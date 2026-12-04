import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/database/app_database.dart';
import '../../core/providers/app_providers.dart';
import '../../core/services/haptic_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/fa_badge.dart';
import '../../core/widgets/mono_bottom_sheet.dart';
import '../../core/widgets/mono_card.dart';

/// Opens the reusable 4-digit SHA-256 PIN manager bottom sheet (Set / Change / Remove).
Future<void> showVaultPinManagerSheet(
  BuildContext context,
  WidgetRef ref, {
  VoidCallback? onPinStateChanged,
}) async {
  HapticService.light();
  final bool hasPin = await ref.read(backupServiceProvider).hasPin();
  if (!context.mounted) return;

  await showMonoBottomSheet<void>(
    context: context,
    title: hasPin ? 'Manage Vault PIN' : 'Set Vault PIN',
    subtitle: 'Local SHA-256 lock protecting your private progress photos',
    builder: (BuildContext _) {
      return _VaultPinManagerSheet(
        initiallyHasPin: hasPin,
        onPinStateChanged: onPinStateChanged,
      );
    },
  );
}

/// Private local progress photo vault with SHA-256 4-digit PIN lock,
/// Camera/Gallery import into local app storage, date-grouped grid, and
/// interactive Before/After split-screen comparison slider.
class PhotoVaultScreen extends ConsumerStatefulWidget {
  const PhotoVaultScreen({super.key});

  @override
  ConsumerState<PhotoVaultScreen> createState() => _PhotoVaultScreenState();
}

class _PhotoVaultScreenState extends ConsumerState<PhotoVaultScreen> {
  final ImagePicker _picker = ImagePicker();

  bool _checkingLock = true;
  bool _hasPin = false;
  bool _isLocked = false;
  String _pinInput = '';
  String? _pinError;
  bool _verifyingPin = false;

  String _selectedPose = 'front';
  String _captureDateKey = AppDatabase.formatDateKey(DateTime.now());
  bool _importingPhoto = false;

  String? _beforePhotoPath;
  String? _afterPhotoPath;
  double _splitFraction = 0.5;

  @override
  void initState() {
    super.initState();
    _loadPinStatus();
  }

  Future<void> _loadPinStatus() async {
    final bool hasPin = await ref.read(backupServiceProvider).hasPin();
    if (!mounted) return;
    setState(() {
      _hasPin = hasPin;
      _isLocked = hasPin;
      _checkingLock = false;
      _pinInput = '';
      _pinError = null;
    });
  }

  Future<void> _refreshPinFlagOnly() async {
    final bool hasPin = await ref.read(backupServiceProvider).hasPin();
    if (!mounted) return;
    setState(() {
      _hasPin = hasPin;
      if (!hasPin) {
        _isLocked = false;
      }
    });
  }

  Future<void> _onUnlockDigit(String digit) async {
    if (_verifyingPin || _pinInput.length >= 4) return;
    HapticService.light();
    final String next = '$_pinInput$digit';
    setState(() {
      _pinInput = next;
      _pinError = null;
    });

    if (next.length == 4) {
      setState(() => _verifyingPin = true);
      final bool valid = await ref.read(backupServiceProvider).verifyPin(next);
      if (!mounted) return;
      if (valid) {
        HapticService.medium();
        setState(() {
          _isLocked = false;
          _verifyingPin = false;
          _pinInput = '';
          _pinError = null;
        });
      } else {
        HapticService.heavy();
        setState(() {
          _verifyingPin = false;
          _pinInput = '';
          _pinError = 'Incorrect PIN. Try again.';
        });
      }
    }
  }

  void _onUnlockBackspace() {
    if (_verifyingPin || _pinInput.isEmpty) return;
    HapticService.selection();
    setState(() {
      _pinInput = _pinInput.substring(0, _pinInput.length - 1);
      _pinError = null;
    });
  }

  Future<void> _pickAndStorePhoto({
    required ImageSource source,
    required String pose,
    required String dateKey,
  }) async {
    if (_importingPhoto) return;
    setState(() => _importingPhoto = true);

    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: 88,
        maxWidth: 2048,
      );
      if (picked == null) {
        if (mounted) setState(() => _importingPhoto = false);
        return;
      }

      final Directory appDir = await getApplicationDocumentsDirectory();
      final Directory vaultDir = Directory(p.join(appDir.path, 'vault'));
      if (!vaultDir.existsSync()) {
        await vaultDir.create(recursive: true);
      }

      final int stamp = DateTime.now().millisecondsSinceEpoch;
      final String destPath = p.join(
        vaultDir.path,
        '${dateKey}_${pose}_$stamp.jpg',
      );
      await File(picked.path).copy(destPath);

      final BodyMeasurementsCompanion companion = switch (pose) {
        'side' => BodyMeasurementsCompanion(
            dateKey: Value<String>(dateKey),
            sidePhotoPath: Value<String?>(destPath),
          ),
        'back' => BodyMeasurementsCompanion(
            dateKey: Value<String>(dateKey),
            backPhotoPath: Value<String?>(destPath),
          ),
        _ => BodyMeasurementsCompanion(
            dateKey: Value<String>(dateKey),
            frontPhotoPath: Value<String?>(destPath),
          ),
      };

      await ref.read(metricsDaoProvider).upsertBodyMeasurement(companion);
      HapticService.medium();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Saved ${_poseTitle(pose)} photo to private vault ($dateKey).',
            ),
          ),
        );
      }
    } on PlatformException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.message ?? 'Camera or photo library access was denied.',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not import photo: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _importingPhoto = false);
      }
    }
  }

  Future<void> _pickCaptureDate() async {
    final DateTime now = DateTime.now();
    final DateTime initial = AppDatabase.parseDateKey(_captureDateKey);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(now) ? now : initial,
      firstDate: DateTime(2018),
      lastDate: now,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _captureDateKey = AppDatabase.formatDateKey(picked);
    });
  }

  Future<void> _deletePhoto(_VaultPhotoRecord photo) async {
    final MonoPalette mono = context.mono;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(
            'Remove Vault Photo?',
            style: AppTypography.headline(mono.primary),
          ),
          content: Text(
            'Permanently delete this ${_poseTitle(photo.pose)} photo from ${photo.dateKey}?',
            style: AppTypography.body(mono.secondary),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    final BodyMeasurementsCompanion clearCompanion = switch (photo.pose) {
      'side' => BodyMeasurementsCompanion(
          dateKey: Value<String>(photo.dateKey),
          sidePhotoPath: const Value<String?>(null),
        ),
      'back' => BodyMeasurementsCompanion(
          dateKey: Value<String>(photo.dateKey),
          backPhotoPath: const Value<String?>(null),
        ),
      _ => BodyMeasurementsCompanion(
          dateKey: Value<String>(photo.dateKey),
          frontPhotoPath: const Value<String?>(null),
        ),
    };

    await ref.read(metricsDaoProvider).upsertBodyMeasurement(clearCompanion);

    try {
      final File file = File(photo.path);
      if (file.existsSync()) {
        await file.delete();
      }
    } catch (_) {
      // Ignore file system errors if file was already removed externally.
    }

    HapticService.light();
    if (mounted) {
      setState(() {
        if (_beforePhotoPath == photo.path) _beforePhotoPath = null;
        if (_afterPhotoPath == photo.path) _afterPhotoPath = null;
      });
    }
  }

  Future<void> _openPhotoPicker({
    required List<_VaultPhotoRecord> allPhotos,
    required bool selectingBefore,
  }) async {
    HapticService.light();
    final MonoPalette mono = context.mono;
    await showMonoBottomSheet<void>(
      context: context,
      title: selectingBefore ? 'Select Before Photo' : 'Select After Photo',
      subtitle: 'Choose any local vault photo for side-by-side comparison',
      builder: (BuildContext sheetContext) {
        return ListView.separated(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          itemCount: allPhotos.length,
          separatorBuilder: (BuildContext _, int __) =>
              const SizedBox(height: 10),
          itemBuilder: (BuildContext _, int index) {
            final _VaultPhotoRecord item = allPhotos[index];
            final bool isCurrent = selectingBefore
                ? item.path == _beforePhotoPath
                : item.path == _afterPhotoPath;

            return InkWell(
              onTap: () {
                HapticService.selection();
                setState(() {
                  if (selectingBefore) {
                    _beforePhotoPath = item.path;
                  } else {
                    _afterPhotoPath = item.path;
                  }
                });
                Navigator.of(sheetContext).pop();
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: mono.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isCurrent ? mono.emphasis : mono.border,
                    width: mono.borderWidth,
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(item.path),
                        width: 48,
                        height: 60,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            _formatShortDate(item.dateKey),
                            style: AppTypography.title(mono.primary)
                                .copyWith(fontSize: 15),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${_poseTitle(item.pose)} pose'
                            '${item.navyBodyFatPct != null ? ' · ${item.navyBodyFatPct!.toStringAsFixed(1)}% BF' : ''}',
                            style: AppTypography.caption(mono.secondary),
                          ),
                        ],
                      ),
                    ),
                    if (isCurrent)
                      const FaBadge(
                        icon: FontAwesomeIcons.check,
                        inverted: true,
                        size: 28,
                        iconSize: 12,
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openPhotoDetail(_VaultPhotoRecord photo) async {
    HapticService.light();
    final MonoPalette mono = context.mono;
    await showMonoBottomSheet<void>(
      context: context,
      title: '${_poseTitle(photo.pose)} Pose',
      subtitle: _formatShortDate(photo.dateKey),
      builder: (BuildContext sheetContext) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 3 / 4,
                  child: InteractiveViewer(
                    minScale: 1.0,
                    maxScale: 4.0,
                    child: Image.file(
                      File(photo.path),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        HapticService.selection();
                        setState(() => _beforePhotoPath = photo.path);
                        Navigator.of(sheetContext).pop();
                      },
                      child: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('Set Before'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        HapticService.selection();
                        setState(() => _afterPhotoPath = photo.path);
                        Navigator.of(sheetContext).pop();
                      },
                      child: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('Set After'),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  _deletePhoto(photo);
                },
                icon: FaIcon(
                  FontAwesomeIcons.trashCan,
                  size: 13,
                  color: mono.primary,
                ),
                label: const Text('Remove Photo'),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openSlotImportSheet({
    required String dateKey,
    required String pose,
  }) async {
    HapticService.light();
    final MonoPalette mono = context.mono;
    await showMonoBottomSheet<void>(
      context: context,
      title: 'Add ${_poseTitle(pose)} Photo',
      subtitle: _formatShortDate(dateKey),
      builder: (BuildContext sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Row(
            children: <Widget>[
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    _pickAndStorePhoto(
                      source: ImageSource.camera,
                      pose: pose,
                      dateKey: dateKey,
                    );
                  },
                  icon: FaIcon(
                    FontAwesomeIcons.cameraRetro,
                    size: 14,
                    color: mono.onEmphasis,
                  ),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Camera'),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    _pickAndStorePhoto(
                      source: ImageSource.gallery,
                      pose: pose,
                      dateKey: dateKey,
                    );
                  },
                  icon: FaIcon(
                    FontAwesomeIcons.images,
                    size: 14,
                    color: mono.primary,
                  ),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Gallery'),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static String _poseTitle(String pose) {
    return switch (pose) {
      'side' => 'Side',
      'back' => 'Back',
      _ => 'Front',
    };
  }

  static String _formatShortDate(String dateKey) {
    try {
      return DateFormat('MMM d, y').format(AppDatabase.parseDateKey(dateKey));
    } catch (_) {
      return dateKey;
    }
  }

  static String _formatCompactDate(String dateKey) {
    try {
      return DateFormat('MMM d').format(AppDatabase.parseDateKey(dateKey));
    } catch (_) {
      return dateKey;
    }
  }

  static List<_VaultPhotoRecord> _extractExistingPhotos(
    List<BodyMeasurement> rows,
  ) {
    final List<_VaultPhotoRecord> list = <_VaultPhotoRecord>[];
    for (final BodyMeasurement row in rows) {
      final List<(String, String?)> slots = <(String, String?)>[
        ('front', row.frontPhotoPath),
        ('side', row.sidePhotoPath),
        ('back', row.backPhotoPath),
      ];
      for (final (String pose, String? path) in slots) {
        if (path != null && path.isNotEmpty && File(path).existsSync()) {
          list.add(
            _VaultPhotoRecord(
              dateKey: row.dateKey,
              pose: pose,
              path: path,
              navyBodyFatPct: row.navyBodyFatPct,
              waistCm: row.waistCm,
            ),
          );
        }
      }
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;

    if (_checkingLock) {
      return Scaffold(
        backgroundColor: mono.canvas,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: Center(
            child: FaBadge(
              icon: FontAwesomeIcons.arrowLeft,
              size: 36,
              iconSize: 15,
              onTap: () => Navigator.of(context).maybePop(),
            ),
          ),
          title: const Text('Photo Vault'),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_hasPin && _isLocked) {
      return Scaffold(
        backgroundColor: mono.canvas,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: Center(
            child: FaBadge(
              icon: FontAwesomeIcons.arrowLeft,
              size: 36,
              iconSize: 15,
              onTap: () {
                HapticService.light();
                Navigator.of(context).maybePop();
              },
            ),
          ),
          title: const Text('Private Photo Vault'),
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
              child: _MonoPinPad(
                icon: FontAwesomeIcons.lock,
                title: 'Vault Locked',
                subtitle: 'Enter your 4-digit PIN to decrypt local progress photos',
                enteredLength: _pinInput.length,
                errorText: _pinError,
                busy: _verifyingPin,
                onDigit: _onUnlockDigit,
                onBackspace: _onUnlockBackspace,
                onClear: () {
                  HapticService.selection();
                  setState(() {
                    _pinInput = '';
                    _pinError = null;
                  });
                },
              ),
            ),
          ),
        ),
      );
    }

    final AsyncValue<List<BodyMeasurement>> rowsAsync =
        ref.watch(bodyMeasurementsStreamProvider);

    return Scaffold(
      backgroundColor: mono.canvas,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: Center(
          child: FaBadge(
            icon: FontAwesomeIcons.arrowLeft,
            size: 36,
            iconSize: 15,
            onTap: () {
              HapticService.light();
              Navigator.of(context).maybePop();
            },
          ),
        ),
        title: const Text('Photo Vault'),
        actions: <Widget>[
          if (_hasPin)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FaBadge(
                icon: FontAwesomeIcons.lock,
                size: 36,
                iconSize: 14,
                onTap: () {
                  HapticService.medium();
                  setState(() {
                    _isLocked = true;
                    _pinInput = '';
                    _pinError = null;
                  });
                },
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: InkWell(
              onTap: () => showVaultPinManagerSheet(
                context,
                ref,
                onPinStateChanged: _refreshPinFlagOnly,
              ),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: mono.elevated,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: mono.border,
                    width: mono.borderWidth,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    FaIcon(
                      _hasPin
                          ? FontAwesomeIcons.shieldHalved
                          : FontAwesomeIcons.lockOpen,
                      size: 12,
                      color: mono.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _hasPin ? 'PIN On' : 'Set PIN',
                      style: AppTypography.caption(mono.primary).copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: rowsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object err, StackTrace _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Unable to load vault photos: $err',
              style: AppTypography.body(mono.secondary),
            ),
          ),
        ),
        data: (List<BodyMeasurement> allRows) {
          final List<_VaultPhotoRecord> allPhotos =
              _extractExistingPhotos(allRows);

          // Resolve Before / After defaults cleanly if unset or deleted.
          _VaultPhotoRecord? beforePhoto;
          _VaultPhotoRecord? afterPhoto;
          if (allPhotos.length >= 2) {
            for (final _VaultPhotoRecord pItem in allPhotos) {
              if (pItem.path == _beforePhotoPath) beforePhoto = pItem;
              if (pItem.path == _afterPhotoPath) afterPhoto = pItem;
            }
            afterPhoto ??= allPhotos.first;
            if (beforePhoto == null || beforePhoto.path == afterPhoto.path) {
              // Prefer oldest photo with matching pose when available.
              _VaultPhotoRecord? samePoseOldest;
              for (int i = allPhotos.length - 1; i >= 0; i--) {
                if (allPhotos[i].path != afterPhoto.path &&
                    allPhotos[i].pose == afterPhoto.pose) {
                  samePoseOldest = allPhotos[i];
                  break;
                }
              }
              beforePhoto = samePoseOldest ?? allPhotos.last;
            }
          }

          final List<BodyMeasurement> dateGroups = allRows.where((
            BodyMeasurement r,
          ) {
            final bool f = r.frontPhotoPath != null &&
                r.frontPhotoPath!.isNotEmpty &&
                File(r.frontPhotoPath!).existsSync();
            final bool s = r.sidePhotoPath != null &&
                r.sidePhotoPath!.isNotEmpty &&
                File(r.sidePhotoPath!).existsSync();
            final bool b = r.backPhotoPath != null &&
                r.backPhotoPath!.isNotEmpty &&
                File(r.backPhotoPath!).existsSync();
            return f || s || b;
          }).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: <Widget>[
              // Capture & Import Card
              MonoCard(
                accentColor: mono.accentCarbs,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'LOCAL ENCRYPTED STORAGE',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.microLabel(mono.muted),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Capture Progress Photo',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.title(mono.primary),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          flex: 0,
                          child: InkWell(
                            onTap: _pickCaptureDate,
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: mono.elevated,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: mono.border,
                                  width: mono.borderWidth,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  FaIcon(
                                    FontAwesomeIcons.calendarDay,
                                    size: 11,
                                    color: mono.secondary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    _formatCompactDate(_captureDateKey),
                                    style: AppTypography.monoNumber(
                                      mono.primary,
                                      size: 11,
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Pose selector pills
                    Row(
                      children: const <String>['front', 'side', 'back']
                          .map((String pose) {
                        final bool selected = _selectedPose == pose;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: pose == 'back' ? 0 : 8,
                            ),
                            child: InkWell(
                              onTap: () {
                                HapticService.selection();
                                setState(() => _selectedPose = pose);
                              },
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 9,
                                  horizontal: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? mono.emphasis
                                      : mono.elevated,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: selected
                                        ? mono.emphasis
                                        : mono.border,
                                    width: mono.borderWidth,
                                  ),
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    _poseTitle(pose),
                                    textAlign: TextAlign.center,
                                    style: AppTypography.subtitle(
                                      selected ? mono.onEmphasis : mono.primary,
                                    ).copyWith(fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: <Widget>[
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _importingPhoto
                                ? null
                                : () => _pickAndStorePhoto(
                                      source: ImageSource.camera,
                                      pose: _selectedPose,
                                      dateKey: _captureDateKey,
                                    ),
                            icon: FaIcon(
                              FontAwesomeIcons.cameraRetro,
                              size: 14,
                              color: mono.onEmphasis,
                            ),
                            label: const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('Camera'),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _importingPhoto
                                ? null
                                : () => _pickAndStorePhoto(
                                      source: ImageSource.gallery,
                                      pose: _selectedPose,
                                      dateKey: _captureDateKey,
                                    ),
                            icon: FaIcon(
                              FontAwesomeIcons.images,
                              size: 14,
                              color: mono.primary,
                            ),
                            label: const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('Gallery'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Interactive Before / After Split-Screen Comparison Slider
              if (beforePhoto != null && afterPhoto != null) ...<Widget>[
                MonoCard(
                  elevated: true,
                  accentColor: mono.accentCarbs,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          FaBadge(
                            icon: FontAwesomeIcons.arrowsLeftRight,
                            inverted: true,
                            accentColor: mono.accentCarbs,
                            size: 34,
                            iconSize: 13,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'BEFORE / AFTER COMPARISON',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.microLabel(mono.muted),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Drag handle to compare side-by-side',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.caption(mono.secondary),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          FaBadge(
                            icon: FontAwesomeIcons.arrowsLeftRight,
                            size: 32,
                            iconSize: 12,
                            onTap: () {
                              HapticService.selection();
                              setState(() {
                                final String tempBefore = beforePhoto!.path;
                                _beforePhotoPath = afterPhoto!.path;
                                _afterPhotoPath = tempBefore;
                              });
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Photo Pickers
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _ComparisonSelectorChip(
                              label: 'BEFORE',
                              value:
                                  '${_formatCompactDate(beforePhoto.dateKey)} · ${_poseTitle(beforePhoto.pose)}',
                              onTap: () => _openPhotoPicker(
                                allPhotos: allPhotos,
                                selectingBefore: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _ComparisonSelectorChip(
                              label: 'AFTER',
                              value:
                                  '${_formatCompactDate(afterPhoto.dateKey)} · ${_poseTitle(afterPhoto.pose)}',
                              onTap: () => _openPhotoPicker(
                                allPhotos: allPhotos,
                                selectingBefore: false,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Interactive Split-Screen Viewport
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: AspectRatio(
                          aspectRatio: 3 / 4,
                          child: LayoutBuilder(
                            builder: (
                              BuildContext context,
                              BoxConstraints constraints,
                            ) {
                              final double width = constraints.maxWidth;
                              final double height = constraints.maxHeight;
                              final double dividerX = width * _splitFraction;

                              return GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTapDown: (TapDownDetails details) {
                                  if (width <= 0) return;
                                  setState(() {
                                    _splitFraction =
                                        (details.localPosition.dx / width)
                                            .clamp(0.05, 0.95)
                                            .toDouble();
                                  });
                                },
                                onHorizontalDragUpdate:
                                    (DragUpdateDetails details) {
                                  if (width <= 0) return;
                                  setState(() {
                                    _splitFraction =
                                        (details.localPosition.dx / width)
                                            .clamp(0.05, 0.95)
                                            .toDouble();
                                  });
                                },
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: <Widget>[
                                    // Right (After) photo layer
                                    Image.file(
                                      File(afterPhoto!.path),
                                      fit: BoxFit.cover,
                                      width: width,
                                      height: height,
                                    ),

                                    // Left (Before) clipped photo layer
                                    ClipRect(
                                      clipper: _HorizontalSplitClipper(
                                        _splitFraction,
                                      ),
                                      child: Image.file(
                                        File(beforePhoto!.path),
                                        fit: BoxFit.cover,
                                        width: width,
                                        height: height,
                                      ),
                                    ),

                                    // Crisp Vertical White Divider Line
                                    Positioned(
                                      left: dividerX - 1.0,
                                      top: 0,
                                      bottom: 0,
                                      child: Container(
                                        width: 2.0,
                                        decoration: BoxDecoration(
                                          color: AppColors.pureWhite,
                                          boxShadow: <BoxShadow>[
                                            BoxShadow(
                                              color: AppColors.voidBlack
                                                  .withValues(alpha: 0.65),
                                              blurRadius: 4,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),

                                    // Center Circular Drag Handle
                                    Positioned(
                                      left: dividerX - 19,
                                      top: (height / 2) - 19,
                                      child: Container(
                                        width: 38,
                                        height: 38,
                                        decoration: BoxDecoration(
                                          color: AppColors.pureWhite,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: AppColors.voidBlack,
                                            width: 1.5,
                                          ),
                                          boxShadow: <BoxShadow>[
                                            BoxShadow(
                                              color: AppColors.voidBlack
                                                  .withValues(alpha: 0.45),
                                              blurRadius: 8,
                                            ),
                                          ],
                                        ),
                                        child: const Center(
                                          child: FaIcon(
                                            FontAwesomeIcons.arrowsLeftRight,
                                            size: 13,
                                            color: AppColors.voidBlack,
                                          ),
                                        ),
                                      ),
                                    ),

                                    // Corner Labels
                                    Positioned(
                                      left: 10,
                                      top: 10,
                                      child: _OverlayPhotoTag(
                                        text:
                                            'BEFORE · ${_formatCompactDate(beforePhoto.dateKey)}',
                                      ),
                                    ),
                                    Positioned(
                                      right: 10,
                                      top: 10,
                                      child: _OverlayPhotoTag(
                                        text:
                                            'AFTER · ${_formatCompactDate(afterPhoto.dateKey)}',
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
              ] else if (allPhotos.length == 1) ...<Widget>[
                MonoCard(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: <Widget>[
                      const FaBadge(
                        icon: FontAwesomeIcons.arrowsLeftRight,
                        size: 36,
                        iconSize: 14,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Add one more vault photo to unlock the interactive Before / After comparison slider.',
                          style: AppTypography.bodyMuted(mono.secondary),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Gallery Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'VAULT GALLERY',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.microLabel(mono.muted),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    flex: 0,
                    child: Text(
                      '${allPhotos.length} ${allPhotos.length == 1 ? 'photo' : 'photos'}',
                      style: AppTypography.monoNumber(
                        mono.secondary,
                        size: 11,
                        weight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              if (dateGroups.isEmpty)
                MonoCard(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: <Widget>[
                      const FaBadge(
                        icon: FontAwesomeIcons.cameraRetro,
                        size: 48,
                        iconSize: 20,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Your Private Vault is Empty',
                        style: AppTypography.title(mono.primary),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'All progress photos stay 100% inside your device\'s local storage — never uploaded to any cloud.',
                        textAlign: TextAlign.center,
                        style: AppTypography.bodyMuted(mono.secondary),
                      ),
                    ],
                  ),
                )
              else
                ...dateGroups.map((BodyMeasurement row) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: MonoCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  _formatShortDate(row.dateKey),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.title(mono.primary)
                                      .copyWith(fontSize: 15),
                                ),
                              ),
                              if (row.navyBodyFatPct != null) ...<Widget>[
                                const SizedBox(width: 8),
                                Text(
                                  '${row.navyBodyFatPct!.toStringAsFixed(1)}% BF',
                                  style: AppTypography.monoNumber(
                                    mono.secondary,
                                    size: 11.5,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: _VaultPoseTile(
                                  pose: 'front',
                                  path: row.frontPhotoPath,
                                  onView: (String path) => _openPhotoDetail(
                                    _VaultPhotoRecord(
                                      dateKey: row.dateKey,
                                      pose: 'front',
                                      path: path,
                                      navyBodyFatPct: row.navyBodyFatPct,
                                      waistCm: row.waistCm,
                                    ),
                                  ),
                                  onAdd: () => _openSlotImportSheet(
                                    dateKey: row.dateKey,
                                    pose: 'front',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _VaultPoseTile(
                                  pose: 'side',
                                  path: row.sidePhotoPath,
                                  onView: (String path) => _openPhotoDetail(
                                    _VaultPhotoRecord(
                                      dateKey: row.dateKey,
                                      pose: 'side',
                                      path: path,
                                      navyBodyFatPct: row.navyBodyFatPct,
                                      waistCm: row.waistCm,
                                    ),
                                  ),
                                  onAdd: () => _openSlotImportSheet(
                                    dateKey: row.dateKey,
                                    pose: 'side',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _VaultPoseTile(
                                  pose: 'back',
                                  path: row.backPhotoPath,
                                  onView: (String path) => _openPhotoDetail(
                                    _VaultPhotoRecord(
                                      dateKey: row.dateKey,
                                      pose: 'back',
                                      path: path,
                                      navyBodyFatPct: row.navyBodyFatPct,
                                      waistCm: row.waistCm,
                                    ),
                                  ),
                                  onAdd: () => _openSlotImportSheet(
                                    dateKey: row.dateKey,
                                    pose: 'back',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }
}

class _VaultPhotoRecord {
  const _VaultPhotoRecord({
    required this.dateKey,
    required this.pose,
    required this.path,
    this.navyBodyFatPct,
    this.waistCm,
  });

  final String dateKey;
  final String pose;
  final String path;
  final double? navyBodyFatPct;
  final double? waistCm;
}

class _HorizontalSplitClipper extends CustomClipper<Rect> {
  const _HorizontalSplitClipper(this.fraction);

  final double fraction;

  @override
  Rect getClip(Size size) {
    return Rect.fromLTWH(0, 0, size.width * fraction, size.height);
  }

  @override
  bool shouldReclip(covariant _HorizontalSplitClipper oldClipper) {
    return oldClipper.fraction != fraction;
  }
}

class _OverlayPhotoTag extends StatelessWidget {
  const _OverlayPhotoTag({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.voidBlack.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.pureWhite.withValues(alpha: 0.28),
          width: 1,
        ),
      ),
      child: Text(
        text,
        style: AppTypography.microLabel(AppColors.pureWhite).copyWith(
          fontSize: 9.5,
        ),
      ),
    );
  }
}

class _ComparisonSelectorChip extends StatelessWidget {
  const _ComparisonSelectorChip({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: mono.card,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: mono.border, width: mono.borderWidth),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label,
              style: AppTypography.microLabel(mono.muted).copyWith(fontSize: 9),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption(mono.primary).copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VaultPoseTile extends StatelessWidget {
  const _VaultPoseTile({
    required this.pose,
    required this.path,
    required this.onView,
    required this.onAdd,
  });

  final String pose;
  final String? path;
  final ValueChanged<String> onView;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final bool exists =
        path != null && path!.isNotEmpty && File(path!).existsSync();
    final String label = switch (pose) {
      'side' => 'SIDE',
      'back' => 'BACK',
      _ => 'FRONT',
    };

    if (exists) {
      return GestureDetector(
        onTap: () => onView(path!),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: 3 / 4,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                Image.file(File(path!), fit: BoxFit.cover),
                Positioned(
                  left: 6,
                  bottom: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.voidBlack.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      label,
                      style: AppTypography.microLabel(AppColors.pureWhite)
                          .copyWith(fontSize: 8.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return InkWell(
      onTap: onAdd,
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: 3 / 4,
        child: Container(
          decoration: BoxDecoration(
            color: mono.elevated,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: mono.border, width: mono.borderWidth),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              FaIcon(FontAwesomeIcons.plus, size: 14, color: mono.muted),
              const SizedBox(height: 6),
              Text(
                label,
                style: AppTypography.microLabel(mono.muted).copyWith(
                  fontSize: 9,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonoPinPad extends StatelessWidget {
  const _MonoPinPad({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.enteredLength,
    required this.onDigit,
    required this.onBackspace,
    required this.onClear,
    this.errorText,
    this.busy = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final int enteredLength;
  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback onClear;
  final String? errorText;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        FaBadge(
          icon: icon,
          inverted: true,
          size: 56,
          iconSize: 22,
          borderRadius: 16,
        ),
        const SizedBox(height: 16),
        Text(
          title,
          style: AppTypography.headline(mono.primary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: AppTypography.bodyMuted(mono.secondary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),

        // 4-Digit Dot Indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List<Widget>.generate(4, (int idx) {
            final bool filled = idx < enteredLength;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              margin: const EdgeInsets.symmetric(horizontal: 10),
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: filled ? mono.emphasis : Colors.transparent,
                border: Border.all(
                  color: filled ? mono.emphasis : mono.muted,
                  width: 1.5,
                ),
              ),
            );
          }),
        ),

        const SizedBox(height: 14),
        SizedBox(
          height: 20,
          child: errorText != null
              ? Text(
                  errorText!,
                  style: AppTypography.caption(mono.emphasis).copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                )
              : const SizedBox.shrink(),
        ),
        const SizedBox(height: 16),

        // Numeric Keypad 1-9, Clear, 0, Backspace
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 276),
          child: GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.25,
            children: <Widget>[
              for (final String d in const <String>[
                '1',
                '2',
                '3',
                '4',
                '5',
                '6',
                '7',
                '8',
                '9',
              ])
                _PinKey(
                  label: d,
                  enabled: !busy,
                  onTap: () => onDigit(d),
                ),
              _PinKey(
                label: 'CLR',
                isMuted: true,
                enabled: !busy && enteredLength > 0,
                onTap: onClear,
              ),
              _PinKey(
                label: '0',
                enabled: !busy,
                onTap: () => onDigit('0'),
              ),
              _PinKey(
                icon: FontAwesomeIcons.deleteLeft,
                isMuted: true,
                enabled: !busy && enteredLength > 0,
                onTap: onBackspace,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PinKey extends StatelessWidget {
  const _PinKey({
    this.label,
    this.icon,
    required this.onTap,
    this.enabled = true,
    this.isMuted = false,
  });

  final String? label;
  final IconData? icon;
  final VoidCallback onTap;
  final bool enabled;
  final bool isMuted;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final BorderRadius radius = BorderRadius.circular(14);

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          color: isMuted ? mono.card : mono.elevated,
          borderRadius: radius,
          border: Border.all(color: mono.border, width: mono.borderWidth),
        ),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: radius,
          splashColor: mono.primary.withValues(alpha: 0.1),
          child: Center(
            child: icon != null
                ? FaIcon(
                    icon!,
                    size: 18,
                    color: enabled ? mono.primary : mono.muted,
                  )
                : Text(
                    label ?? '',
                    style: isMuted
                        ? AppTypography.caption(
                            enabled ? mono.secondary : mono.muted,
                          ).copyWith(fontWeight: FontWeight.w700)
                        : AppTypography.monoNumber(
                            enabled ? mono.emphasis : mono.muted,
                            size: 22,
                            weight: FontWeight.w600,
                          ),
                  ),
          ),
        ),
      ),
    );
  }
}

enum _PinFlowStep {
  menu,
  verifyForChange,
  verifyForRemove,
  enterNew,
  confirmNew,
}

class _VaultPinManagerSheet extends ConsumerStatefulWidget {
  const _VaultPinManagerSheet({
    required this.initiallyHasPin,
    this.onPinStateChanged,
  });

  final bool initiallyHasPin;
  final VoidCallback? onPinStateChanged;

  @override
  ConsumerState<_VaultPinManagerSheet> createState() =>
      _VaultPinManagerSheetState();
}

class _VaultPinManagerSheetState extends ConsumerState<_VaultPinManagerSheet> {
  late _PinFlowStep _step;
  String _currentEntry = '';
  String _firstNewPin = '';
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _step = widget.initiallyHasPin ? _PinFlowStep.menu : _PinFlowStep.enterNew;
  }

  Future<void> _onDigit(String digit) async {
    if (_busy || _currentEntry.length >= 4) return;
    HapticService.light();
    final String next = '$_currentEntry$digit';
    setState(() {
      _currentEntry = next;
      _error = null;
    });

    if (next.length < 4) return;

    if (_step == _PinFlowStep.verifyForChange ||
        _step == _PinFlowStep.verifyForRemove) {
      setState(() => _busy = true);
      final bool ok = await ref.read(backupServiceProvider).verifyPin(next);
      if (!mounted) return;
      if (!ok) {
        HapticService.heavy();
        setState(() {
          _busy = false;
          _currentEntry = '';
          _error = 'Current PIN does not match.';
        });
        return;
      }

      if (_step == _PinFlowStep.verifyForRemove) {
        await ref.read(backupServiceProvider).clearPin();
        widget.onPinStateChanged?.call();
        HapticService.medium();
        if (mounted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Vault PIN lock removed.')),
          );
        }
        return;
      }

      HapticService.selection();
      setState(() {
        _busy = false;
        _currentEntry = '';
        _step = _PinFlowStep.enterNew;
      });
      return;
    }

    if (_step == _PinFlowStep.enterNew) {
      HapticService.selection();
      setState(() {
        _firstNewPin = next;
        _currentEntry = '';
        _step = _PinFlowStep.confirmNew;
      });
      return;
    }

    if (_step == _PinFlowStep.confirmNew) {
      if (next != _firstNewPin) {
        HapticService.heavy();
        setState(() {
          _currentEntry = '';
          _firstNewPin = '';
          _step = _PinFlowStep.enterNew;
          _error = 'PINs did not match. Enter a new 4-digit PIN.';
        });
        return;
      }

      setState(() => _busy = true);
      await ref.read(backupServiceProvider).savePin(next);
      widget.onPinStateChanged?.call();
      HapticService.medium();
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('4-digit SHA-256 Vault PIN saved.')),
        );
      }
    }
  }

  void _onBackspace() {
    if (_busy || _currentEntry.isEmpty) return;
    HapticService.selection();
    setState(() {
      _currentEntry = _currentEntry.substring(0, _currentEntry.length - 1);
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;

    if (_step == _PinFlowStep.menu) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: mono.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: mono.border, width: mono.borderWidth),
              ),
              child: Row(
                children: <Widget>[
                  const FaBadge(
                    icon: FontAwesomeIcons.shieldHalved,
                    inverted: true,
                    size: 38,
                    iconSize: 16,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Vault PIN Lock Active',
                          style: AppTypography.title(mono.primary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Secured locally with domain-separated SHA-256 digest.',
                          style: AppTypography.caption(mono.secondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                HapticService.light();
                setState(() {
                  _step = _PinFlowStep.verifyForChange;
                  _currentEntry = '';
                  _error = null;
                });
              },
              icon: FaIcon(
                FontAwesomeIcons.key,
                size: 13,
                color: mono.onEmphasis,
              ),
              label: const Text('Change 4-Digit PIN'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () {
                HapticService.light();
                setState(() {
                  _step = _PinFlowStep.verifyForRemove;
                  _currentEntry = '';
                  _error = null;
                });
              },
              icon: FaIcon(
                FontAwesomeIcons.lockOpen,
                size: 13,
                color: mono.primary,
              ),
              label: const Text('Remove PIN Lock'),
            ),
          ],
        ),
      );
    }

    final (IconData icon, String title, String subtitle) = switch (_step) {
      _PinFlowStep.verifyForChange => (
          FontAwesomeIcons.lock,
          'Verify Current PIN',
          'Enter your existing 4-digit PIN before setting a new one',
        ),
      _PinFlowStep.verifyForRemove => (
          FontAwesomeIcons.lockOpen,
          'Confirm PIN Removal',
          'Enter your current 4-digit PIN to disable vault lock',
        ),
      _PinFlowStep.confirmNew => (
          FontAwesomeIcons.shieldHalved,
          'Confirm New PIN',
          'Re-enter your 4-digit PIN to confirm',
        ),
      _ => (
          FontAwesomeIcons.key,
          'Create 4-Digit PIN',
          'Choose a 4-digit numeric passcode for your local photo vault',
        ),
    };

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
      child: _MonoPinPad(
        icon: icon,
        title: title,
        subtitle: subtitle,
        enteredLength: _currentEntry.length,
        errorText: _error,
        busy: _busy,
        onDigit: _onDigit,
        onBackspace: _onBackspace,
        onClear: () {
          HapticService.selection();
          setState(() {
            _currentEntry = '';
            _error = null;
          });
        },
      ),
    );
  }
}

import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';

import '../../core/database/app_database.dart';
import '../../core/providers/app_providers.dart';
import '../../core/services/haptic_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/unit_formatter.dart';
import '../../core/widgets/fa_badge.dart';
import '../../core/widgets/mono_bottom_sheet.dart';
import '../../core/widgets/mono_card.dart';
import 'photo_vault_screen.dart';

/// Complete local-first Settings screen covering appearance, accessibility,
/// units & anthropometric profile, step & hydration scheduling, vault PIN
/// security, JSON/CSV data ownership, and app provenance.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  double? _draftStepGoal;
  double? _draftWaterGoalMl;
  bool _hasPin = false;
  bool _busyBackup = false;
  bool _sendingTestNotification = false;

  @override
  void initState() {
    super.initState();
    _loadPinStatus();
  }

  Future<void> _loadPinStatus() async {
    final bool hasPin = await ref.read(backupServiceProvider).hasPin();
    if (!mounted) return;
    setState(() => _hasPin = hasPin);
  }

  Future<void> _pickWakeTime({
    required bool isStart,
    required int currentMinutes,
  }) async {
    final int clamped = currentMinutes.clamp(0, 1439);
    final TimeOfDay initial = TimeOfDay(
      hour: clamped ~/ 60,
      minute: clamped % 60,
    );

    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked == null || !mounted) return;

    final int minutes = picked.hour * 60 + picked.minute;
    HapticService.selection();

    if (isStart) {
      await ref
          .read(profileDaoProvider)
          .updateHydrationSettings(wakeStartMinutes: minutes);
    } else {
      await ref
          .read(profileDaoProvider)
          .updateHydrationSettings(wakeEndMinutes: minutes);
    }
    await ref.read(nutroActionsProvider).syncHydrationReminders();
  }

  Future<void> _sendTestNotification() async {
    if (_sendingTestNotification) return;
    setState(() => _sendingTestNotification = true);
    HapticService.medium();

    try {
      final notificationService = ref.read(notificationServiceProvider);
      await notificationService.requestPermissions();
      await notificationService.showInstantHydrationTestNotification();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Test hydration notification dispatched.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Notification dispatch failed: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _sendingTestNotification = false);
      }
    }
  }

  Future<void> _exportJson() async {
    if (_busyBackup) return;
    setState(() => _busyBackup = true);
    HapticService.medium();

    try {
      await ref.read(backupServiceProvider).exportAndShareJson();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Full 11-table JSON backup ready to share.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('JSON export failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busyBackup = false);
    }
  }

  Future<void> _exportCsv() async {
    if (_busyBackup) return;
    setState(() => _busyBackup = true);
    HapticService.medium();

    try {
      await ref.read(backupServiceProvider).exportAndShareCsv();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Food, weight, step & hydration CSV logs ready.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('CSV export failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busyBackup = false);
    }
  }

  Future<void> _importJson() async {
    if (_busyBackup) return;
    HapticService.light();

    try {
      final FilePickerResult? picked = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: <String>['json'],
        withData: true,
      );
      if (picked == null || picked.files.isEmpty || !mounted) return;

      final PlatformFile file = picked.files.first;
      final String? rawJson;
      if (file.path != null && file.path!.isNotEmpty) {
        rawJson = await File(file.path!).readAsString();
      } else if (file.bytes != null) {
        rawJson = utf8.decode(file.bytes!);
      } else {
        rawJson = null;
      }

      if (rawJson == null || rawJson.trim().isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Selected JSON file is empty.')),
          );
        }
        return;
      }

      if (!mounted) return;
      final MonoPalette mono = context.mono;
      final bool? confirmed = await showDialog<bool>(
        context: context,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            title: Text(
              'Restore JSON Backup?',
              style: AppTypography.headline(mono.primary),
            ),
            content: Text(
              'Importing "${file.name}" will atomically replace your current local SQLite tables with the backup contents. Proceed?',
              style: AppTypography.body(mono.secondary),
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Restore'),
              ),
            ],
          );
        },
      );

      if (confirmed != true || !mounted) return;

      setState(() => _busyBackup = true);
      final Map<String, int> counts =
          await ref.read(backupServiceProvider).importFromJson(rawJson);
      final int totalRows =
          counts.values.fold<int>(0, (int sum, int n) => sum + n);
      await ref.read(nutroActionsProvider).syncHydrationReminders();
      await _loadPinStatus();
      HapticService.medium();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Restored $totalRows records across ${counts.length} tables.',
            ),
          ),
        );
      }
    } on FormatException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Invalid backup file: ${e.message}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Backup import failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busyBackup = false);
    }
  }

  Future<void> _openProfileEditor(UserProfile? profile) async {
    HapticService.light();
    await showMonoBottomSheet<void>(
      context: context,
      title: 'Edit Profile',
      subtitle: 'Biometrics used for Mifflin-St Jeor BMR & US Navy BF%',
      builder: (BuildContext _) => _ProfileEditorSheet(profile: profile),
    );
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final UserProfile? profile = ref.watch(userProfileStreamProvider).valueOrNull;
    final int dynamicWaterGoalMl = ref.watch(effectiveWaterGoalMlProvider);

    final bool darkMode = profile?.darkThemeMode ?? true;
    final bool highContrast = profile?.highContrastMode ?? false;
    final String unitSystem = profile?.unitSystem ?? 'metric';
    final String displayName =
        (profile?.name.trim().isNotEmpty ?? false) ? profile!.name.trim() : 'Athlete';
    final String sex = profile?.sex ?? 'male';
    final int age = profile?.age ?? 28;
    final double heightCm = profile?.heightCm ?? 175.0;

    final int stepGoal =
        (_draftStepGoal ?? (profile?.dailyStepGoal ?? 10000).toDouble())
            .round()
            .clamp(4000, 25000);
    final bool autoWaterGoal = profile?.autoWaterGoal ?? true;
    final int manualWaterGoalMl =
        (_draftWaterGoalMl ?? (profile?.dailyWaterGoalMl ?? 3000).toDouble())
            .round()
            .clamp(1500, 6000);
    final bool waterRemindersEnabled = profile?.waterRemindersEnabled ?? true;
    final int reminderInterval = profile?.waterReminderIntervalMins ?? 90;
    final int wakeStartMinutes = profile?.wakeStartMinutes ?? 450;
    final int wakeEndMinutes = profile?.wakeEndMinutes ?? 1380;

    final NumberFormat commaFmt = NumberFormat('#,##0', 'en_US');

    return Scaffold(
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
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 36),
        children: <Widget>[
          // 1. APPEARANCE & ACCESSIBILITY
          _SectionHeading(
            title: 'APPEARANCE & ACCESSIBILITY',
            icon: FontAwesomeIcons.circleHalfStroke,
          ),
          const SizedBox(height: 8),
          MonoCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(
              children: <Widget>[
                _SwitchRow(
                  icon: darkMode
                      ? FontAwesomeIcons.moon
                      : FontAwesomeIcons.sun,
                  title: 'Dark Obsidian Theme',
                  subtitle: darkMode
                      ? 'Pure OLED obsidian monochrome active'
                      : 'Crisp alabaster light monochrome active',
                  value: darkMode,
                  onChanged: (bool val) async {
                    HapticService.selection();
                    await ref.read(profileDaoProvider).setDarkTheme(val);
                  },
                ),
                Divider(color: mono.border, height: 1),
                _SwitchRow(
                  icon: FontAwesomeIcons.circleHalfStroke,
                  title: 'High-Contrast Mode',
                  subtitle: 'Thicker 1.5px borders & maximum luminance contrast',
                  value: highContrast,
                  onChanged: (bool val) async {
                    HapticService.selection();
                    await ref.read(profileDaoProvider).setHighContrast(val);
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 2. UNITS & PROFILE
          _SectionHeading(
            title: 'UNITS & PROFILE',
            icon: FontAwesomeIcons.user,
          ),
          const SizedBox(height: 8),
          MonoCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'UNIT SYSTEM',
                  style: AppTypography.microLabel(mono.muted),
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _SegmentChoice(
                        label: 'Metric',
                        caption: 'kg · cm · ml',
                        selected: unitSystem == 'metric',
                        onTap: () async {
                          HapticService.selection();
                          await ref.read(profileDaoProvider).upsertProfile(
                                const UserProfilesCompanion(
                                  unitSystem: Value<String>('metric'),
                                ),
                              );
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _SegmentChoice(
                        label: 'Imperial',
                        caption: 'lb · in · oz',
                        selected: unitSystem == 'imperial',
                        onTap: () async {
                          HapticService.selection();
                          await ref.read(profileDaoProvider).upsertProfile(
                                const UserProfilesCompanion(
                                  unitSystem: Value<String>('imperial'),
                                ),
                              );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Divider(color: mono.border, height: 1),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    const FaBadge(
                      icon: FontAwesomeIcons.user,
                      size: 40,
                      iconSize: 16,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            displayName,
                            style: AppTypography.title(mono.primary),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${sex.toLowerCase() == 'female' ? 'Female' : 'Male'} · $age yrs · ${UnitFormatter.formatLength(heightCm, unitSystem, decimals: 1)}',
                            style: AppTypography.caption(mono.secondary)
                                .copyWith(
                              fontFeatures: AppTypography.tabularFigures,
                            ),
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _openProfileEditor(profile),
                      icon: FaIcon(
                        FontAwesomeIcons.penToSquare,
                        size: 13,
                        color: mono.primary,
                      ),
                      label: const Text('Edit'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 3. STEPS & HYDRATION
          _SectionHeading(
            title: 'STEPS & HYDRATION',
            icon: FontAwesomeIcons.droplet,
          ),
          const SizedBox(height: 8),
          MonoCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // Daily Step Goal Slider
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        FaIcon(
                          FontAwesomeIcons.personWalking,
                          size: 14,
                          color: mono.secondary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Daily Step Goal',
                          style: AppTypography.subtitle(mono.primary),
                        ),
                      ],
                    ),
                    Text(
                      '${commaFmt.format(stepGoal)} steps',
                      style: AppTypography.monoNumber(
                        mono.emphasis,
                        size: 15,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: stepGoal.toDouble(),
                  min: 4000,
                  max: 25000,
                  divisions: 42,
                  onChanged: (double value) {
                    setState(() => _draftStepGoal = value);
                  },
                  onChangeEnd: (double value) async {
                    final int rounded = (value / 500).round() * 500;
                    HapticService.selection();
                    await ref.read(profileDaoProvider).upsertProfile(
                          UserProfilesCompanion(
                            dailyStepGoal: Value<int>(rounded.clamp(4000, 25000)),
                          ),
                        );
                    if (mounted) setState(() => _draftStepGoal = null);
                  },
                ),

                Divider(color: mono.border, height: 1),
                const SizedBox(height: 6),

                // Auto Dynamic Hydration Toggle
                _SwitchRow(
                  icon: FontAwesomeIcons.droplet,
                  title: 'Auto Dynamic Hydration',
                  subtitle: autoWaterGoal
                      ? 'Active target: ${UnitFormatter.formatVolume(dynamicWaterGoalMl, unitSystem)} (weight + steps)'
                      : 'Using manual daily water goal',
                  value: autoWaterGoal,
                  onChanged: (bool val) async {
                    HapticService.selection();
                    await ref
                        .read(profileDaoProvider)
                        .updateHydrationSettings(autoWaterGoal: val);
                    await ref.read(nutroActionsProvider).syncHydrationReminders();
                  },
                ),

                const SizedBox(height: 6),

                // Manual Water Goal Slider
                Opacity(
                  opacity: autoWaterGoal ? 0.55 : 1.0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            autoWaterGoal
                                ? 'Manual Fallback Goal'
                                : 'Manual Water Goal',
                            style: AppTypography.subtitle(mono.primary),
                          ),
                          Text(
                            UnitFormatter.formatVolume(
                              manualWaterGoalMl,
                              unitSystem,
                            ),
                            style: AppTypography.monoNumber(
                              mono.emphasis,
                              size: 15,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: manualWaterGoalMl.toDouble(),
                        min: 1500,
                        max: 6000,
                        divisions: 45,
                        onChanged: (double value) {
                          setState(() => _draftWaterGoalMl = value);
                        },
                        onChangeEnd: (double value) async {
                          final int rounded = (value / 100).round() * 100;
                          HapticService.selection();
                          await ref
                              .read(profileDaoProvider)
                              .updateHydrationSettings(
                                dailyWaterGoalMl: rounded.clamp(1500, 6000),
                              );
                          await ref
                              .read(nutroActionsProvider)
                              .syncHydrationReminders();
                          if (mounted) {
                            setState(() => _draftWaterGoalMl = null);
                          }
                        },
                      ),
                    ],
                  ),
                ),

                Divider(color: mono.border, height: 1),
                const SizedBox(height: 6),

                // Water Reminders Toggle
                _SwitchRow(
                  icon: FontAwesomeIcons.bell,
                  title: 'Hydration Reminders',
                  subtitle: waterRemindersEnabled
                      ? 'Scheduled inside your wake window every ${reminderInterval}m'
                      : 'Local hydration alerts paused',
                  value: waterRemindersEnabled,
                  onChanged: (bool val) async {
                    HapticService.selection();
                    if (val) {
                      await ref
                          .read(notificationServiceProvider)
                          .requestPermissions();
                    }
                    await ref
                        .read(profileDaoProvider)
                        .updateHydrationSettings(waterRemindersEnabled: val);
                    await ref.read(nutroActionsProvider).syncHydrationReminders();
                  },
                ),

                const SizedBox(height: 10),

                // Reminder Interval Chips (45m, 60m, 90m, 120m)
                Text(
                  'REMINDER INTERVAL',
                  style: AppTypography.microLabel(mono.muted),
                ),
                const SizedBox(height: 8),
                Row(
                  children: const <int>[45, 60, 90, 120].map((int mins) {
                    final bool selected = reminderInterval == mins;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: mins == 120 ? 0 : 8),
                        child: InkWell(
                          onTap: () async {
                            HapticService.selection();
                            await ref
                                .read(profileDaoProvider)
                                .updateHydrationSettings(
                                  waterReminderIntervalMins: mins,
                                );
                            await ref
                                .read(nutroActionsProvider)
                                .syncHydrationReminders();
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            decoration: BoxDecoration(
                              color:
                                  selected ? mono.emphasis : mono.elevated,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: selected ? mono.emphasis : mono.border,
                                width: mono.borderWidth,
                              ),
                            ),
                            child: Text(
                              '${mins}m',
                              textAlign: TextAlign.center,
                              style: AppTypography.subtitle(
                                selected ? mono.onEmphasis : mono.primary,
                              ).copyWith(
                                fontWeight: FontWeight.w700,
                                fontFeatures: AppTypography.tabularFigures,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 14),

                // Wake Window Start & End Time Pickers
                Text(
                  'WAKE WINDOW',
                  style: AppTypography.microLabel(mono.muted),
                ),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _TimePickerTile(
                        label: 'START',
                        value: UnitFormatter.formatMinutesOfDay(
                          wakeStartMinutes,
                        ),
                        icon: FontAwesomeIcons.sun,
                        onTap: () => _pickWakeTime(
                          isStart: true,
                          currentMinutes: wakeStartMinutes,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _TimePickerTile(
                        label: 'END',
                        value: UnitFormatter.formatMinutesOfDay(
                          wakeEndMinutes,
                        ),
                        icon: FontAwesomeIcons.moon,
                        onTap: () => _pickWakeTime(
                          isStart: false,
                          currentMinutes: wakeEndMinutes,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Send Test Notification Button
                OutlinedButton.icon(
                  onPressed:
                      _sendingTestNotification ? null : _sendTestNotification,
                  icon: FaIcon(
                    FontAwesomeIcons.bell,
                    size: 13,
                    color: mono.primary,
                  ),
                  label: Text(
                    _sendingTestNotification
                        ? 'Dispatching...'
                        : 'Send Test Notification',
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 4. PRIVACY & VAULT SECURITY
          _SectionHeading(
            title: 'PRIVACY & VAULT SECURITY',
            icon: FontAwesomeIcons.shieldHalved,
          ),
          const SizedBox(height: 8),
          MonoCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    FaBadge(
                      icon: _hasPin
                          ? FontAwesomeIcons.lock
                          : FontAwesomeIcons.lockOpen,
                      inverted: _hasPin,
                      size: 40,
                      iconSize: 15,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            _hasPin
                                ? 'Vault PIN Lock Enabled'
                                : 'Vault PIN Lock Off',
                            style: AppTypography.title(mono.primary),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _hasPin
                                ? '4-digit SHA-256 hash stored locally & securely'
                                : 'Protect your progress photo vault with a 4-digit PIN',
                            style: AppTypography.caption(mono.secondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  onPressed: () => showVaultPinManagerSheet(
                    context,
                    ref,
                    onPinStateChanged: _loadPinStatus,
                  ),
                  icon: FaIcon(
                    _hasPin ? FontAwesomeIcons.key : FontAwesomeIcons.lock,
                    size: 13,
                    color: mono.onEmphasis,
                  ),
                  label: Text(
                    _hasPin
                        ? 'Change or Remove 4-Digit PIN'
                        : 'Set 4-Digit SHA-256 PIN',
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 5. DATA OWNERSHIP (100% LOCAL)
          _SectionHeading(
            title: 'DATA OWNERSHIP (100% LOCAL)',
            icon: FontAwesomeIcons.database,
          ),
          const SizedBox(height: 8),
          MonoCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'Every food log, weight trend, measurement, and preference lives solely on your device in SQLite. Export or restore anytime with zero lock-in.',
                  style: AppTypography.bodyMuted(mono.secondary),
                ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  onPressed: _busyBackup ? null : _exportJson,
                  icon: FaIcon(
                    FontAwesomeIcons.fileExport,
                    size: 13,
                    color: mono.onEmphasis,
                  ),
                  label: const Text('Export Full JSON Backup'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _busyBackup ? null : _importJson,
                  icon: FaIcon(
                    FontAwesomeIcons.fileImport,
                    size: 13,
                    color: mono.primary,
                  ),
                  label: const Text('Import JSON Backup'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _busyBackup ? null : _exportCsv,
                  icon: FaIcon(
                    FontAwesomeIcons.fileCsv,
                    size: 13,
                    color: mono.primary,
                  ),
                  label: const Text('Export Logs as CSV'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 6. APP INFO
          _SectionHeading(
            title: 'APP INFO',
            icon: FontAwesomeIcons.circleCheck,
          ),
          const SizedBox(height: 8),
          MonoCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const FaBadge(
                      icon: FontAwesomeIcons.database,
                      inverted: true,
                      size: 38,
                      iconSize: 15,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'NutroFactor v1.0.0',
                            style: AppTypography.title(mono.primary),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'MIT Open Source · 100% Local SQLite · Zero Telemetry',
                            style: AppTypography.caption(mono.secondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Divider(color: mono.border, height: 1),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: const <String>[
                    'MIT License',
                    'Offline-First SQLite',
                    'Zero Cloud Tracking',
                    'Adaptive TDEE Engine',
                  ].map((String tag) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: mono.elevated,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: mono.border,
                          width: mono.borderWidth,
                        ),
                      ),
                      child: Text(
                        tag,
                        style: AppTypography.caption(mono.secondary),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    required this.icon,
  });

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return Row(
      children: <Widget>[
        FaIcon(icon, size: 11, color: mono.muted),
        const SizedBox(width: 7),
        Text(title, style: AppTypography.microLabel(mono.muted)),
      ],
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: <Widget>[
          FaBadge(icon: icon, size: 34, iconSize: 13),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: AppTypography.subtitle(mono.primary)),
                const SizedBox(height: 2),
                Text(subtitle, style: AppTypography.caption(mono.secondary)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _SegmentChoice extends StatelessWidget {
  const _SegmentChoice({
    required this.label,
    required this.caption,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String caption;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: selected ? mono.emphasis : mono.elevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? mono.emphasis : mono.border,
            width: mono.borderWidth,
          ),
        ),
        child: Column(
          children: <Widget>[
            Text(
              label,
              style: AppTypography.title(
                selected ? mono.onEmphasis : mono.primary,
              ).copyWith(fontSize: 14),
            ),
            const SizedBox(height: 2),
            Text(
              caption,
              style: AppTypography.caption(
                selected
                    ? mono.onEmphasis.withValues(alpha: 0.78)
                    : mono.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimePickerTile extends StatelessWidget {
  const _TimePickerTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: mono.elevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: mono.border, width: mono.borderWidth),
        ),
        child: Row(
          children: <Widget>[
            FaIcon(icon, size: 13, color: mono.secondary),
            const SizedBox(width: 9),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: AppTypography.microLabel(mono.muted).copyWith(
                    fontSize: 9,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: AppTypography.monoNumber(
                    mono.emphasis,
                    size: 16,
                    weight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileEditorSheet extends ConsumerStatefulWidget {
  const _ProfileEditorSheet({required this.profile});

  final UserProfile? profile;

  @override
  ConsumerState<_ProfileEditorSheet> createState() =>
      _ProfileEditorSheetState();
}

class _ProfileEditorSheetState extends ConsumerState<_ProfileEditorSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _ageCtrl;
  late final TextEditingController _heightCtrl;
  late String _sex;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final UserProfile? p = widget.profile;
    final String unitSystem = p?.unitSystem ?? 'metric';
    _sex = p?.sex ?? 'male';
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _ageCtrl = TextEditingController(text: '${p?.age ?? 28}');
    final double displayHeight = UnitFormatter.displayLength(
      p?.heightCm ?? 175.0,
      unitSystem,
    );
    _heightCtrl = TextEditingController(
      text: displayHeight.toStringAsFixed(1),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _heightCtrl.dispose();
    super.dispose();
  }

  Future<void> _save(String unitSystem) async {
    if (_saving) return;
    final int? age = int.tryParse(_ageCtrl.text.trim());
    final double? heightDisplay =
        double.tryParse(_heightCtrl.text.trim().replaceAll(',', '.'));

    if (age == null || age < 13 || age > 110) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an age between 13 and 110.')),
      );
      return;
    }
    if (heightDisplay == null || heightDisplay <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid height.')),
      );
      return;
    }

    final double heightCm =
        UnitFormatter.inputLengthToCm(heightDisplay, unitSystem)
            .clamp(100.0, 250.0)
            .toDouble();

    setState(() => _saving = true);
    HapticService.medium();

    await ref.read(profileDaoProvider).upsertProfile(
          UserProfilesCompanion(
            name: Value<String>(_nameCtrl.text.trim()),
            sex: Value<String>(_sex),
            age: Value<int>(age),
            heightCm: Value<double>(heightCm),
          ),
        );
    await ref.read(nutroActionsProvider).refreshExpenditure();

    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final String unitSystem = widget.profile?.unitSystem ?? 'metric';
    final String heightUnit = UnitFormatter.lengthUnit(unitSystem);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          TextField(
            controller: _nameCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Name',
              hintText: 'Your display name',
            ),
          ),
          const SizedBox(height: 12),

          Text('BIOLOGICAL SEX', style: AppTypography.microLabel(mono.muted)),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: _SegmentChoice(
                  label: 'Male',
                  caption: 'Mifflin / Navy M',
                  selected: _sex == 'male',
                  onTap: () {
                    HapticService.selection();
                    setState(() => _sex = 'male');
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SegmentChoice(
                  label: 'Female',
                  caption: 'Mifflin / Navy F',
                  selected: _sex == 'female',
                  onTap: () {
                    HapticService.selection();
                    setState(() => _sex = 'female');
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: _ageCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  style: AppTypography.monoNumber(mono.primary, size: 15),
                  decoration: const InputDecoration(
                    labelText: 'Age (years)',
                    hintText: '28',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _heightCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  style: AppTypography.monoNumber(mono.primary, size: 15),
                  decoration: InputDecoration(
                    labelText: 'Height ($heightUnit)',
                    hintText: unitSystem == 'imperial' ? '69.0' : '175.0',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          ElevatedButton.icon(
            onPressed: _saving ? null : () => _save(unitSystem),
            icon: FaIcon(
              FontAwesomeIcons.check,
              size: 13,
              color: mono.onEmphasis,
            ),
            label: Text(_saving ? 'Saving...' : 'Save Profile'),
          ),
        ],
      ),
    );
  }
}

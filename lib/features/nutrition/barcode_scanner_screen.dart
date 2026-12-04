import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:nutrofactor/core/database/app_database.dart';
import 'package:nutrofactor/core/providers/app_providers.dart';
import 'package:nutrofactor/core/services/haptic_service.dart';
import 'package:nutrofactor/core/services/recipe_share_service.dart';
import 'package:nutrofactor/core/theme/app_colors.dart';
import 'package:nutrofactor/core/theme/app_typography.dart';
import 'package:nutrofactor/core/widgets/fa_badge.dart';
import 'package:nutrofactor/core/widgets/mono_bottom_sheet.dart';
import 'package:nutrofactor/features/nutrition/data/openfoodfacts_api.dart';
import 'package:nutrofactor/features/nutrition/food_search_sheet.dart';
import 'package:nutrofactor/features/nutrition/recipe_share_sheet.dart';

/// Fullscreen monochromatic camera barcode & recipe QR scanner wired to local
/// Drift cache, Recipe Share importer, and OpenFoodFacts API v2.
class BarcodeScannerScreen extends ConsumerStatefulWidget {
  const BarcodeScannerScreen({
    super.key,
    required this.dateKey,
    required this.hourSlot,
    this.returnRawQrOnly = false,
  });

  final String dateKey;
  final int hourSlot;
  final bool returnRawQrOnly;

  @override
  ConsumerState<BarcodeScannerScreen> createState() =>
      _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends ConsumerState<BarcodeScannerScreen>
    with SingleTickerProviderStateMixin {
  late final MobileScannerController _scannerController;
  late final AnimationController _laserController;

  bool _isProcessing = false;
  String? _statusMessage;
  String? _lastScannedCode;

  @override
  void initState() {
    super.initState();
    _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
      torchEnabled: false,
    );
    _laserController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _laserController.dispose();
    unawaited(_scannerController.dispose());
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_isProcessing) return;
    for (final Barcode barcode in capture.barcodes) {
      final String? raw = barcode.rawValue?.trim();
      if (raw != null && raw.isNotEmpty) {
        unawaited(_processBarcode(raw));
        break;
      }
    }
  }

  Future<void> _processBarcode(String code) async {
    final String cleanCode = code.trim();
    if (cleanCode.isEmpty || _isProcessing) return;

    setState(() {
      _isProcessing = true;
      _lastScannedCode = cleanCode;
      _statusMessage = 'Looking up $cleanCode...';
    });

    await HapticService.medium();

    try {
      await _scannerController.pause();
    } catch (_) {
      // Ignore pause errors if camera failed to initialize (e.g. emulator).
    }

    if (widget.returnRawQrOnly) {
      if (mounted) {
        Navigator.of(context).pop<String>(cleanCode);
      }
      return;
    }

    if (RecipeShareService.looksLikeSharePayload(cleanCode)) {
      if (!mounted) return;
      final FoodItem? imported = await showRecipeImportSheet(
        context,
        ref,
        initialPayloadText: cleanCode,
        dateKey: widget.dateKey,
        hourSlot: widget.hourSlot,
      );
      if (!mounted) return;
      if (imported != null) {
        await showLogPortionSheet(
          context,
          ref,
          item: imported,
          dateKey: widget.dateKey,
          hourSlot: widget.hourSlot,
        );
      }
      if (!mounted) return;
      await _resumeScanner();
      return;
    }

    FoodItem? item;
    try {
      final OpenFoodFactsApi api = ref.read(openFoodFactsApiProvider);
      final NutritionDao dao = ref.read(nutritionDaoProvider);
      item = await api.lookupAndCacheBarcode(cleanCode, dao);
    } catch (_) {
      item = null;
    }

    if (!mounted) return;

    if (item != null) {
      setState(() {
        _statusMessage = 'Found: ${item!.name}';
      });

      final bool logged = await showLogPortionSheet(
        context,
        ref,
        item: item,
        dateKey: widget.dateKey,
        hourSlot: widget.hourSlot,
      );

      if (!mounted) return;
      if (logged) {
        Navigator.of(context).pop<bool>(true);
        return;
      }
      await _resumeScanner();
      return;
    }

    // Barcode not found in local DB or OpenFoodFacts -> offer Custom Food creation.
    setState(() {
      _statusMessage = 'Barcode $cleanCode not found';
    });

    final bool? shouldCreateCustom = await showMonoBottomSheet<bool>(
      context: context,
      title: 'Product Not Found',
      subtitle: 'Barcode $cleanCode was not found in local cache or OpenFoodFacts',
      maxHeightFactor: 0.45,
      builder: (BuildContext sheetCtx) {
        final MonoPalette mono = sheetCtx.mono;
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'You can create a custom food linked to this barcode so future scans resolve instantaneously offline.',
                style: AppTypography.bodyMuted(mono.secondary),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: () {
                  HapticService.light();
                  Navigator.of(sheetCtx).pop<bool>(true);
                },
                icon: FaIcon(
                  FontAwesomeIcons.plus,
                  size: 13,
                  color: mono.onEmphasis,
                ),
                label: const Text('Create Custom Food'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () {
                  HapticService.light();
                  Navigator.of(sheetCtx).pop<bool>(false);
                },
                icon: FaIcon(
                  FontAwesomeIcons.barcode,
                  size: 13,
                  color: mono.primary,
                ),
                label: const Text('Scan Another Barcode'),
              ),
            ],
          ),
        );
      },
    );

    if (!mounted) return;

    if (shouldCreateCustom == true) {
      final FoodItem? created = await showCreateCustomFoodSheet(
        context,
        ref,
        initialBarcode: cleanCode,
      );
      if (!mounted) return;
      if (created != null) {
        final bool logged = await showLogPortionSheet(
          context,
          ref,
          item: created,
          dateKey: widget.dateKey,
          hourSlot: widget.hourSlot,
        );
        if (logged && mounted) {
          Navigator.of(context).pop<bool>(true);
          return;
        }
      }
    }

    await _resumeScanner();
  }

  Future<void> _resumeScanner() async {
    if (!mounted) return;
    setState(() {
      _isProcessing = false;
      _statusMessage = null;
    });
    try {
      await _scannerController.start();
    } catch (_) {
      // Camera may be unavailable in test/desktop environments.
    }
  }

  Future<void> _toggleTorch() async {
    HapticService.light();
    final MobileScannerState state = _scannerController.value;
    if (!state.isInitialized ||
        !state.isRunning ||
        state.torchState == TorchState.unavailable) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Flashlight unavailable on this device.')),
        );
      }
      return;
    }
    try {
      await _scannerController.toggleTorch();
    } catch (_) {
      // Ignore platform torch errors gracefully.
    }
  }

  Future<void> _openManualBarcodeSheet() async {
    HapticService.light();
    try {
      await _scannerController.pause();
    } catch (_) {}

    if (!mounted) return;
    final TextEditingController codeCtrl = TextEditingController();
    final String? enteredCode = await showMonoBottomSheet<String?>(
      context: context,
      title: 'Manual Barcode Entry',
      subtitle: 'Enter EAN-13, EAN-8, or UPC product digits',
      maxHeightFactor: 0.48,
      builder: (BuildContext sheetCtx) {
        final MonoPalette mono = sheetCtx.mono;
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextField(
                controller: codeCtrl,
                autofocus: true,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.search,
                style: AppTypography.monoNumber(
                  mono.emphasis,
                  size: 18,
                  weight: FontWeight.w600,
                ),
                onSubmitted: (String val) {
                  if (val.trim().isNotEmpty) {
                    Navigator.of(sheetCtx).pop<String>(val.trim());
                  }
                },
                decoration: InputDecoration(
                  labelText: 'Barcode Number',
                  hintText: 'e.g., 3017620422003',
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(14),
                    child: FaIcon(
                      FontAwesomeIcons.barcode,
                      size: 15,
                      color: mono.secondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  final String trimmed = codeCtrl.text.trim();
                  if (trimmed.isEmpty) return;
                  Navigator.of(sheetCtx).pop<String>(trimmed);
                },
                icon: FaIcon(
                  FontAwesomeIcons.magnifyingGlass,
                  size: 13,
                  color: mono.onEmphasis,
                ),
                label: const Text('Look Up Product'),
              ),
            ],
          ),
        );
      },
    );
    codeCtrl.dispose();

    if (!mounted) return;
    if (enteredCode != null && enteredCode.isNotEmpty) {
      await _processBarcode(enteredCode);
    } else {
      await _resumeScanner();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.voidBlack,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          // Live camera feed
          MobileScanner(
            controller: _scannerController,
            onDetect: _onDetect,
            placeholderBuilder: (BuildContext ctx, Widget? child) {
              return ColoredBox(
                color: AppColors.voidBlack,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.pureWhite,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Initializing camera...',
                        style: AppTypography.bodyMuted(AppColors.silver),
                      ),
                    ],
                  ),
                ),
              );
            },
            errorBuilder: (
              BuildContext ctx,
              MobileScannerException error,
              Widget? child,
            ) {
              return ColoredBox(
                color: AppColors.voidBlack,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const FaBadge(
                          icon: FontAwesomeIcons.barcode,
                          size: 52,
                          iconSize: 22,
                          backgroundColor: AppColors.charcoal,
                          iconColor: AppColors.pureWhite,
                          borderColor: AppColors.hairline,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Camera Unavailable',
                          style: AppTypography.headline(AppColors.pureWhite),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          error.errorDetails?.message ??
                              'Grant camera permission or enter a barcode manually below.',
                          textAlign: TextAlign.center,
                          style: AppTypography.bodyMuted(AppColors.silver),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: _openManualBarcodeSheet,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.pureWhite,
                            foregroundColor: AppColors.voidBlack,
                          ),
                          icon: const FaIcon(
                            FontAwesomeIcons.keyboard,
                            size: 14,
                            color: AppColors.voidBlack,
                          ),
                          label: const Text('Enter Barcode Manually'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          // Monochrome viewfinder cutout + corner brackets + animated laser line
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _laserController,
              builder: (BuildContext ctx, Widget? _) {
                return CustomPaint(
                  size: Size.infinite,
                  painter: _ScannerViewfinderPainter(
                    scanProgress: _laserController.value,
                    isPaused: _isProcessing,
                  ),
                );
              },
            ),
          ),

          // Top monochrome HUD bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Row(
                  children: <Widget>[
                    _ScannerHudButton(
                      icon: FontAwesomeIcons.arrowLeft,
                      tooltip: 'Back',
                      onTap: () {
                        HapticService.light();
                        Navigator.of(context).maybePop();
                      },
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'BARCODE SCANNER',
                            style: AppTypography.microLabel(AppColors.pureWhite)
                                .copyWith(fontSize: 11),
                          ),
                          Text(
                            'Local cache + OpenFoodFacts v2',
                            style: AppTypography.caption(AppColors.silver),
                          ),
                        ],
                      ),
                    ),
                    ValueListenableBuilder<MobileScannerState>(
                      valueListenable: _scannerController,
                      builder: (
                        BuildContext ctx,
                        MobileScannerState state,
                        Widget? _,
                      ) {
                        final bool torchOn = state.torchState == TorchState.on;
                        return _ScannerHudButton(
                          icon: FontAwesomeIcons.bolt,
                          tooltip: 'Toggle torch',
                          active: torchOn,
                          onTap: _toggleTorch,
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    _ScannerHudButton(
                      icon: FontAwesomeIcons.keyboard,
                      tooltip: 'Manual barcode entry',
                      onTap: _openManualBarcodeSheet,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Bottom status HUD pill
          Positioned(
            left: 20,
            right: 20,
            bottom: 24,
            child: SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: AppColors.obsidian.withValues(alpha: 0.90),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.hairline, width: 1.0),
                ),
                child: Row(
                  children: <Widget>[
                    if (_isProcessing)
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.pureWhite,
                        ),
                      )
                    else
                      const FaIcon(
                        FontAwesomeIcons.barcode,
                        size: 16,
                        color: AppColors.pureWhite,
                      ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            _statusMessage ?? 'Align product barcode in frame',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.subtitle(AppColors.pureWhite),
                          ),
                          if (_lastScannedCode != null && _isProcessing)
                            Text(
                              'Code: $_lastScannedCode',
                              style: AppTypography.caption(AppColors.silver),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: _openManualBarcodeSheet,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.elevated,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.hairline,
                            width: 1.0,
                          ),
                        ),
                        child: Text(
                          'Type Code',
                          style: AppTypography.caption(AppColors.pureWhite)
                              .copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScannerHudButton extends StatelessWidget {
  const _ScannerHudButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: active
                ? AppColors.pureWhite
                : AppColors.obsidian.withValues(alpha: 0.84),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: active ? AppColors.pureWhite : AppColors.hairline,
              width: 1.0,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            child: Center(
              child: FaIcon(
                icon,
                size: 16,
                color: active ? AppColors.voidBlack : AppColors.pureWhite,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScannerViewfinderPainter extends CustomPainter {
  const _ScannerViewfinderPainter({
    required this.scanProgress,
    required this.isPaused,
  });

  final double scanProgress;
  final bool isPaused;

  @override
  void paint(Canvas canvas, Size size) {
    final double boxWidth = math.min(size.width * 0.78, 300.0);
    final double boxHeight = 186.0;
    final Rect scanRect = Rect.fromCenter(
      center: Offset(size.width / 2.0, size.height * 0.46),
      width: boxWidth,
      height: boxHeight,
    );
    final RRect cutout = RRect.fromRectAndRadius(
      scanRect,
      const Radius.circular(18),
    );

    // Translucent obsidian mask outside cutout
    final Path maskPath = Path.combine(
      PathOperation.difference,
      Path()..addRect(Offset.zero & size),
      Path()..addRRect(cutout),
    );
    canvas.drawPath(
      maskPath,
      Paint()..color = AppColors.voidBlack.withValues(alpha: 0.66),
    );

    // Subtle hairline outline around cutout
    canvas.drawRRect(
      cutout,
      Paint()
        ..color = AppColors.pureWhite.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // Crisp monochrome corner brackets
    final Paint bracketPaint = Paint()
      ..color = AppColors.pureWhite
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    const double len = 26.0;
    const double r = 18.0;
    final double l = scanRect.left;
    final double t = scanRect.top;
    final double ri = scanRect.right;
    final double b = scanRect.bottom;

    // Top-left bracket
    canvas.drawPath(
      Path()
        ..moveTo(l, t + len)
        ..lineTo(l, t + r)
        ..quadraticBezierTo(l, t, l + r, t)
        ..lineTo(l + len, t),
      bracketPaint,
    );
    // Top-right bracket
    canvas.drawPath(
      Path()
        ..moveTo(ri - len, t)
        ..lineTo(ri - r, t)
        ..quadraticBezierTo(ri, t, ri, t + r)
        ..lineTo(ri, t + len),
      bracketPaint,
    );
    // Bottom-left bracket
    canvas.drawPath(
      Path()
        ..moveTo(l, b - len)
        ..lineTo(l, b - r)
        ..quadraticBezierTo(l, b, l + r, b)
        ..lineTo(l + len, b),
      bracketPaint,
    );
    // Bottom-right bracket
    canvas.drawPath(
      Path()
        ..moveTo(ri - len, b)
        ..lineTo(ri - r, b)
        ..quadraticBezierTo(ri, b, ri, b - r)
        ..lineTo(ri, b - len),
      bracketPaint,
    );

    // Animated white horizontal laser scanline inside cutout
    if (!isPaused) {
      final double y = t + 16.0 + (boxHeight - 32.0) * scanProgress;
      final Rect glowRect = Rect.fromLTRB(l + 10.0, y - 10.0, ri - 10.0, y + 10.0);
      final Paint glowPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            AppColors.pureWhite.withValues(alpha: 0.0),
            AppColors.pureWhite.withValues(alpha: 0.28),
            AppColors.pureWhite.withValues(alpha: 0.0),
          ],
        ).createShader(glowRect);
      canvas.drawRect(glowRect, glowPaint);

      final Paint linePaint = Paint()
        ..shader = LinearGradient(
          colors: <Color>[
            AppColors.pureWhite.withValues(alpha: 0.05),
            AppColors.pureWhite,
            AppColors.pureWhite.withValues(alpha: 0.05),
          ],
        ).createShader(Rect.fromLTRB(l + 10.0, y, ri - 10.0, y))
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(l + 12.0, y),
        Offset(ri - 12.0, y),
        linePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ScannerViewfinderPainter oldDelegate) {
    return oldDelegate.scanProgress != scanProgress ||
        oldDelegate.isPaused != isPaused;
  }
}

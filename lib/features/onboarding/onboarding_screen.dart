import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';

import '../../core/database/app_database.dart';
import '../../core/providers/app_providers.dart';
import '../../core/services/haptic_service.dart';
import '../../core/services/notification_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/unit_formatter.dart';
import '../../core/widgets/fa_badge.dart';
import '../../core/widgets/mono_bottom_sheet.dart';
import '../../core/widgets/mono_card.dart';
import '../../core/widgets/rolling_number.dart';
import '../expenditure/macro_allocator.dart';
import 'onboarding_controller.dart';

/// 6-step obsidian monochromatic onboarding wizard that calibrates the user's
/// biometrics, adaptive TDEE cold-start baseline, goal, coaching style, macro
/// architecture, step target, and wake-window hydration engine.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({
    super.key,
    this.onCompleted,
  });

  /// Optional callback invoked after onboarding completes and SQLite is initialized.
  final VoidCallback? onCompleted;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const int _totalSteps = 6;
  static const List<String> _stepLabels = <String>[
    'Biometrics',
    'Goal',
    'Coaching',
    'Macros',
    'Movement',
    'Blueprint',
  ];

  int _currentStep = 0;
  bool _isSubmitting = false;
  double? _goalWeightKg;
  late final TextEditingController _nameController;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final OnboardingDraft draft = ref.read(onboardingControllerProvider);
    _nameController = TextEditingController(text: draft.name);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _goNext() {
    FocusScope.of(context).unfocus();
    if (_currentStep < _totalSteps - 1) {
      HapticService.light();
      setState(() => _currentStep++);
      _scrollToTop();
    } else {
      _launchNutroFactor();
    }
  }

  void _goBack() {
    FocusScope.of(context).unfocus();
    if (_currentStep > 0) {
      HapticService.light();
      setState(() => _currentStep--);
      _scrollToTop();
    } else if (Navigator.of(context).canPop()) {
      HapticService.light();
      Navigator.of(context).pop();
    }
  }

  void _scrollToTop() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _launchNutroFactor() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);
    HapticService.medium();

    try {
      final ProfileDao profileDao = ref.read(profileDaoProvider);
      final double? pendingGoalWeightKg = _goalWeightKg;
      await ref
          .read(onboardingControllerProvider.notifier)
          .completeOnboarding(ref);
      if (pendingGoalWeightKg != null) {
        await profileDao.setGoalWeightKg(pendingGoalWeightKg);
      }
      if (!mounted) return;
      widget.onCompleted?.call();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not initialize profile: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final OnboardingDraft draft = ref.watch(onboardingControllerProvider);
    final OnboardingController controller =
        ref.read(onboardingControllerProvider.notifier);

    final bool canGoBack = _currentStep > 0 || Navigator.of(context).canPop();
    final bool isLastStep = _currentStep == _totalSteps - 1;

    return PopScope(
      canPop: _currentStep == 0 && !_isSubmitting,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop && _currentStep > 0 && !_isSubmitting) {
          _goBack();
        }
      },
      child: Scaffold(
        backgroundColor: mono.canvas,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _buildTopHeader(
                context: context,
                mono: mono,
                canGoBack: canGoBack,
              ),
              Divider(
                height: 1,
                thickness: mono.borderWidth,
                color: mono.border,
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: () => FocusScope.of(context).unfocus(),
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      layoutBuilder: (
                        Widget? currentChild,
                        List<Widget> previousChildren,
                      ) {
                        return Stack(
                          alignment: Alignment.topCenter,
                          children: <Widget>[
                            ...previousChildren,
                            if (currentChild != null) currentChild,
                          ],
                        );
                      },
                      transitionBuilder: (Widget child, Animation<double> anim) {
                        return FadeTransition(
                          opacity: anim,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0.025, 0),
                              end: Offset.zero,
                            ).animate(anim),
                            child: child,
                          ),
                        );
                      },
                      child: KeyedSubtree(
                        key: ValueKey<int>(_currentStep),
                        child: _buildCurrentStep(
                          context: context,
                          mono: mono,
                          draft: draft,
                          controller: controller,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              _buildBottomActionBar(
                context: context,
                mono: mono,
                isLastStep: isLastStep,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopHeader({
    required BuildContext context,
    required MonoPalette mono,
    required bool canGoBack,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              SizedBox(
                width: 38,
                height: 38,
                child: canGoBack
                    ? FaBadge(
                        icon: FontAwesomeIcons.arrowLeft,
                        size: 38,
                        iconSize: 14,
                        onTap: _isSubmitting ? null : _goBack,
                      )
                    : const FaBadge(
                        icon: FontAwesomeIcons.bolt,
                        size: 38,
                        iconSize: 14,
                        inverted: true,
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'STEP ${_currentStep + 1} OF $_totalSteps',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.microLabel(mono.secondary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _stepLabels[_currentStep],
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
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: mono.card,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: mono.border,
                      width: mono.borderWidth,
                    ),
                  ),
                  child: Text(
                    'NUTROFACTOR',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.microLabel(mono.primary),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: List<Widget>.generate(_totalSteps, (int index) {
              final bool isCompleted = index < _currentStep;
              final bool isActive = index == _currentStep;
              final Color activeBarColor = mono.studioColors
                  ? mono.accentEnergyBalance
                  : mono.emphasis;
              final Color barColor = isCompleted || isActive
                  ? activeBarColor
                  : mono.border;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: index == _totalSteps - 1 ? 0 : 6,
                  ),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    height: isActive ? 4.5 : 3.0,
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? barColor.withValues(alpha: 0.72)
                          : barColor,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionBar({
    required BuildContext context,
    required MonoPalette mono,
    required bool isLastStep,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: mono.surface,
        border: Border(
          top: BorderSide(color: mono.border, width: mono.borderWidth),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: _isSubmitting ? null : _goNext,
          child: _isSubmitting
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: mono.onEmphasis,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          isLastStep ? 'Launch NutroFactor' : 'Continue',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FaIcon(
                      isLastStep
                          ? FontAwesomeIcons.rocket
                          : FontAwesomeIcons.arrowRight,
                      size: 14,
                      color: mono.onEmphasis,
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildCurrentStep({
    required BuildContext context,
    required MonoPalette mono,
    required OnboardingDraft draft,
    required OnboardingController controller,
  }) {
    switch (_currentStep) {
      case 0:
        return _buildStep1Biometrics(context, mono, draft, controller);
      case 1:
        return _buildStep2Goal(context, mono, draft, controller);
      case 2:
        return _buildStep3Coaching(context, mono, draft, controller);
      case 3:
        return _buildStep4Macros(context, mono, draft, controller);
      case 4:
        return _buildStep5MovementHydration(context, mono, draft, controller);
      case 5:
      default:
        return _buildStep6Blueprint(context, mono, draft);
    }
  }

  // ---------------------------------------------------------------------------
  // STEP 1 — Biometrics & Units
  // ---------------------------------------------------------------------------

  Widget _buildStep1Biometrics(
    BuildContext context,
    MonoPalette mono,
    OnboardingDraft draft,
    OnboardingController controller,
  ) {
    final bool isImperial = UnitFormatter.isImperial(draft.unitSystem);
    final int totalInches = (draft.heightCm * UnitFormatter.cmToIn).round();
    final int feet = totalInches ~/ 12;
    final int inches = totalInches % 12;
    final String heightDisplay = isImperial
        ? "$feet' $inches\""
        : '${draft.heightCm.round()} cm';
    final String weightDisplay =
        UnitFormatter.formatWeight(draft.weightKg, draft.unitSystem, decimals: 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _StepIntroHeader(
          icon: FontAwesomeIcons.dna,
          title: 'Biometrics & Units',
          subtitle:
              'Establish your resting metabolic baseline. Everything stays 100% local on this device.',
        ),
        const SizedBox(height: 18),

        // Metric / Imperial Segmented Toggle
        _MonoSegmentedToggle<String>(
          value: draft.unitSystem,
          options: const <_SegmentOption<String>>[
            _SegmentOption<String>(
              value: 'metric',
              label: 'Metric (kg, cm)',
              icon: FontAwesomeIcons.ruler,
            ),
            _SegmentOption<String>(
              value: 'imperial',
              label: 'Imperial (lb, in)',
              icon: FontAwesomeIcons.rulerHorizontal,
            ),
          ],
          onChanged: (String val) {
            HapticService.selection();
            controller.setUnitSystem(val);
          },
        ),
        const SizedBox(height: 14),

        // Name Input
        MonoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'NAME (OPTIONAL)',
                style: AppTypography.microLabel(mono.secondary),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                onChanged: controller.setName,
                style: AppTypography.body(mono.primary),
                decoration: InputDecoration(
                  hintText: 'How should NutroFactor address you?',
                  prefixIcon: Padding(
                    padding: const EdgeInsets.only(left: 14, right: 10),
                    child: FaIcon(
                      FontAwesomeIcons.user,
                      size: 14,
                      color: mono.secondary,
                    ),
                  ),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 38,
                    minHeight: 38,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Biological Sex Selector
        Row(
          children: <Widget>[
            Expanded(
              child: _SelectableOptionTile(
                icon: FontAwesomeIcons.mars,
                title: 'Male',
                subtitle: 'BMR & Navy BF%',
                selected: draft.sex == 'male',
                onTap: () {
                  HapticService.selection();
                  controller.setSex('male');
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SelectableOptionTile(
                icon: FontAwesomeIcons.venus,
                title: 'Female',
                subtitle: 'BMR & Navy BF%',
                selected: draft.sex == 'female',
                onTap: () {
                  HapticService.selection();
                  controller.setSex('female');
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Age Stepper, Slider & Tap-to-Edit
        MonoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => _showAgeInputSheet(
                        context: context,
                        draft: draft,
                        controller: controller,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Flexible(
                                  child: Text(
                                    'AGE',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        AppTypography.microLabel(mono.secondary),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                FaIcon(
                                  FontAwesomeIcons.penToSquare,
                                  size: 10,
                                  color: mono.muted,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: RollingNumber(
                                value: draft.age.toDouble(),
                                suffix: ' yrs',
                                useCommas: false,
                                duration: const Duration(milliseconds: 220),
                                style: AppTypography.monoNumber(
                                  mono.emphasis,
                                  size: 22,
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _MonoStepperControls(
                    onDecrement: draft.age > 8
                        ? () {
                            HapticService.selection();
                            controller.setAge(draft.age - 1);
                          }
                        : null,
                    onIncrement: draft.age < 100
                        ? () {
                            HapticService.selection();
                            controller.setAge(draft.age + 1);
                          }
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Slider(
                value: draft.age.clamp(8, 100).toDouble(),
                min: 8,
                max: 100,
                divisions: 92,
                onChanged: (double v) => controller.setAge(v.round()),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Height Slider, Steppers & Tap-to-Edit
        MonoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => _showHeightInputSheet(
                        context: context,
                        draft: draft,
                        controller: controller,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Flexible(
                                  child: Text(
                                    'HEIGHT',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        AppTypography.microLabel(mono.secondary),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                FaIcon(
                                  FontAwesomeIcons.penToSquare,
                                  size: 10,
                                  color: mono.muted,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                heightDisplay,
                                style: AppTypography.monoNumber(
                                  mono.emphasis,
                                  size: 22,
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _MonoStepperControls(
                    onDecrement: draft.heightCm > 100
                        ? () {
                            HapticService.selection();
                            final double deltaCm =
                                isImperial ? (1.0 / UnitFormatter.cmToIn) : 1.0;
                            controller.setHeightCm(draft.heightCm - deltaCm);
                          }
                        : null,
                    onIncrement: draft.heightCm < 230
                        ? () {
                            HapticService.selection();
                            final double deltaCm =
                                isImperial ? (1.0 / UnitFormatter.cmToIn) : 1.0;
                            controller.setHeightCm(draft.heightCm + deltaCm);
                          }
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Slider(
                value: draft.heightCm.clamp(100.0, 230.0),
                min: 100.0,
                max: 230.0,
                divisions: 130,
                onChanged: (double v) =>
                    controller.setHeightCm(v.roundToDouble()),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Current Weight Slider, Steppers & Tap-to-Edit
        MonoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => _showWeightInputSheet(
                        context: context,
                        draft: draft,
                        controller: controller,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Flexible(
                                  child: Text(
                                    'CURRENT WEIGHT',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        AppTypography.microLabel(mono.secondary),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                FaIcon(
                                  FontAwesomeIcons.penToSquare,
                                  size: 10,
                                  color: mono.muted,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                weightDisplay,
                                style: AppTypography.monoNumber(
                                  mono.emphasis,
                                  size: 22,
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _MonoStepperControls(
                    onDecrement: draft.weightKg > 20.5
                        ? () {
                            HapticService.selection();
                            final double stepKg =
                                isImperial ? (0.5 / UnitFormatter.kgToLb) : 0.5;
                            controller.setWeightKg(draft.weightKg - stepKg);
                          }
                        : null,
                    onIncrement: draft.weightKg < 219.5
                        ? () {
                            HapticService.selection();
                            final double stepKg =
                                isImperial ? (0.5 / UnitFormatter.kgToLb) : 0.5;
                            controller.setWeightKg(draft.weightKg + stepKg);
                          }
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Slider(
                value: draft.weightKg.clamp(20.0, 220.0),
                min: 20.0,
                max: 220.0,
                divisions: 400,
                onChanged: (double v) {
                  final double rounded = (v * 2).round() / 2.0;
                  controller.setWeightKg(rounded);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Optional Body Fat % + Live Katch-McArdle vs Mifflin-St Jeor Badge
        MonoCard(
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
                          'Body Fat % (Optional)',
                          style: AppTypography.title(mono.primary),
                        ),
                        const SizedBox(height: 4),
                        _MonoPillBadge(
                          icon: draft.usesKatchMcArdle
                              ? FontAwesomeIcons.flask
                              : FontAwesomeIcons.calculator,
                          label: draft.bmrFormulaName,
                          inverted: draft.usesKatchMcArdle,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Switch(
                    value: draft.usesKatchMcArdle,
                    onChanged: (bool val) {
                      HapticService.selection();
                      controller.toggleBodyFatEnabled(val);
                    },
                  ),
                ],
              ),
              if (draft.usesKatchMcArdle) ...<Widget>[
                const SizedBox(height: 12),
                Divider(
                  height: 1,
                  thickness: mono.borderWidth,
                  color: mono.border,
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${draft.bodyFatPct!.toStringAsFixed(1)}% Body Fat',
                          style: AppTypography.monoNumber(
                            mono.emphasis,
                            size: 18,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          'LBM ${UnitFormatter.formatWeight(draft.leanBodyMassKg ?? 0, draft.unitSystem, decimals: 1)}',
                          style: AppTypography.monoNumber(
                            mono.secondary,
                            size: 11.5,
                            weight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: draft.bodyFatPct!.clamp(5.0, 50.0),
                  min: 5.0,
                  max: 50.0,
                  divisions: 90,
                  onChanged: (double v) {
                    final double rounded = (v * 2).round() / 2.0;
                    controller.setBodyFatPct(rounded);
                  },
                ),
              ] else ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  'Provide an estimated body fat percentage to unlock lean-mass Katch-McArdle BMR precision.',
                  style: AppTypography.bodyMuted(mono.secondary),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Activity Level Cards
        Text(
          'BASELINE ACTIVITY LEVEL',
          style: AppTypography.microLabel(mono.secondary),
        ),
        const SizedBox(height: 10),
        ..._activityLevels.map((_ActivityPreset preset) {
          final bool isSelected =
              (draft.activityMultiplier - preset.multiplier).abs() < 0.02;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _SelectableRowCard(
              icon: preset.icon,
              title: preset.label,
              subtitle: preset.description,
              trailingText: '${preset.multiplier.toStringAsFixed(2)}x',
              selected: isSelected,
              onTap: () {
                HapticService.selection();
                controller.setActivityMultiplier(preset.multiplier);
              },
            ),
          );
        }),
        const SizedBox(height: 6),

        // Live Cold-Start Preview Strip
        MonoCard(
          elevated: true,
          accentColor: mono.accentExpenditure,
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'ESTIMATED BMR (${draft.bmrFormulaName.toUpperCase()})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.microLabel(mono.secondary),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: RollingNumber(
                        value: draft.coldStartBmr,
                        suffix: ' kcal',
                        style: AppTypography.monoNumber(
                          mono.primary,
                          size: 18,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: mono.borderWidth,
                height: 36,
                color: mono.border,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'COLD-START TDEE',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.microLabel(mono.secondary),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: RollingNumber(
                        value: draft.coldStartTdee,
                        suffix: ' kcal',
                        style: AppTypography.monoNumber(
                          mono.studioColors
                              ? mono.accentExpenditure
                              : mono.emphasis,
                          size: 18,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showAgeInputSheet({
    required BuildContext context,
    required OnboardingDraft draft,
    required OnboardingController controller,
  }) async {
    await showMonoTextPromptSheet<void>(
      context: context,
      title: 'Enter Exact Age',
      subtitle: 'Ages 8 to 110 years supported for metabolic baselines',
      initialValue: '${draft.age}',
      labelText: 'Age (years)',
      hintText: '9',
      suffixText: 'yrs',
      keyboardType: TextInputType.number,
      inputFormatters: <TextInputFormatter>[
        FilteringTextInputFormatter.digitsOnly,
      ],
      confirmLabel: 'Apply Age',
      onConfirm: (BuildContext sheetContext, String text) async {
        final int? parsed = int.tryParse(text.trim());
        if (parsed != null && parsed >= 8 && parsed <= 110) {
          controller.setAge(parsed);
          await HapticService.light();
          if (sheetContext.mounted) {
            Navigator.of(sheetContext).pop();
          }
        } else {
          ScaffoldMessenger.of(sheetContext).showSnackBar(
            const SnackBar(
              content: Text('Please enter an age between 8 and 110.'),
            ),
          );
        }
      },
    );
  }

  Future<void> _showHeightInputSheet({
    required BuildContext context,
    required OnboardingDraft draft,
    required OnboardingController controller,
  }) async {
    final bool isImperial = UnitFormatter.isImperial(draft.unitSystem);
    final String initial = isImperial
        ? (draft.heightCm * UnitFormatter.cmToIn).toStringAsFixed(1)
        : draft.heightCm.toStringAsFixed(0);
    await showMonoTextPromptSheet<void>(
      context: context,
      title: 'Enter Exact Height',
      subtitle:
          isImperial ? 'Enter total height in inches' : 'Enter height in cm',
      initialValue: initial,
      labelText: isImperial ? 'Height (inches)' : 'Height (cm)',
      suffixText: isImperial ? 'in' : 'cm',
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: <TextInputFormatter>[
        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
      ],
      confirmLabel: 'Apply Height',
      onConfirm: (BuildContext sheetContext, String text) async {
        final double? parsed = double.tryParse(text.trim());
        if (parsed != null && parsed > 0) {
          final double cm = UnitFormatter.inputLengthToCm(
            parsed,
            draft.unitSystem,
          );
          controller.setHeightCm(cm);
          await HapticService.light();
        }
        if (sheetContext.mounted) {
          Navigator.of(sheetContext).pop();
        }
      },
    );
  }

  Future<void> _showWeightInputSheet({
    required BuildContext context,
    required OnboardingDraft draft,
    required OnboardingController controller,
  }) async {
    final bool isImperial = UnitFormatter.isImperial(draft.unitSystem);
    await showMonoTextPromptSheet<void>(
      context: context,
      title: 'Enter Exact Weight',
      subtitle:
          isImperial ? 'Enter current scale weight in lb' : 'Enter weight in kg',
      initialValue: UnitFormatter.displayWeight(draft.weightKg, draft.unitSystem)
          .toStringAsFixed(1),
      labelText: isImperial ? 'Weight (lb)' : 'Weight (kg)',
      suffixText: UnitFormatter.weightUnit(draft.unitSystem),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: <TextInputFormatter>[
        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
      ],
      confirmLabel: 'Apply Weight',
      onConfirm: (BuildContext sheetContext, String text) async {
        final double? parsed = double.tryParse(text.trim());
        if (parsed != null && parsed > 0) {
          final double kg = UnitFormatter.inputWeightToKg(
            parsed,
            draft.unitSystem,
          );
          controller.setWeightKg(kg);
          await HapticService.light();
        }
        if (sheetContext.mounted) {
          Navigator.of(sheetContext).pop();
        }
      },
    );
  }

  // ---------------------------------------------------------------------------
  // STEP 2 — Metabolic Goal
  // ---------------------------------------------------------------------------

  Widget _buildStep2Goal(
    BuildContext context,
    MonoPalette mono,
    OnboardingDraft draft,
    OnboardingController controller,
  ) {
    final MacroTargets targets = draft.initialTargets;
    final double weeklyDeltaKg = draft.projectedWeeklyWeightDeltaKg;
    final double weeklyDeltaDisplay =
        UnitFormatter.displayWeight(weeklyDeltaKg, draft.unitSystem);
    final String weightUnit = UnitFormatter.weightUnit(draft.unitSystem);
    final String signedWeeklyChange =
        '${weeklyDeltaDisplay > 0 ? '+' : ''}${weeklyDeltaDisplay.toStringAsFixed(2)} $weightUnit/wk';
    final int dailyDeltaKcal = targets.dailyCaloricDelta.round();
    final String signedKcalDelta =
        '${dailyDeltaKcal > 0 ? '+' : ''}$dailyDeltaKcal kcal/day';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _StepIntroHeader(
          icon: FontAwesomeIcons.bullseye,
          title: 'Metabolic Goal',
          subtitle:
              'Select your energy direction and weekly rate of change (% body weight per week).',
        ),
        const SizedBox(height: 18),
        ..._goalOptions.map((_GoalOption option) {
          final bool selected = draft.goalType == option.id;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _SelectableRowCard(
              icon: option.icon,
              title: option.title,
              subtitle: option.subtitle,
              trailingText: option.tag,
              selected: selected,
              onTap: () {
                HapticService.selection();
                controller.setGoalType(option.id);
              },
            ),
          );
        }),
        const SizedBox(height: 8),

        // Weekly Rate Slider & Live Projections
        MonoCard(
          elevated: true,
          accentColor: mono.accentWeightTrend,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'WEEKLY RATE',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.microLabel(mono.secondary),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    flex: 0,
                    child: _MonoPillBadge(
                      icon: FontAwesomeIcons.gaugeHigh,
                      label: _ratePaceLabel(
                        draft.goalType,
                        draft.weeklyRateMagnitudePct,
                      ),
                      inverted: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (draft.goalType == 'maintain') ...<Widget>[
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '0.00% BW / week',
                    style: AppTypography.displayMetric(mono.emphasis),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Targets track your live adaptive expenditure directly to maintain weight equilibrium.',
                  style: AppTypography.bodyMuted(mono.secondary),
                ),
              ] else ...<Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: <Widget>[
                    Flexible(
                      flex: 0,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${draft.goalType == 'lose' ? '-' : '+'}${draft.weeklyRateMagnitudePct.toStringAsFixed(2)}%',
                          style: AppTypography.displayMetric(
                            mono.studioColors
                                ? mono.accentWeightTrend
                                : mono.emphasis,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'BW / week',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.subtitle(mono.secondary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                _buildGoalRateSlider(draft, controller, mono),
              ],
              const SizedBox(height: 12),
              Divider(
                height: 1,
                thickness: mono.borderWidth,
                color: mono.border,
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _MetricReadoutColumn(
                      label: 'PROJECTED CHANGE',
                      valueText: signedWeeklyChange,
                      mono: mono,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetricReadoutColumn(
                      label: 'DAILY ENERGY DELTA',
                      valueText: signedKcalDelta,
                      mono: mono,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: mono.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: mono.border,
                    width: mono.borderWidth,
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Initial Daily Target',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.subtitle(mono.secondary),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      flex: 0,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: RollingNumber(
                          value: targets.calories.toDouble(),
                          suffix: ' kcal',
                          style: AppTypography.monoNumber(
                            mono.emphasis,
                            size: 20,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (targets.floorApplied) ...<Widget>[
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: FaIcon(
                        FontAwesomeIcons.shieldHalved,
                        size: 13,
                        color: mono.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Safety floor active (${targets.calories} kcal/day minimum) to defend lean body mass and micronutrient adequacy.',
                        style: AppTypography.caption(mono.secondary),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        _buildGoalWeightCard(context, mono, draft),
      ],
    );
  }

  Widget _buildGoalWeightCard(
    BuildContext context,
    MonoPalette mono,
    OnboardingDraft draft,
  ) {
    final bool hasGoalWeight = _goalWeightKg != null;
    final bool isImperial = UnitFormatter.isImperial(draft.unitSystem);
    final double goalKg = (_goalWeightKg ?? draft.weightKg).clamp(20.0, 220.0);
    final double deltaKg = goalKg - draft.weightKg;
    final double weeklyDeltaKg = draft.projectedWeeklyWeightDeltaKg;
    final int? etaWeeks = (hasGoalWeight &&
            weeklyDeltaKg.abs() > 0.02 &&
            deltaKg * weeklyDeltaKg > 0)
        ? (deltaKg.abs() / weeklyDeltaKg.abs()).ceil()
        : null;
    final double deltaDisplay =
        UnitFormatter.displayWeight(deltaKg, draft.unitSystem);
    final String weightUnit = UnitFormatter.weightUnit(draft.unitSystem);
    final String signedDelta =
        '${deltaDisplay > 0 ? '+' : ''}${deltaDisplay.toStringAsFixed(1)} $weightUnit';

    return MonoCard(
      accentColor: mono.accentWeightTrend,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              FaBadge(
                icon: FontAwesomeIcons.bullseye,
                size: 36,
                iconSize: 15,
                accentColor: mono.accentWeightTrend,
                inverted: hasGoalWeight,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Goal Weight (Optional)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.title(mono.primary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasGoalWeight
                          ? 'Target milestone for Dashboard trajectory'
                          : 'Track target weight & ETA alongside rate',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption(mono.secondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Switch(
                value: hasGoalWeight,
                onChanged: (bool enabled) {
                  HapticService.selection();
                  setState(() {
                    if (!enabled) {
                      _goalWeightKg = null;
                    } else {
                      final double offset = switch (draft.goalType) {
                        'lose' => -5.0,
                        'gain' || 'reverse' => 5.0,
                        _ => 0.0,
                      };
                      _goalWeightKg = (draft.weightKg + offset)
                          .clamp(20.0, 220.0)
                          .toDouble();
                    }
                  });
                },
              ),
            ],
          ),
          if (hasGoalWeight) ...<Widget>[
            const SizedBox(height: 12),
            Divider(
              height: 1,
              thickness: mono.borderWidth,
              color: mono.border,
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => _showGoalWeightInputSheet(
                      context: context,
                      draft: draft,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Flexible(
                                child: Text(
                                  'TARGET WEIGHT',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style:
                                      AppTypography.microLabel(mono.secondary),
                                ),
                              ),
                              const SizedBox(width: 6),
                              FaIcon(
                                FontAwesomeIcons.penToSquare,
                                size: 10,
                                color: mono.muted,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              UnitFormatter.formatWeight(
                                goalKg,
                                draft.unitSystem,
                                decimals: 1,
                              ),
                              style: AppTypography.monoNumber(
                                mono.studioColors
                                    ? mono.accentWeightTrend
                                    : mono.emphasis,
                                size: 22,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _MonoStepperControls(
                  onDecrement: goalKg > 20.5
                      ? () {
                          HapticService.selection();
                          final double stepKg =
                              isImperial ? (0.5 / UnitFormatter.kgToLb) : 0.5;
                          setState(() {
                            _goalWeightKg = (goalKg - stepKg)
                                .clamp(20.0, 220.0)
                                .toDouble();
                          });
                        }
                      : null,
                  onIncrement: goalKg < 219.5
                      ? () {
                          HapticService.selection();
                          final double stepKg =
                              isImperial ? (0.5 / UnitFormatter.kgToLb) : 0.5;
                          setState(() {
                            _goalWeightKg = (goalKg + stepKg)
                                .clamp(20.0, 220.0)
                                .toDouble();
                          });
                        }
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Slider(
              value: goalKg,
              min: 20.0,
              max: 220.0,
              divisions: 400,
              activeColor: mono.studioColors
                  ? mono.accentWeightTrend
                  : mono.emphasis,
              onChanged: (double v) {
                setState(() {
                  _goalWeightKg = (v * 2).round() / 2.0;
                });
              },
            ),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'Net change: $signedDelta',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.monoNumber(
                      mono.secondary,
                      size: 11.5,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
                if (etaWeeks != null) ...<Widget>[
                  const SizedBox(width: 8),
                  Flexible(
                    flex: 0,
                    child: Text(
                      '~$etaWeeks wks at rate',
                      style: AppTypography.monoNumber(
                        mono.studioColors
                            ? mono.accentWeightTrend
                            : mono.primary,
                        size: 11.5,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _showGoalWeightInputSheet({
    required BuildContext context,
    required OnboardingDraft draft,
  }) async {
    final bool isImperial = UnitFormatter.isImperial(draft.unitSystem);
    final double currentGoalKg = _goalWeightKg ?? draft.weightKg;
    await showMonoTextPromptSheet<void>(
      context: context,
      title: 'Enter Goal Weight',
      subtitle:
          isImperial ? 'Enter target weight in lb' : 'Enter target weight in kg',
      initialValue:
          UnitFormatter.displayWeight(currentGoalKg, draft.unitSystem)
              .toStringAsFixed(1),
      labelText: isImperial ? 'Goal Weight (lb)' : 'Goal Weight (kg)',
      suffixText: UnitFormatter.weightUnit(draft.unitSystem),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: <TextInputFormatter>[
        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
      ],
      confirmLabel: 'Apply Goal Weight',
      onConfirm: (BuildContext sheetContext, String text) async {
        final double? parsed = double.tryParse(text.trim());
        if (parsed != null && parsed > 0) {
          final double kg = UnitFormatter.inputWeightToKg(
            parsed,
            draft.unitSystem,
          ).clamp(20.0, 220.0).toDouble();
          if (mounted) {
            setState(() => _goalWeightKg = kg);
          }
          await HapticService.light();
        }
        if (sheetContext.mounted) {
          Navigator.of(sheetContext).pop();
        }
      },
    );
  }

  Widget _buildGoalRateSlider(
    OnboardingDraft draft,
    OnboardingController controller,
    MonoPalette mono,
  ) {
    final double minRate;
    final double maxRate;
    final int divisions;

    switch (draft.goalType) {
      case 'lose':
        minRate = 0.25;
        maxRate = 1.25;
        divisions = 20;
        break;
      case 'gain':
        minRate = 0.10;
        maxRate = 0.50;
        divisions = 16;
        break;
      case 'reverse':
      default:
        minRate = 0.05;
        maxRate = 0.25;
        divisions = 8;
        break;
    }

    final double currentVal =
        draft.weeklyRateMagnitudePct.clamp(minRate, maxRate);

    return Column(
      children: <Widget>[
        Slider(
          value: currentVal,
          min: minRate,
          max: maxRate,
          divisions: divisions,
          activeColor:
              mono.studioColors ? mono.accentWeightTrend : mono.emphasis,
          onChanged: (double v) {
            controller.setTargetWeeklyRatePct(v);
          },
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Flexible(
              child: Text(
                '${minRate.toStringAsFixed(2)}%',
                style: AppTypography.monoNumber(
                  mono.muted,
                  size: 11,
                  weight: FontWeight.w500,
                ),
              ),
            ),
            Flexible(
              child: Text(
                '${maxRate.toStringAsFixed(2)}%',
                style: AppTypography.monoNumber(
                  mono.muted,
                  size: 11,
                  weight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // STEP 3 — Coaching Style
  // ---------------------------------------------------------------------------

  Widget _buildStep3Coaching(
    BuildContext context,
    MonoPalette mono,
    OnboardingDraft draft,
    OnboardingController controller,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _StepIntroHeader(
          icon: FontAwesomeIcons.chessKnight,
          title: 'Coaching Style',
          subtitle:
              'Choose how NutroFactor adapts your calories and schedules your weekly energy budget.',
        ),
        const SizedBox(height: 18),
        ..._coachingModes.map((_CoachingOption option) {
          final bool selected = draft.coachingMode == option.id;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: MonoCard(
              elevated: selected,
              accentColor: selected ? mono.accentEnergyBalance : null,
              borderColor: selected ? mono.emphasis : mono.border,
              borderWidth: selected ? (mono.borderWidth + 0.5) : mono.borderWidth,
              onTap: () {
                HapticService.selection();
                controller.setCoachingMode(option.id);
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      FaBadge(
                        icon: option.icon,
                        size: 40,
                        iconSize: 16,
                        inverted: selected,
                        accentColor:
                            selected ? mono.accentEnergyBalance : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              option.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.title(mono.emphasis),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              option.badge,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.microLabel(mono.secondary),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _SelectionIndicator(selected: selected),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    option.description,
                    style: AppTypography.body(mono.secondary),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: option.highlights.map((String h) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: selected ? mono.card : mono.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: mono.border,
                            width: mono.borderWidth,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            FaIcon(
                              FontAwesomeIcons.check,
                              size: 10,
                              color: selected ? mono.emphasis : mono.secondary,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                h,
                                style: AppTypography.caption(
                                  selected ? mono.primary : mono.secondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // STEP 4 — Macro Architecture
  // ---------------------------------------------------------------------------

  Widget _buildStep4Macros(
    BuildContext context,
    MonoPalette mono,
    OnboardingDraft draft,
    OnboardingController controller,
  ) {
    final MacroTargets targets = draft.initialTargets;
    final double totalMacroKcal =
        (targets.macroCalories > 0 ? targets.macroCalories : 1).toDouble();
    final double proteinPct = (targets.proteinG * 4.0) / totalMacroKcal;
    final double carbsPct = (targets.carbsG * 4.0) / totalMacroKcal;
    final double fatPct = (targets.fatG * 9.0) / totalMacroKcal;
    final double proteinPerLb = draft.proteinPerKg / UnitFormatter.kgToLb;
    final double minProteinPerKg =
        draft.macroPreset == 'high_protein' ? 2.4 : 1.4;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _StepIntroHeader(
          icon: FontAwesomeIcons.chartPie,
          title: 'Macro Architecture',
          subtitle:
              'Anchor your daily protein target and choose how remaining calories distribute across carbs and fat.',
        ),
        const SizedBox(height: 18),

        // Preset Chips
        Text(
          'DISTRIBUTION PRESET',
          style: AppTypography.microLabel(mono.secondary),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _macroPresets.map((_MacroPresetOption preset) {
            final bool selected = draft.macroPreset == preset.id;
            return ChoiceChip(
              label: Text(preset.label),
              selected: selected,
              showCheckmark: false,
              avatar: FaIcon(
                preset.icon,
                size: 12,
                color: selected ? mono.onEmphasis : mono.secondary,
              ),
              onSelected: (_) {
                HapticService.selection();
                controller.setMacroPreset(preset.id);
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 10),
        Text(
          _macroPresetDescription(draft.macroPreset),
          style: AppTypography.bodyMuted(mono.secondary),
        ),
        const SizedBox(height: 16),

        // Protein per kg Slider
        MonoCard(
          accentColor: mono.accentProtein,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'PROTEIN ANCHOR',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.microLabel(mono.secondary),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        '${draft.proteinPerKg.toStringAsFixed(2)} g/kg · ${proteinPerLb.toStringAsFixed(2)} g/lb',
                        style: AppTypography.monoNumber(
                          mono.studioColors
                              ? mono.accentProtein
                              : mono.emphasis,
                          size: 14,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Slider(
                value: draft.proteinPerKg.clamp(minProteinPerKg, 2.8),
                min: 1.4,
                max: 2.8,
                divisions: 28,
                activeColor:
                    mono.studioColors ? mono.accentProtein : mono.emphasis,
                onChanged: (double v) {
                  final double snapped = (v * 20).round() / 20.0;
                  controller.setProteinPerKg(snapped);
                },
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Flexible(
                    child: Text(
                      '1.4 g/kg (Baseline)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption(mono.muted),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      '2.8 g/kg (Peak)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption(mono.muted),
                    ),
                  ),
                ],
              ),
              if (draft.macroPreset == 'high_protein') ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  'High Protein preset enforces a minimum anchor of 2.40 g/kg.',
                  style: AppTypography.caption(mono.secondary),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Live RollingNumber Macro Breakdown Card
        MonoCard(
          elevated: true,
          accentColor: mono.accentProtein,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'LIVE DAILY ALLOCATION',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.microLabel(mono.secondary),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    flex: 0,
                    child: Text(
                      '${draft.goalType.toUpperCase()} TARGET',
                      style: AppTypography.microLabel(mono.primary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: <Widget>[
                  Flexible(
                    flex: 0,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: RollingNumber(
                        value: targets.calories.toDouble(),
                        style: AppTypography.displayHero(mono.emphasis),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'kcal / day',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.subtitle(mono.secondary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Studio Proportional Macro Split Bar
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: SizedBox(
                  height: 10,
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        flex: (proteinPct * 1000).round().clamp(1, 1000),
                        child: Container(
                          color: mono.studioColors
                              ? mono.accentProtein
                              : mono.emphasis,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        flex: (carbsPct * 1000).round().clamp(1, 1000),
                        child: Container(
                          color: mono.studioColors
                              ? mono.accentCarbs
                              : mono.secondary,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        flex: (fatPct * 1000).round().clamp(1, 1000),
                        child: Container(
                          color: mono.studioColors
                              ? mono.accentFat
                              : mono.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _MacroSplitTile(
                      label: 'PROTEIN',
                      grams: targets.proteinG.toDouble(),
                      percent: (proteinPct * 100).round(),
                      swatchColor: mono.studioColors
                          ? mono.accentProtein
                          : mono.emphasis,
                      mono: mono,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MacroSplitTile(
                      label: 'CARBS',
                      grams: targets.carbsG.toDouble(),
                      percent: (carbsPct * 100).round(),
                      swatchColor: mono.studioColors
                          ? mono.accentCarbs
                          : mono.secondary,
                      mono: mono,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MacroSplitTile(
                      label: 'FAT',
                      grams: targets.fatG.toDouble(),
                      percent: (fatPct * 100).round(),
                      swatchColor:
                          mono.studioColors ? mono.accentFat : mono.muted,
                      mono: mono,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // STEP 5 — Steps & Hydration Engine
  // ---------------------------------------------------------------------------

  Widget _buildStep5MovementHydration(
    BuildContext context,
    MonoPalette mono,
    OnboardingDraft draft,
    OnboardingController controller,
  ) {
    final double estDistanceKm = MacroAllocator.estimateStepDistanceKm(
      steps: draft.dailyStepGoal,
      heightCm: draft.heightCm,
    );
    final double estStepKcal = MacroAllocator.estimateStepCalories(
      steps: draft.dailyStepGoal,
      weightKg: draft.weightKg,
    );
    final int activeWaterGoalMl = draft.initialWaterGoalMl;
    final bool isImperial = UnitFormatter.isImperial(draft.unitSystem);

    final List<DateTime> previewSlots = NotificationService.computeWakeWindowSlots(
      now: DateTime(2026, 1, 1, 0, 0),
      wakeStartMinutes: draft.wakeStartMinutes,
      wakeEndMinutes: draft.wakeEndMinutes,
      intervalMins: draft.waterReminderIntervalMins,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _StepIntroHeader(
          icon: FontAwesomeIcons.droplet,
          title: 'Steps & Hydration Engine',
          subtitle:
              'Pair consistent daily NEAT movement with dynamic hydration alerts inside your wake window.',
        ),
        const SizedBox(height: 18),

        // Daily Step Goal Card
        MonoCard(
          accentColor: mono.accentSteps,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  FaBadge(
                    icon: FontAwesomeIcons.shoePrints,
                    size: 38,
                    iconSize: 15,
                    accentColor: mono.accentSteps,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'DAILY STEP GOAL',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.microLabel(mono.secondary),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: RollingNumber(
                            value: draft.dailyStepGoal.toDouble(),
                            suffix: ' steps',
                            style: AppTypography.monoNumber(
                              mono.studioColors
                                  ? mono.accentSteps
                                  : mono.emphasis,
                              size: 22,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Slider(
                value: draft.dailyStepGoal.clamp(5000, 20000).toDouble(),
                min: 5000,
                max: 20000,
                divisions: 30,
                activeColor:
                    mono.studioColors ? mono.accentSteps : mono.emphasis,
                onChanged: (double v) {
                  final int snapped = (v / 500).round() * 500;
                  controller.setDailyStepGoal(snapped);
                },
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Flexible(
                    child: Text(
                      '~${UnitFormatter.formatDistance(estDistanceKm, draft.unitSystem)} / day',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption(mono.secondary),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      '~${estStepKcal.round()} active kcal',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption(mono.secondary),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Auto Dynamic Water Goal Card
        MonoCard(
          accentColor: mono.accentHydration,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  FaBadge(
                    icon: FontAwesomeIcons.glassWater,
                    size: 38,
                    iconSize: 15,
                    accentColor: mono.accentHydration,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Auto Dynamic Water Goal',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.title(mono.primary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '35 ml/kg + 50 ml per 1,000 steps',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption(mono.secondary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Switch(
                    value: draft.autoWaterGoal,
                    onChanged: (bool val) {
                      HapticService.selection();
                      controller.setAutoWaterGoal(val);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: mono.elevated,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: mono.border,
                    width: mono.borderWidth,
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        draft.autoWaterGoal
                            ? 'Calculated Hydration Target'
                            : 'Manual Hydration Target',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.subtitle(mono.secondary),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      flex: 0,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: RollingNumber(
                          value: isImperial
                              ? activeWaterGoalMl * UnitFormatter.mlToFlOz
                              : activeWaterGoalMl.toDouble(),
                          suffix: isImperial ? ' oz' : ' ml',
                          style: AppTypography.monoNumber(
                            mono.studioColors
                                ? mono.accentHydration
                                : mono.emphasis,
                            size: 18,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (!draft.autoWaterGoal) ...<Widget>[
                const SizedBox(height: 8),
                Slider(
                  value: draft.dailyWaterGoalMl.clamp(1500, 6000).toDouble(),
                  min: 1500,
                  max: 6000,
                  divisions: 45,
                  activeColor: mono.studioColors
                      ? mono.accentHydration
                      : mono.emphasis,
                  onChanged: (double v) {
                    final int snapped = (v / 100).round() * 100;
                    controller.setDailyWaterGoalMl(snapped);
                  },
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Reminder Interval & Wake Window Card
        MonoCard(
          accentColor: mono.accentHydration,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  FaBadge(
                    icon: draft.waterRemindersEnabled
                        ? FontAwesomeIcons.bell
                        : FontAwesomeIcons.bellSlash,
                    size: 38,
                    iconSize: 15,
                    accentColor: mono.accentHydration,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Wake-Window Reminders',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.title(mono.primary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          draft.waterRemindersEnabled
                              ? '${previewSlots.length} alerts/day · auto-pauses at 100% goal'
                              : 'Hydration alerts disabled',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption(mono.secondary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Switch(
                    value: draft.waterRemindersEnabled,
                    onChanged: (bool val) {
                      HapticService.selection();
                      controller.setWaterRemindersEnabled(val);
                    },
                  ),
                ],
              ),
              if (draft.waterRemindersEnabled) ...<Widget>[
                const SizedBox(height: 14),
                Text(
                  'REMINDER INTERVAL',
                  style: AppTypography.microLabel(mono.secondary),
                ),
                const SizedBox(height: 8),
                Row(
                  children: const <int>[45, 60, 90, 120].map((int mins) {
                    final bool selected =
                        draft.waterReminderIntervalMins == mins;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: mins == 120 ? 0 : 8),
                        child: _MonoCompactChip(
                          label: '${mins}m',
                          selected: selected,
                          onTap: () {
                            HapticService.selection();
                            controller.setWaterReminderIntervalMins(mins);
                          },
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                Text(
                  'WAKE WINDOW',
                  style: AppTypography.microLabel(mono.secondary),
                ),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _TimeSelectorCard(
                        label: 'WAKE START',
                        timeText: UnitFormatter.formatMinutesOfDay(
                          draft.wakeStartMinutes,
                        ),
                        onTap: () => _pickWakeMinutes(
                          context: context,
                          title: 'Wake Window Start',
                          initialMinutes: draft.wakeStartMinutes,
                          onSelected: controller.setWakeStartMinutes,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _TimeSelectorCard(
                        label: 'WAKE END',
                        timeText: UnitFormatter.formatMinutesOfDay(
                          draft.wakeEndMinutes,
                        ),
                        onTap: () => _pickWakeMinutes(
                          context: context,
                          title: 'Wake Window End',
                          initialMinutes: draft.wakeEndMinutes,
                          onSelected: controller.setWakeEndMinutes,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _pickWakeMinutes({
    required BuildContext context,
    required String title,
    required int initialMinutes,
    required ValueChanged<int> onSelected,
  }) async {
    int selectedHour = (initialMinutes ~/ 60).clamp(0, 23);
    int selectedMinute = ((initialMinutes % 60) ~/ 15) * 15;

    await showMonoBottomSheet<void>(
      context: context,
      title: title,
      subtitle: '24-hour local schedule (15-minute increments)',
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext innerContext, StateSetter setSheetState) {
            final MonoPalette mono = innerContext.mono;
            final int totalMins = selectedHour * 60 + selectedMinute;
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Center(
                    child: Text(
                      UnitFormatter.formatMinutesOfDay(totalMins),
                      style: AppTypography.displayHero(mono.emphasis),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: MonoCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          child: Column(
                            children: <Widget>[
                              Text(
                                'HOUR',
                                style: AppTypography.microLabel(mono.secondary),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  FaBadge(
                                    icon: FontAwesomeIcons.minus,
                                    size: 34,
                                    iconSize: 12,
                                    onTap: () {
                                      HapticService.selection();
                                      setSheetState(() {
                                        selectedHour = (selectedHour + 23) % 24;
                                      });
                                    },
                                  ),
                                  Flexible(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        selectedHour.toString().padLeft(2, '0'),
                                        style: AppTypography.monoNumber(
                                          mono.emphasis,
                                          size: 20,
                                          weight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                  FaBadge(
                                    icon: FontAwesomeIcons.plus,
                                    size: 34,
                                    iconSize: 12,
                                    onTap: () {
                                      HapticService.selection();
                                      setSheetState(() {
                                        selectedHour = (selectedHour + 1) % 24;
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: MonoCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          child: Column(
                            children: <Widget>[
                              Text(
                                'MINUTE',
                                style: AppTypography.microLabel(mono.secondary),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  FaBadge(
                                    icon: FontAwesomeIcons.minus,
                                    size: 34,
                                    iconSize: 12,
                                    onTap: () {
                                      HapticService.selection();
                                      setSheetState(() {
                                        selectedMinute =
                                            (selectedMinute + 45) % 60;
                                      });
                                    },
                                  ),
                                  Flexible(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        selectedMinute.toString().padLeft(2, '0'),
                                        style: AppTypography.monoNumber(
                                          mono.emphasis,
                                          size: 20,
                                          weight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                  FaBadge(
                                    icon: FontAwesomeIcons.plus,
                                    size: 34,
                                    iconSize: 12,
                                    onTap: () {
                                      HapticService.selection();
                                      setSheetState(() {
                                        selectedMinute =
                                            (selectedMinute + 15) % 60;
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton(
                    onPressed: () {
                      HapticService.light();
                      onSelected(selectedHour * 60 + selectedMinute);
                      Navigator.of(sheetContext).pop();
                    },
                    child: const Text('Save Time'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // STEP 6 — Your Adaptive TDEE Blueprint
  // ---------------------------------------------------------------------------

  Widget _buildStep6Blueprint(
    BuildContext context,
    MonoPalette mono,
    OnboardingDraft draft,
  ) {
    final MacroTargets targets = draft.initialTargets;
    final NumberFormat intFmt = NumberFormat('#,##0', 'en_US');
    final String greeting = draft.name.trim().isNotEmpty
        ? '${draft.name.trim()}, your metabolic engine is calibrated.'
        : 'Your private adaptive TDEE engine is calibrated and ready.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _StepIntroHeader(
          icon: FontAwesomeIcons.bolt,
          title: 'Your Adaptive TDEE Blueprint',
          subtitle: greeting,
        ),
        const SizedBox(height: 18),

        // Luxury Blueprint Summary Card
        MonoCard(
          elevated: true,
          borderColor: mono.emphasis.withValues(alpha: 0.35),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  _MonoPillBadge(
                    icon: FontAwesomeIcons.bullseye,
                    label: _goalSummaryBadge(draft),
                    inverted: true,
                  ),
                  _MonoPillBadge(
                    icon: FontAwesomeIcons.chessKnight,
                    label: draft.coachingMode.toUpperCase(),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Daily Calorie Target Hero
              Text(
                'INITIAL DAILY TARGET',
                style: AppTypography.microLabel(mono.secondary),
              ),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: <Widget>[
                  RollingNumber(
                    value: targets.calories.toDouble(),
                    style: AppTypography.displayHero(mono.emphasis),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'kcal / day',
                    style: AppTypography.subtitle(mono.secondary),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // P / C / F Summary Row
              Row(
                children: <Widget>[
                  Expanded(
                    child: _BlueprintMacroBox(
                      label: 'PROTEIN',
                      value: '${targets.proteinG}g',
                      mono: mono,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _BlueprintMacroBox(
                      label: 'CARBS',
                      value: '${targets.carbsG}g',
                      mono: mono,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _BlueprintMacroBox(
                      label: 'FAT',
                      value: '${targets.fatG}g',
                      mono: mono,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Divider(
                height: 1,
                thickness: mono.borderWidth,
                color: mono.border,
              ),
              const SizedBox(height: 16),

              // Cold-Start BMR & Initial TDEE
              Row(
                children: <Widget>[
                  Expanded(
                    child: _BlueprintStatLine(
                      icon: FontAwesomeIcons.fireFlameCurved,
                      label: 'COLD-START BMR',
                      value: '${intFmt.format(draft.coldStartBmr.round())} kcal',
                      caption: draft.bmrFormulaName,
                      mono: mono,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _BlueprintStatLine(
                      icon: FontAwesomeIcons.bolt,
                      label: 'INITIAL TDEE',
                      value: '${intFmt.format(draft.coldStartTdee.round())} kcal',
                      caption: '${draft.activityMultiplier.toStringAsFixed(2)}x activity',
                      mono: mono,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Step & Water Targets
              Row(
                children: <Widget>[
                  Expanded(
                    child: _BlueprintStatLine(
                      icon: FontAwesomeIcons.shoePrints,
                      label: 'DAILY STEPS',
                      value: intFmt.format(draft.dailyStepGoal),
                      caption: 'NEAT baseline',
                      mono: mono,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _BlueprintStatLine(
                      icon: FontAwesomeIcons.droplet,
                      label: 'HYDRATION GOAL',
                      value: UnitFormatter.formatVolume(
                        draft.initialWaterGoalMl,
                        draft.unitSystem,
                      ),
                      caption: draft.autoWaterGoal
                          ? 'Dynamic · ${draft.waterReminderIntervalMins}m alerts'
                          : 'Manual · ${draft.waterReminderIntervalMins}m alerts',
                      mono: mono,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _BlueprintStatLine(
                      icon: FontAwesomeIcons.weightScale,
                      label: 'DAY 1 WEIGHT',
                      value: UnitFormatter.formatWeight(
                        draft.weightKg,
                        draft.unitSystem,
                        decimals: 1,
                      ),
                      caption: draft.usesKatchMcArdle
                          ? '${draft.bodyFatPct!.toStringAsFixed(1)}% BF logged'
                          : 'EWMA trend anchor',
                      mono: mono,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _BlueprintStatLine(
                      icon: FontAwesomeIcons.calendarCheck,
                      label: 'CHECK-IN CADENCE',
                      value: 'Mondays 08:00',
                      caption: 'Adaptive TDEE solver',
                      mono: mono,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Privacy Promise Card
        MonoCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const FaBadge(
                icon: FontAwesomeIcons.shieldHalved,
                size: 40,
                iconSize: 16,
                inverted: true,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '100% Local SQLite — Zero Telemetry',
                      style: AppTypography.title(mono.emphasis),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Zero accounts, zero cloud servers, zero tracking SDKs. Your weights, nutrition logs, body measurements, and metabolic history stay exclusively in your on-device SQLite database.',
                      style: AppTypography.bodyMuted(mono.secondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _goalSummaryBadge(OnboardingDraft draft) {
    return switch (draft.goalType) {
      'lose' => 'LOSE · -${draft.weeklyRateMagnitudePct.toStringAsFixed(2)}%/WK',
      'gain' => 'GAIN · +${draft.weeklyRateMagnitudePct.toStringAsFixed(2)}%/WK',
      'reverse' =>
        'REVERSE · +${draft.weeklyRateMagnitudePct.toStringAsFixed(2)}%/WK',
      _ => 'MAINTAIN · EQUILIBRIUM',
    };
  }

  String _ratePaceLabel(String goalType, double ratePct) {
    if (goalType == 'maintain') return 'Equilibrium';
    if (goalType == 'lose') {
      if (ratePct <= 0.40) return 'Conservative';
      if (ratePct <= 0.85) return 'Recommended';
      return 'Aggressive';
    }
    if (goalType == 'gain') {
      if (ratePct <= 0.20) return 'Lean & Slow';
      if (ratePct <= 0.35) return 'Optimal Lean';
      return 'Accelerated';
    }
    return 'Metabolic Rebuild';
  }

  String _macroPresetDescription(String preset) {
    return switch (preset) {
      'high_protein' =>
        'Prioritizes elevated protein (>= 2.4 g/kg) for superior satiety and lean mass retention.',
      'low_carb' =>
        'Shifts 55% of non-protein energy to dietary fats while keeping carbs moderate.',
      'low_fat' =>
        'Maximizes training glycogen with 78% of non-protein energy routed to carbohydrates.',
      'keto' =>
        'Caps net carbohydrates at <= 30g/day with fat-adapted energy allocation.',
      _ =>
        'Balanced 35% fat / 65% carb distribution of non-protein calories around your protein anchor.',
    };
  }
}

// =============================================================================
// Static Metadata Presets & Monochrome Sub-Components
// =============================================================================

class _ActivityPreset {
  const _ActivityPreset({
    required this.label,
    required this.description,
    required this.multiplier,
    required this.icon,
  });

  final String label;
  final String description;
  final double multiplier;
  final IconData icon;
}

const List<_ActivityPreset> _activityLevels = <_ActivityPreset>[
  _ActivityPreset(
    label: 'Sedentary',
    description: 'Desk-bound days, < 5,000 steps, minimal planned training',
    multiplier: 1.35,
    icon: FontAwesomeIcons.chair,
  ),
  _ActivityPreset(
    label: 'Light',
    description: 'Light daily movement or 1–2 workouts per week',
    multiplier: 1.48,
    icon: FontAwesomeIcons.personWalking,
  ),
  _ActivityPreset(
    label: 'Moderate',
    description: 'Active lifestyle or 3–4 structured workouts per week',
    multiplier: 1.60,
    icon: FontAwesomeIcons.dumbbell,
  ),
  _ActivityPreset(
    label: 'Active',
    description: 'High daily step count plus 5–6 demanding sessions per week',
    multiplier: 1.72,
    icon: FontAwesomeIcons.personRunning,
  ),
  _ActivityPreset(
    label: 'Athlete',
    description: 'Physical occupation or intense daily / twice-daily training',
    multiplier: 1.85,
    icon: FontAwesomeIcons.fireFlameCurved,
  ),
];

class _GoalOption {
  const _GoalOption({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.icon,
  });

  final String id;
  final String title;
  final String subtitle;
  final String tag;
  final IconData icon;
}

const List<_GoalOption> _goalOptions = <_GoalOption>[
  _GoalOption(
    id: 'lose',
    title: 'Lose Weight',
    subtitle: 'Controlled energy deficit calibrated to preserve lean tissue',
    tag: 'DEFICIT',
    icon: FontAwesomeIcons.arrowTrendDown,
  ),
  _GoalOption(
    id: 'maintain',
    title: 'Maintain',
    subtitle: 'Hold trend weight steady while calibrating true expenditure',
    tag: 'BALANCE',
    icon: FontAwesomeIcons.scaleBalanced,
  ),
  _GoalOption(
    id: 'gain',
    title: 'Lean Gain',
    subtitle: 'Measured caloric surplus designed for steady hypertrophy',
    tag: 'SURPLUS',
    icon: FontAwesomeIcons.arrowTrendUp,
  ),
  _GoalOption(
    id: 'reverse',
    title: 'Reverse Diet',
    subtitle: 'Gradually walk intake upward post-cut to rebuild expenditure',
    tag: 'REBUILD',
    icon: FontAwesomeIcons.arrowsRotate,
  ),
];

class _CoachingOption {
  const _CoachingOption({
    required this.id,
    required this.title,
    required this.badge,
    required this.description,
    required this.icon,
    required this.highlights,
  });

  final String id;
  final String title;
  final String badge;
  final String description;
  final IconData icon;
  final List<String> highlights;
}

const List<_CoachingOption> _coachingModes = <_CoachingOption>[
  _CoachingOption(
    id: 'coached',
    title: 'Coached',
    badge: 'AUTOMATED WEEKLY CHECK-INS',
    description:
        'NutroFactor analyzes your 14-day trend weight velocity and logged intake each week to propose precise adaptive calorie and macro updates.',
    icon: FontAwesomeIcons.wandMagicSparkles,
    highlights: <String>[
      'Adaptive TDEE updates',
      'Auto macro scaling',
      'Safety floor guard',
    ],
  ),
  _CoachingOption(
    id: 'collaborative',
    title: 'Collaborative',
    badge: '7-DAY LOCKED WEEKLY BUDGET',
    description:
        'Shift calories freely across Monday–Sunday for training days or social weekends while keeping your 7-day energy budget mathematically locked.',
    icon: FontAwesomeIcons.sliders,
    highlights: <String>[
      '7-day calorie cycling',
      'Locked weekly sum',
      'Weekly check-ins',
    ],
  ),
  _CoachingOption(
    id: 'manual',
    title: 'Manual',
    badge: 'FULL CUSTOM CONTROL',
    description:
        'Set and edit your own calorie and macro targets whenever you like while the adaptive TDEE solver continues tracking your real metabolism in the background.',
    icon: FontAwesomeIcons.compassDrafting,
    highlights: <String>[
      'Manual overrides',
      'Passive TDEE tracking',
      'Zero forced shifts',
    ],
  ),
];

class _MacroPresetOption {
  const _MacroPresetOption({
    required this.id,
    required this.label,
    required this.icon,
  });

  final String id;
  final String label;
  final IconData icon;
}

const List<_MacroPresetOption> _macroPresets = <_MacroPresetOption>[
  _MacroPresetOption(
    id: 'balanced',
    label: 'Balanced',
    icon: FontAwesomeIcons.scaleBalanced,
  ),
  _MacroPresetOption(
    id: 'high_protein',
    label: 'High Protein',
    icon: FontAwesomeIcons.dumbbell,
  ),
  _MacroPresetOption(
    id: 'low_carb',
    label: 'Low Carb',
    icon: FontAwesomeIcons.fire,
  ),
  _MacroPresetOption(
    id: 'low_fat',
    label: 'Low Fat',
    icon: FontAwesomeIcons.bolt,
  ),
  _MacroPresetOption(
    id: 'keto',
    label: 'Keto',
    icon: FontAwesomeIcons.flask,
  ),
];

class _StepIntroHeader extends StatelessWidget {
  const _StepIntroHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        FaBadge(
          icon: icon,
          size: 44,
          iconSize: 18,
          inverted: true,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: AppTypography.headline(mono.emphasis)),
              const SizedBox(height: 4),
              Text(subtitle, style: AppTypography.bodyMuted(mono.secondary)),
            ],
          ),
        ),
      ],
    );
  }
}

class _SegmentOption<T> {
  const _SegmentOption({
    required this.value,
    required this.label,
    required this.icon,
  });

  final T value;
  final String label;
  final IconData icon;
}

class _MonoSegmentedToggle<T> extends StatelessWidget {
  const _MonoSegmentedToggle({
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final T value;
  final List<_SegmentOption<T>> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: mono.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: mono.border, width: mono.borderWidth),
      ),
      child: Row(
        children: options.map((_SegmentOption<T> option) {
          final bool selected = option.value == value;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(option.value),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
                decoration: BoxDecoration(
                  color: selected ? mono.emphasis : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    FaIcon(
                      option.icon,
                      size: 12,
                      color: selected ? mono.onEmphasis : mono.secondary,
                    ),
                    const SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        option.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.subtitle(
                          selected ? mono.onEmphasis : mono.secondary,
                        ).copyWith(
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _SelectableOptionTile extends StatelessWidget {
  const _SelectableOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return MonoCard(
      elevated: selected,
      borderColor: selected ? mono.emphasis : mono.border,
      borderWidth: selected ? (mono.borderWidth + 0.5) : mono.borderWidth,
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: <Widget>[
          FaBadge(
            icon: icon,
            size: 36,
            iconSize: 15,
            inverted: selected,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: AppTypography.title(
                    selected ? mono.emphasis : mono.primary,
                  ),
                ),
                Text(
                  subtitle,
                  style: AppTypography.caption(mono.secondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectableRowCard extends StatelessWidget {
  const _SelectableRowCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailingText,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String trailingText;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return MonoCard(
      elevated: selected,
      borderColor: selected ? mono.emphasis : mono.border,
      borderWidth: selected ? (mono.borderWidth + 0.5) : mono.borderWidth,
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: <Widget>[
          FaBadge(
            icon: icon,
            size: 38,
            iconSize: 15,
            inverted: selected,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: AppTypography.title(
                    selected ? mono.emphasis : mono.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTypography.caption(mono.secondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: selected ? mono.emphasis : mono.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: selected ? mono.emphasis : mono.border,
                width: mono.borderWidth,
              ),
            ),
            child: Text(
              trailingText,
              style: AppTypography.microLabel(
                selected ? mono.onEmphasis : mono.secondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MonoStepperControls extends StatelessWidget {
  const _MonoStepperControls({
    required this.onDecrement,
    required this.onIncrement,
  });

  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        FaBadge(
          icon: FontAwesomeIcons.minus,
          size: 36,
          iconSize: 13,
          onTap: onDecrement,
        ),
        const SizedBox(width: 8),
        FaBadge(
          icon: FontAwesomeIcons.plus,
          size: 36,
          iconSize: 13,
          onTap: onIncrement,
        ),
      ],
    );
  }
}

class _MonoPillBadge extends StatelessWidget {
  const _MonoPillBadge({
    required this.icon,
    required this.label,
    this.inverted = false,
  });

  final IconData icon;
  final String label;
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: inverted ? mono.emphasis : mono.card,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: inverted ? mono.emphasis : mono.border,
          width: mono.borderWidth,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          FaIcon(
            icon,
            size: 10,
            color: inverted ? mono.onEmphasis : mono.secondary,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTypography.microLabel(
              inverted ? mono.onEmphasis : mono.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectionIndicator extends StatelessWidget {
  const _SelectionIndicator({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: selected ? mono.emphasis : Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? mono.emphasis : mono.border,
          width: mono.borderWidth,
        ),
      ),
      child: selected
          ? Center(
              child: FaIcon(
                FontAwesomeIcons.check,
                size: 11,
                color: mono.onEmphasis,
              ),
            )
          : null,
    );
  }
}

class _MetricReadoutColumn extends StatelessWidget {
  const _MetricReadoutColumn({
    required this.label,
    required this.valueText,
    required this.mono,
  });

  final String label;
  final String valueText;
  final MonoPalette mono;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: AppTypography.microLabel(mono.secondary)),
        const SizedBox(height: 4),
        Text(
          valueText,
          style: AppTypography.monoNumber(
            mono.primary,
            size: 15,
            weight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _MacroSplitTile extends StatelessWidget {
  const _MacroSplitTile({
    required this.label,
    required this.grams,
    required this.percent,
    required this.swatchColor,
    required this.mono,
  });

  final String label;
  final double grams;
  final int percent;
  final Color swatchColor;
  final MonoPalette mono;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: mono.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: mono.border, width: mono.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: swatchColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.microLabel(mono.secondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          RollingNumber(
            value: grams,
            suffix: 'g',
            useCommas: false,
            style: AppTypography.monoNumber(
              mono.emphasis,
              size: 19,
              weight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$percent% kcal',
            style: AppTypography.caption(mono.muted),
          ),
        ],
      ),
    );
  }
}

class _MonoCompactChip extends StatelessWidget {
  const _MonoCompactChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          color: selected ? mono.emphasis : mono.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? mono.emphasis : mono.border,
            width: mono.borderWidth,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Center(
              child: Text(
                label,
                style: AppTypography.monoNumber(
                  selected ? mono.onEmphasis : mono.primary,
                  size: 13,
                  weight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TimeSelectorCard extends StatelessWidget {
  const _TimeSelectorCard({
    required this.label,
    required this.timeText,
    required this.onTap,
  });

  final String label;
  final String timeText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return MonoCard(
      elevated: true,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(label, style: AppTypography.microLabel(mono.secondary)),
                const SizedBox(height: 4),
                Text(
                  timeText,
                  style: AppTypography.monoNumber(
                    mono.emphasis,
                    size: 18,
                    weight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          FaIcon(
            FontAwesomeIcons.clock,
            size: 14,
            color: mono.secondary,
          ),
        ],
      ),
    );
  }
}

class _BlueprintMacroBox extends StatelessWidget {
  const _BlueprintMacroBox({
    required this.label,
    required this.value,
    required this.mono,
  });

  final String label;
  final String value;
  final MonoPalette mono;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: mono.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: mono.border, width: mono.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: AppTypography.microLabel(mono.secondary)),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTypography.monoNumber(
              mono.emphasis,
              size: 18,
              weight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _BlueprintStatLine extends StatelessWidget {
  const _BlueprintStatLine({
    required this.icon,
    required this.label,
    required this.value,
    required this.caption,
    required this.mono,
  });

  final IconData icon;
  final String label;
  final String value;
  final String caption;
  final MonoPalette mono;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: FaIcon(icon, size: 13, color: mono.secondary),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(label, style: AppTypography.microLabel(mono.secondary)),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTypography.monoNumber(
                  mono.primary,
                  size: 14,
                  weight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                caption,
                style: AppTypography.caption(mono.muted),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

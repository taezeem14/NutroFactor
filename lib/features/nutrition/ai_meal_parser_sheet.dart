import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:nutrofactor/core/database/app_database.dart';
import 'package:nutrofactor/core/providers/app_providers.dart';
import 'package:nutrofactor/core/services/haptic_service.dart';
import 'package:nutrofactor/core/theme/app_colors.dart';
import 'package:nutrofactor/core/theme/app_typography.dart';
import 'package:nutrofactor/core/widgets/mono_bottom_sheet.dart';
import 'package:nutrofactor/core/widgets/mono_card.dart';
import 'package:nutrofactor/core/widgets/rolling_number.dart';
import 'package:nutrofactor/features/nutrition/data/nlp_meal_parser.dart';

/// Displays the deterministic offline AI / NLP Multi-Item Meal Parser sheet.
Future<void> showAiMealParserSheet(
  BuildContext context,
  WidgetRef ref, {
  required String dateKey,
  required int hourSlot,
}) async {
  await showMonoBottomSheet<void>(
    context: context,
    title: 'Offline Meal Parser',
    subtitle: 'Describe multiple foods in natural language — 100% on-device',
    maxHeightFactor: 0.94,
    builder: (BuildContext ctx) => _AiMealParserBody(
      dateKey: dateKey,
      initialHourSlot: hourSlot,
    ),
  );
}

class _AiMealParserBody extends ConsumerStatefulWidget {
  const _AiMealParserBody({
    required this.dateKey,
    required this.initialHourSlot,
  });

  final String dateKey;
  final int initialHourSlot;

  @override
  ConsumerState<_AiMealParserBody> createState() => _AiMealParserBodyState();
}

class _AiMealParserBodyState extends ConsumerState<_AiMealParserBody> {
  final TextEditingController _inputCtrl = TextEditingController();
  Timer? _debounce;

  List<FoodItem> _catalog = const <FoodItem>[];
  List<ParsedMealItem> _items = <ParsedMealItem>[];
  bool _loadingCatalog = true;
  bool _isLogging = false;
  late int _hourSlot;
  late String _mealLabel;

  static const List<String> _examples = <String>[
    '200g chicken breast, 150g cooked basmati rice, 1 tbsp olive oil',
    '2 whole eggs, 80g rolled oats, 1 banana',
    '150g paneer, 2 chapati, 1 bowl toor dal',
  ];

  @override
  void initState() {
    super.initState();
    _hourSlot = widget.initialHourSlot.clamp(0, 23);
    _mealLabel = _defaultMealLabel(_hourSlot);
    _loadCatalog();
  }

  Future<void> _loadCatalog() async {
    final List<FoodItem> all =
        await ref.read(nutritionDaoProvider).getAllFoodItems();
    if (!mounted) return;
    setState(() {
      _catalog = all;
      _loadingCatalog = false;
    });
    if (_inputCtrl.text.trim().isNotEmpty) {
      _runParse(_inputCtrl.text);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _inputCtrl.dispose();
    super.dispose();
  }

  void _onInputChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 140), () {
      _runParse(text);
    });
  }

  void _runParse(String text) {
    if (!mounted) return;
    final List<ParsedMealItem> parsed = NlpMealParser.parse(text, _catalog);
    setState(() {
      _items = parsed;
    });
  }

  void _applyExample(String example) {
    HapticService.selection();
    _inputCtrl.text = example;
    _inputCtrl.selection = TextSelection.fromPosition(
      TextPosition(offset: example.length),
    );
    _runParse(example);
  }

  Future<void> _pickManualReplacement(int index) async {
    HapticService.light();
    final FoodItem? picked = await showMonoBottomSheet<FoodItem?>(
      context: context,
      title: 'Select Food Match',
      subtitle: 'Segment: "${_items[index].rawSegment}"',
      maxHeightFactor: 0.85,
      builder: (BuildContext ctx) => _CatalogMatchPicker(
        initialQuery: _items[index].rawSegment,
      ),
    );

    if (picked == null || !mounted) return;
    HapticService.selection();
    setState(() {
      final ParsedMealItem current = _items[index];
      final double updatedGrams =
          current.unit == 'g' || current.unit == 'kg' || current.unit == 'oz'
              ? current.grams
              : NlpMealParser.gramsForFood(current, picked);
      final List<FoodItem> updatedCandidates = <FoodItem>[
        picked,
        ...current.candidates.where((FoodItem c) => c.id != picked.id),
      ];
      _items[index] = current.copyWith(
        matchedFood: picked,
        grams: updatedGrams,
        candidates: updatedCandidates.take(6).toList(),
        confidence: 1.0,
      );
    });
  }

  Future<void> _logAllMatched() async {
    final List<ParsedMealItem> loggable = _items
        .where((ParsedMealItem i) => i.matchedFood != null && i.grams > 0)
        .toList();
    if (loggable.isEmpty) return;

    setState(() => _isLogging = true);
    try {
      final NutritionDao dao = ref.read(nutritionDaoProvider);
      for (final ParsedMealItem item in loggable) {
        await dao.logFoodItem(
          item: item.matchedFood!,
          dateKey: widget.dateKey,
          hourSlot: _hourSlot,
          mealLabel: _mealLabel,
          quantityG: item.grams,
        );
      }
      await ref.read(nutroActionsProvider).refreshExpenditure();
      await ref.read(nutroActionsProvider).syncHomeWidget();
      HapticService.medium();
      if (mounted) {
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) setState(() => _isLogging = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final List<ParsedMealItem> matchedItems = _items
        .where((ParsedMealItem i) => i.matchedFood != null && i.grams > 0)
        .toList();

    final double totalKcal = matchedItems.fold<double>(
      0.0,
      (double s, ParsedMealItem i) => s + i.calories,
    );
    final double totalP = matchedItems.fold<double>(
      0.0,
      (double s, ParsedMealItem i) => s + i.proteinG,
    );
    final double totalC = matchedItems.fold<double>(
      0.0,
      (double s, ParsedMealItem i) => s + i.carbsG,
    );
    final double totalF = matchedItems.fold<double>(
      0.0,
      (double s, ParsedMealItem i) => s + i.fatG,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            children: <Widget>[
              // Natural language multi-line text field
              TextField(
                controller: _inputCtrl,
                maxLines: 3,
                minLines: 2,
                textInputAction: TextInputAction.done,
                onChanged: _onInputChanged,
                decoration: InputDecoration(
                  hintText:
                      'Type a full meal e.g. "200g chicken breast, 150g cooked basmati rice, 1 tbsp olive oil"',
                  prefixIcon: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
                    child: FaIcon(
                      FontAwesomeIcons.wandMagicSparkles,
                      size: 15,
                      color: mono.studioColors
                          ? mono.accentWeightTrend
                          : mono.emphasis,
                    ),
                  ),
                  suffixIcon: _inputCtrl.text.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            HapticService.selection();
                            _inputCtrl.clear();
                            setState(() => _items = <ParsedMealItem>[]);
                          },
                          icon: FaIcon(
                            FontAwesomeIcons.xmark,
                            size: 13,
                            color: mono.secondary,
                          ),
                        )
                      : null,
                ),
              ),

              const SizedBox(height: 10),

              // Quick example chips
              Text(
                'QUICK EXAMPLES',
                style: AppTypography.microLabel(mono.secondary),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _examples.map((String ex) {
                  return GestureDetector(
                    onTap: () => _applyExample(ex),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: mono.card,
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
                            FontAwesomeIcons.wandMagicSparkles,
                            size: 10,
                            color: mono.studioColors
                                ? mono.accentWeightTrend
                                : mono.secondary,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              ex,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.caption(mono.primary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 12),

              // Compact Hour Slot Selector
              SizedBox(
                height: 30,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: 24,
                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                  itemBuilder: (BuildContext ctx, int hour) {
                    final bool sel = hour == _hourSlot;
                    return GestureDetector(
                      onTap: () {
                        HapticService.selection();
                        setState(() {
                          _hourSlot = hour;
                          _mealLabel = _defaultMealLabel(hour);
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9),
                        decoration: BoxDecoration(
                          color: sel ? mono.emphasis : mono.card,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: sel ? mono.emphasis : mono.border,
                            width: mono.borderWidth,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${hour.toString().padLeft(2, '0')}:00',
                          style: AppTypography.monoNumber(
                            sel ? mono.onEmphasis : mono.secondary,
                            size: 11,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 14),

              if (_loadingCatalog)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: mono.emphasis,
                    ),
                  ),
                )
              else if (_items.isEmpty)
                MonoCard(
                  backgroundColor: mono.card,
                  child: Row(
                    children: <Widget>[
                      FaIcon(
                        FontAwesomeIcons.utensils,
                        size: 16,
                        color: mono.secondary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Separate items with commas, new lines, "+", or "and". Supports grams, oz, cups, tbsp, bowls, scoops, and whole counts.',
                          style: AppTypography.bodyMuted(mono.secondary),
                        ),
                      ),
                    ],
                  ),
                )
              else ...<Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'PARSED BREAKDOWN (${_items.length})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.microLabel(mono.secondary),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${matchedItems.length} matched',
                      style: AppTypography.caption(mono.secondary),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...List<Widget>.generate(_items.length, (int idx) {
                  final ParsedMealItem item = _items[idx];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _ParsedItemCard(
                      item: item,
                      onAdjustGrams: (double newG) {
                        setState(() {
                          _items[idx] =
                              item.copyWith(grams: newG.clamp(1.0, 5000.0));
                        });
                      },
                      onSelectCandidate: (FoodItem candidate) {
                        HapticService.selection();
                        setState(() {
                          final double nextG = item.unit == 'g' ||
                                  item.unit == 'kg' ||
                                  item.unit == 'oz'
                              ? item.grams
                              : NlpMealParser.gramsForFood(item, candidate);
                          _items[idx] = item.copyWith(
                            matchedFood: candidate,
                            grams: nextG,
                          );
                        });
                      },
                      onManualPick: () => _pickManualReplacement(idx),
                      onRemove: () {
                        HapticService.light();
                        setState(() => _items.removeAt(idx));
                      },
                    ),
                  );
                }),
              ],
            ],
          ),
        ),

        // Sticky totals & batch log footer
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          decoration: BoxDecoration(
            color: mono.card,
            border: Border(
              top: BorderSide(color: mono.border, width: mono.borderWidth),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: <Widget>[
                      RollingNumber(
                        value: totalKcal,
                        decimals: 0,
                        style: AppTypography.monoNumber(
                          mono.studioColors
                              ? mono.accentExpenditure
                              : mono.emphasis,
                          size: 22,
                          weight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text('kcal', style: AppTypography.caption(mono.secondary)),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            _MacroDot(color: mono.accentProtein),
                            const SizedBox(width: 4),
                            Text(
                              'P ${totalP.toStringAsFixed(0)}g',
                              style: AppTypography.monoNumber(
                                mono.primary,
                                size: 12,
                                weight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              ' · ',
                              style: AppTypography.caption(mono.muted),
                            ),
                            _MacroDot(color: mono.accentCarbs),
                            const SizedBox(width: 4),
                            Text(
                              'C ${totalC.toStringAsFixed(0)}g',
                              style: AppTypography.monoNumber(
                                mono.primary,
                                size: 12,
                                weight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              ' · ',
                              style: AppTypography.caption(mono.muted),
                            ),
                            _MacroDot(color: mono.accentFat),
                            const SizedBox(width: 4),
                            Text(
                              'F ${totalF.toStringAsFixed(0)}g',
                              style: AppTypography.monoNumber(
                                mono.primary,
                                size: 12,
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
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: (_isLogging || matchedItems.isEmpty)
                    ? null
                    : _logAllMatched,
                icon: FaIcon(
                  FontAwesomeIcons.checkDouble,
                  size: 14,
                  color: matchedItems.isEmpty ? mono.muted : mono.onEmphasis,
                ),
                label: Text(
                  _isLogging
                      ? 'Logging Items...'
                      : matchedItems.isEmpty
                          ? 'Type a meal above to log'
                          : 'Log All ${matchedItems.length} ${matchedItems.length == 1 ? 'Item' : 'Items'}',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static String _defaultMealLabel(int hour) {
    if (hour >= 5 && hour <= 10) return 'Breakfast';
    if (hour >= 11 && hour <= 14) return 'Lunch';
    if (hour >= 15 && hour <= 17) return 'Snack';
    if (hour >= 18 && hour <= 21) return 'Dinner';
    return 'Late Meal';
  }
}

class _ParsedItemCard extends StatefulWidget {
  const _ParsedItemCard({
    required this.item,
    required this.onAdjustGrams,
    required this.onSelectCandidate,
    required this.onManualPick,
    required this.onRemove,
  });

  final ParsedMealItem item;
  final ValueChanged<double> onAdjustGrams;
  final ValueChanged<FoodItem> onSelectCandidate;
  final VoidCallback onManualPick;
  final VoidCallback onRemove;

  @override
  State<_ParsedItemCard> createState() => _ParsedItemCardState();
}

class _ParsedItemCardState extends State<_ParsedItemCard> {
  late final TextEditingController _gramsCtrl;

  @override
  void initState() {
    super.initState();
    _gramsCtrl =
        TextEditingController(text: widget.item.grams.round().toString());
  }

  @override
  void didUpdateWidget(covariant _ParsedItemCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final double? parsed = double.tryParse(_gramsCtrl.text.trim());
    if (parsed == null || (parsed - widget.item.grams).abs() > 0.6) {
      _gramsCtrl.text = widget.item.grams.round().toString();
    }
  }

  @override
  void dispose() {
    _gramsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final ParsedMealItem item = widget.item;
    final FoodItem? matched = item.matchedFood;

    return MonoCard(
      padding: const EdgeInsets.all(12),
      backgroundColor: mono.card,
      accentColor: matched != null ? mono.accentCarbs : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            '"${item.rawSegment}"',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption(mono.muted),
                          ),
                        ),
                        if (matched != null) ...<Widget>[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: mono.elevated,
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(
                                color: mono.border,
                                width: mono.borderWidth,
                              ),
                            ),
                            child: Text(
                              '${(item.confidence * 100).round()}%',
                              style: AppTypography.monoNumber(
                                mono.studioColors
                                    ? mono.accentCarbs
                                    : mono.secondary,
                                size: 9.5,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    GestureDetector(
                      onTap: widget.onManualPick,
                      child: Row(
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              matched?.name ?? 'Unmatched — tap to select food',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.title(
                                matched != null ? mono.emphasis : mono.secondary,
                              ).copyWith(fontSize: 14),
                            ),
                          ),
                          const SizedBox(width: 5),
                          FaIcon(
                            FontAwesomeIcons.penToSquare,
                            size: 11,
                            color: mono.secondary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (matched != null)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        '${item.calories.round()} kcal',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.monoNumber(
                          mono.studioColors
                              ? mono.accentExpenditure
                              : mono.emphasis,
                          size: 14,
                          weight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            _MacroDot(color: mono.accentProtein),
                            const SizedBox(width: 3),
                            Text(
                              'P${item.proteinG.round()}',
                              style: AppTypography.monoNumber(
                                mono.secondary,
                                size: 10.5,
                              ),
                            ),
                            const SizedBox(width: 5),
                            _MacroDot(color: mono.accentCarbs),
                            const SizedBox(width: 3),
                            Text(
                              'C${item.carbsG.round()}',
                              style: AppTypography.monoNumber(
                                mono.secondary,
                                size: 10.5,
                              ),
                            ),
                            const SizedBox(width: 5),
                            _MacroDot(color: mono.accentFat),
                            const SizedBox(width: 3),
                            Text(
                              'F${item.fatG.round()}',
                              style: AppTypography.monoNumber(
                                mono.secondary,
                                size: 10.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: widget.onRemove,
                icon: FaIcon(
                  FontAwesomeIcons.trashCan,
                  size: 13,
                  color: mono.secondary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Grams adjustment controls
          Row(
            children: <Widget>[
              _GramAdjustChip(
                label: '-10g',
                onTap: () {
                  HapticService.selection();
                  widget.onAdjustGrams((item.grams - 10.0).clamp(1.0, 5000.0));
                },
              ),
              const SizedBox(width: 6),
              SizedBox(
                width: 82,
                height: 34,
                child: TextField(
                  controller: _gramsCtrl,
                  textAlign: TextAlign.center,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  style: AppTypography.monoNumber(mono.emphasis, size: 13),
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 7,
                    ),
                    suffixText: 'g',
                  ),
                  onChanged: (String value) {
                    final double? parsed = double.tryParse(value.trim());
                    if (parsed != null && parsed > 0) {
                      widget.onAdjustGrams(parsed);
                    }
                  },
                ),
              ),
              const SizedBox(width: 6),
              _GramAdjustChip(
                label: '+10g',
                onTap: () {
                  HapticService.selection();
                  widget.onAdjustGrams((item.grams + 10.0).clamp(1.0, 5000.0));
                },
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: widget.onManualPick,
                    child: Text(
                      'Swap food',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption(mono.primary)
                          .copyWith(decoration: TextDecoration.underline),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Alternative candidate chips
          if (item.candidates.length > 1) ...<Widget>[
            const SizedBox(height: 8),
            SizedBox(
              height: 28,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: item.candidates.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (BuildContext ctx, int cIdx) {
                  final FoodItem candidate = item.candidates[cIdx];
                  final bool isCurrent = matched?.id == candidate.id;
                  return GestureDetector(
                    onTap: () => widget.onSelectCandidate(candidate),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9),
                      decoration: BoxDecoration(
                        color: isCurrent ? mono.emphasis : mono.elevated,
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(
                          color: isCurrent ? mono.emphasis : mono.border,
                          width: mono.borderWidth,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        candidate.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption(
                          isCurrent ? mono.onEmphasis : mono.secondary,
                        ).copyWith(fontSize: 10.5),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CatalogMatchPicker extends ConsumerStatefulWidget {
  const _CatalogMatchPicker({required this.initialQuery});

  final String initialQuery;

  @override
  ConsumerState<_CatalogMatchPicker> createState() =>
      _CatalogMatchPickerState();
}

class _CatalogMatchPickerState extends ConsumerState<_CatalogMatchPicker> {
  late final TextEditingController _ctrl;
  List<FoodItem> _results = <FoodItem>[];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    final String cleaned = widget.initialQuery
        .replaceFirst(RegExp(r'^[\d\s/\.]+\s*[a-zA-Z]*\s*'), '')
        .trim();
    _ctrl = TextEditingController(text: cleaned);
    _search(cleaned);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _search(String q) async {
    setState(() => _loading = true);
    final List<FoodItem> list =
        await ref.read(nutritionDaoProvider).searchFoodItems(q, limit: 40);
    if (!mounted) return;
    setState(() {
      _results = list;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _ctrl,
            autofocus: true,
            onChanged: _search,
            decoration: InputDecoration(
              hintText: 'Search local catalog...',
              prefixIcon: Padding(
                padding: const EdgeInsets.all(14),
                child: FaIcon(
                  FontAwesomeIcons.magnifyingGlass,
                  size: 14,
                  color: mono.secondary,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: _loading
              ? Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: mono.emphasis,
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: _results.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 6),
                  itemBuilder: (BuildContext ctx, int idx) {
                    final FoodItem f = _results[idx];
                    return MonoCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      onTap: () => Navigator.of(ctx).pop<FoodItem>(f),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  f.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.title(mono.primary)
                                      .copyWith(fontSize: 14),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${f.kcalPer100g.round()} kcal / 100g · P ${f.proteinPer100g.round()}g · C ${f.carbsPer100g.round()}g · F ${f.fatPer100g.round()}g',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.caption(mono.secondary),
                                ),
                              ],
                            ),
                          ),
                          FaIcon(
                            FontAwesomeIcons.check,
                            size: 13,
                            color: mono.primary,
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _GramAdjustChip extends StatelessWidget {
  const _GramAdjustChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: mono.elevated,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: mono.border, width: mono.borderWidth),
        ),
        child: Text(
          label,
          style: AppTypography.caption(mono.primary)
              .copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _MacroDot extends StatelessWidget {
  const _MacroDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}

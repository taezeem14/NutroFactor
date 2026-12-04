import 'dart:convert';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:nutrofactor/core/database/app_database.dart';
import 'package:nutrofactor/core/providers/app_providers.dart';
import 'package:nutrofactor/core/services/haptic_service.dart';
import 'package:nutrofactor/core/services/recipe_share_service.dart';
import 'package:nutrofactor/core/theme/app_colors.dart';
import 'package:nutrofactor/core/theme/app_typography.dart';
import 'package:nutrofactor/core/widgets/fa_badge.dart';
import 'package:nutrofactor/core/widgets/mono_bottom_sheet.dart';
import 'package:nutrofactor/core/widgets/mono_card.dart';
import 'package:nutrofactor/core/widgets/rolling_number.dart';
import 'package:nutrofactor/core/widgets/studio_chrome.dart';
import 'package:nutrofactor/features/expenditure/macro_allocator.dart';
import 'package:nutrofactor/features/nutrition/ai_meal_parser_sheet.dart';
import 'package:nutrofactor/features/nutrition/barcode_scanner_screen.dart';
import 'package:nutrofactor/features/nutrition/food_search_sheet.dart';
import 'package:nutrofactor/features/nutrition/micronutrients_screen.dart';
import 'package:nutrofactor/features/nutrition/quick_add_sheet.dart';
import 'package:nutrofactor/features/nutrition/recipe_builder_screen.dart';
import 'package:nutrofactor/features/nutrition/recipe_share_sheet.dart';

/// Main Food Log tab featuring a 24-hour expandable meal timeline, quick logging
/// actions, date navigation, empty-day copy-yesterday, and multi-select batch ops.
class FoodLogScreen extends ConsumerStatefulWidget {
  const FoodLogScreen({super.key});

  @override
  ConsumerState<FoodLogScreen> createState() => _FoodLogScreenState();
}

class _FoodLogScreenState extends ConsumerState<FoodLogScreen> {
  final Set<int> _selectedLogIds = <int>{};
  final Set<int> _collapsedHours = <int>{};
  bool _showEmptyHours = true;
  bool _showEarlyMorning = false;
  String? _lastDateKey;

  bool get _isMultiSelect => _selectedLogIds.isNotEmpty;

  int _defaultHourForDate(DateTime date) {
    final DateTime now = DateTime.now();
    final bool isToday =
        date.year == now.year && date.month == now.month && date.day == now.day;
    return isToday ? now.hour : 12;
  }

  void _shiftDate(int deltaDays) {
    HapticService.selection();
    final DateTime current = ref.read(selectedDateProvider);
    ref.read(selectedDateProvider.notifier).state = DateTime(
      current.year,
      current.month,
      current.day + deltaDays,
    );
  }

  Future<void> _pickDate() async {
    HapticService.light();
    final DateTime current = ref.read(selectedDateProvider);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2020, 1, 1),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      HapticService.selection();
      ref.read(selectedDateProvider.notifier).state = DateTime(
        picked.year,
        picked.month,
        picked.day,
      );
    }
  }

  Future<void> _copyYesterday(DateTime selectedDate, String dateKey) async {
    HapticService.medium();
    final DateTime yesterday = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day - 1,
    );
    final String yesterdayKey = AppDatabase.formatDateKey(yesterday);
    final List<int> copiedIds = await ref
        .read(nutritionDaoProvider)
        .copyDateToDate(yesterdayKey, dateKey);

    if (!mounted) return;
    if (copiedIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No logged meals found on the previous day to copy.'),
        ),
      );
      return;
    }

    await ref.read(nutroActionsProvider).refreshExpenditure();
    await ref.read(nutroActionsProvider).syncHomeWidget();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Copied ${copiedIds.length} ${copiedIds.length == 1 ? 'item' : 'items'} from yesterday.',
        ),
      ),
    );
  }

  Future<void> _copyFromAnyDate(DateTime selectedDate, String dateKey) async {
    HapticService.light();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate.subtract(const Duration(days: 1)),
      firstDate: DateTime(2020, 1, 1),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      helpText: 'Copy meals from date',
    );
    if (picked == null || !mounted) return;

    final String fromKey = AppDatabase.formatDateKey(picked);
    if (fromKey == dateKey) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a different date to copy from.')),
      );
      return;
    }

    HapticService.medium();
    final List<int> copiedIds =
        await ref.read(nutritionDaoProvider).copyDateToDate(fromKey, dateKey);

    if (!mounted) return;
    if (copiedIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No logged meals found on ${DateFormat('MMM d, yyyy').format(picked)}.',
          ),
        ),
      );
      return;
    }

    await ref.read(nutroActionsProvider).refreshExpenditure();
    await ref.read(nutroActionsProvider).syncHomeWidget();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Copied ${copiedIds.length} ${copiedIds.length == 1 ? 'item' : 'items'} from ${DateFormat('MMM d').format(picked)}.',
        ),
      ),
    );
  }

  Future<void> _openCopyDateOptionsSheet(
    DateTime selectedDate,
    String dateKey,
  ) async {
    HapticService.light();
    await showMonoBottomSheet<void>(
      context: context,
      title: 'Copy Meals to ${_relativeDateLabel(selectedDate)}',
      subtitle: 'Duplicate a full day of logged entries into this timeline',
      maxHeightFactor: 0.45,
      builder: (BuildContext sheetCtx) {
        final MonoPalette mono = sheetCtx.mono;
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              MonoCard(
                onTap: () {
                  Navigator.of(sheetCtx).pop();
                  _copyYesterday(selectedDate, dateKey);
                },
                child: Row(
                  children: <Widget>[
                    FaBadge(
                      icon: FontAwesomeIcons.copy,
                      size: 36,
                      iconSize: 14,
                      accentColor: mono.accentCarbs,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Copy Yesterday -> Current Day',
                            style: AppTypography.title(mono.primary)
                                .copyWith(fontSize: 14),
                          ),
                          Text(
                            'Clone all logged meals from the prior day',
                            style: AppTypography.caption(mono.secondary),
                          ),
                        ],
                      ),
                    ),
                    FaIcon(
                      FontAwesomeIcons.chevronRight,
                      size: 12,
                      color: mono.muted,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              MonoCard(
                onTap: () {
                  Navigator.of(sheetCtx).pop();
                  _copyFromAnyDate(selectedDate, dateKey);
                },
                child: Row(
                  children: <Widget>[
                    FaBadge(
                      icon: FontAwesomeIcons.calendarDay,
                      size: 36,
                      iconSize: 14,
                      accentColor: mono.accentProtein,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Copy from Any Date...',
                            style: AppTypography.title(mono.primary)
                                .copyWith(fontSize: 14),
                          ),
                          Text(
                            'Pick any past day from the calendar',
                            style: AppTypography.caption(mono.secondary),
                          ),
                        ],
                      ),
                    ),
                    FaIcon(
                      FontAwesomeIcons.chevronRight,
                      size: 12,
                      color: mono.muted,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _copyHourToToday(int hour, List<FoodLog> slotLogs) async {
    if (slotLogs.isEmpty) return;
    HapticService.medium();
    final String todayKey = AppDatabase.formatDateKey(DateTime.now());
    final List<int> copied = await ref
        .read(nutritionDaoProvider)
        .copyFoodLogsToDate(
          slotLogs.map((FoodLog l) => l.id).toList(),
          todayKey,
          targetHour: hour,
        );
    await ref.read(nutroActionsProvider).refreshExpenditure();
    await ref.read(nutroActionsProvider).syncHomeWidget();
    if (!mounted) return;
    final String hourStr = '${hour.toString().padLeft(2, '0')}:00';
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Copied ${copied.length} ${copied.length == 1 ? 'item' : 'items'} from $hourStr to Today.',
        ),
      ),
    );
  }

  Future<void> _openShareOrImportSheet(
    List<FoodLog> dayLogs,
    DateTime selectedDate,
    String dateKey,
    int defaultHour,
  ) async {
    HapticService.light();
    await showMonoBottomSheet<void>(
      context: context,
      title: 'Share & Import Meals',
      subtitle: 'Offline QR codes, NFREC1 strings & portable JSON',
      maxHeightFactor: 0.48,
      builder: (BuildContext sheetCtx) {
        final MonoPalette mono = sheetCtx.mono;
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              MonoCard(
                onTap: dayLogs.isEmpty
                    ? () {
                        Navigator.of(sheetCtx).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Log at least one food item to share this day.',
                            ),
                          ),
                        );
                      }
                    : () {
                        Navigator.of(sheetCtx).pop();
                        final SharedRecipePayload payload =
                            RecipeShareService.fromFoodLogs(
                          title: '${_relativeDateLabel(selectedDate)} Meals',
                          logs: dayLogs,
                        );
                        showRecipeShareSheet(context, payload: payload);
                      },
                child: Row(
                  children: <Widget>[
                    FaBadge(
                      icon: FontAwesomeIcons.shareNodes,
                      size: 36,
                      iconSize: 14,
                      accentColor: mono.accentExpenditure,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Share Day\'s Meal Log',
                            style: AppTypography.title(mono.primary)
                                .copyWith(fontSize: 14),
                          ),
                          Text(
                            dayLogs.isEmpty
                                ? 'No items logged on this day yet'
                                : 'Generate QR / NFREC1 code for ${dayLogs.length} logged items',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption(mono.secondary),
                          ),
                        ],
                      ),
                    ),
                    FaIcon(
                      FontAwesomeIcons.chevronRight,
                      size: 12,
                      color: mono.muted,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              MonoCard(
                onTap: () async {
                  Navigator.of(sheetCtx).pop();
                  await showRecipeImportSheet(
                    context,
                    ref,
                    dateKey: dateKey,
                    hourSlot: defaultHour,
                  );
                  await ref.read(nutroActionsProvider).syncHomeWidget();
                },
                child: Row(
                  children: <Widget>[
                    FaBadge(
                      icon: FontAwesomeIcons.qrcode,
                      size: 36,
                      iconSize: 14,
                      accentColor: mono.accentCarbs,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Import Recipe or Meal QR',
                            style: AppTypography.title(mono.primary)
                                .copyWith(fontSize: 14),
                          ),
                          Text(
                            'Scan QR or paste NFREC1 code / JSON snippet',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption(mono.secondary),
                          ),
                        ],
                      ),
                    ),
                    FaIcon(
                      FontAwesomeIcons.chevronRight,
                      size: 12,
                      color: mono.muted,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openDailyNoteSheet(String dateKey, String currentNote) async {
    HapticService.light();
    final TextEditingController ctrl = TextEditingController(text: currentNote);
    await showMonoBottomSheet<void>(
      context: context,
      title: 'Daily Nutrition Note',
      subtitle: 'Track context, dining out, hunger cues, or travel notes',
      maxHeightFactor: 0.55,
      builder: (BuildContext sheetCtx) {
        final MonoPalette mono = sheetCtx.mono;
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextField(
                controller: ctrl,
                autofocus: true,
                minLines: 3,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Daily Food Note',
                  hintText: 'e.g., High-carb refeed day, social dinner at 8 PM',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  if (currentNote.trim().isNotEmpty) ...<Widget>[
                    OutlinedButton(
                      onPressed: () async {
                        await ref
                            .read(nutroActionsProvider)
                            .setDailyFoodNote(dateKey, '');
                        HapticService.light();
                        if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
                      },
                      child: const Text('Clear'),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await ref
                            .read(nutroActionsProvider)
                            .setDailyFoodNote(dateKey, ctrl.text.trim());
                        HapticService.medium();
                        if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
                      },
                      icon: FaIcon(
                        FontAwesomeIcons.check,
                        size: 13,
                        color: mono.onEmphasis,
                      ),
                      label: const Text('Save Note'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
    ctrl.dispose();
  }

  Future<void> _deleteSingleWithUndo(FoodLog log) async {
    HapticService.light();
    final NutritionDao dao = ref.read(nutritionDaoProvider);
    await dao.deleteFoodLogs(<int>[log.id]);
    await ref.read(nutroActionsProvider).refreshExpenditure();
    await ref.read(nutroActionsProvider).syncHomeWidget();

    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Removed "${log.foodNameSnapshot}"'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () async {
            await dao.insertFoodLog(
              FoodLogsCompanion.insert(
                dateKey: log.dateKey,
                hourSlot: log.hourSlot,
                mealLabel: Value<String>(log.mealLabel),
                foodItemId: Value<int?>(log.foodItemId),
                foodNameSnapshot: log.foodNameSnapshot,
                quantityG: log.quantityG,
                calories: log.calories,
                proteinG: log.proteinG,
                carbsG: log.carbsG,
                fatG: log.fatG,
                fiberG: Value<double>(log.fiberG),
                microsJson: Value<String>(log.microsJson),
                loggedAt: Value<DateTime>(log.loggedAt),
              ),
            );
            await ref.read(nutroActionsProvider).refreshExpenditure();
            await ref.read(nutroActionsProvider).syncHomeWidget();
          },
        ),
      ),
    );
  }

  Future<void> _openEditFoodLogSheet(FoodLog log) async {
    HapticService.light();
    await showMonoBottomSheet<void>(
      context: context,
      title: log.foodNameSnapshot,
      subtitle: 'Edit logged entry · ${log.hourSlot.toString().padLeft(2, '0')}:00',
      maxHeightFactor: 0.82,
      builder: (BuildContext sheetCtx) => _EditLoggedEntryBody(
        log: log,
        onDeleted: () => _deleteSingleWithUndo(log),
        onCopyToNow: () => _copyLogToNow(log),
      ),
    );
  }

  Future<void> _copyLogToNow(FoodLog log) async {
    HapticService.medium();
    final DateTime now = DateTime.now();
    final String todayKey = AppDatabase.formatDateKey(now);
    final int currentHour = now.hour.clamp(0, 23);

    await ref.read(nutritionDaoProvider).insertFoodLog(
          FoodLogsCompanion.insert(
            dateKey: todayKey,
            hourSlot: currentHour,
            mealLabel: Value<String>(log.mealLabel),
            foodItemId: Value<int?>(log.foodItemId),
            foodNameSnapshot: log.foodNameSnapshot,
            quantityG: log.quantityG,
            calories: log.calories,
            proteinG: log.proteinG,
            carbsG: log.carbsG,
            fatG: log.fatG,
            fiberG: Value<double>(log.fiberG),
            microsJson: Value<String>(log.microsJson),
            loggedAt: Value<DateTime>(now),
          ),
        );
    await ref.read(nutroActionsProvider).refreshExpenditure();
    await ref.read(nutroActionsProvider).syncHomeWidget();

    if (!mounted) return;
    setState(() {
      _collapsedHours.remove(currentHour);
    });
    final String hourStr = '${currentHour.toString().padLeft(2, '0')}:00';
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Copied "${log.foodNameSnapshot}" to Today at $hourStr.',
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Multi-Select Batch Operations
  // ---------------------------------------------------------------------------

  void _toggleSelection(int id) {
    HapticService.selection();
    setState(() {
      if (_selectedLogIds.contains(id)) {
        _selectedLogIds.remove(id);
      } else {
        _selectedLogIds.add(id);
      }
    });
  }

  Future<void> _batchShareMeal(
    List<FoodLog> allDayLogs,
    DateTime selectedDate,
  ) async {
    final List<FoodLog> chosenLogs = allDayLogs
        .where((FoodLog l) => _selectedLogIds.contains(l.id))
        .toList();
    if (chosenLogs.isEmpty) return;

    HapticService.light();
    final SharedRecipePayload payload = RecipeShareService.fromFoodLogs(
      title: '${_relativeDateLabel(selectedDate)} Meal',
      logs: chosenLogs,
    );
    setState(() => _selectedLogIds.clear());
    await showRecipeShareSheet(context, payload: payload);
  }

  Future<void> _batchCopyToDate(String targetDateKey, String label) async {
    if (_selectedLogIds.isEmpty) return;
    final List<int> ids = _selectedLogIds.toList();
    final List<int> inserted = await ref
        .read(nutritionDaoProvider)
        .copyFoodLogsToDate(ids, targetDateKey);
    await ref.read(nutroActionsProvider).refreshExpenditure();
    await ref.read(nutroActionsProvider).syncHomeWidget();
    HapticService.medium();

    if (!mounted) return;
    setState(() => _selectedLogIds.clear());
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Copied ${inserted.length} ${inserted.length == 1 ? 'item' : 'items'} to $label.',
        ),
      ),
    );
  }

  Future<void> _batchMoveHour() async {
    if (_selectedLogIds.isEmpty) return;
    HapticService.light();

    final int? chosenHour = await showMonoBottomSheet<int?>(
      context: context,
      title: 'Move to Hour Slot',
      subtitle:
          'Relocate ${_selectedLogIds.length} selected ${_selectedLogIds.length == 1 ? 'entry' : 'entries'}',
      maxHeightFactor: 0.65,
      builder: (BuildContext sheetCtx) {
        final MonoPalette mono = sheetCtx.mono;
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.9,
          ),
          itemCount: 24,
          itemBuilder: (BuildContext ctx, int hour) {
            return InkWell(
              onTap: () {
                HapticService.selection();
                Navigator.of(sheetCtx).pop<int>(hour);
              },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                decoration: BoxDecoration(
                  color: mono.card,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: mono.border,
                    width: mono.borderWidth,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${hour.toString().padLeft(2, '0')}:00',
                  style: AppTypography.monoNumber(
                    mono.primary,
                    size: 13,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (chosenHour == null || !mounted) return;
    final List<int> ids = _selectedLogIds.toList();
    await ref
        .read(nutritionDaoProvider)
        .moveFoodLogsToHour(ids, chosenHour);
    await ref.read(nutroActionsProvider).syncHomeWidget();
    HapticService.medium();

    if (!mounted) return;
    setState(() {
      _collapsedHours.remove(chosenHour);
      _selectedLogIds.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Moved ${ids.length} ${ids.length == 1 ? 'item' : 'items'} to ${chosenHour.toString().padLeft(2, '0')}:00.',
        ),
      ),
    );
  }

  Future<void> _batchSaveAsRecipe(
    List<FoodLog> allDayLogs,
    String dateKey,
    int defaultHour,
  ) async {
    final List<FoodLog> chosenLogs = allDayLogs
        .where((FoodLog l) => _selectedLogIds.contains(l.id))
        .toList();
    if (chosenLogs.isEmpty) return;

    HapticService.light();
    final NutritionDao dao = ref.read(nutritionDaoProvider);
    final List<RecipeIngredientDraft> drafts = <RecipeIngredientDraft>[];
    for (final FoodLog log in chosenLogs) {
      if (log.foodItemId != null) {
        final FoodItem? dbItem = await dao.getFoodItemById(log.foodItemId!);
        if (dbItem != null) {
          drafts.add(
            RecipeIngredientDraft.fromFoodItem(dbItem, grams: log.quantityG),
          );
          continue;
        }
      }
      drafts.add(RecipeIngredientDraft.fromFoodLog(log));
    }

    if (!mounted) return;
    setState(() => _selectedLogIds.clear());

    final FoodItem? created = await Navigator.of(context).push<FoodItem?>(
      MaterialPageRoute<FoodItem?>(
        builder: (_) => RecipeBuilderScreen(
          dateKey: dateKey,
          hourSlot: defaultHour,
          initialIngredients: drafts,
          initialRecipeName: 'Custom Meal Recipe',
        ),
      ),
    );

    if (created != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved recipe "${created.name}".')),
      );
    }
  }

  Future<void> _batchDelete() async {
    if (_selectedLogIds.isEmpty) return;
    final List<int> ids = _selectedLogIds.toList();
    await ref.read(nutritionDaoProvider).deleteFoodLogs(ids);
    await ref.read(nutroActionsProvider).refreshExpenditure();
    await ref.read(nutroActionsProvider).syncHomeWidget();
    HapticService.medium();

    if (!mounted) return;
    setState(() => _selectedLogIds.clear());
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Deleted ${ids.length} ${ids.length == 1 ? 'entry' : 'entries'}.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final DateTime selectedDate = ref.watch(selectedDateProvider);
    final String dateKey = ref.watch(selectedDateKeyProvider);
    final AsyncValue<List<FoodLog>> logsAsync =
        ref.watch(selectedDayFoodLogsProvider);
    final DailyHabit? habit = ref.watch(selectedDayHabitProvider).valueOrNull;
    final DailyMacroTotals totals = ref.watch(selectedDayMacroTotalsProvider);
    final MacroTargets targets = ref.watch(effectiveDayTargetsProvider);

    final String dayLogStatus = habit?.dayLogStatus ?? 'normal';
    final String foodNote = habit?.foodNote ?? '';

    if (_lastDateKey != dateKey) {
      _lastDateKey = dateKey;
      if (_selectedLogIds.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _selectedLogIds.clear());
        });
      }
    }

    final List<FoodLog> dayLogs = logsAsync.valueOrNull ?? const <FoodLog>[];
    final int defaultHour = _defaultHourForDate(selectedDate);

    // Group logs by hour slot (0..23)
    final Map<int, List<FoodLog>> logsByHour = <int, List<FoodLog>>{};
    for (final FoodLog log in dayLogs) {
      logsByHour.putIfAbsent(log.hourSlot.clamp(0, 23), () => <FoodLog>[]).add(
            log,
          );
    }

    // Determine visible hour slots
    final List<int> visibleHours = <int>[];
    for (int h = 0; h < 24; h++) {
      final bool hasLogs = (logsByHour[h]?.isNotEmpty ?? false);
      final bool isEarly = h < 6;
      if (hasLogs) {
        visibleHours.add(h);
      } else if (_showEmptyHours && (!isEarly || _showEarlyMorning)) {
        visibleHours.add(h);
      }
    }

    final DateTime today = DateTime.now();
    final String todayKey = AppDatabase.formatDateKey(today);

    return Scaffold(
      backgroundColor: mono.canvas,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: <Widget>[
            CustomScrollView(
              slivers: <Widget>[
                // Unified Studio Page Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                    child: StudioPageHeader(
                      eyebrow: 'TIMELINE',
                      title: 'Food Log',
                      icon: FontAwesomeIcons.utensils,
                      accentColor: mono.accentCarbs,
                      actions: <Widget>[
                        FaBadge(
                          icon: FontAwesomeIcons.capsules,
                          size: 36,
                          iconSize: 14,
                          accentColor: mono.accentHydration,
                          onTap: () {
                            HapticService.light();
                            Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => const MicronutrientsScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 8),
                        FaBadge(
                          icon: FontAwesomeIcons.qrcode,
                          size: 36,
                          iconSize: 14,
                          accentColor: mono.accentCarbs,
                          onTap: () => _openShareOrImportSheet(
                            dayLogs,
                            selectedDate,
                            dateKey,
                            defaultHour,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Date Navigator or Multi-Select Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: _isMultiSelect
                        ? _MultiSelectBanner(
                            count: _selectedLogIds.length,
                            totalCount: dayLogs.length,
                            onSelectAll: () {
                              HapticService.selection();
                              setState(() {
                                if (_selectedLogIds.length == dayLogs.length) {
                                  _selectedLogIds.clear();
                                } else {
                                  _selectedLogIds
                                    ..clear()
                                    ..addAll(dayLogs.map((FoodLog l) => l.id));
                                }
                              });
                            },
                            onCancel: () {
                              HapticService.light();
                              setState(() => _selectedLogIds.clear());
                            },
                          )
                        : _DateNavigatorHeader(
                            selectedDate: selectedDate,
                            onPrev: () => _shiftDate(-1),
                            onNext: () => _shiftDate(1),
                            onPickDate: _pickDate,
                          ),
                  ),
                ),

                // MacroFactor Day Logging Status & Daily Note Strip
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: _DayStatusAndNoteStrip(
                      dayLogStatus: dayLogStatus,
                      foodNote: foodNote,
                      onSelectStatus: (String nextStatus) async {
                        if (nextStatus == dayLogStatus) return;
                        HapticService.selection();
                        await ref
                            .read(nutroActionsProvider)
                            .setDayLogStatus(dateKey, nextStatus);
                        await ref.read(nutroActionsProvider).syncHomeWidget();
                      },
                      onEditNote: () => _openDailyNoteSheet(dateKey, foodNote),
                    ),
                  ),
                ),

                // Compact Macro Summary Strip
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: _MacroSummaryStrip(
                      totals: totals,
                      targets: targets,
                      onTapMicros: () {
                        HapticService.light();
                        Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(
                            builder: (_) => const MicronutrientsScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // 6-Action Quick Row
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    child: _QuickActionRow(
                      onSearch: () {
                        HapticService.light();
                        showFoodSearchSheet(
                          context,
                          ref,
                          dateKey: dateKey,
                          hourSlot: defaultHour,
                        );
                      },
                      onBarcode: () async {
                        HapticService.light();
                        await Navigator.of(context).push<bool>(
                          MaterialPageRoute<bool>(
                            builder: (_) => BarcodeScannerScreen(
                              dateKey: dateKey,
                              hourSlot: defaultHour,
                            ),
                          ),
                        );
                        await ref.read(nutroActionsProvider).syncHomeWidget();
                      },
                      onAiParse: () {
                        HapticService.light();
                        showAiMealParserSheet(
                          context,
                          ref,
                          dateKey: dateKey,
                          hourSlot: defaultHour,
                        );
                      },
                      onQuickAdd: () {
                        HapticService.light();
                        showQuickAddSheet(
                          context,
                          ref,
                          dateKey: dateKey,
                          hourSlot: defaultHour,
                        );
                      },
                      onRecipe: () {
                        HapticService.light();
                        Navigator.of(context).push<FoodItem?>(
                          MaterialPageRoute<FoodItem?>(
                            builder: (_) => RecipeBuilderScreen(
                              dateKey: dateKey,
                              hourSlot: defaultHour,
                            ),
                          ),
                        );
                      },
                      onMicros: () {
                        HapticService.light();
                        Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(
                            builder: (_) => const MicronutrientsScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // Empty State Card when day has 0 meals
                if (dayLogs.isEmpty && !logsAsync.isLoading)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: MonoCard(
                        elevated: true,
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: <Widget>[
                            FaBadge(
                              icon: FontAwesomeIcons.utensils,
                              size: 46,
                              iconSize: 18,
                              inverted: true,
                              accentColor: mono.accentCarbs,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No meals logged for ${_relativeDateLabel(selectedDate)}',
                              textAlign: TextAlign.center,
                              style: AppTypography.title(mono.primary),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Log from the 600+ offline staple database, scan a barcode, parse a full meal, or duplicate another day\'s timeline.',
                              textAlign: TextAlign.center,
                              style: AppTypography.bodyMuted(mono.secondary),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () =>
                                        _copyYesterday(selectedDate, dateKey),
                                    icon: FaIcon(
                                      FontAwesomeIcons.copy,
                                      size: 13,
                                      color: mono.primary,
                                    ),
                                    label: const FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text('Copy Yesterday'),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () =>
                                        _copyFromAnyDate(selectedDate, dateKey),
                                    icon: FaIcon(
                                      FontAwesomeIcons.calendarDay,
                                      size: 13,
                                      color: mono.primary,
                                    ),
                                    label: const FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text('Copy Any Date'),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  HapticService.light();
                                  showFoodSearchSheet(
                                    context,
                                    ref,
                                    dateKey: dateKey,
                                    hourSlot: defaultHour,
                                  );
                                },
                                icon: FaIcon(
                                  FontAwesomeIcons.plus,
                                  size: 13,
                                  color: mono.onEmphasis,
                                ),
                                label: const Text('Log First Meal'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                // Timeline Filter & Copy Bar
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            '24-HOUR TIMELINE',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.microLabel(mono.secondary),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          fit: FlexFit.loose,
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            alignment: WrapAlignment.end,
                            children: <Widget>[
                              _TimelineToggleChip(
                                label: 'Copy Date',
                                active: false,
                                onTap: () => _openCopyDateOptionsSheet(
                                  selectedDate,
                                  dateKey,
                                ),
                              ),
                              _TimelineToggleChip(
                                label: '00–05',
                                active: _showEarlyMorning,
                                onTap: () {
                                  HapticService.selection();
                                  setState(() {
                                    _showEarlyMorning = !_showEarlyMorning;
                                    if (_showEarlyMorning) {
                                      _showEmptyHours = true;
                                    }
                                  });
                                },
                              ),
                              _TimelineToggleChip(
                                label: _showEmptyHours
                                    ? 'Hide Empty'
                                    : 'Show Empty',
                                active: _showEmptyHours,
                                onTap: () {
                                  HapticService.selection();
                                  setState(
                                    () => _showEmptyHours = !_showEmptyHours,
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Expandable 24-Hour Timeline Slots
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    0,
                    16,
                    _isMultiSelect ? 116 : 32,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (BuildContext ctx, int idx) {
                        final int hour = visibleHours[idx];
                        final List<FoodLog> slotLogs =
                            logsByHour[hour] ?? const <FoodLog>[];
                        final bool isExpanded = slotLogs.isNotEmpty &&
                            !_collapsedHours.contains(hour);

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _HourTimelineBlock(
                            hour: hour,
                            logs: slotLogs,
                            isExpanded: isExpanded,
                            isMultiSelect: _isMultiSelect,
                            selectedLogIds: _selectedLogIds,
                            onToggleExpand: slotLogs.isEmpty
                                ? () {
                                    HapticService.light();
                                    showFoodSearchSheet(
                                      context,
                                      ref,
                                      dateKey: dateKey,
                                      hourSlot: hour,
                                    );
                                  }
                                : () {
                                    HapticService.selection();
                                    setState(() {
                                      if (_collapsedHours.contains(hour)) {
                                        _collapsedHours.remove(hour);
                                      } else {
                                        _collapsedHours.add(hour);
                                      }
                                    });
                                  },
                            onAddToHour: () {
                              HapticService.light();
                              showFoodSearchSheet(
                                context,
                                ref,
                                dateKey: dateKey,
                                hourSlot: hour,
                              );
                            },
                            onCopyHourToToday: () =>
                                _copyHourToToday(hour, slotLogs),
                            onTapLog: (FoodLog log) {
                              if (_isMultiSelect) {
                                _toggleSelection(log.id);
                              } else {
                                _openEditFoodLogSheet(log);
                              }
                            },
                            onLongPressLog: (FoodLog log) {
                              HapticService.medium();
                              setState(() {
                                _selectedLogIds.add(log.id);
                              });
                            },
                            onCopyToNow: _copyLogToNow,
                            onSwipeDelete: _deleteSingleWithUndo,
                          ),
                        );
                      },
                      childCount: visibleHours.length,
                    ),
                  ),
                ),
              ],
            ),

            // Multi-Select Floating Action Bar
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: IgnorePointer(
                ignoring: !_isMultiSelect,
                child: AnimatedSlide(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  offset: _isMultiSelect
                      ? Offset.zero
                      : const Offset(0, 1.3),
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 180),
                    opacity: _isMultiSelect ? 1.0 : 0.0,
                    child: _MultiSelectActionBar(
                      onShareMeal: () =>
                          _batchShareMeal(dayLogs, selectedDate),
                      onSaveRecipe: () =>
                          _batchSaveAsRecipe(dayLogs, dateKey, defaultHour),
                      onMoveHour: _batchMoveHour,
                      onCopyToday: () => _batchCopyToDate(todayKey, 'Today'),
                      onDelete: _batchDelete,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _relativeDateLabel(DateTime date) {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime d = DateTime(date.year, date.month, date.day);
    final int diff = d.difference(today).inDays;
    if (diff == 0) return 'Today';
    if (diff == -1) return 'Yesterday';
    if (diff == 1) return 'Tomorrow';
    return DateFormat('EEE, MMM d').format(date);
  }
}

class _DayStatusAndNoteStrip extends StatelessWidget {
  const _DayStatusAndNoteStrip({
    required this.dayLogStatus,
    required this.foodNote,
    required this.onSelectStatus,
    required this.onEditNote,
  });

  final String dayLogStatus;
  final String foodNote;
  final ValueChanged<String> onSelectStatus;
  final VoidCallback onEditNote;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final bool hasNote = foodNote.trim().isNotEmpty;
    final String normalized = dayLogStatus.toLowerCase().trim();
    final bool isFasted = normalized == 'fasted';
    final bool isExcluded = normalized == 'excluded';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            _StatusPill(
              label: 'Tracked',
              selected: !isFasted && !isExcluded,
              accentColor: mono.accentCarbs,
              onTap: () => onSelectStatus('normal'),
            ),
            _StatusPill(
              label: 'Fasted Day',
              selected: isFasted,
              accentColor: mono.accentFat,
              onTap: () => onSelectStatus('fasted'),
            ),
            _StatusPill(
              label: 'Exclude from TDEE',
              selected: isExcluded,
              accentColor: mono.accentExpenditure,
              onTap: () => onSelectStatus('excluded'),
            ),
            StudioActionPill(
              label: hasNote ? 'Edit Note' : 'Daily Note',
              icon: FontAwesomeIcons.penToSquare,
              accentColor: hasNote ? mono.accentProtein : null,
              onTap: onEditNote,
            ),
          ],
        ),
        if (isFasted || isExcluded) ...<Widget>[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: mono.card,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: mono.studioColors
                    ? (isFasted ? mono.accentFat : mono.accentExpenditure)
                        .withValues(alpha: 0.45)
                    : mono.border,
                width: mono.borderWidth,
              ),
            ),
            child: Row(
              children: <Widget>[
                FaIcon(
                  isFasted
                      ? FontAwesomeIcons.clock
                      : FontAwesomeIcons.scaleBalanced,
                  size: 11,
                  color: mono.studioColors
                      ? (isFasted ? mono.accentFat : mono.accentExpenditure)
                      : mono.emphasis,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    isFasted
                        ? 'Fasted (0 kcal counted) · Included as a true 0 kcal day in adaptive TDEE'
                        : 'Excluded from TDEE · Incomplete day ignored by the expenditure solver',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption(mono.primary),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (hasNote) ...<Widget>[
          const SizedBox(height: 6),
          InkWell(
            onTap: onEditNote,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: mono.card,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: mono.border,
                  width: mono.borderWidth,
                ),
              ),
              child: Row(
                children: <Widget>[
                  FaIcon(
                    FontAwesomeIcons.penToSquare,
                    size: 11,
                    color: mono.studioColors
                        ? mono.accentProtein
                        : mono.secondary,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      foodNote.trim(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption(mono.secondary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.selected,
    required this.accentColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final Color? studioTint = mono.studioColors ? accentColor : null;
    final Color bg = selected ? (studioTint ?? mono.emphasis) : mono.card;
    final Color fg = selected ? mono.onEmphasis : mono.secondary;
    final Color borderColor = selected ? bg : mono.border;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor, width: mono.borderWidth),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.caption(fg).copyWith(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _DateNavigatorHeader extends StatelessWidget {
  const _DateNavigatorHeader({
    required this.selectedDate,
    required this.onPrev,
    required this.onNext,
    required this.onPickDate,
  });

  final DateTime selectedDate;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime target = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
    );
    final int diff = target.difference(today).inDays;

    final String title;
    if (diff == 0) {
      title = 'Today';
    } else if (diff == -1) {
      title = 'Yesterday';
    } else if (diff == 1) {
      title = 'Tomorrow';
    } else {
      title = DateFormat('EEEE').format(selectedDate);
    }

    final String subtitle = DateFormat('MMM d, yyyy').format(selectedDate);

    return Row(
      children: <Widget>[
        FaBadge(
          icon: FontAwesomeIcons.chevronLeft,
          size: 38,
          iconSize: 13,
          onTap: onPrev,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: InkWell(
            onTap: onPickDate,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              height: 38,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: mono.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: mono.border,
                  width: mono.borderWidth,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  FaIcon(
                    FontAwesomeIcons.calendarDay,
                    size: 13,
                    color: mono.secondary,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.title(mono.emphasis)
                          .copyWith(fontSize: 14),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      '· $subtitle',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption(mono.secondary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        FaBadge(
          icon: FontAwesomeIcons.chevronRight,
          size: 38,
          iconSize: 13,
          onTap: onNext,
        ),
      ],
    );
  }
}

class _MultiSelectBanner extends StatelessWidget {
  const _MultiSelectBanner({
    required this.count,
    required this.totalCount,
    required this.onSelectAll,
    required this.onCancel,
  });

  final int count;
  final int totalCount;
  final VoidCallback onSelectAll;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: mono.emphasis,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: <Widget>[
          FaIcon(
            FontAwesomeIcons.solidSquareCheck,
            size: 14,
            color: mono.onEmphasis,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$count Selected',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.title(mono.onEmphasis).copyWith(fontSize: 14),
            ),
          ),
          GestureDetector(
            onTap: onSelectAll,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Text(
                count == totalCount ? 'Clear' : 'Select All',
                style: AppTypography.caption(mono.onEmphasis)
                    .copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onCancel,
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: FaIcon(
                FontAwesomeIcons.xmark,
                size: 14,
                color: mono.onEmphasis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

({int pPct, int fPct, int cPct, bool hasMacros}) _computeMacroPercentages(
  double proteinG,
  double fatG,
  double carbsG,
) {
  final double pKcal = proteinG > 0 ? proteinG * 4.0 : 0.0;
  final double fKcal = fatG > 0 ? fatG * 9.0 : 0.0;
  final double cKcal = carbsG > 0 ? carbsG * 4.0 : 0.0;
  final double total = pKcal + fKcal + cKcal;
  if (total <= 0.0) {
    return (pPct: 0, fPct: 0, cPct: 0, hasMacros: false);
  }
  final int pPct = ((pKcal / total) * 100.0).round().clamp(0, 100);
  final int fPct = ((fKcal / total) * 100.0).round().clamp(0, 100 - pPct);
  final int cPct = (100 - pPct - fPct).clamp(0, 100);
  return (pPct: pPct, fPct: fPct, cPct: cPct, hasMacros: true);
}

class _MacroSummaryStrip extends StatelessWidget {
  const _MacroSummaryStrip({
    required this.totals,
    required this.targets,
    required this.onTapMicros,
  });

  final DailyMacroTotals totals;
  final MacroTargets targets;
  final VoidCallback onTapMicros;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final double kcalRatio =
        targets.calories > 0 ? totals.calories / targets.calories : 0.0;
    final int remainingKcal = (targets.calories - totals.calories).round();
    final ({int pPct, int fPct, int cPct, bool hasMacros}) split =
        _computeMacroPercentages(totals.proteinG, totals.fatG, totals.carbsG);

    return MonoCard(
      accentColor: mono.accentExpenditure,
      padding: const EdgeInsets.all(14),
      onTap: onTapMicros,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: <Widget>[
                    RollingNumber(
                      value: totals.calories,
                      decimals: 0,
                      style: AppTypography.monoNumber(
                        mono.emphasis,
                        size: 24,
                        weight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '/ ${targets.calories} kcal',
                          style: AppTypography.monoNumber(
                            mono.secondary,
                            size: 13,
                            weight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                fit: FlexFit.loose,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: mono.elevated,
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(
                      color: (remainingKcal < 0 && mono.studioColors)
                          ? mono.accentExpenditure.withValues(alpha: 0.45)
                          : mono.border,
                      width: mono.borderWidth,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: mono.accentExpenditure,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          remainingKcal >= 0
                              ? '$remainingKcal left'
                              : '+${remainingKcal.abs()} over',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.monoNumber(
                            remainingKcal >= 0 ? mono.primary : mono.emphasis,
                            size: 11,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _ThinMonoBar(
            ratio: kcalRatio,
            height: 5,
            fillColor: mono.accentExpenditure,
          ),
          const SizedBox(height: 11),
          // Studio "Closer Look at Your Macros" % P · % F · % C distribution pill bar
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'CLOSER LOOK · MACRO SPLIT',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.microLabel(mono.muted).copyWith(
                    fontSize: 9,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                fit: FlexFit.loose,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: mono.elevated,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: mono.border,
                      width: mono.borderWidth,
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        _MacroDot(color: mono.accentProtein),
                        const SizedBox(width: 4),
                        Text(
                          '${split.pPct}% P',
                          style: AppTypography.monoNumber(
                            mono.primary,
                            size: 10.5,
                            weight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          ' · ',
                          style: AppTypography.caption(mono.muted),
                        ),
                        _MacroDot(color: mono.accentFat),
                        const SizedBox(width: 4),
                        Text(
                          '${split.fPct}% F',
                          style: AppTypography.monoNumber(
                            mono.primary,
                            size: 10.5,
                            weight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          ' · ',
                          style: AppTypography.caption(mono.muted),
                        ),
                        _MacroDot(color: mono.accentCarbs),
                        const SizedBox(width: 4),
                        Text(
                          '${split.cPct}% C',
                          style: AppTypography.monoNumber(
                            mono.primary,
                            size: 10.5,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          _MacroSplitBar(
            pPct: split.pPct,
            fPct: split.fPct,
            cPct: split.cPct,
            hasMacros: split.hasMacros,
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: _MacroMiniColumn(
                  label: 'PROTEIN',
                  consumed: totals.proteinG,
                  target: targets.proteinG,
                  accentColor: mono.accentProtein,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MacroMiniColumn(
                  label: 'CARBS',
                  consumed: totals.carbsG,
                  target: targets.carbsG,
                  accentColor: mono.accentCarbs,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MacroMiniColumn(
                  label: 'FAT',
                  consumed: totals.fatG,
                  target: targets.fatG,
                  accentColor: mono.accentFat,
                ),
              ),
            ],
          ),
        ],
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

class _MacroSplitBar extends StatelessWidget {
  const _MacroSplitBar({
    required this.pPct,
    required this.fPct,
    required this.cPct,
    required this.hasMacros,
  });

  final int pPct;
  final int fPct;
  final int cPct;
  final bool hasMacros;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    if (!hasMacros) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: SizedBox(
          height: 4,
          child: ColoredBox(color: mono.border),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        height: 4.5,
        child: Row(
          children: <Widget>[
            if (pPct > 0)
              Expanded(
                flex: pPct,
                child: ColoredBox(color: mono.accentProtein),
              ),
            if (fPct > 0)
              Expanded(
                flex: fPct,
                child: ColoredBox(color: mono.accentFat),
              ),
            if (cPct > 0)
              Expanded(
                flex: cPct,
                child: ColoredBox(color: mono.accentCarbs),
              ),
          ],
        ),
      ),
    );
  }
}

class _MacroMiniColumn extends StatelessWidget {
  const _MacroMiniColumn({
    required this.label,
    required this.consumed,
    required this.target,
    required this.accentColor,
  });

  final String label;
  final double consumed;
  final int target;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final double ratio = target > 0 ? consumed / target : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _MacroDot(color: accentColor),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: AppTypography.microLabel(mono.secondary)
                      .copyWith(fontSize: 9),
                ),
              ],
            ),
            const SizedBox(width: 4),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  '${consumed.round()}/${target}g',
                  style: AppTypography.monoNumber(
                    mono.primary,
                    size: 11,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        _ThinMonoBar(
          ratio: ratio,
          height: 3.5,
          fillColor: accentColor,
        ),
      ],
    );
  }
}

class _ThinMonoBar extends StatelessWidget {
  const _ThinMonoBar({
    required this.ratio,
    required this.height,
    this.fillColor,
  });

  final double ratio;
  final double height;
  final Color? fillColor;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            ColoredBox(color: mono.border),
            Align(
              alignment: Alignment.centerLeft,
              child: AnimatedFractionallySizedBox(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                widthFactor: ratio.clamp(0.0, 1.0),
                child: ColoredBox(color: fillColor ?? mono.emphasis),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionRow extends StatelessWidget {
  const _QuickActionRow({
    required this.onSearch,
    required this.onBarcode,
    required this.onAiParse,
    required this.onQuickAdd,
    required this.onRecipe,
    required this.onMicros,
  });

  final VoidCallback onSearch;
  final VoidCallback onBarcode;
  final VoidCallback onAiParse;
  final VoidCallback onQuickAdd;
  final VoidCallback onRecipe;
  final VoidCallback onMicros;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return Row(
      children: <Widget>[
        Expanded(
          child: _QuickActionTile(
            icon: FontAwesomeIcons.magnifyingGlass,
            label: 'Search',
            iconColor: mono.emphasis,
            onTap: onSearch,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _QuickActionTile(
            icon: FontAwesomeIcons.barcode,
            label: 'Scan',
            iconColor: mono.accentProtein,
            onTap: onBarcode,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _QuickActionTile(
            icon: FontAwesomeIcons.wandMagicSparkles,
            label: 'AI Parse',
            iconColor: mono.accentWeightTrend,
            onTap: onAiParse,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _QuickActionTile(
            icon: FontAwesomeIcons.calculator,
            label: 'Quick',
            iconColor: mono.accentExpenditure,
            onTap: onQuickAdd,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _QuickActionTile(
            icon: FontAwesomeIcons.kitchenSet,
            label: 'Recipe',
            iconColor: mono.accentCarbs,
            onTap: onRecipe,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _QuickActionTile(
            icon: FontAwesomeIcons.capsules,
            label: 'Micros',
            iconColor: mono.accentHydration,
            onTap: onMicros,
          ),
        ),
      ],
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final BorderRadius radius = BorderRadius.circular(12);
    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: Ink(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
        decoration: BoxDecoration(
          color: mono.card,
          borderRadius: radius,
          border: Border.all(color: mono.border, width: mono.borderWidth),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              FaIcon(
                icon,
                size: 14,
                color: mono.studioColors ? (iconColor ?? mono.emphasis) : mono.emphasis,
              ),
              const SizedBox(height: 5),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption(mono.secondary)
                    .copyWith(fontSize: 10, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimelineToggleChip extends StatelessWidget {
  const _TimelineToggleChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: active ? mono.elevated : mono.card,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(
            color: active ? mono.primary : mono.border,
            width: mono.borderWidth,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.caption(
            active ? mono.primary : mono.muted,
          ).copyWith(fontSize: 10.5, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _HourTimelineBlock extends StatelessWidget {
  const _HourTimelineBlock({
    required this.hour,
    required this.logs,
    required this.isExpanded,
    required this.isMultiSelect,
    required this.selectedLogIds,
    required this.onToggleExpand,
    required this.onAddToHour,
    required this.onCopyHourToToday,
    required this.onTapLog,
    required this.onLongPressLog,
    required this.onCopyToNow,
    required this.onSwipeDelete,
  });

  final int hour;
  final List<FoodLog> logs;
  final bool isExpanded;
  final bool isMultiSelect;
  final Set<int> selectedLogIds;
  final VoidCallback onToggleExpand;
  final VoidCallback onAddToHour;
  final VoidCallback onCopyHourToToday;
  final ValueChanged<FoodLog> onTapLog;
  final ValueChanged<FoodLog> onLongPressLog;
  final ValueChanged<FoodLog> onCopyToNow;
  final ValueChanged<FoodLog> onSwipeDelete;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final bool hasLogs = logs.isNotEmpty;
    final double hourKcal = logs.fold<double>(
      0.0,
      (double sum, FoodLog l) => sum + l.calories,
    );
    final double hourProtein = logs.fold<double>(
      0.0,
      (double sum, FoodLog l) => sum + l.proteinG,
    );
    final double hourFat = logs.fold<double>(
      0.0,
      (double sum, FoodLog l) => sum + l.fatG,
    );
    final double hourCarbs = logs.fold<double>(
      0.0,
      (double sum, FoodLog l) => sum + l.carbsG,
    );
    final ({int pPct, int fPct, int cPct, bool hasMacros}) hourSplit =
        _computeMacroPercentages(hourProtein, hourFat, hourCarbs);
    final String hourStr = '${hour.toString().padLeft(2, '0')}:00';

    final Color hourBadgeBg = hasLogs
        ? (mono.studioColors
            ? mono.accentExpenditure.withValues(alpha: 0.14)
            : mono.emphasis)
        : mono.card;
    final Color hourBadgeBorder = hasLogs
        ? (mono.studioColors
            ? mono.accentExpenditure.withValues(alpha: 0.45)
            : mono.emphasis)
        : mono.border;
    final Color hourBadgeText = hasLogs
        ? (mono.studioColors
            ? (mono.isDark ? mono.accentExpenditure : mono.emphasis)
            : mono.onEmphasis)
        : mono.muted;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: hasLogs ? mono.card : mono.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: hasLogs ? mono.border : mono.border.withValues(alpha: 0.65),
          width: mono.borderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Hour header row
          InkWell(
            onTap: onToggleExpand,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: hasLogs ? 10 : 8,
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: hourBadgeBg,
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(
                        color: hourBadgeBorder,
                        width: mono.borderWidth,
                      ),
                    ),
                    child: Text(
                      hourStr,
                      style: AppTypography.monoNumber(
                        hourBadgeText,
                        size: 11.5,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: hasLogs
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Flexible(
                                    child: Text(
                                      '${hourKcal.round()} kcal',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.monoNumber(
                                        mono.emphasis,
                                        size: 14,
                                        weight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      '${logs.length} ${logs.length == 1 ? 'item' : 'items'}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.monoNumber(
                                        mono.secondary,
                                        size: 11,
                                        weight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (hourSplit.hasMacros) ...<Widget>[
                                const SizedBox(height: 3),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      _MacroDot(color: mono.accentProtein),
                                      const SizedBox(width: 3),
                                      Text(
                                        '${hourSplit.pPct}%P',
                                        style: AppTypography.monoNumber(
                                          mono.secondary,
                                          size: 10,
                                          weight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      _MacroDot(color: mono.accentFat),
                                      const SizedBox(width: 3),
                                      Text(
                                        '${hourSplit.fPct}%F',
                                        style: AppTypography.monoNumber(
                                          mono.secondary,
                                          size: 10,
                                          weight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      _MacroDot(color: mono.accentCarbs),
                                      const SizedBox(width: 3),
                                      Text(
                                        '${hourSplit.cPct}%C',
                                        style: AppTypography.monoNumber(
                                          mono.secondary,
                                          size: 10,
                                          weight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          )
                        : Text(
                            _hourWindowLabel(hour),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption(mono.muted),
                          ),
                  ),
                  if (hasLogs) ...<Widget>[
                    Tooltip(
                      message: 'Copy Hour to Today',
                      child: InkWell(
                        onTap: onCopyHourToToday,
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: mono.elevated,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: mono.border,
                              width: mono.borderWidth,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: FaIcon(
                            FontAwesomeIcons.clone,
                            size: 11,
                            color: mono.studioColors
                                ? mono.accentCarbs
                                : mono.secondary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    FaIcon(
                      isExpanded
                          ? FontAwesomeIcons.chevronUp
                          : FontAwesomeIcons.chevronDown,
                      size: 11,
                      color: mono.secondary,
                    ),
                    const SizedBox(width: 8),
                  ],
                  InkWell(
                    onTap: onAddToHour,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: mono.elevated,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: mono.border,
                          width: mono.borderWidth,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: FaIcon(
                        FontAwesomeIcons.plus,
                        size: 11,
                        color: hasLogs ? mono.emphasis : mono.secondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Expanded logged items
          if (isExpanded && hasLogs) ...<Widget>[
            Divider(height: 1, thickness: mono.borderWidth, color: mono.border),
            ...List<Widget>.generate(logs.length, (int i) {
              final FoodLog log = logs[i];
              final bool isSelected = selectedLogIds.contains(log.id);
              final bool isLast = i == logs.length - 1;
              final ({int pPct, int fPct, int cPct, bool hasMacros}) itemSplit =
                  _computeMacroPercentages(
                log.proteinG,
                log.fatG,
                log.carbsG,
              );

              final Widget tile = InkWell(
                onTap: () => onTapLog(log),
                onLongPress: () => onLongPressLog(log),
                borderRadius: isLast
                    ? const BorderRadius.vertical(bottom: Radius.circular(14))
                    : BorderRadius.zero,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? mono.emphasis.withValues(alpha: 0.10)
                        : Colors.transparent,
                    border: isLast
                        ? null
                        : Border(
                            bottom: BorderSide(
                              color: mono.border.withValues(alpha: 0.6),
                              width: mono.borderWidth,
                            ),
                          ),
                  ),
                  child: Row(
                    children: <Widget>[
                      if (isMultiSelect) ...<Widget>[
                        FaIcon(
                          isSelected
                              ? FontAwesomeIcons.solidSquareCheck
                              : FontAwesomeIcons.square,
                          size: 16,
                          color: isSelected ? mono.emphasis : mono.muted,
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              log.foodNameSnapshot,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.title(mono.primary)
                                  .copyWith(fontSize: 13.5),
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: <Widget>[
                                Flexible(
                                  child: Text(
                                    '${log.quantityG.round()}g · ${log.mealLabel}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.monoNumber(
                                      mono.secondary,
                                      size: 11,
                                      weight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        _MacroDot(color: mono.accentProtein),
                                        const SizedBox(width: 3),
                                        Text(
                                          'P${log.proteinG.round()}',
                                          style: AppTypography.monoNumber(
                                            mono.primary,
                                            size: 10.5,
                                            weight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(width: 5),
                                        _MacroDot(color: mono.accentCarbs),
                                        const SizedBox(width: 3),
                                        Text(
                                          'C${log.carbsG.round()}',
                                          style: AppTypography.monoNumber(
                                            mono.primary,
                                            size: 10.5,
                                            weight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(width: 5),
                                        _MacroDot(color: mono.accentFat),
                                        const SizedBox(width: 3),
                                        Text(
                                          'F${log.fatG.round()}',
                                          style: AppTypography.monoNumber(
                                            mono.primary,
                                            size: 10.5,
                                            weight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (itemSplit.hasMacros) ...<Widget>[
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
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
                                  '${itemSplit.pPct}% P · ${itemSplit.fPct}% F · ${itemSplit.cPct}% C',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.monoNumber(
                                    mono.secondary,
                                    size: 9.5,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          Text(
                            '${log.calories.round()}',
                            style: AppTypography.monoNumber(
                              mono.emphasis,
                              size: 15,
                              weight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'kcal',
                            style: AppTypography.caption(mono.muted)
                                .copyWith(fontSize: 10),
                          ),
                        ],
                      ),
                      if (!isMultiSelect) ...<Widget>[
                        const SizedBox(width: 8),
                        Tooltip(
                          message: 'Copy to Now',
                          child: InkWell(
                            onTap: () => onCopyToNow(log),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: mono.elevated,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: mono.border,
                                  width: mono.borderWidth,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: FaIcon(
                                FontAwesomeIcons.clone,
                                size: 11,
                                color: mono.secondary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );

              if (isMultiSelect) return tile;

              return Dismissible(
                key: ValueKey<String>('food_log_${log.id}'),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 18),
                  color: mono.elevated,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        'DELETE',
                        style: AppTypography.microLabel(mono.emphasis),
                      ),
                      const SizedBox(width: 8),
                      FaIcon(
                        FontAwesomeIcons.trashCan,
                        size: 14,
                        color: mono.emphasis,
                      ),
                    ],
                  ),
                ),
                onDismissed: (_) => onSwipeDelete(log),
                child: tile,
              );
            }),
          ],
        ],
      ),
    );
  }

  static String _hourWindowLabel(int hour) {
    if (hour < 6) return 'Early Morning';
    if (hour < 11) return 'Morning';
    if (hour < 15) return 'Midday';
    if (hour < 18) return 'Afternoon';
    if (hour < 22) return 'Evening';
    return 'Late Night';
  }
}

class _MultiSelectActionBar extends StatelessWidget {
  const _MultiSelectActionBar({
    required this.onShareMeal,
    required this.onSaveRecipe,
    required this.onMoveHour,
    required this.onCopyToday,
    required this.onDelete,
  });

  final VoidCallback onShareMeal;
  final VoidCallback onSaveRecipe;
  final VoidCallback onMoveHour;
  final VoidCallback onCopyToday;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: mono.elevated,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: mono.emphasis, width: mono.borderWidth),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        child: Row(
          children: <Widget>[
            Expanded(
              child: _BatchActionItem(
                icon: FontAwesomeIcons.qrcode,
                label: 'Share Meal',
                onTap: onShareMeal,
              ),
            ),
            Expanded(
              child: _BatchActionItem(
                icon: FontAwesomeIcons.kitchenSet,
                label: 'Save Recipe',
                onTap: onSaveRecipe,
              ),
            ),
            Expanded(
              child: _BatchActionItem(
                icon: FontAwesomeIcons.clock,
                label: 'Move Hour',
                onTap: onMoveHour,
              ),
            ),
            Expanded(
              child: _BatchActionItem(
                icon: FontAwesomeIcons.calendarDay,
                label: 'Copy Today',
                onTap: onCopyToday,
              ),
            ),
            Expanded(
              child: _BatchActionItem(
                icon: FontAwesomeIcons.trashCan,
                label: 'Delete',
                onTap: onDelete,
                emphasized: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BatchActionItem extends StatelessWidget {
  const _BatchActionItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.emphasized = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            FaIcon(
              icon,
              size: 14,
              color: emphasized ? mono.emphasis : mono.primary,
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption(
                  emphasized ? mono.emphasis : mono.secondary,
                ).copyWith(fontSize: 9.5, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditLoggedEntryBody extends ConsumerStatefulWidget {
  const _EditLoggedEntryBody({
    required this.log,
    required this.onDeleted,
    required this.onCopyToNow,
  });

  final FoodLog log;
  final VoidCallback onDeleted;
  final VoidCallback onCopyToNow;

  @override
  ConsumerState<_EditLoggedEntryBody> createState() =>
      _EditLoggedEntryBodyState();
}

class _EditLoggedEntryBodyState extends ConsumerState<_EditLoggedEntryBody> {
  late double _grams;
  late int _hourSlot;
  late String _mealLabel;
  late final TextEditingController _gramsCtrl;
  bool _saving = false;
  FoodItem? _linkedRecipe;

  static const List<String> _mealLabels = <String>[
    'Breakfast',
    'Lunch',
    'Dinner',
    'Snack',
    'Pre-Workout',
    'Post-Workout',
  ];

  @override
  void initState() {
    super.initState();
    _grams = widget.log.quantityG > 0 ? widget.log.quantityG : 100.0;
    _hourSlot = widget.log.hourSlot.clamp(0, 23);
    _mealLabel = widget.log.mealLabel;
    _gramsCtrl = TextEditingController(text: _grams.round().toString());
    _loadLinkedRecipe();
  }

  Future<void> _loadLinkedRecipe() async {
    final int? foodId = widget.log.foodItemId;
    if (foodId == null) return;
    final FoodItem? item =
        await ref.read(nutritionDaoProvider).getFoodItemById(foodId);
    if (!mounted) return;
    if (item != null &&
        item.isRecipe &&
        item.recipeIngredientsJson != null &&
        item.recipeIngredientsJson!.isNotEmpty) {
      setState(() => _linkedRecipe = item);
    }
  }

  Future<void> _explodeRecipe() async {
    final FoodItem? recipe = _linkedRecipe;
    if (recipe == null || _saving) return;

    setState(() => _saving = true);
    try {
      final NutritionDao dao = ref.read(nutritionDaoProvider);
      final SharedRecipePayload payload =
          await RecipeShareService.fromRecipeFoodItem(recipe, dao);
      final double recipeEffectiveYield = payload.effectiveYieldWeightG > 0
          ? payload.effectiveYieldWeightG
          : 100.0;
      final double loggedQty =
          widget.log.quantityG > 0 ? widget.log.quantityG : recipeEffectiveYield;
      final double scale = loggedQty / recipeEffectiveYield;

      final int count = await RecipeShareService.logIngredientsDirectly(
        payload,
        dao,
        dateKey: widget.log.dateKey,
        hourSlot: _hourSlot,
        mealLabel: _mealLabel,
        scale: scale,
      );
      await dao.deleteFoodLogs(<int>[widget.log.id]);
      await ref.read(nutroActionsProvider).refreshExpenditure();
      await ref.read(nutroActionsProvider).syncHomeWidget();
      HapticService.medium();

      if (!mounted) return;
      final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Exploded "${widget.log.foodNameSnapshot}" into $count ${count == 1 ? 'ingredient' : 'ingredients'}.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _gramsCtrl.dispose();
    super.dispose();
  }

  double get _scaleRatio {
    final double base = widget.log.quantityG > 0 ? widget.log.quantityG : 100.0;
    return _grams / base;
  }

  Future<void> _saveChanges() async {
    setState(() => _saving = true);
    try {
      final double ratio = _scaleRatio;
      double r2(double v) => double.parse((v * ratio).toStringAsFixed(2));

      String scaledMicrosJson = widget.log.microsJson;
      if (widget.log.microsJson.isNotEmpty && widget.log.microsJson != '{}') {
        try {
          final Object? decoded = jsonDecode(widget.log.microsJson);
          if (decoded is Map<String, dynamic>) {
            final Map<String, double> scaled = <String, double>{};
            for (final MapEntry<String, dynamic> e in decoded.entries) {
              if (e.value is num) {
                scaled[e.key] = r2((e.value as num).toDouble());
              }
            }
            scaledMicrosJson = jsonEncode(scaled);
          }
        } catch (_) {}
      }

      await ref.read(nutritionDaoProvider).updateFoodLog(
            FoodLogsCompanion(
              id: Value<int>(widget.log.id),
              hourSlot: Value<int>(_hourSlot),
              mealLabel: Value<String>(_mealLabel),
              quantityG: Value<double>(double.parse(_grams.toStringAsFixed(1))),
              calories: Value<double>(r2(widget.log.calories)),
              proteinG: Value<double>(r2(widget.log.proteinG)),
              carbsG: Value<double>(r2(widget.log.carbsG)),
              fatG: Value<double>(r2(widget.log.fatG)),
              fiberG: Value<double>(r2(widget.log.fiberG)),
              microsJson: Value<String>(scaledMicrosJson),
            ),
          );
      await ref.read(nutroActionsProvider).refreshExpenditure();
      await ref.read(nutroActionsProvider).syncHomeWidget();
      HapticService.medium();
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final double ratio = _scaleRatio;
    final double kcal = widget.log.calories * ratio;
    final double protein = widget.log.proteinG * ratio;
    final double carbs = widget.log.carbsG * ratio;
    final double fat = widget.log.fatG * ratio;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          MonoCard(
            accentColor: mono.accentExpenditure,
            backgroundColor: mono.card,
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'SCALED ENERGY',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.microLabel(mono.secondary),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: <Widget>[
                          RollingNumber(
                            value: kcal,
                            decimals: 0,
                            style: AppTypography.displayMetric(mono.emphasis),
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              'kcal',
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
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        _MacroDot(color: mono.accentProtein),
                        const SizedBox(width: 5),
                        Text(
                          'P ${protein.toStringAsFixed(1)}g',
                          style: AppTypography.monoNumber(mono.primary, size: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        _MacroDot(color: mono.accentCarbs),
                        const SizedBox(width: 5),
                        Text(
                          'C ${carbs.toStringAsFixed(1)}g',
                          style: AppTypography.monoNumber(mono.primary, size: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        _MacroDot(color: mono.accentFat),
                        const SizedBox(width: 5),
                        Text(
                          'F ${fat.toStringAsFixed(1)}g',
                          style: AppTypography.monoNumber(mono.primary, size: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              OutlinedButton(
                onPressed: () {
                  HapticService.selection();
                  setState(() {
                    _grams = (_grams - 10.0).clamp(1.0, 10000.0);
                    _gramsCtrl.text = _grams.round().toString();
                  });
                },
                child: const Text('-10g'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _gramsCtrl,
                  textAlign: TextAlign.center,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  style: AppTypography.monoNumber(mono.emphasis, size: 17),
                  decoration: const InputDecoration(suffixText: 'g'),
                  onChanged: (String v) {
                    final double? parsed = double.tryParse(v.trim());
                    if (parsed != null && parsed > 0) {
                      setState(() => _grams = parsed.clamp(1.0, 10000.0));
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () {
                  HapticService.selection();
                  setState(() {
                    _grams = (_grams + 10.0).clamp(1.0, 10000.0);
                    _gramsCtrl.text = _grams.round().toString();
                  });
                },
                child: const Text('+10g'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text('HOUR SLOT', style: AppTypography.microLabel(mono.secondary)),
          const SizedBox(height: 8),
          SizedBox(
            height: 32,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 24,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (BuildContext ctx, int h) {
                final bool sel = h == _hourSlot;
                return GestureDetector(
                  onTap: () {
                    HapticService.selection();
                    setState(() => _hourSlot = h);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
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
                      '${h.toString().padLeft(2, '0')}:00',
                      style: AppTypography.monoNumber(
                        sel ? mono.onEmphasis : mono.secondary,
                        size: 11.5,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _mealLabels.map((String label) {
              final bool sel = label == _mealLabel;
              return GestureDetector(
                onTap: () {
                  HapticService.selection();
                  setState(() => _mealLabel = label);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: sel ? mono.emphasis : mono.card,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: sel ? mono.emphasis : mono.border,
                      width: mono.borderWidth,
                    ),
                  ),
                  child: Text(
                    label,
                    style: AppTypography.caption(
                      sel ? mono.onEmphasis : mono.secondary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          if (_linkedRecipe != null) ...<Widget>[
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: _saving ? null : _explodeRecipe,
              icon: FaIcon(
                FontAwesomeIcons.layerGroup,
                size: 13,
                color: mono.studioColors ? mono.accentCarbs : mono.primary,
              ),
              label: const Text('Explode to Ingredients'),
            ),
          ],
          const SizedBox(height: 18),
          Row(
            children: <Widget>[
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  widget.onDeleted();
                },
                icon: FaIcon(
                  FontAwesomeIcons.trashCan,
                  size: 13,
                  color: mono.primary,
                ),
                label: const Text('Delete'),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  widget.onCopyToNow();
                },
                icon: FaIcon(
                  FontAwesomeIcons.clone,
                  size: 12,
                  color: mono.primary,
                ),
                label: const Text('Now'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _saving ? null : _saveChanges,
                  icon: FaIcon(
                    FontAwesomeIcons.check,
                    size: 13,
                    color: mono.onEmphasis,
                  ),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(_saving ? 'Saving...' : 'Update Entry'),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

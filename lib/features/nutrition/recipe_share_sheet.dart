import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:nutrofactor/core/database/app_database.dart';
import 'package:nutrofactor/core/providers/app_providers.dart';
import 'package:nutrofactor/core/services/haptic_service.dart';
import 'package:nutrofactor/core/services/recipe_share_service.dart';
import 'package:nutrofactor/core/theme/app_colors.dart';
import 'package:nutrofactor/core/theme/app_typography.dart';
import 'package:nutrofactor/core/widgets/fa_badge.dart';
import 'package:nutrofactor/core/widgets/mono_bottom_sheet.dart';
import 'package:nutrofactor/core/widgets/mono_card.dart';
import 'package:nutrofactor/features/nutrition/barcode_scanner_screen.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

/// Opens the Studio QR & compact share code / JSON export sheet for a
/// single custom recipe or multi-item meal prep.
Future<void> showRecipeShareSheet(
  BuildContext context, {
  required SharedRecipePayload payload,
}) async {
  HapticService.light();
  await showMonoBottomSheet<void>(
    context: context,
    title: payload.kind == 'meal' ? 'Share Meal Prep' : 'Share Recipe',
    subtitle: 'Offline QR code, compact NFREC1 code & portable JSON snippet',
    maxHeightFactor: 0.92,
    builder: (BuildContext _) => _RecipeShareBody(payload: payload),
  );
}

/// Opens the Studio recipe / meal importer sheet accepting QR scan, compact
/// `NFREC1:...` share strings, or formatted JSON snippets.
Future<FoodItem?> showRecipeImportSheet(
  BuildContext context,
  WidgetRef ref, {
  String? initialPayloadText,
  String? dateKey,
  int? hourSlot,
}) {
  HapticService.light();
  return showMonoBottomSheet<FoodItem?>(
    context: context,
    title: 'Import Recipe or Meal',
    subtitle: 'Scan a NutroFactor QR code or paste an NFREC1 code / JSON snippet',
    maxHeightFactor: 0.92,
    builder: (BuildContext _) => _RecipeImportBody(
      initialPayloadText: initialPayloadText,
      dateKey: dateKey,
      hourSlot: hourSlot,
    ),
  );
}

class _RecipeShareBody extends StatefulWidget {
  const _RecipeShareBody({required this.payload});

  final SharedRecipePayload payload;

  @override
  State<_RecipeShareBody> createState() => _RecipeShareBodyState();
}

class _RecipeShareBodyState extends State<_RecipeShareBody> {
  bool _showJson = false;
  late final String _compactCode = widget.payload.toCompactShareCode();
  late final String _prettyJson = widget.payload.toPrettyJson();

  Future<void> _copyText(String text, String label) async {
    await Clipboard.setData(ClipboardData(text: text));
    await HapticService.medium();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label copied to clipboard.')),
    );
  }

  Future<void> _shareSystem() async {
    await HapticService.medium();
    final SharedRecipePayload p = widget.payload;
    await Share.share(
      '${p.name} (${p.servings} serv · ${p.perServingCalories.round()} kcal/serv, '
      'P ${p.perServingProteinG.round()}g · C ${p.perServingCarbsG.round()}g · '
      'F ${p.perServingFatG.round()}g)\n\n'
      'Paste into NutroFactor -> Import Recipe:\n$_compactCode',
      subject: 'NutroFactor Recipe: ${p.name}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final SharedRecipePayload p = widget.payload;
    final String activePayload = _showJson ? _prettyJson : _compactCode;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Macro Summary Strip
          MonoCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  p.name,
                  style: AppTypography.title(mono.primary),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${p.ingredients.length} ingredients · ${p.servings} '
                  '${p.servings == 1 ? 'serving' : 'servings'} · '
                  '${p.effectiveYieldWeightG.round()}g yield',
                  style: AppTypography.caption(mono.secondary),
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    _MacroBadge(
                      label: 'KCAL/SERV',
                      value: '${p.perServingCalories.round()}',
                      color: mono.accentExpenditure,
                    ),
                    const SizedBox(width: 6),
                    _MacroBadge(
                      label: 'PROTEIN',
                      value: '${p.perServingProteinG.round()}g',
                      color: mono.accentProtein,
                    ),
                    const SizedBox(width: 6),
                    _MacroBadge(
                      label: 'CARBS',
                      value: '${p.perServingCarbsG.round()}g',
                      color: mono.accentCarbs,
                    ),
                    const SizedBox(width: 6),
                    _MacroBadge(
                      label: 'FAT',
                      value: '${p.perServingFatG.round()}g',
                      color: mono.accentFat,
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Scannable High-Contrast QR Matrix
          Center(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.pureWhite,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: mono.border,
                  width: mono.borderWidth,
                ),
              ),
              child: QrImageView(
                data: _compactCode,
                version: QrVersions.auto,
                errorCorrectionLevel: QrErrorCorrectLevel.M,
                size: 204,
                gapless: true,
                backgroundColor: AppColors.pureWhite,
                eyeStyle: const QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: AppColors.voidBlack,
                ),
                dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: AppColors.voidBlack,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Scan with NutroFactor Barcode/QR Scanner (${_compactCode.length} chars)',
            textAlign: TextAlign.center,
            style: AppTypography.caption(mono.secondary),
          ),

          const SizedBox(height: 14),

          // Code vs JSON Format Toggle
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: mono.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: mono.border, width: mono.borderWidth),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: _ModeTabButton(
                    label: 'Compact Code',
                    selected: !_showJson,
                    onTap: () {
                      HapticService.selection();
                      setState(() => _showJson = false);
                    },
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: _ModeTabButton(
                    label: 'Portable JSON',
                    selected: _showJson,
                    onTap: () {
                      HapticService.selection();
                      setState(() => _showJson = true);
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          Container(
            constraints: const BoxConstraints(maxHeight: 150),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: mono.elevated,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: mono.border, width: mono.borderWidth),
            ),
            child: SingleChildScrollView(
              child: SelectableText(
                activePayload,
                style: AppTypography.monoNumber(mono.secondary, size: 11.5),
              ),
            ),
          ),

          const SizedBox(height: 14),

          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _copyText(
                    activePayload,
                    _showJson ? 'JSON snippet' : 'Share code',
                  ),
                  icon: const FaIcon(FontAwesomeIcons.copy, size: 13),
                  label: Text(_showJson ? 'Copy JSON' : 'Copy Code'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _shareSystem,
                  icon: FaIcon(
                    FontAwesomeIcons.shareNodes,
                    size: 13,
                    color: mono.onEmphasis,
                  ),
                  label: const Text('Share'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecipeImportBody extends ConsumerStatefulWidget {
  const _RecipeImportBody({
    this.initialPayloadText,
    this.dateKey,
    this.hourSlot,
  });

  final String? initialPayloadText;
  final String? dateKey;
  final int? hourSlot;

  @override
  ConsumerState<_RecipeImportBody> createState() => _RecipeImportBodyState();
}

class _RecipeImportBodyState extends ConsumerState<_RecipeImportBody> {
  final TextEditingController _ctrl = TextEditingController();
  SharedRecipePayload? _parsed;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialPayloadText != null &&
        widget.initialPayloadText!.trim().isNotEmpty) {
      _ctrl.text = widget.initialPayloadText!.trim();
      _tryDecode(_ctrl.text);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _tryDecode(String raw) {
    final String text = raw.trim();
    if (text.isEmpty) {
      setState(() {
        _parsed = null;
        _error = null;
      });
      return;
    }
    try {
      final SharedRecipePayload decoded = RecipeShareService.decode(text);
      setState(() {
        _parsed = decoded;
        _error = null;
      });
    } on RecipeShareParseException catch (e) {
      setState(() {
        _parsed = null;
        _error = e.message;
      });
    } catch (_) {
      setState(() {
        _parsed = null;
        _error = 'Invalid share payload.';
      });
    }
  }

  Future<void> _pasteClipboard() async {
    final ClipboardData? clip = await Clipboard.getData(Clipboard.kTextPlain);
    final String text = clip?.text?.trim() ?? '';
    if (text.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Clipboard is empty.')),
      );
      return;
    }
    await HapticService.selection();
    _ctrl.text = text;
    _tryDecode(text);
  }

  Future<void> _scanQrCode() async {
    final NavigatorState navigator = Navigator.of(context);
    await HapticService.light();
    final String? scanned = await navigator.push<String?>(
      MaterialPageRoute<String?>(
        builder: (_) => const BarcodeScannerScreen(
          dateKey: '',
          hourSlot: 12,
          returnRawQrOnly: true,
        ),
      ),
    );
    if (scanned != null && scanned.trim().isNotEmpty && mounted) {
      _ctrl.text = scanned.trim();
      _tryDecode(scanned.trim());
    }
  }

  Future<void> _saveToLibrary() async {
    final SharedRecipePayload? payload = _parsed;
    if (payload == null || _saving) return;
    setState(() => _saving = true);
    await HapticService.medium();

    try {
      final FoodItem saved = await RecipeShareService.importAsRecipe(
        payload,
        ref.read(nutritionDaoProvider),
      );
      if (!mounted) return;
      Navigator.of(context).pop<FoodItem>(saved);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _logDirectly() async {
    final SharedRecipePayload? payload = _parsed;
    if (payload == null || _saving) return;
    setState(() => _saving = true);
    await HapticService.medium();

    try {
      final String targetDate = widget.dateKey ?? ref.read(selectedDateKeyProvider);
      final int targetHour =
          (widget.hourSlot ?? DateTime.now().hour).clamp(0, 23);
      final String mealLabel = switch (targetHour) {
        >= 5 && <= 10 => 'Breakfast',
        >= 11 && <= 15 => 'Lunch',
        >= 16 && <= 21 => 'Dinner',
        _ => 'Snack',
      };

      final int logged = await RecipeShareService.logIngredientsDirectly(
        payload,
        ref.read(nutritionDaoProvider),
        dateKey: targetDate,
        hourSlot: targetHour,
        mealLabel: mealLabel,
      );
      await ref.read(nutroActionsProvider).refreshExpenditure();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Logged $logged ${logged == 1 ? 'ingredient' : 'ingredients'} from "${payload.name}".',
          ),
        ),
      );
      Navigator.of(context).pop<FoodItem?>(null);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final SharedRecipePayload? p = _parsed;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _scanQrCode,
                  icon: const FaIcon(FontAwesomeIcons.qrcode, size: 13),
                  label: const Text('Scan QR'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pasteClipboard,
                  icon: const FaIcon(FontAwesomeIcons.paste, size: 13),
                  label: const Text('Paste'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          TextField(
            controller: _ctrl,
            minLines: 3,
            maxLines: 5,
            onChanged: _tryDecode,
            style: AppTypography.monoNumber(mono.primary, size: 12),
            decoration: const InputDecoration(
              labelText: 'NFREC1 Code or JSON Snippet',
              hintText: 'NFREC1:H4sI... or {"format":"nutrofactor.recipe.v1",...}',
              alignLabelWithHint: true,
            ),
          ),

          if (_error != null) ...<Widget>[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: mono.elevated,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: mono.accentExpenditure.withValues(alpha: 0.45),
                  width: mono.borderWidth,
                ),
              ),
              child: Text(
                _error!,
                style: AppTypography.caption(mono.primary),
              ),
            ),
          ],

          if (p != null) ...<Widget>[
            const SizedBox(height: 14),
            MonoCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      FaBadge(
                        icon: p.kind == 'meal'
                            ? FontAwesomeIcons.utensils
                            : FontAwesomeIcons.bookOpen,
                        size: 32,
                        iconSize: 13,
                        accentColor: mono.accentCarbs,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              p.name,
                              style: AppTypography.title(mono.primary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '${p.servings} serv · ${p.effectiveYieldWeightG.round()}g · ${p.ingredients.length} items',
                              style: AppTypography.caption(mono.secondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      _MacroBadge(
                        label: 'KCAL',
                        value: '${p.perServingCalories.round()}',
                        color: mono.accentExpenditure,
                      ),
                      const SizedBox(width: 6),
                      _MacroBadge(
                        label: 'P',
                        value: '${p.perServingProteinG.round()}g',
                        color: mono.accentProtein,
                      ),
                      const SizedBox(width: 6),
                      _MacroBadge(
                        label: 'C',
                        value: '${p.perServingCarbsG.round()}g',
                        color: mono.accentCarbs,
                      ),
                      const SizedBox(width: 6),
                      _MacroBadge(
                        label: 'F',
                        value: '${p.perServingFatG.round()}g',
                        color: mono.accentFat,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Divider(color: mono.border, height: 1),
                  const SizedBox(height: 8),
                  for (final SharedIngredientSpec ing in p.ingredients.take(6))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              ing.name,
                              style: AppTypography.caption(mono.primary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${ing.grams.round()}g · ${ing.calories.round()} kcal',
                            style: AppTypography.monoNumber(
                              mono.secondary,
                              size: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (p.ingredients.length > 6)
                    Text(
                      '+ ${p.ingredients.length - 6} more ingredients',
                      style: AppTypography.caption(mono.muted),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _saving ? null : _logDirectly,
                    icon: const FaIcon(FontAwesomeIcons.clockRotateLeft, size: 12),
                    label: const Text('Log Items'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _saving ? null : _saveToLibrary,
                    icon: FaIcon(
                      FontAwesomeIcons.bookmark,
                      size: 12,
                      color: mono.onEmphasis,
                    ),
                    label: Text(_saving ? 'Saving...' : 'Save Recipe'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _MacroBadge extends StatelessWidget {
  const _MacroBadge({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
        decoration: BoxDecoration(
          color: mono.elevated,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: mono.border, width: mono.borderWidth),
        ),
        child: Column(
          children: <Widget>[
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.microLabel(mono.muted).copyWith(fontSize: 8.5),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: AppTypography.monoNumber(
                  mono.studioColors ? color : mono.emphasis,
                  size: 13,
                  weight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeTabButton extends StatelessWidget {
  const _ModeTabButton({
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: selected ? mono.emphasis : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.caption(
            selected ? mono.onEmphasis : mono.secondary,
          ).copyWith(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

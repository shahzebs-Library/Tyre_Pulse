/// The searchable brand picker shared by the Store item card (Set brand,
/// Add part number) and Stock Count (the brand seen while counting): a text
/// field that filters the company's known brands into chips, and offers the
/// typed name as a new brand when no known one matches.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/app/theme/tp_spacing.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';
import 'package:tyre_pulse/features/stock_count/domain/store_item_card.dart';
import 'package:tyre_pulse/features/stock_count/store_item_providers.dart';

/// Why a brand typed into "Add new brand" cannot be used yet.
enum NewBrandProblem { tooShort, tooLong, duplicate }

/// The shortest and longest brand name the picker accepts.
const int kNewBrandMinLength = 2;
const int kNewBrandMaxLength = 60;

/// Checks a new brand name: trimmed, 2 to 60 characters, and not already
/// among [known] (ignoring case). `null` means it can be added.
NewBrandProblem? validateNewBrand(String raw, Iterable<String> known) {
  final String name = raw.trim();
  if (name.length < kNewBrandMinLength) return NewBrandProblem.tooShort;
  if (name.length > kNewBrandMaxLength) return NewBrandProblem.tooLong;
  final String lower = name.toLowerCase();
  if (known.any((String b) => b.trim().toLowerCase() == lower)) {
    return NewBrandProblem.duplicate;
  }
  return null;
}

/// The known brand matching [raw] ignoring case, so the duplicate message
/// names it as it is written in the list.
String? knownBrandMatching(String raw, Iterable<String> known) {
  final String lower = raw.trim().toLowerCase();
  for (final String b in known) {
    if (b.trim().toLowerCase() == lower) return b;
  }
  return null;
}

/// Words the picker shows, from whichever screen hosts it.
@immutable
final class StoreBrandFieldLabels {
  const StoreBrandFieldLabels({
    required this.label,
    required this.hint,
    required this.newBrand,
    required this.failed,
  });
  final String label;
  final String hint;
  final String newBrand;

  /// Shown when the known brands could not be read (a typed brand still
  /// works).
  final String failed;
}

class StoreBrandField extends ConsumerWidget {
  const StoreBrandField({
    required this.controller,
    required this.labels,
    this.keyPrefix = 'storeItem',
    this.enabled = true,
    this.maxChips = 12,
    this.alsoKnown = const <String>[],
    super.key,
  });

  final TextEditingController controller;
  final StoreBrandFieldLabels labels;

  /// Keys: `$keyPrefix.field.brand`, `$keyPrefix.brand.<name>`,
  /// `$keyPrefix.newBrand`, `$keyPrefix.brandsFailed`.
  final String keyPrefix;
  final bool enabled;
  final int maxChips;

  /// Brands to treat as known besides the company list (the line's current
  /// brand), so a prefilled brand is never offered as "New brand".
  final List<String> alsoKnown;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<String>> brands = ref.watch(storeBrandsProvider);
    final List<String> all = mergeBrands(<Iterable<String?>>[
      alsoKnown,
      brands.asData?.value ?? const <String>[],
    ]);
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (BuildContext context, TextEditingValue value, _) {
        final String typed = value.text.trim();
        final bool isNew = typed.isNotEmpty &&
            !all.any((String b) => b.toLowerCase() == typed.toLowerCase());
        // A brand already picked (or prefilled) shows the whole list again,
        // so the person can switch without clearing the field.
        // Nothing matches a new name: still offer the known brands, so the
        // person can switch to one without clearing the field.
        final List<String> found = filterBrands(all, isNew ? typed : '');
        final List<String> matches =
            (found.isEmpty ? all : found).take(maxChips).toList();
        return Padding(
          padding: const EdgeInsetsDirectional.only(bottom: TpSpace.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextField(
                key: Key('$keyPrefix.field.brand'),
                controller: controller,
                enabled: enabled,
                textCapitalization: TextCapitalization.words,
                decoration: tpFieldDecoration(
                  context,
                  labelText: labels.label,
                  hintText: labels.hint,
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
              if (brands.hasError)
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: TpSpace.xs),
                  child: Text(
                    labels.failed,
                    key: Key('$keyPrefix.brandsFailed'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              const SizedBox(height: TpSpace.xs),
              Wrap(
                spacing: TpSpace.xs,
                runSpacing: TpSpace.xs,
                children: <Widget>[
                  for (final String b in matches)
                    ChoiceChip(
                      key: Key('$keyPrefix.brand.$b'),
                      label: Text(b),
                      selected: b.toLowerCase() == typed.toLowerCase(),
                      onSelected: enabled ? (_) => controller.text = b : null,
                    ),
                  if (isNew)
                    ActionChip(
                      key: Key('$keyPrefix.newBrand'),
                      avatar: const Icon(Icons.add_rounded, size: 18),
                      label: Text('${labels.newBrand}: $typed'),
                      // The one add action while the typed name is new:
                      // opens the same checked dialog, prefilled.
                      onPressed: enabled ? () => _addBrand(context, all) : null,
                    ),
                ],
              ),
              // Only one add action at a time: the "New brand: <name>" chip
              // above while the typed name matches nothing, else this button.
              if (!isNew) ...<Widget>[
                const SizedBox(height: TpSpace.xs),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TpButton.text(
                    key: Key('$keyPrefix.addBrand'),
                    label: AppLocalizations.of(context).storeBrandAddNew,
                    icon: Icons.add_circle_outline_rounded,
                    isCompact: true,
                    onPressed: enabled ? () => _addBrand(context, all) : null,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _addBrand(BuildContext context, List<String> known) async {
    final String? added = await showDialog<String>(
      context: context,
      builder: (BuildContext _) => _AddBrandDialog(
        known: known,
        initial: controller.text.trim(),
        keyPrefix: keyPrefix,
      ),
    );
    if (added != null) controller.text = added;
  }
}

/// Owns its controller, so nothing is disposed while the route animates out.
class _AddBrandDialog extends StatefulWidget {
  const _AddBrandDialog({
    required this.known,
    required this.initial,
    required this.keyPrefix,
  });

  final List<String> known;
  final String initial;
  final String keyPrefix;

  @override
  State<_AddBrandDialog> createState() => _AddBrandDialogState();
}

class _AddBrandDialogState extends State<_AddBrandDialog> {
  late final TextEditingController _name;
  bool _tried = false;

  @override
  void initState() {
    super.initState();
    final bool knownAlready =
        knownBrandMatching(widget.initial, widget.known) != null;
    _name = TextEditingController(text: knownAlready ? '' : widget.initial);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String? _error(AppLocalizations l10n) {
    final String raw = _name.text;
    return switch (validateNewBrand(raw, widget.known)) {
      null => null,
      NewBrandProblem.tooShort => l10n.storeBrandAddTooShort,
      NewBrandProblem.tooLong => l10n.storeBrandAddTooLong,
      NewBrandProblem.duplicate => l10n.storeBrandAddDuplicate(
          knownBrandMatching(raw, widget.known) ?? raw.trim(),
        ),
    };
  }

  void _submit(AppLocalizations l10n) {
    setState(() => _tried = true);
    if (_error(l10n) != null) return;
    Navigator.of(context).pop(_name.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.storeBrandAddTitle),
      content: TextField(
        key: Key('${widget.keyPrefix}.addBrand.field'),
        controller: _name,
        autofocus: true,
        maxLength: kNewBrandMaxLength,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.done,
        onChanged: (_) {
          if (_tried) setState(() {});
        },
        onSubmitted: (_) => _submit(l10n),
        decoration: tpFieldDecoration(
          context,
          labelText: l10n.storeBrandAddHint,
          errorText: _tried ? _error(l10n) : null,
        ),
      ),
      actions: <Widget>[
        TpButton.text(
          label: l10n.actionCancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
        TpButton.primary(
          key: Key('${widget.keyPrefix}.addBrand.confirm'),
          label: l10n.storeBrandAddConfirm,
          onPressed: () => _submit(l10n),
        ),
      ],
    );
  }
}

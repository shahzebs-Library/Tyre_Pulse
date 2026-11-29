/// The searchable brand picker shared by the Store item card (Set brand,
/// Add part number) and Stock Count (the brand seen while counting): a text
/// field that filters the company's known brands into chips, and offers the
/// typed name as a new brand when no known one matches.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tyre_pulse/app/theme/tp_spacing.dart';
import 'package:tyre_pulse/features/stock_count/domain/store_item_card.dart';
import 'package:tyre_pulse/features/stock_count/store_item_providers.dart';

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
                decoration: InputDecoration(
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
                      onPressed: enabled ? () {} : null,
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

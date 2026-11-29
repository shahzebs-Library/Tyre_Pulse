/// Chemicals used for one wash: not recorded, none, or the products used.
///
/// The washing checklist that used to sit here is no longer asked for: a
/// wash always covers the whole vehicle, the before and after photos are
/// the proof, and no report reads the checklist (the web dropped it first).
/// Chemicals stay because the wash report and its export print them.
///
/// What is stored is unchanged: `wash_details` keeps `chemical_status` and
/// `chemicals[]`; `checklist[]` stays empty for new washes.
library;

import 'package:flutter/material.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/app/theme/tp_colors.dart';
import 'package:tyre_pulse/app/theme/tp_spacing.dart';
import 'package:tyre_pulse/features/washing/domain/wash_details.dart';
import 'package:uuid/uuid.dart';

class WashDetailsForm extends StatelessWidget {
  const WashDetailsForm({
    required this.value,
    required this.onChanged,
    super.key,
  });
  final Map<String, dynamic> value;
  final ValueChanged<Map<String, dynamic>> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final TpPalette palette = TpPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final chemicals = detailItems(value, 'chemicals');
    final String chemicalStatus =
        value['chemical_status'] as String? ?? 'not_recorded';

    void updateItem(
      String field,
      List<Map<String, dynamic>> items,
      int index,
      String key,
      String text,
    ) {
      onChanged({
        ...value,
        field: [
          for (var i = 0; i < items.length; i++)
            if (i == index) {...items[i], key: text} else items[i],
        ],
      });
    }

    return Material(
      type: MaterialType.transparency,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(l.washChemicalUseLabel, style: text.labelLarge),
          ),
          const SizedBox(height: TpSpace.xs),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Wrap(
              spacing: TpSpace.sm,
              runSpacing: TpSpace.xs,
              children: [
                for (final MapEntry<String, String> option in <String, String>{
                  'not_recorded': l.washNotRecorded,
                  'none': l.washNoChemical,
                  'used': l.washChemicalUsed,
                }.entries)
                  ChoiceChip(
                    key: ValueKey<String>('washing.chemical.${option.key}'),
                    label: Text(option.value),
                    selected: chemicalStatus == option.key,
                    // "Not recorded" is no data: selected, it is a quiet grey,
                    // never the green of a real answer (owner, 2026-11-29).
                    selectedColor: option.key == 'not_recorded'
                        ? palette.unknown.soft
                        : null,
                    checkmarkColor: option.key == 'not_recorded'
                        ? palette.unknown.onSoft
                        : null,
                    labelStyle: option.key == 'not_recorded' &&
                            chemicalStatus == option.key
                        ? TextStyle(color: palette.unknown.onSoft)
                        : null,
                    onSelected: (_) => onChanged({
                      ...value,
                      'chemical_status': option.key,
                      'chemicals': option.key == 'used'
                          ? (chemicals.isEmpty
                              ? <Map<String, dynamic>>[
                                  {'id': const Uuid().v4(), 'name': ''},
                                ]
                              : chemicals)
                          : <Map<String, dynamic>>[],
                    }),
                  ),
              ],
            ),
          ),
          for (var i = 0; i < chemicals.length; i++)
            Container(
              margin: const EdgeInsets.only(top: TpSpace.sm),
              padding: const EdgeInsets.all(TpSpace.md),
              decoration: BoxDecoration(
                color: palette.surfaceAlt,
                borderRadius: BorderRadius.circular(TpRadius.md),
              ),
              child: Column(
                children: [
                  for (final field in <String, String>{
                    'name': l.washProductName,
                    'manufacturer': l.washManufacturer,
                    'quantity': l.washQuantity,
                    'dilution': l.washDilution,
                  }.entries)
                    TextFormField(
                      key: ValueKey(
                        'chemical-${chemicals[i]['id'] ?? i}-${field.key}',
                      ),
                      initialValue: chemicals[i][field.key] as String? ?? '',
                      maxLength: field.key == 'quantity'
                          ? 40
                          : field.key == 'dilution'
                              ? 120
                              : 160,
                      decoration: InputDecoration(
                        labelText: field.value,
                        counterText: '',
                      ),
                      onChanged: (v) =>
                          updateItem('chemicals', chemicals, i, field.key, v),
                    ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton.icon(
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () => onChanged({
                        ...value,
                        'chemicals': [
                          for (var n = 0; n < chemicals.length; n++)
                            if (n != i) chemicals[n],
                        ],
                      }),
                      label: Text(l.washRemoveProduct),
                    ),
                  ),
                ],
              ),
            ),
          if (chemicalStatus == 'used' && chemicals.length < 10)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                icon: const Icon(Icons.science_rounded),
                onPressed: () => onChanged({
                  ...value,
                  'chemicals': [
                    ...chemicals,
                    {'id': const Uuid().v4(), 'name': ''},
                  ],
                }),
                label: Text(l.washAddProduct),
              ),
            ),
        ],
      ),
    );
  }
}

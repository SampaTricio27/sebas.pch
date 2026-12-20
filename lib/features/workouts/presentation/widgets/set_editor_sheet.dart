import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/database/enums.dart';
import '../../../../core/l10n/enum_labels.dart';
import '../../../../core/utils/number_format.dart';
import '../../../../core/utils/weight_units.dart';
import '../../../../l10n/app_localizations.dart';

/// What the user decided in the set editor.
/// A `sealed` class lets the caller handle every case with a `switch`.
sealed class SetEditorResult {
  const SetEditorResult();
}

class SaveSet extends SetEditorResult {
  const SaveSet({
    required this.reps,
    required this.weightKg,
    required this.isWarmup,
  });

  final int reps;
  final double weightKg;
  final bool isWarmup;
}

class DeleteSet extends SetEditorResult {
  const DeleteSet();
}

/// Opens the bottom sheet to create or edit a set.
/// [setNumber] is null for a new set (and then "Borrar" is hidden).
/// The weight is shown in [unit] but always returned in kg.
/// [onUnitChanged] saves the user's choice when they switch kg ↔ lb.
Future<SetEditorResult?> showSetEditor(
  BuildContext context, {
  required int reps,
  required double weightKg,
  required WeightUnit unit,
  required ValueChanged<WeightUnit> onUnitChanged,
  bool isWarmup = false,
  int? setNumber,
}) {
  return showModalBottomSheet<SetEditorResult>(
    context: context,
    isScrollControlled: true, // lets the sheet move up with the keyboard
    builder: (_) => _SetEditorSheet(
      reps: reps,
      weightKg: weightKg,
      unit: unit,
      onUnitChanged: onUnitChanged,
      isWarmup: isWarmup,
      setNumber: setNumber,
    ),
  );
}

class _SetEditorSheet extends StatefulWidget {
  const _SetEditorSheet({
    required this.reps,
    required this.weightKg,
    required this.unit,
    required this.onUnitChanged,
    required this.isWarmup,
    required this.setNumber,
  });

  final int reps;
  final double weightKg;
  final WeightUnit unit;
  final ValueChanged<WeightUnit> onUnitChanged;
  final bool isWarmup;
  final int? setNumber;

  @override
  State<_SetEditorSheet> createState() => _SetEditorSheetState();
}

class _SetEditorSheetState extends State<_SetEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late WeightUnit _unit = widget.unit;
  late final _weight = TextEditingController(
    text: formatWeight(_unit.fromKg(widget.weightKg)),
  );
  late final _reps = TextEditingController(text: '${widget.reps}');
  late bool _isWarmup = widget.isWarmup;

  @override
  void dispose() {
    _weight.dispose();
    _reps.dispose();
    super.dispose();
  }

  void _changeWeight(double delta) {
    final current = parseDecimal(_weight.text) ?? 0;
    final next = (current + delta).clamp(0, 1000).toDouble();
    _weight.text = formatWeight(next);
  }

  /// Converts what is typed to the other unit (100 kg → 220,46 lb).
  void _switchUnit(WeightUnit unit) {
    if (unit == _unit) return;
    final typed = parseDecimal(_weight.text);
    setState(() {
      if (typed != null) {
        _weight.text = formatWeight(unit.fromKg(_unit.toKg(typed)));
      }
      _unit = unit;
    });
    widget.onUnitChanged(unit);
  }

  void _changeReps(int delta) {
    final current = int.tryParse(_reps.text) ?? 0;
    _reps.text = '${(current + delta).clamp(0, 1000)}';
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      SaveSet(
        reps: int.parse(_reps.text),
        weightKg: _unit.toKg(parseDecimal(_weight.text)!),
        isWarmup: _isWarmup,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final setNumber = widget.setNumber;

    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              setNumber == null
                  ? l10n.newSetTitle
                  : l10n.editSetTitle(setNumber),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: SegmentedButton<WeightUnit>(
                showSelectedIcon: false,
                segments: [
                  for (final u in WeightUnit.values)
                    ButtonSegment(value: u, label: Text(u.label(l10n))),
                ],
                selected: {_unit},
                onSelectionChanged: (choice) => _switchUnit(choice.single),
              ),
            ),
            const SizedBox(height: 8),
            _StepperField(
              controller: _weight,
              label: l10n.weightInUnit(_unit.label(l10n)),
              helper: l10n.bodyweightHint,
              decimal: true,
              onMinus: () => _changeWeight(-_unit.step),
              onPlus: () => _changeWeight(_unit.step),
              validator: (value) {
                final number = parseDecimal(value ?? '');
                return (number == null || number < 0)
                    ? l10n.invalidNumber
                    : null;
              },
            ),
            const SizedBox(height: 16),
            _StepperField(
              controller: _reps,
              label: l10n.repsLabel,
              decimal: false,
              onMinus: () => _changeReps(-1),
              onPlus: () => _changeReps(1),
              validator: (value) {
                final number = int.tryParse(value ?? '');
                return (number == null || number < 0)
                    ? l10n.invalidNumber
                    : null;
              },
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _isWarmup,
              title: Text(l10n.warmupLabel),
              onChanged: (value) => setState(() => _isWarmup = value ?? false),
            ),
            const SizedBox(height: 8),
            FilledButton(onPressed: _save, child: Text(l10n.save)),
            if (setNumber != null) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                icon: const Icon(Icons.delete_outline),
                label: Text(l10n.delete),
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
                onPressed: () => Navigator.of(context).pop(const DeleteSet()),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A number field with big − and + buttons on its sides.
class _StepperField extends StatelessWidget {
  const _StepperField({
    required this.controller,
    required this.label,
    required this.decimal,
    required this.onMinus,
    required this.onPlus,
    required this.validator,
    this.helper,
  });

  final TextEditingController controller;
  final String label;
  final String? helper;
  final bool decimal;
  final VoidCallback onMinus;
  final VoidCallback onPlus;
  final FormFieldValidator<String> validator;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconButton.filledTonal(
          iconSize: 28,
          onPressed: onMinus,
          icon: const Icon(Icons.remove),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextFormField(
            controller: controller,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
            keyboardType: TextInputType.numberWithOptions(decimal: decimal),
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                decimal ? RegExp(r'[0-9.,]') : RegExp(r'[0-9]'),
              ),
            ],
            decoration: InputDecoration(labelText: label, helperText: helper),
            validator: validator,
          ),
        ),
        const SizedBox(width: 12),
        IconButton.filledTonal(
          iconSize: 28,
          onPressed: onPlus,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

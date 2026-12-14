import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/number_format.dart';
import '../../../l10n/app_localizations.dart';
import '../data/food_repository.dart';
import '../domain/food_item.dart';
import '../domain/nutrients.dart';

/// Form to create a food that is not in the catalog. Values are per
/// serving; only the calories are required (macros default to 0).
/// Pops with the created [FoodItem].
class CustomFoodScreen extends ConsumerStatefulWidget {
  const CustomFoodScreen({super.key, this.initialName = ''});

  final String initialName;

  @override
  ConsumerState<CustomFoodScreen> createState() => _CustomFoodScreenState();
}

class _CustomFoodScreenState extends ConsumerState<CustomFoodScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initialName);
  final _serving = TextEditingController();
  final _grams = TextEditingController();
  final _kcal = TextEditingController();
  final _protein = TextEditingController();
  final _carbs = TextEditingController();
  final _fat = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _serving, _grams, _kcal, _protein, _carbs, _fat]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    double value(TextEditingController c) => parseDecimal(c.text) ?? 0;
    final food = await ref
        .read(foodRepositoryProvider)
        .createCustomFood(
          name: _name.text,
          servingName: _serving.text,
          servingGrams: parseDecimal(_grams.text),
          perServing: Nutrients(
            kcal: value(_kcal),
            proteinG: value(_protein),
            carbsG: value(_carbs),
            fatG: value(_fat),
          ),
        );
    if (mounted) Navigator.of(context).pop(food);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    String? required(String? value) =>
        (value ?? '').trim().isEmpty ? l10n.fieldRequired : null;

    FormFieldValidator<String> number({
      required bool isRequired,
      double min = 0,
    }) => (value) {
      final text = (value ?? '').trim();
      if (text.isEmpty) return isRequired ? l10n.fieldRequired : null;
      final n = parseDecimal(text);
      return (n == null || n < min || n > 10000) ? l10n.invalidNumber : null;
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.newFoodTitle)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _field(_name, l10n.foodNameLabel, validator: required),
            _field(
              _serving,
              l10n.servingNameLabel,
              hint: l10n.servingNameHint,
              validator: required,
            ),
            _field(
              _grams,
              l10n.servingGramsLabel,
              numeric: true,
              validator: number(isRequired: false, min: 0.1),
            ),
            _field(
              _kcal,
              l10n.kcalPerServingLabel,
              numeric: true,
              validator: number(isRequired: true),
            ),
            _field(
              _protein,
              l10n.proteinGLabel,
              numeric: true,
              validator: number(isRequired: false),
            ),
            _field(
              _carbs,
              l10n.carbsGLabel,
              numeric: true,
              validator: number(isRequired: false),
            ),
            _field(
              _fat,
              l10n.fatGLabel,
              numeric: true,
              validator: number(isRequired: false),
            ),
            const SizedBox(height: 8),
            FilledButton(onPressed: _save, child: Text(l10n.save)),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    String? hint,
    bool numeric = false,
    FormFieldValidator<String>? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label, hintText: hint),
        textCapitalization: numeric
            ? TextCapitalization.none
            : TextCapitalization.sentences,
        keyboardType: numeric
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        inputFormatters: numeric
            ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))]
            : null,
        validator: validator,
      ),
    );
  }
}

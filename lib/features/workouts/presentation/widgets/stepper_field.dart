import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// A number field with big − and + buttons on its sides.
class StepperField extends StatelessWidget {
  const StepperField({
    super.key,
    required this.controller,
    required this.label,
    required this.decimal,
    required this.onMinus,
    required this.onPlus,
    required this.validator,
    this.helper,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String? helper;
  final bool decimal;
  final VoidCallback onMinus;
  final VoidCallback onPlus;
  final FormFieldValidator<String> validator;
  final ValueChanged<String>? onChanged;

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
            onChanged: onChanged,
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

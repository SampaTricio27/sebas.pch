import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/number_format.dart';
import '../../../../l10n/app_localizations.dart';

/// Asks for a body weight in kg. Returns null if cancelled.
Future<double?> showWeightDialog(BuildContext context, {double? initial}) {
  return showDialog<double>(
    context: context,
    builder: (_) => _WeightDialog(initial: initial),
  );
}

class _WeightDialog extends StatefulWidget {
  const _WeightDialog({this.initial});

  final double? initial;

  @override
  State<_WeightDialog> createState() => _WeightDialogState();
}

class _WeightDialogState extends State<_WeightDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _controller = TextEditingController(
    text: widget.initial == null ? '' : formatWeight(widget.initial!),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(parseDecimal(_controller.text));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.logWeight),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
          ],
          decoration: InputDecoration(labelText: l10n.weightLabel),
          validator: (value) {
            final number = parseDecimal(value ?? '');
            return (number == null || number < 30 || number > 300)
                ? l10n.numberBetween(30, 300)
                : null;
          },
          onFieldSubmitted: (_) => _save(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        TextButton(onPressed: _save, child: Text(l10n.save)),
      ],
    );
  }
}

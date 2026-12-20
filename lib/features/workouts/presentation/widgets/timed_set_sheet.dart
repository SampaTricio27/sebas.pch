import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/duration_format.dart';
import '../../../../core/utils/number_format.dart';
import '../../../../l10n/app_localizations.dart';
import 'set_editor_sheet.dart';
import 'stepper_field.dart';

/// Bottom sheet for timed sets (plank: seconds) and cardio (treadmill:
/// minutes and an optional distance). Returns [SaveTimedSet] or [DeleteSet].
Future<SetEditorResult?> showTimedSetEditor(
  BuildContext context, {
  required bool isCardio,
  required int durationSeconds,
  double? distanceKm,
  int? setNumber,
}) {
  return showModalBottomSheet<SetEditorResult>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _TimedSetSheet(
      isCardio: isCardio,
      durationSeconds: durationSeconds,
      distanceKm: distanceKm,
      setNumber: setNumber,
    ),
  );
}

class _TimedSetSheet extends StatefulWidget {
  const _TimedSetSheet({
    required this.isCardio,
    required this.durationSeconds,
    required this.distanceKm,
    required this.setNumber,
  });

  final bool isCardio;
  final int durationSeconds;
  final double? distanceKm;
  final int? setNumber;

  @override
  State<_TimedSetSheet> createState() => _TimedSetSheetState();
}

class _TimedSetSheetState extends State<_TimedSetSheet> {
  final _formKey = GlobalKey<FormState>();

  /// Cardio is counted in minutes (30 min of treadmill); timed exercises
  /// in seconds (45 s of plank).
  late final _time = TextEditingController(
    text: widget.isCardio
        ? '${(widget.durationSeconds / 60).round()}'
        : '${widget.durationSeconds}',
  );
  late final _distance = TextEditingController(
    text: widget.distanceKm == null ? '' : formatWeight(widget.distanceKm!),
  );

  int get _step => widget.isCardio ? 5 : 15;

  @override
  void dispose() {
    _time.dispose();
    _distance.dispose();
    super.dispose();
  }

  int? get _seconds {
    final value = int.tryParse(_time.text);
    if (value == null) return null;
    return widget.isCardio ? value * 60 : value;
  }

  void _changeTime(int delta) {
    final current = int.tryParse(_time.text) ?? 0;
    setState(() => _time.text = '${(current + delta).clamp(0, 1000)}');
  }

  void _changeDistance(double delta) {
    final current = parseDecimal(_distance.text) ?? 0;
    final next = (current + delta).clamp(0, 500).toDouble();
    _distance.text = next == 0 ? '' : formatWeight(next);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final distance = parseDecimal(_distance.text);
    Navigator.of(context).pop(
      SaveTimedSet(
        durationSeconds: _seconds!,
        distanceKm: widget.isCardio && distance != null && distance > 0
            ? distance
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final setNumber = widget.setNumber;
    final seconds = _seconds;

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
            StepperField(
              controller: _time,
              label: widget.isCardio ? l10n.minutesLabel : l10n.secondsLabel,
              // Seconds are hard to read past 60: show "= 1:30".
              helper: !widget.isCardio && seconds != null && seconds >= 60
                  ? l10n.durationEquals(formatRest(seconds))
                  : null,
              decimal: false,
              onMinus: () => _changeTime(-_step),
              onPlus: () => _changeTime(_step),
              onChanged: (_) => setState(() {}),
              validator: (value) {
                final number = int.tryParse(value ?? '');
                return (number == null || number <= 0)
                    ? l10n.invalidNumber
                    : null;
              },
            ),
            if (widget.isCardio) ...[
              const SizedBox(height: 16),
              StepperField(
                controller: _distance,
                label: l10n.distanceKmLabel,
                decimal: true,
                onMinus: () => _changeDistance(-0.5),
                onPlus: () => _changeDistance(0.5),
                validator: (value) {
                  if ((value ?? '').trim().isEmpty) return null; // optional
                  final number = parseDecimal(value!);
                  return (number == null || number < 0)
                      ? l10n.invalidNumber
                      : null;
                },
              ),
            ],
            const SizedBox(height: 16),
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

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../utils/duration_format.dart';

/// A stopwatch text that counts from [since]. Only this small widget
/// redraws every second, not the whole screen (cheap on low-end phones).
class ElapsedTimeText extends StatefulWidget {
  const ElapsedTimeText({super.key, required this.since, this.style});

  final DateTime since;
  final TextStyle? style;

  @override
  State<ElapsedTimeText> createState() => _ElapsedTimeTextState();
}

class _ElapsedTimeTextState extends State<ElapsedTimeText> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      formatElapsed(DateTime.now().toUtc().difference(widget.since)),
      style: widget.style,
    );
  }
}

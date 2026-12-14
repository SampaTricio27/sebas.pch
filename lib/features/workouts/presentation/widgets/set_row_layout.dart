import 'package:material_ui/material_ui.dart';

/// Three aligned columns: set number, weight and reps.
class SetRowLayout extends StatelessWidget {
  const SetRowLayout({
    super.key,
    required this.number,
    required this.weight,
    required this.reps,
    this.style,
  });

  final Widget number;
  final Widget weight;
  final Widget reps;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return DefaultTextStyle.merge(
      style: style,
      textAlign: TextAlign.center,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Expanded(child: number),
            Expanded(child: weight),
            Expanded(child: reps),
          ],
        ),
      ),
    );
  }
}

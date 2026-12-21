import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

import '../../domain/progress.dart';

/// A small line chart drawn by hand with a [CustomPainter]: no chart
/// library, so the app stays light.
///
/// X = date (proportional to time), Y = value. Only the useful labels are
/// drawn: highest and lowest value, first and last date.
class ProgressChart extends StatelessWidget {
  const ProgressChart({
    super.key,
    required this.points,
    required this.formatValue,
    required this.semanticLabel,
    this.height = 180,
  });

  /// Oldest first.
  final List<ProgressPoint> points;
  final String Function(double value) formatValue;

  /// Read by screen readers instead of the drawing.
  final String semanticLabel;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final material = MaterialLocalizations.of(context);
    final range = chartRange(points);
    // Labels show real values (the highest and lowest), not the padded axis.
    final values = points.map((p) => p.value);
    final high = points.isEmpty
        ? range.max
        : values.reduce((a, b) => a > b ? a : b);
    final low = points.isEmpty
        ? range.min
        : values.reduce((a, b) => a < b ? a : b);

    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(
            painter: _ChartPainter(
              points: points,
              minY: range.min,
              maxY: range.max,
              high: high,
              low: low,
              topLabel: formatValue(high),
              bottomLabel: formatValue(low),
              firstDate: points.isEmpty
                  ? ''
                  : material.formatShortMonthDay(points.first.date.toLocal()),
              lastDate: points.isEmpty
                  ? ''
                  : material.formatShortMonthDay(points.last.date.toLocal()),
              // Orange = progress (palette accent); it is a line, not text.
              lineColor: AppColors.naranja,
              gridColor: theme.colorScheme.outlineVariant,
              labelStyle: theme.textTheme.labelSmall!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.points,
    required this.minY,
    required this.maxY,
    required this.high,
    required this.low,
    required this.topLabel,
    required this.bottomLabel,
    required this.firstDate,
    required this.lastDate,
    required this.lineColor,
    required this.gridColor,
    required this.labelStyle,
  });

  final List<ProgressPoint> points;
  final double minY;
  final double maxY;
  final double high;
  final double low;
  final String topLabel;
  final String bottomLabel;
  final String firstDate;
  final String lastDate;
  final Color lineColor;
  final Color gridColor;
  final TextStyle labelStyle;

  TextPainter _text(String text) => TextPainter(
    text: TextSpan(text: text, style: labelStyle),
    textDirection: TextDirection.ltr,
  )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    final top = _text(topLabel);
    final bottom = _text(bottomLabel);
    final first = _text(firstDate);
    final last = _text(lastDate);

    // The drawing area leaves room for the labels on the left and below.
    final labelWidth = (top.width > bottom.width ? top.width : bottom.width);
    final area = Rect.fromLTRB(
      labelWidth + 8,
      top.height / 2,
      size.width - 8,
      size.height - first.height - 6,
    );

    if (points.isEmpty) return;

    // Value -> pixel. X is proportional to time; one point goes centered.
    final start = points.first.date.millisecondsSinceEpoch;
    final span = points.last.date.millisecondsSinceEpoch - start;
    Offset toPixel(ProgressPoint p) {
      final x = span == 0
          ? area.center.dx
          : area.left +
                (p.date.millisecondsSinceEpoch - start) / span * area.width;
      final y = area.bottom - (p.value - minY) / (maxY - minY) * area.height;
      return Offset(x, y);
    }

    // Guide lines at the highest and lowest value, with their labels.
    // A flat line has a single guide.
    final grid = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    final highY = toPixel(ProgressPoint(points.first.date, high)).dy;
    final lowY = toPixel(ProgressPoint(points.first.date, low)).dy;
    canvas.drawLine(Offset(area.left, highY), Offset(area.right, highY), grid);
    top.paint(canvas, Offset(0, highY - top.height / 2));
    if (high != low) {
      canvas.drawLine(Offset(area.left, lowY), Offset(area.right, lowY), grid);
      bottom.paint(canvas, Offset(0, lowY - bottom.height / 2));
    }

    final offsets = points.map(toPixel).toList();
    final line = Paint()
      ..color = lineColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(Path()..addPolygon(offsets, false), line);

    final dot = Paint()..color = lineColor;
    for (final o in offsets) {
      canvas.drawCircle(o, 4, dot);
    }

    // Dates under the first and last point.
    final dateY = area.bottom + 6;
    first.paint(canvas, Offset(area.left, dateY));
    if (points.length > 1) {
      last.paint(canvas, Offset(area.right - last.width, dateY));
    }
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      old.points != points ||
      old.lineColor != lineColor ||
      old.topLabel != topLabel ||
      old.bottomLabel != bottomLabel;
}

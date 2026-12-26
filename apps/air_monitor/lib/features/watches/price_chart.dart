import 'dart:math' as math;

import 'package:air_monitor_core/air_monitor_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../ui/format.dart';

/// One day of history: the cheapest price seen that day.
final class PricePoint {
  const PricePoint(this.at, this.price);

  final DateTime at;
  final Money price;
}

/// Lowest price per day, in one currency. Points are drawn with doubles;
/// all shown values come from exact [Money].
class PriceChart extends StatefulWidget {
  const PriceChart({super.key, required this.points, this.limit});

  /// Ascending by time, same currency.
  final List<PricePoint> points;
  final Money? limit;

  @override
  State<PriceChart> createState() => _PriceChartState();
}

class _PriceChartState extends State<PriceChart> {
  int? _active;

  @override
  Widget build(BuildContext context) {
    final formats = Formats(context.l10n);
    final points = widget.points;
    final summary = points.isEmpty
        ? ''
        : '${context.l10n.latest}: ${formats.money(points.last.price)}, '
              '${context.l10n.lowest}: ${formats.money(points.map((p) => p.price).reduce((a, b) => a <= b ? a : b))}';
    return Semantics(
      label: '${context.l10n.priceHistory}. $summary',
      child: SizedBox(
        height: 220,
        child: LayoutBuilder(
          builder: (context, box) {
            final painter = _ChartPainter(
              points: points,
              limit: widget.limit,
              active: _active,
              formats: formats,
              limitLabel: widget.limit == null ? '' : context.l10n.yourLimit(formats.money(widget.limit!)),
              colors: context.colors,
              labelStyle: context.text.labelSmall!.copyWith(
                color: context.colors.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              tooltipStyle: context.text.labelLarge!.copyWith(color: context.colors.onSurface),
            );
            void select(Offset position) {
              final next = painter.nearest(position, box.biggest);
              if (next != _active) setState(() => _active = next);
            }

            return MouseRegion(
              onHover: (e) => select(e.localPosition),
              onExit: (_) => setState(() => _active = null),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (d) => select(d.localPosition),
                onHorizontalDragUpdate: (d) => select(d.localPosition),
                child: CustomPaint(painter: painter, size: box.biggest),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.points,
    required this.limit,
    required this.active,
    required this.formats,
    required this.limitLabel,
    required this.colors,
    required this.labelStyle,
    required this.tooltipStyle,
  });

  final List<PricePoint> points;
  final Money? limit;
  final int? active;
  final Formats formats;
  final String limitLabel;
  final ColorScheme colors;
  final TextStyle labelStyle;
  final TextStyle tooltipStyle;

  static const double _left = 64;
  static const double _right = 16;
  static const double _top = 16;
  static const double _bottom = 26;

  Rect _plot(Size size) => Rect.fromLTRB(_left, _top, size.width - _right, size.height - _bottom);

  double _x(int i, Rect plot) {
    if (points.length == 1) return plot.center.dx;
    final first = points.first.at.millisecondsSinceEpoch;
    final span = points.last.at.millisecondsSinceEpoch - first;
    return plot.left + plot.width * (points[i].at.millisecondsSinceEpoch - first) / span;
  }

  /// Round axis steps: 1, 2, 2.5 or 5 times a power of ten, in whole units.
  static double _step(double span) {
    final raw = math.max(span / 3, 100.0);
    final power = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
    for (final m in const [1.0, 2.0, 2.5, 5.0, 10.0]) {
      if (raw <= m * power) return math.max(m * power, 100);
    }
    return 10 * power;
  }

  (double, double) get _range {
    final values = [
      for (final p in points) p.price.minorUnits.toDouble(),
      if (limit case final l?) l.minorUnits.toDouble(),
    ];
    final low = values.reduce(math.min);
    final high = values.reduce(math.max);
    final pad = math.max((high - low) * 0.15, high * 0.03);
    final step = _step(high - low + 2 * pad);
    return (math.max(0, ((low - pad) / step).floor() * step), ((high + pad) / step).ceil() * step);
  }

  int? nearest(Offset position, Size size) {
    if (points.isEmpty) return null;
    final plot = _plot(size);
    var best = 0;
    for (var i = 1; i < points.length; i++) {
      if ((_x(i, plot) - position.dx).abs() < (_x(best, plot) - position.dx).abs()) best = i;
    }
    return best;
  }

  TextPainter _text(String text, TextStyle style, {double maxWidth = double.infinity}) => TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    maxLines: 1,
    ellipsis: '…',
  )..layout(maxWidth: maxWidth);

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final plot = _plot(size);
    final (low, high) = _range;
    double y(num minor) => plot.bottom - plot.height * (minor - low) / (high - low);
    final currency = points.first.price.currency;

    final grid = Paint()
      ..color = colors.outlineVariant
      ..strokeWidth = 1;
    final step = _step(high - low);
    for (var value = low; value <= high + 1; value += step) {
      final dy = y(value);
      canvas.drawLine(Offset(plot.left, dy), Offset(plot.right, dy), grid);
      final rounded = Money.ofMinor((value / 100).round() * 100, currency);
      final label = _text(formats.money(rounded), labelStyle, maxWidth: _left - 8);
      label.paint(canvas, Offset(plot.left - label.width - 8, dy - label.height / 2));
    }

    final firstLabel = _text(formats.day(TravelDate.fromDateTime(points.first.at)), labelStyle);
    if (points.length == 1) {
      firstLabel.paint(canvas, Offset(plot.center.dx - firstLabel.width / 2, plot.bottom + 8));
    } else {
      firstLabel.paint(canvas, Offset(plot.left, plot.bottom + 8));
      final lastLabel = _text(formats.day(TravelDate.fromDateTime(points.last.at)), labelStyle);
      lastLabel.paint(canvas, Offset(plot.right - lastLabel.width, plot.bottom + 8));
    }

    if (limit case final limit?) {
      final dy = y(limit.minorUnits);
      final paint = Paint()
        ..color = colors.tertiary
        ..strokeWidth = 1.5;
      for (var dx = plot.left; dx < plot.right; dx += 10) {
        canvas.drawLine(Offset(dx, dy), Offset(math.min(dx + 5, plot.right), dy), paint);
      }
      final label = _text(limitLabel, labelStyle);
      label.paint(canvas, Offset(plot.left + 4, dy + 4 + label.height > plot.bottom ? dy - label.height - 4 : dy + 4));
    }

    final line = Paint()
      ..color = colors.primary
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final offsets = [for (var i = 0; i < points.length; i++) Offset(_x(i, plot), y(points[i].price.minorUnits))];
    final path = Path()..moveTo(offsets.first.dx, offsets.first.dy);
    for (final o in offsets.skip(1)) {
      path.lineTo(o.dx, o.dy);
    }
    canvas.drawPath(path, line);
    void dot(Offset o, double r) {
      canvas
        ..drawCircle(o, r + 2, Paint()..color = colors.surfaceContainerLow)
        ..drawCircle(o, r, Paint()..color = colors.primary);
    }

    dot(offsets.last, 4.5);

    final i = active;
    if (i == null || i >= points.length) return;
    final o = offsets[i];
    canvas.drawLine(Offset(o.dx, plot.top), Offset(o.dx, plot.bottom), Paint()..color = colors.outline);
    dot(o, 5.5);
    final tip = _text(
      '${formats.money(points[i].price)}  ·  ${formats.day(TravelDate.fromDateTime(points[i].at))}',
      tooltipStyle,
    );
    final width = tip.width + 20;
    final left = math.max(2.0, math.min(o.dx - width / 2, size.width - width - 2));
    final above = o.dy - 44 > 0;
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, above ? o.dy - 44 : o.dy + 14, width, 30),
      const Radius.circular(8),
    );
    canvas
      ..drawRRect(rect, Paint()..color = colors.surfaceContainerHighest)
      ..drawRRect(
        rect,
        Paint()
          ..color = colors.outline
          ..style = PaintingStyle.stroke,
      );
    tip.paint(canvas, Offset(rect.left + 10, rect.top + (30 - tip.height) / 2));
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      old.points != points || old.active != active || old.limit != limit || old.colors != colors;
}

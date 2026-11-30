import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/money/money.dart';
import '../../theme/mono_theme.dart';

class TrendChart extends StatefulWidget {
  const TrendChart({super.key, required this.points, required this.toCode, this.loading = false, this.estimated = false});
  final List<HistoryPoint> points;
  final String toCode;
  final bool loading;
  final bool estimated;

  @override
  State<TrendChart> createState() => _TrendChartState();
}

class _TrendChartState extends State<TrendChart> {
  int? _active;

  @override
  Widget build(BuildContext context) {
    final t = context.mono;
    final mono = context.monoText;
    final points = widget.points;
    if (widget.loading) {
      return Container(height: 180, alignment: Alignment.center, decoration: BoxDecoration(color: t.panel, borderRadius: BorderRadius.circular(20), border: Border.all(color: t.line)),
        child: Text('LOADING CHART…', style: mono.labelSmall?.copyWith(color: t.z500, fontSize: 10, letterSpacing: 1.8)));
    }
    if (points.length < 2) {
      return Container(height: 180, alignment: Alignment.center, decoration: BoxDecoration(color: t.panel, borderRadius: BorderRadius.circular(20), border: Border.all(color: t.line)),
        child: Text('NO CHART DATA', style: mono.labelSmall?.copyWith(color: t.z500, fontSize: 10, letterSpacing: 1.8)));
    }
    final values = points.map((p) => p.value).toList();
    final minV = values.reduce(math.min);
    final maxV = values.reduce(math.max);
    final active = _active != null && _active! >= 0 && _active! < points.length ? points[_active!] : points.last;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: t.panel, borderRadius: BorderRadius.circular(20), border: Border.all(color: t.line)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text('7D TREND', style: mono.labelSmall?.copyWith(color: t.z500, fontSize: 10, letterSpacing: 1.8)),
          const SizedBox(width: 8),
          if (widget.estimated) Text('ESTIMATED', style: mono.labelSmall?.copyWith(color: t.z600, fontSize: 9, letterSpacing: 1.2)),
          const Spacer(),
          Text(fmtDayShort(active.date), style: mono.labelSmall?.copyWith(color: t.z500, fontSize: 9)),
        ]),
        const SizedBox(height: 4),
        Text(formatRate(active.value), style: TextStyle(color: t.fg, fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        SizedBox(
          height: 120,
          width: double.infinity,
          child: LayoutBuilder(builder: (context, c) {
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanDown: (d) => _setActive(d.localPosition.dx, c.maxWidth, points.length),
              onPanUpdate: (d) => _setActive(d.localPosition.dx, c.maxWidth, points.length),
              onPanEnd: (_) => setState(() => _active = null),
              onTapDown: (d) => _setActive(d.localPosition.dx, c.maxWidth, points.length),
              onTapUp: (_) => setState(() => _active = null),
              child: CustomPaint(
                painter: _TrendPainter(points: points, minV: minV, maxV: maxV, line: t.fg, grid: t.line, fill: t.fg.withValues(alpha: 0.08), active: _active),
              ),
            );
          }),
        ),
        const SizedBox(height: 6),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(fmtDayShort(points.first.date), style: mono.labelSmall?.copyWith(color: t.z600, fontSize: 9)),
          Text(fmtDayShort(points.last.date), style: mono.labelSmall?.copyWith(color: t.z600, fontSize: 9)),
        ]),
      ]),
    );
  }

  void _setActive(double dx, double width, int len) {
    final i = ((dx / width) * (len - 1)).round().clamp(0, len - 1);
    setState(() => _active = i);
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({required this.points, required this.minV, required this.maxV, required this.line, required this.grid, required this.fill, required this.active});
  final List<HistoryPoint> points;
  final double minV;
  final double maxV;
  final Color line;
  final Color grid;
  final Color fill;
  final int? active;

  @override
  void paint(Canvas canvas, Size size) {
    final padTop = 8.0;
    final padBottom = 8.0;
    final h = size.height - padTop - padBottom;
    final w = size.width;
    final range = (maxV - minV).abs() < 1e-12 ? 1.0 : (maxV - minV);
    Offset pt(int i) {
      final x = (i / (points.length - 1)) * w;
      final y = padTop + h - ((points[i].value - minV) / range) * h;
      return Offset(x, y);
    }

    final gridPaint = Paint()..color = grid..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      final y = padTop + h * i / 3;
      canvas.drawLine(Offset(0, y), Offset(w, y), gridPaint);
    }

    final path = Path()..moveTo(pt(0).dx, pt(0).dy);
    for (var i = 1; i < points.length; i++) {
      final p = pt(i);
      path.lineTo(p.dx, p.dy);
    }
    final fillPath = Path.from(path)..lineTo(w, size.height - padBottom)..lineTo(0, size.height - padBottom)..close();
    canvas.drawPath(fillPath, Paint()..color = fill);

    canvas.drawPath(path, Paint()..color = line..style = PaintingStyle.stroke..strokeWidth = 2..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round);

    final dotPaint = Paint()..color = line;
    for (var i = 0; i < points.length; i++) {
      final p = pt(i);
      canvas.drawCircle(p, i == points.length - 1 ? 3 : 2, dotPaint);
    }
    if (active != null && active! >= 0 && active! < points.length) {
      final p = pt(active!);
      canvas.drawLine(Offset(p.dx, padTop), Offset(p.dx, size.height - padBottom), Paint()..color = line.withValues(alpha: 0.25)..strokeWidth = 1);
      canvas.drawCircle(p, 4, Paint()..color = line);
      canvas.drawCircle(p, 2, Paint()..color = grid);
    }
  }

  @override
  bool shouldRepaint(covariant _TrendPainter old) => old.points != points || old.active != active || old.minV != minV || old.maxV != maxV || old.line != line;
}
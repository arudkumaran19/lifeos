import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/state/life_store.dart';
import '../core/theme/app_theme.dart';

/// Smooth circular progress ring with crisp tabular center label.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    required this.color,
    this.size = 76,
    this.strokeWidth = 7,
    this.centerLabel,
    this.subLabel,
  });

  final double value;
  final Color color;
  final double size;
  final double strokeWidth;
  final String? centerLabel;
  final String? subLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.life;
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeOutCubic,
        builder: (context, animValue, _) {
          return CustomPaint(
            painter: _RingPainter(
              value: animValue,
              color: color,
              trackColor: c.surfaceElevated,
              strokeWidth: strokeWidth,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    centerLabel ?? '${(animValue * 100).round()}%',
                    style: TextStyle(
                      color: c.ink,
                      fontSize: size * 0.22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (subLabel != null)
                    Text(
                      subLabel!,
                      style: TextStyle(
                        color: c.inkFaint,
                        fontSize: (size * 0.12).clamp(8.5, 11.0),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.value,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
  });

  final double value;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    final arcPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * value, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.value != value || oldDelegate.color != color;
}

/// Multi-axis Radar Chart for evaluating life & productivity dimensions.
class RadarChartView extends StatelessWidget {
  const RadarChartView({
    super.key,
    required this.dimensions,
    this.height = 240,
  });

  final Map<String, double> dimensions;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.life;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _RadarPainter(
          dimensions: dimensions,
          fillColor: c.cobalt.withValues(alpha: 0.22),
          strokeColor: c.cobalt,
          gridColor: c.border,
          labelColor: c.inkMuted,
          dotColor: c.emerald,
        ),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  _RadarPainter({
    required this.dimensions,
    required this.fillColor,
    required this.strokeColor,
    required this.gridColor,
    required this.labelColor,
    required this.dotColor,
  });

  final Map<String, double> dimensions;
  final Color fillColor;
  final Color strokeColor;
  final Color gridColor;
  final Color labelColor;
  final Color dotColor;

  @override
  void paint(Canvas canvas, Size size) {
    final entries = dimensions.entries.toList();
    if (entries.length < 3) return;

    final center = Offset(size.width / 2, size.height / 2 + 2);
    final radius = math.min(size.width, size.height) * 0.34;
    final n = entries.length;

    Offset pointAt(int index, double scale) {
      final angle = (-math.pi / 2) + (2 * math.pi * index / n);
      return Offset(
        center.dx + math.cos(angle) * radius * scale,
        center.dy + math.sin(angle) * radius * scale,
      );
    }

    final gridPaint = Paint()
      ..color = gridColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (final ring in [0.33, 0.66, 1.0]) {
      final path = Path();
      for (var i = 0; i < n; i++) {
        final p = pointAt(i, ring);
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      path.close();
      canvas.drawPath(path, gridPaint);
    }

    for (var i = 0; i < n; i++) {
      canvas.drawLine(center, pointAt(i, 1.0), gridPaint);
    }

    final dataPath = Path();
    for (var i = 0; i < n; i++) {
      final p = pointAt(i, entries[i].value.clamp(0.1, 1.0));
      if (i == 0) {
        dataPath.moveTo(p.dx, p.dy);
      } else {
        dataPath.lineTo(p.dx, p.dy);
      }
    }
    dataPath.close();

    canvas.drawPath(dataPath, Paint()..color = fillColor..style = PaintingStyle.fill);
    canvas.drawPath(
      dataPath,
      Paint()
        ..color = strokeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final dotPaint = Paint()..color = dotColor;
    for (var i = 0; i < n; i++) {
      final p = pointAt(i, entries[i].value.clamp(0.1, 1.0));
      canvas.drawCircle(p, 3.5, dotPaint);

      final labelPos = pointAt(i, 1.24);
      final tp = TextPainter(
        text: TextSpan(
          text: '${entries[i].key}\n${(entries[i].value * 100).round()}%',
          style: TextStyle(
            color: labelColor,
            fontSize: 10.5,
            height: 1.2,
            fontWeight: FontWeight.w600,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 88);
      tp.paint(canvas, Offset(labelPos.dx - tp.width / 2, labelPos.dy - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) => true;
}

/// Line chart comparing current productivity trend against previous period.
class TrendLineChart extends StatelessWidget {
  const TrendLineChart({
    super.key,
    required this.current,
    required this.previous,
    this.height = 170,
  });

  final List<double> current;
  final List<double> previous;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.life;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _TrendLinePainter(
          current: current,
          previous: previous,
          lineColor: c.emerald,
          prevColor: c.inkFaint,
          gridColor: c.border,
          fillColor: c.emerald.withValues(alpha: 0.14),
        ),
      ),
    );
  }
}

class _TrendLinePainter extends CustomPainter {
  _TrendLinePainter({
    required this.current,
    required this.previous,
    required this.lineColor,
    required this.prevColor,
    required this.gridColor,
    required this.fillColor,
  });

  final List<double> current;
  final List<double> previous;
  final Color lineColor;
  final Color prevColor;
  final Color gridColor;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (current.length < 2) return;
    const padL = 8.0;
    const padR = 8.0;
    const padT = 12.0;
    const padB = 14.0;
    final w = size.width - padL - padR;
    final h = size.height - padT - padB;

    final gridPaint = Paint()..color = gridColor..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = padT + h * (i / 3);
      canvas.drawLine(Offset(padL, y), Offset(padL + w, y), gridPaint);
    }

    Offset pt(int idx, int len, double val) {
      final x = padL + w * (idx / (len - 1));
      final y = padT + h * (1 - val.clamp(0.0, 1.0));
      return Offset(x, y);
    }

    // Dashed previous period
    if (previous.length >= 2) {
      final dashPaint = Paint()
        ..color = prevColor.withValues(alpha: 0.65)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;
      for (var i = 0; i < previous.length - 1; i++) {
        final a = pt(i, previous.length, previous[i]);
        final b = pt(i + 1, previous.length, previous[i + 1]);
        final totalLen = (b - a).distance;
        const dash = 5.0;
        const gap = 4.0;
        var dist = 0.0;
        while (dist < totalLen) {
          final start = Offset.lerp(a, b, dist / totalLen)!;
          final end = Offset.lerp(a, b, math.min(dist + dash, totalLen) / totalLen)!;
          canvas.drawLine(start, end, dashPaint);
          dist += dash + gap;
        }
      }
    }

    // Current solid line + subtle area fill
    final path = Path();
    final fillPath = Path();
    for (var i = 0; i < current.length; i++) {
      final p = pt(i, current.length, current[i]);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
        fillPath.moveTo(p.dx, padT + h);
        fillPath.lineTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
        fillPath.lineTo(p.dx, p.dy);
      }
    }
    fillPath.lineTo(padL + w, padT + h);
    fillPath.close();

    canvas.drawPath(fillPath, Paint()..color = fillColor);
    canvas.drawPath(
      path,
      Paint()
        ..color = lineColor
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );

    final last = pt(current.length - 1, current.length, current.last);
    canvas.drawCircle(last, 4.5, Paint()..color = lineColor);
  }

  @override
  bool shouldRepaint(covariant _TrendLinePainter oldDelegate) => true;
}

/// Bar chart comparing daily task completions vs deferred.
class ActivityBarChart extends StatelessWidget {
  const ActivityBarChart({
    super.key,
    required this.metrics,
    this.height = 156,
  });

  final List<DayBarMetric> metrics;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.life;
    final maxVal = metrics
        .map((m) => math.max(m.completed, m.deferred))
        .fold<int>(1, math.max);

    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: metrics.map((m) {
          final doneRatio = m.completed / maxVal;
          final defRatio = m.deferred / maxVal;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '${m.completed}',
                    style: TextStyle(
                      color: c.inkFaint,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Flexible(
                            child: FractionallySizedBox(
                              heightFactor: doneRatio.clamp(0.08, 1.0),
                              child: Container(
                                width: 14,
                                decoration: BoxDecoration(
                                  color: c.cobalt,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),
                            ),
                          ),
                          if (m.deferred > 0) ...[
                            const SizedBox(width: 3),
                            Flexible(
                              child: FractionallySizedBox(
                                heightFactor: defRatio.clamp(0.12, 1.0),
                                child: Container(
                                  width: 8,
                                  decoration: BoxDecoration(
                                    color: c.amber.withValues(alpha: 0.85),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    m.label,
                    style: TextStyle(
                      color: c.inkMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// 12-week contribution heatmap grid (84 days = 12 cols × 7 rows).
class ContributionHeatmap extends StatelessWidget {
  const ContributionHeatmap({
    super.key,
    required this.values,
    this.accent,
  });

  final List<int> values; // 0..4
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final c = context.life;
    final base = accent ?? c.emerald;
    final cols = (values.length / 7).ceil();

    Color cellColor(int level) => switch (level) {
          0 => c.surfaceElevated,
          1 => base.withValues(alpha: 0.28),
          2 => base.withValues(alpha: 0.52),
          3 => base.withValues(alpha: 0.78),
          _ => base,
        };

    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 4.0;
        final cellSize = ((constraints.maxWidth - gap * (cols - 1)) / cols).clamp(10.0, 22.0);
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(cols, (col) {
              return Padding(
                padding: EdgeInsets.only(right: col == cols - 1 ? 0 : gap),
                child: Column(
                  children: List.generate(7, (row) {
                    final idx = col * 7 + row;
                    final level = idx < values.length ? values[idx] : 0;
                    return Padding(
                      padding: EdgeInsets.only(bottom: row == 6 ? 0 : gap),
                      child: Container(
                        width: cellSize,
                        height: cellSize,
                        decoration: BoxDecoration(
                          color: cellColor(level),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    );
                  }),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

/// Interactive-feel Donut Chart for time allocation & task distribution.
class DonutChartView extends StatelessWidget {
  const DonutChartView({
    super.key,
    required this.data,
    required this.centerValue,
    required this.centerLabel,
    this.size = 132,
  });

  final Map<String, double> data;
  final String centerValue;
  final String centerLabel;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.life;
    final total = data.values.fold<double>(0, (s, v) => s + v);
    final colors = data.keys.map(c.categoryColor).toList();

    return Row(
      children: [
        SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _DonutPainter(
              values: data.values.toList(),
              colors: colors,
              trackColor: c.surfaceElevated,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    centerValue,
                    style: TextStyle(
                      color: c.ink,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    centerLabel,
                    style: TextStyle(color: c.inkFaint, fontSize: 10.5, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: data.entries.map((e) {
              final pct = total <= 0 ? 0 : ((e.value / total) * 100).round();
              final col = c.categoryColor(e.key);
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(color: col, borderRadius: BorderRadius.circular(3)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        e.key,
                        style: TextStyle(color: c.ink, fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                    ),
                    Text(
                      '$pct%',
                      style: TextStyle(
                        color: c.inkMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.values,
    required this.colors,
    required this.trackColor,
  });

  final List<double> values;
  final List<Color> colors;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold<double>(0, (s, v) => s + v);
    final center = Offset(size.width / 2, size.height / 2);
    const stroke = 16.0;
    final radius = (math.min(size.width, size.height) - stroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );

    if (total <= 0) return;
    var startAngle = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      final sweep = (values[i] / total) * math.pi * 2;
      if (sweep <= 0.02) continue;
      canvas.drawArc(
        rect,
        startAngle,
        sweep - 0.04,
        false,
        Paint()
          ..color = colors[i]
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.butt,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) => true;
}

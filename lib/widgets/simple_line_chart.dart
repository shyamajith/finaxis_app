// lib/widgets/simple_line_chart.dart
import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'dart:math';
import 'package:flutter/gestures.dart';

class SimpleLineChart extends StatefulWidget {
  final List<double> values;
  final List<DateTime>? timestamps; // optional
  final Color lineColor;
  final Color fillColor;
  final double height;
  final bool showGrid;

  const SimpleLineChart({
    Key? key,
    required this.values,
    this.timestamps,
    required this.lineColor,
    required this.fillColor,
    this.height = 200,
    this.showGrid = false,
  }) : super(key: key);

  @override
  State<SimpleLineChart> createState() => _SimpleLineChartState();
}

class _SimpleLineChartState extends State<SimpleLineChart> {
  // index of the hovered point, or null
  int? _activeIndex;

  void _updateActive(Offset localPosition, Size size) {
    if (widget.values.isEmpty) return;
    final double wStep = size.width / (max(1, widget.values.length - 1));
    final int idx = (localPosition.dx / wStep).clamp(0, widget.values.length - 1).round();
    setState(() => _activeIndex = idx);
  }

  void _clearActive() => setState(() => _activeIndex = null);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: MouseRegion(
        // onHover gives a PointerHoverEvent with a global position; convert to local
        onHover: (PointerHoverEvent evt) {
          final renderBox = context.findRenderObject() as RenderBox?;
          if (renderBox != null) {
            final local = renderBox.globalToLocal(evt.position);
            _updateActive(local, renderBox.size);
          }
        },
        onExit: (_) => _clearActive(),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          // keep touch support for mobile (pan / tap)
          onTapDown: (d) {
            final renderBox = context.findRenderObject() as RenderBox?;
            if (renderBox != null) _updateActive(d.localPosition, renderBox.size);
          },
          onPanDown: (d) {
            final renderBox = context.findRenderObject() as RenderBox?;
            if (renderBox != null) _updateActive(d.localPosition, renderBox.size);
          },
          onPanUpdate: (d) {
            final renderBox = context.findRenderObject() as RenderBox?;
            if (renderBox != null) _updateActive(d.localPosition, renderBox.size);
          },
          onTapUp: (_) => _clearActive(),
          onPanEnd: (_) => _clearActive(),
          child: CustomPaint(
            painter: _SimpleLinePainter(
              values: widget.values,
              timestamps: widget.timestamps,
              lineColor: widget.lineColor,
              fillColor: widget.fillColor,
              showGrid: widget.showGrid,
              activeIndex: _activeIndex,
            ),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }
}

class _SimpleLinePainter extends CustomPainter {
  final List<double> values;
  final List<DateTime>? timestamps;
  final Color lineColor;
  final Color fillColor;
  final bool showGrid;
  final int? activeIndex;

  _SimpleLinePainter({
    required this.values,
    this.timestamps,
    required this.lineColor,
    required this.fillColor,
    required this.showGrid,
    required this.activeIndex,
  });

  // produce a sensible fallback timestamp for index i when timestamps == null
  DateTime _inferTimestampForIndex(int i) {
    final n = values.length;
    final now = DateTime.now();
    if (n <= 24) {
      // assume hours
      return now.subtract(Duration(hours: (n - 1 - i)));
    } else if (n <= 31) {
      // assume days (1 month)
      return now.subtract(Duration(days: (n - 1 - i)));
    } else if (n <= 90) {
      // assume daily/weekly range — use days
      return now.subtract(Duration(days: (n - 1 - i)));
    } else {
      // fallback: use days
      return now.subtract(Duration(days: (n - 1 - i)));
    }
  }

  String _formatTimestampLabel(DateTime dt, int totalPoints) {
    if (totalPoints <= 24) {
      // show hour:minute
      return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } else {
      // show day + month
      final m = _monthShort(dt.month);
      return '${dt.day} $m';
    }
  }

  String _monthShort(int m) {
    const months = [
      'Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    return months[(m - 1).clamp(0, 11)];
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final paintLine = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..isAntiAlias = true
      ..color = lineColor;

    final paintFill = Paint()
      ..style = PaintingStyle.fill
      ..isAntiAlias = true
      ..color = fillColor;

    final double minVal = values.reduce(min);
    final double maxVal = values.reduce(max);
    final double range = (maxVal - minVal) == 0 ? 1 : (maxVal - minVal);
    final double wStep = size.width / (values.length - 1).clamp(1, double.infinity);

    // Prepare paths
    final Path linePath = Path();
    final Path fillPath = Path();

    for (int i = 0; i < values.length; ++i) {
      final x = wStep * i;
      final normalized = (values[i] - minVal) / range;
      final y = size.height - (normalized * size.height);

      if (i == 0) {
        linePath.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        // smoother line can be added with quadraticTo, but keep simple
        linePath.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    // optional grid
    if (showGrid) {
      final gridPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6
        ..color = Colors.white12;
      const int rows = 4;
      for (int r = 0; r <= rows; r++) {
        final y = size.height * (r / rows);
        canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
      }
      // vertical lines
      const int cols = 4;
      for (int c = 0; c <= cols; c++) {
        final x = size.width * (c / cols);
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
      }
    }

    // fill and stroke
    canvas.drawPath(fillPath, paintFill);
    canvas.drawPath(linePath, paintLine);

    // axes labels (min & max) on left
    final tpMin = TextPainter(
      text: TextSpan(text: '₹${minVal.toStringAsFixed(0)}', style: TextStyle(color: Colors.white54, fontSize: 10)),
      textDirection: TextDirection.ltr,
    )..layout();
    tpMin.paint(canvas, Offset(4, size.height - tpMin.height));

    final tpMax = TextPainter(
      text: TextSpan(text: '₹${maxVal.toStringAsFixed(0)}', style: TextStyle(color: Colors.white54, fontSize: 10)),
      textDirection: TextDirection.ltr,
    )..layout();
    tpMax.paint(canvas, Offset(4, 0));

    // draw pointer if activeIndex provided
    if (activeIndex != null && activeIndex! >= 0 && activeIndex! < values.length) {
      final i = activeIndex!;
      final px = wStep * i;
      final normalized = (values[i] - minVal) / range;
      final py = size.height - (normalized * size.height);

      final pointerLinePaint = Paint()
        ..color = Colors.white24
        ..strokeWidth = 0.9;
      // vertical line
      canvas.drawLine(Offset(px, 0), Offset(px, size.height), pointerLinePaint);

      // circle marker
      canvas.drawCircle(Offset(px, py), 5.0, Paint()..color = lineColor);

      // tooltip bubble (draw a rounded rect above the point)
      final tooltipPadding = 8.0;
      final priceText = '₹${values[i].toStringAsFixed(0)}';
      final DateTime ts = (timestamps != null && i < timestamps!.length) ? timestamps![i] : _inferTimestampForIndex(i);
      final timeText = _formatTimestampLabel(ts, values.length);

      final TextPainter tpPrice = TextPainter(
        text: TextSpan(text: priceText, style: TextStyle(color: Colors.black, fontSize: 12, fontWeight: FontWeight.w700)),
        textDirection: TextDirection.ltr,
      )..layout();
      final TextPainter tpTime = TextPainter(
        text: TextSpan(text: timeText, style: TextStyle(color: Colors.black87, fontSize: 10)),
        textDirection: TextDirection.ltr,
      )..layout();

      final double bubbleW = max(tpPrice.width, tpTime.width) + tooltipPadding * 2;
      final double bubbleH = tpPrice.height + tpTime.height + tooltipPadding * 1.2;
      double bubbleLeft = px - bubbleW / 2;
      // keep bubble inside chart horizontally
      bubbleLeft = bubbleLeft.clamp(6.0, size.width - bubbleW - 6.0);

      final bubbleTop = max(6.0, py - bubbleH - 12.0);

      final rrect = RRect.fromRectAndRadius(Rect.fromLTWH(bubbleLeft, bubbleTop, bubbleW, bubbleH), Radius.circular(6));
      // white bubble with subtle shadow
      final bubblePaint = Paint()..color = Colors.white;
      canvas.drawRRect(rrect, bubblePaint);
      // paint price/time
      tpPrice.paint(canvas, Offset(bubbleLeft + tooltipPadding, bubbleTop + 4));
      tpTime.paint(canvas, Offset(bubbleLeft + tooltipPadding, bubbleTop + 4 + tpPrice.height));
    }
  }

  @override
  bool shouldRepaint(covariant _SimpleLinePainter old) {
    return old.values != values ||
        old.lineColor != lineColor ||
        old.fillColor != fillColor ||
        old.showGrid != showGrid ||
        old.activeIndex != activeIndex;
  }
}

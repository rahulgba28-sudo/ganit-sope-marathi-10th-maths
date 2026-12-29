import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

class MathDiagramCard extends StatelessWidget {
  final String diagramType;
  final Color accent;

  const MathDiagramCard({
    super.key,
    required this.diagramType,
    required this.accent,
  });

  static const _supported = {
    'number_line',
    'pythagoras',
    'trig_triangle',
    'circle_theorems',
    'similar_triangles',
    'linear_graph',
    'coord_plane',
    'parabola',
    'pie_stats',
    'gst_split',
  };

  @override
  Widget build(BuildContext context) {
    if (!_supported.contains(diagramType)) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: cs.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: cs.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'आकृतीवरून सोप्या भाषेत समजून घ्या',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: cs.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 140,
              child: CustomPaint(
                painter: _MathDiagramPainter(
                  type: diagramType,
                  accent: accent,
                  ink: cs.onSurface,
                  muted: cs.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MathDiagramPainter extends CustomPainter {
  final String type;
  final Color accent;
  final Color ink;
  final Color muted;

  _MathDiagramPainter({
    required this.type,
    required this.accent,
    required this.ink,
    required this.muted,
  });

  void _drawText(Canvas canvas, String text, Offset pos,
      {Color? color, double size = 12, FontWeight weight = FontWeight.w600, bool center = true}) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: color ?? ink, fontSize: size, fontWeight: weight),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final offset = center ? Offset(pos.dx - tp.width / 2, pos.dy - tp.height / 2) : pos;
    tp.paint(canvas, offset);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final axisPaint = Paint()
      ..color = muted.withValues(alpha: 0.6)
      ..strokeWidth = 1.6;
    final strokePaint = Paint()
      ..color = accent
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke;
    final fillPaint = Paint()
      ..color = accent.withValues(alpha: 0.14)
      ..style = PaintingStyle.fill;

    switch (type) {
      case 'number_line':
        final y = h * 0.56;
        canvas.drawLine(Offset(16, y), Offset(w - 16, y), axisPaint);
        for (int i = -4; i <= 4; i++) {
          final x = 28 + ((i + 4) / 8) * (w - 56);
          final p = Paint()
            ..color = i == 0 ? accent : ink
            ..strokeWidth = i == 0 ? 3 : 1.5;
          canvas.drawLine(Offset(x, y - 8), Offset(x, y + 8), p);
          _drawText(canvas, '$i', Offset(x, y + 22),
              color: i == 0 ? accent : ink, weight: i == 0 ? FontWeight.bold : FontWeight.w500);
        }
        _drawText(canvas, '← ऋण (कर्ज)', Offset(w * 0.25, h * 0.22), color: Colors.redAccent);
        _drawText(canvas, 'धन (पैसे) →', Offset(w * 0.75, h * 0.22), color: Colors.teal);
        break;

      case 'pythagoras':
      case 'trig_triangle':
        final p1 = Offset(w * 0.22, h * 0.80);
        final p2 = Offset(w * 0.76, h * 0.80);
        final p3 = Offset(w * 0.22, h * 0.16);
        final path = Path()
          ..moveTo(p1.dx, p1.dy)
          ..lineTo(p2.dx, p2.dy)
          ..lineTo(p3.dx, p3.dy)
          ..close();
        canvas.drawPath(path, fillPaint);
        canvas.drawPath(path, strokePaint);
        canvas.drawRect(Rect.fromLTWH(p1.dx, p1.dy - 14, 14, 14),
            Paint()..color = accent..strokeWidth = 1.6..style = PaintingStyle.stroke);
        _drawText(canvas, 'उंची', Offset(p1.dx - 24, (p1.dy + p3.dy) / 2));
        _drawText(canvas, 'पाया (लगतची बाजू)', Offset((p1.dx + p2.dx) / 2, p1.dy + 16));
        _drawText(canvas, 'कर्ण', Offset((p2.dx + p3.dx) / 2 + 20, (p2.dy + p3.dy) / 2 - 6),
            color: accent, weight: FontWeight.bold);
        if (type == 'trig_triangle') {
          _drawText(canvas, 'θ', Offset(p2.dx - 24, p2.dy - 10), weight: FontWeight.bold);
        }
        break;

      case 'circle_theorems':
        final c = Offset(w * 0.5, h * 0.44);
        final r = math.min(w, h) * 0.34;
        canvas.drawCircle(c, r, fillPaint);
        canvas.drawCircle(c, r, strokePaint);
        canvas.drawCircle(c, 3.5, Paint()..color = ink);
        final tY = c.dy + r;
        canvas.drawLine(Offset(w * 0.18, tY), Offset(w * 0.82, tY), Paint()..color = ink..strokeWidth = 2.2);
        canvas.drawLine(c, Offset(c.dx, tY), strokePaint);
        canvas.drawRect(Rect.fromLTWH(c.dx, tY - 12, 12, 12),
            Paint()..color = accent..strokeWidth = 1.5..style = PaintingStyle.stroke);
        _drawText(canvas, 'O', Offset(c.dx + 12, c.dy - 4));
        _drawText(canvas, 'r', Offset(c.dx - 12, c.dy + r / 2), color: accent);
        _drawText(canvas, 'स्पर्शिका ⊥ त्रिज्या (90°)', Offset(w * 0.5, tY + 18));
        break;

      case 'similar_triangles':
        final a1 = Path()
          ..moveTo(w * 0.08, h * 0.78)
          ..lineTo(w * 0.34, h * 0.78)
          ..lineTo(w * 0.21, h * 0.36)
          ..close();
        canvas.drawPath(a1, fillPaint);
        canvas.drawPath(a1, strokePaint);
        _drawText(canvas, 'ΔABC', Offset(w * 0.21, h * 0.90));
        _drawText(canvas, '~', Offset(w * 0.44, h * 0.56), color: accent, size: 26, weight: FontWeight.bold);
        final a2 = Path()
          ..moveTo(w * 0.54, h * 0.78)
          ..lineTo(w * 0.92, h * 0.78)
          ..lineTo(w * 0.73, h * 0.12)
          ..close();
        canvas.drawPath(a2, fillPaint);
        canvas.drawPath(a2, strokePaint);
        _drawText(canvas, 'ΔPQR', Offset(w * 0.73, h * 0.90));
        break;

      case 'linear_graph':
      case 'coord_plane':
        final cx = w * 0.5, cy = h * 0.5;
        canvas.drawLine(Offset(20, cy), Offset(w - 20, cy), axisPaint);
        canvas.drawLine(Offset(cx, 12), Offset(cx, h - 12), axisPaint);
        canvas.drawLine(Offset(w * 0.2, h * 0.85), Offset(w * 0.8, h * 0.18), strokePaint);
        canvas.drawLine(Offset(w * 0.2, h * 0.2), Offset(w * 0.8, h * 0.82),
            Paint()..color = Colors.teal..strokeWidth = 2.4);
        canvas.drawCircle(Offset(cx + 2, cy + 1), 5, Paint()..color = Colors.amber.shade700);
        _drawText(canvas, 'उकल (x, y)', Offset(cx + 42, cy - 16), weight: FontWeight.bold);
        _drawText(canvas, 'X', Offset(w - 12, cy));
        _drawText(canvas, 'Y', Offset(cx + 12, 16));
        break;

      case 'parabola':
        canvas.drawLine(Offset(20, h * 0.68), Offset(w - 20, h * 0.68), axisPaint);
        canvas.drawLine(Offset(w * 0.5, 10), Offset(w * 0.5, h - 10), axisPaint);
        final path = Path()
          ..moveTo(w * 0.22, h * 0.14)
          ..quadraticBezierTo(w * 0.5, h * 1.15, w * 0.78, h * 0.14);
        canvas.drawPath(path, strokePaint);
        canvas.drawCircle(Offset(w * 0.34, h * 0.68), 4.5, Paint()..color = Colors.teal);
        canvas.drawCircle(Offset(w * 0.66, h * 0.68), 4.5, Paint()..color = Colors.teal);
        _drawText(canvas, 'α', Offset(w * 0.30, h * 0.82));
        _drawText(canvas, 'β', Offset(w * 0.70, h * 0.82));
        break;

      case 'pie_stats':
        final center = Offset(w * 0.32, h * 0.5);
        final radius = math.min(w * 0.22, h * 0.42);
        final rect = Rect.fromCircle(center: center, radius: radius);
        canvas.drawArc(rect, -math.pi / 2, math.pi / 2, true, Paint()..color = Colors.teal);
        canvas.drawArc(rect, 0, math.pi * 2 / 3, true, Paint()..color = Colors.amber.shade600);
        canvas.drawArc(rect, math.pi * 2 / 3, math.pi * 5 / 6, true, Paint()..color = accent);
        _drawText(canvas, '■ गणित: 90°', Offset(w * 0.68, h * 0.30), color: Colors.teal);
        _drawText(canvas, '■ विज्ञान: 120°', Offset(w * 0.68, h * 0.52), color: Colors.amber.shade700);
        _drawText(canvas, '■ इतर: 150°', Offset(w * 0.68, h * 0.74), color: accent);
        break;

      case 'gst_split':
        final top = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.15, 14, w * 0.70, 36), const Radius.circular(10));
        canvas.drawRRect(top, fillPaint);
        canvas.drawRRect(top, strokePaint);
        _drawText(canvas, 'एकूण GST = 18%', Offset(w * 0.5, 32), weight: FontWeight.bold);
        canvas.drawLine(Offset(w * 0.38, 50), Offset(w * 0.28, 82), axisPaint);
        canvas.drawLine(Offset(w * 0.62, 50), Offset(w * 0.72, 82), axisPaint);
        final left = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.06, 82, w * 0.40, 38), const Radius.circular(10));
        final right = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.54, 82, w * 0.40, 38), const Radius.circular(10));
        canvas.drawRRect(left, Paint()..color = Colors.teal.withValues(alpha: 0.15));
        canvas.drawRRect(left, Paint()..color = Colors.teal..strokeWidth = 2..style = PaintingStyle.stroke);
        canvas.drawRRect(right, Paint()..color = Colors.amber.withValues(alpha: 0.18));
        canvas.drawRRect(right, Paint()..color = Colors.amber.shade700..strokeWidth = 2..style = PaintingStyle.stroke);
        _drawText(canvas, 'CGST = 9% (केंद्र)', Offset(w * 0.26, 101));
        _drawText(canvas, 'SGST = 9% (राज्य)', Offset(w * 0.74, 101));
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _MathDiagramPainter oldDelegate) =>
      oldDelegate.type != type || oldDelegate.accent != accent;
}

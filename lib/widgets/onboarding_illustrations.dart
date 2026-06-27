import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../utils/cinema_theme.dart';

/// Trois illustrations en CustomPaint, sans dépendance externe — même
/// approche que Mon Jardin pour rester cohérent et léger.

class TicketIllustration extends StatelessWidget {
  const TicketIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: 220, height: 180, child: CustomPaint(painter: _TicketPainter()));
  }
}

class _TicketPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    final ticketPaint = Paint()..color = CinemaTheme.gold;
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy), width: 180, height: 100),
      const Radius.circular(10),
    );
    canvas.drawRRect(rect, ticketPaint);

    // Encoches façon ticket de cinéma
    final notchPaint = Paint()..color = CinemaTheme.backdrop;
    canvas.drawCircle(Offset(cx - 90, cy), 10, notchPaint);
    canvas.drawCircle(Offset(cx + 90, cy), 10, notchPaint);

    // Ligne perforée verticale
    final dashPaint = Paint()
      ..color = CinemaTheme.backdrop.withOpacity(0.4)
      ..strokeWidth = 2;
    for (double y = cy - 38; y < cy + 38; y += 10) {
      canvas.drawLine(Offset(cx - 30, y), Offset(cx - 30, y + 5), dashPaint);
    }

    // Étoile décorative
    final starPaint = Paint()..color = CinemaTheme.backdrop;
    _drawStar(canvas, Offset(cx + 35, cy), 16, starPaint);
  }

  void _drawStar(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    const points = 5;
    for (int i = 0; i < points * 2; i++) {
      final r = i.isEven ? radius : radius / 2.5;
      final angle = (i * math.pi / points) - math.pi / 2;
      final point = Offset(center.dx + r * math.cos(angle), center.dy + r * math.sin(angle));
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ProgressIllustration extends StatelessWidget {
  const ProgressIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: 220, height: 180, child: CustomPaint(painter: _ProgressPainter()));
  }
}

class _ProgressPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;

    // Trois "épisodes" représentés en cases, certaines cochées
    const boxSize = 36.0;
    const gap = 14.0;
    final startX = cx - (boxSize * 3 + gap * 2) / 2;

    for (int i = 0; i < 3; i++) {
      final x = startX + i * (boxSize + gap);
      final isChecked = i < 2;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, 60, boxSize, boxSize),
        const Radius.circular(6),
      );
      canvas.drawRRect(
        rect,
        Paint()..color = isChecked ? CinemaTheme.gold : CinemaTheme.card,
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..color = CinemaTheme.gold
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );

      if (isChecked) {
        final checkPaint = Paint()
          ..color = CinemaTheme.backdrop
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;
        final path = Path()
          ..moveTo(x + 9, 78)
          ..lineTo(x + 16, 85)
          ..lineTo(x + 27, 70);
        canvas.drawPath(path, checkPaint);
      }
    }

    // Barre de progression sous les cases
    final barBg = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - 80, 130, 160, 10),
      const Radius.circular(5),
    );
    canvas.drawRRect(barBg, Paint()..color = CinemaTheme.card);
    final barFg = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - 80, 130, 106, 10),
      const Radius.circular(5),
    );
    canvas.drawRRect(barFg, Paint()..color = CinemaTheme.gold);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class CollectionIllustration extends StatelessWidget {
  const CollectionIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: 220, height: 180, child: CustomPaint(painter: _CollectionPainter()));
  }
}

class _CollectionPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final colors = [CinemaTheme.burgundy, CinemaTheme.gold, CinemaTheme.sage];

    for (int i = 0; i < 3; i++) {
      final offsetX = (i - 1) * 50.0;
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx + offsetX, 90), width: 70, height: 100),
        const Radius.circular(8),
      );
      canvas.save();
      canvas.translate(0, i == 1 ? -10 : 0);
      canvas.drawRRect(rect, Paint()..color = colors[i]);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

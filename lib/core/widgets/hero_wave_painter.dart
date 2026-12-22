import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

class HeroWavePainter extends CustomPainter {
  const HeroWavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double scaleX = size.width / 330.0;
    final double scaleY = size.height / 200.0;

    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (int i = 0; i < 11; i++) {
      linePaint.color = AppColors.heroWaveMint.withValues(alpha: 0.15 + i * 0.009);
      final path = Path()
        ..moveTo((48 + i * 9) * scaleX, 220 * scaleY)
        ..cubicTo(
          (117 + i * 7) * scaleX,
          (213 - i * 9) * scaleY,
          (123 + i * 9) * scaleX,
          (118 - i * 5) * scaleY,
          (197 + i * 8) * scaleX,
          (114 - i * 5) * scaleY,
        )
        ..cubicTo(
          (271 + i * 7) * scaleX,
          (110 - i * 5) * scaleY,
          (278 + i * 6) * scaleX,
          (132 - i * 7) * scaleY,
          (349 + i * 6) * scaleX,
          (38 - i * 8) * scaleY,
        );
      canvas.drawPath(path, linePaint);
    }

    final dotPaint = Paint()..style = PaintingStyle.fill;

    dotPaint.color = AppColors.heroWaveMint.withValues(alpha: 0.75);
    canvas.drawCircle(Offset(273 * scaleX, 78 * scaleY), 3.0, dotPaint);

    dotPaint.color = AppColors.heroWaveMint.withValues(alpha: 0.55);
    canvas.drawCircle(Offset(222 * scaleX, 125 * scaleY), 2.0, dotPaint);
    canvas.drawCircle(Offset(304 * scaleX, 45 * scaleY), 2.0, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
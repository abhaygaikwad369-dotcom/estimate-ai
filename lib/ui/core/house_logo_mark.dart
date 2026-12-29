import 'package:material_ui/material_ui.dart';
import 'estimate_theme.dart';

class HouseLogoMark extends StatelessWidget {
  const HouseLogoMark({super.key, this.size = 34});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _HouseLogoPainter()),
    );
  }
}

class _HouseLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final k = s / 128;
    final bg = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(28 * k));
    canvas.drawRRect(bg, Paint()..color = EstimateColors.navyBase);
    canvas.drawRRect(
      bg,
      Paint()
        ..color = EstimateColors.goldPrimary.withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * k,
    );

    final gold = Paint()
      ..shader = const LinearGradient(
        colors: [EstimateColors.goldLight, EstimateColors.goldPrimary],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6 * k
      ..strokeJoin = StrokeJoin.round;

    final roof = Path()
      ..moveTo(64 * k, 25 * k)
      ..lineTo(102 * k, 57 * k)
      ..lineTo(102 * k, 100 * k)
      ..lineTo(26 * k, 100 * k)
      ..lineTo(26 * k, 57 * k)
      ..close();
    canvas.drawPath(roof, gold);

    final fillGold = Paint()..color = EstimateColors.goldPrimary;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(42 * k, 75 * k, 10 * k, 17 * k), Radius.circular(2 * k)),
      fillGold,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(59 * k, 66 * k, 10 * k, 26 * k), Radius.circular(2 * k)),
      fillGold,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(76 * k, 57 * k, 10 * k, 35 * k), Radius.circular(2 * k)),
      Paint()..color = EstimateColors.goldLight,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

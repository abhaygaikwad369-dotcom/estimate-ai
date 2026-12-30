import 'package:material_ui/material_ui.dart';
import '../../../domain/models/interior_studio_models.dart';

/// 2D architectural concept elevation painter showing Before (raw shell)
/// vs After (styled room concept using the selected style's exact 4-color palette).
class RoomVisualiserPainter extends CustomPainter {
  const RoomVisualiserPainter({
    required this.category,
    required this.style,
    required this.showAfter,
    required this.variationIndex,
    required this.lightingMode,
    this.splitFraction = 1.0,
  });

  final InteriorCategory category;
  final InteriorStyle style;
  final bool showAfter;
  final int variationIndex; // 0 = Fluted, 1 = Arch/Minimal, 2 = Panelled
  final String lightingMode;
  final double splitFraction; // 0.0 = all Before, 1.0 = all After

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(rect, const Radius.circular(14)));

    // Always draw Before shell first
    _paintBeforeShell(canvas, size);

    // Clip After concept to splitFraction
    final afterSplit = showAfter ? splitFraction.clamp(0.0, 1.0) : 0.0;
    if (afterSplit > 0.005) {
      canvas.save();
      canvas.clipRect(Rect.fromLTWH(0, 0, size.width * afterSplit, size.height));
      _paintAfterConcept(canvas, size);
      canvas.restore();

      if (afterSplit > 0.02 && afterSplit < 0.98) {
        final x = size.width * afterSplit;
        canvas.drawLine(
          Offset(x, 0),
          Offset(x, size.height),
          Paint()
            ..color = Colors.white
            ..strokeWidth = 2.0,
        );
        canvas.drawCircle(
          Offset(x, size.height * 0.5),
          10,
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(
          Offset(x, size.height * 0.5),
          8,
          Paint()..color = Color(style.paletteHex[1]),
        );
      }
    }

    // Corner badges
    _drawBadge(
      canvas,
      Offset(10, 10),
      afterSplit < 0.05
          ? 'BEFORE · Raw Shell'
          : (afterSplit > 0.95 ? 'AFTER · ${style.label}' : 'BEFORE / AFTER'),
      Colors.black.withValues(alpha: 0.62),
    );
    _drawBadge(
      canvas,
      Offset(10, size.height - 28),
      'Concept Preview · Not Construction Drawing',
      Colors.black.withValues(alpha: 0.56),
    );

    canvas.restore();
  }

  void _paintBeforeShell(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final wallRect = Rect.fromLTWH(w * 0.12, h * 0.16, w * 0.76, h * 0.56);

    // Concrete ceiling
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h * 0.16),
      Paint()..color = const Color(0xFF9EA4AD),
    );
    // Side walls
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(w * 0.12, h * 0.16)
        ..lineTo(w * 0.12, h * 0.72)
        ..lineTo(0, h),
      Paint()..color = const Color(0xFF8C929B),
    );
    canvas.drawPath(
      Path()
        ..moveTo(w, 0)
        ..lineTo(w * 0.88, h * 0.16)
        ..lineTo(w * 0.88, h * 0.72)
        ..lineTo(w, h),
      Paint()..color = const Color(0xFF8C929B),
    );
    // Back plastered shell wall
    canvas.drawRect(wallRect, Paint()..color = const Color(0xFFB5BAC1));

    // Bare concrete floor
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.12, h * 0.72)
        ..lineTo(w * 0.88, h * 0.72)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      Paint()..color = const Color(0xFF7D828A),
    );

    // Subtle bare wire/plaster hatching + outline window
    final linePaint = Paint()
      ..color = Colors.black26
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;
    canvas.drawRect(wallRect, linePaint);
    canvas.drawRect(
      Rect.fromLTWH(w * 0.70, h * 0.25, w * 0.14, h * 0.28),
      Paint()..color = const Color(0xFFDFE6EE),
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.70, h * 0.25, w * 0.14, h * 0.28),
      linePaint,
    );
    // Bare bulb cord
    canvas.drawLine(
      Offset(w * 0.5, 0),
      Offset(w * 0.5, h * 0.20),
      Paint()
        ..color = Colors.black45
        ..strokeWidth = 1.4,
    );
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.21),
      4,
      Paint()..color = const Color(0xFFF3E9C9),
    );
  }

  void _paintAfterConcept(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final primary = Color(style.paletteHex[0]);
    final accent = Color(style.paletteHex[1]);
    final base = Color(style.paletteHex[2]);
    final secondary = Color(style.paletteHex[3]);

    final glowColor = lightingMode.contains('Daylight')
        ? const Color(0xFFE0F2FE)
        : lightingMode.contains('Gallery')
            ? Color.lerp(accent, Colors.white, 0.45)!
            : const Color(0xFFFFE4A3);

    final wallTop = h * 0.16;
    final floorTop = h * 0.72;
    final leftX = w * 0.12;
    final rightX = w * 0.88;

    // Painted side walls
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(leftX, wallTop)
        ..lineTo(leftX, floorTop)
        ..lineTo(0, h)
        ..close(),
      Paint()..color = Color.lerp(base, secondary, 0.22)!,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w, 0)
        ..lineTo(rightX, wallTop)
        ..lineTo(rightX, floorTop)
        ..lineTo(w, h)
        ..close(),
      Paint()..color = Color.lerp(base, secondary, 0.28)!,
    );

    // Back wall
    final backWall = Rect.fromLTWH(leftX, wallTop, rightX - leftX, floorTop - wallTop);
    canvas.drawRect(backWall, Paint()..color = base);

    // False ceiling & cove glow
    final ceilingPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(rightX, wallTop)
      ..lineTo(leftX, wallTop)
      ..close();
    canvas.drawPath(ceilingPath, Paint()..color = Color.lerp(base, Colors.white, 0.35)!);

    // Drop ceiling tray
    final tray = Rect.fromLTWH(w * 0.18, h * 0.04, w * 0.64, h * 0.085);
    canvas.drawRect(
      tray.inflate(3),
      Paint()
        ..color = glowColor.withValues(alpha: 0.75)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(tray, const Radius.circular(4)),
      Paint()..color = Colors.white.withValues(alpha: 0.90),
    );

    // Pendant or chandelier fixture
    canvas.drawLine(
      Offset(w * 0.5, tray.bottom),
      Offset(w * 0.5, h * 0.24),
      Paint()
        ..color = primary
        ..strokeWidth = 1.6,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.5, h * 0.255), width: 32, height: 11),
      Paint()..color = accent,
    );

    // Wall feature treatment by variationIndex
    if (variationIndex == 0) {
      // Vertical fluted slats panel
      final panelRect = Rect.fromLTWH(w * 0.20, wallTop + 6, w * 0.44, (floorTop - wallTop) * 0.85);
      canvas.drawRect(panelRect, Paint()..color = primary.withValues(alpha: 0.14));
      final slatPaint = Paint()
        ..color = secondary.withValues(alpha: 0.55)
        ..strokeWidth = 3;
      for (double x = panelRect.left + 6; x < panelRect.right - 4; x += 9) {
        canvas.drawLine(Offset(x, panelRect.top), Offset(x, panelRect.bottom), slatPaint);
      }
    } else if (variationIndex == 1) {
      // Arched recessed niche
      final arch = RRect.fromRectAndCorners(
        Rect.fromLTWH(w * 0.24, wallTop + 14, w * 0.34, (floorTop - wallTop) * 0.76),
        topLeft: const Radius.circular(60),
        topRight: const Radius.circular(60),
      );
      canvas.drawRRect(arch, Paint()..color = secondary.withValues(alpha: 0.34));
      canvas.drawRRect(
        arch,
        Paint()
          ..color = accent.withValues(alpha: 0.75)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    } else {
      // Classic wainscoting / box mouldings
      final framePaint = Paint()
        ..color = primary.withValues(alpha: 0.38)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      for (var i = 0; i < 3; i++) {
        canvas.drawRect(
          Rect.fromLTWH(w * (0.16 + i * 0.175), wallTop + 12, w * 0.145, (floorTop - wallTop) * 0.72),
          framePaint,
        );
      }
    }

    // Window with daylight wash
    final winRect = Rect.fromLTWH(w * 0.70, h * 0.25, w * 0.14, h * 0.28);
    canvas.drawRect(
      winRect,
      Paint()
        ..shader = LinearGradient(
          colors: [const Color(0xFFBAE6FD), const Color(0xFFEFF6FF)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(winRect),
    );
    canvas.drawRect(
      winRect,
      Paint()
        ..color = primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
    // Curtains
    canvas.drawRect(
      Rect.fromLTWH(winRect.left - 8, winRect.top - 4, 12, floorTop - winRect.top + 4),
      Paint()..color = secondary.withValues(alpha: 0.85),
    );
    canvas.drawRect(
      Rect.fromLTWH(winRect.right - 4, winRect.top - 4, 12, floorTop - winRect.top + 4),
      Paint()..color = secondary.withValues(alpha: 0.85),
    );

    // Flooring with perspective tile lines
    final floorPath = Path()
      ..moveTo(leftX, floorTop)
      ..lineTo(rightX, floorTop)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      floorPath,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Color.lerp(base, primary, 0.22)!,
            Color.lerp(base, primary, 0.36)!,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, floorTop, w, h - floorTop)),
    );
    final grout = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..strokeWidth = 1;
    for (var i = 1; i < 6; i++) {
      final t = i / 6.0;
      canvas.drawLine(
        Offset(leftX + (rightX - leftX) * t, floorTop),
        Offset(w * t, h),
        grout,
      );
    }
    canvas.drawLine(Offset(0, h * 0.83), Offset(w, h * 0.83), grout);
    canvas.drawLine(Offset(0, h * 0.92), Offset(w, h * 0.92), grout);

    // Skirting band
    canvas.drawRect(
      Rect.fromLTWH(leftX, floorTop - 5, rightX - leftX, 5),
      Paint()..color = primary,
    );

    // Category-aware furniture silhouette
    _paintFurnitureSilhouette(canvas, size, primary, accent, base, secondary);
  }

  void _paintFurnitureSilhouette(
    Canvas canvas,
    Size size,
    Color primary,
    Color accent,
    Color base,
    Color secondary,
  ) {
    final w = size.width;
    final h = size.height;
    final floorY = h * 0.72;

    if (category == InteriorCategory.modularKitchen) {
      // Base cabinets + countertop + upper cabinets
      canvas.drawRect(
        Rect.fromLTWH(w * 0.16, floorY - h * 0.20, w * 0.50, h * 0.20),
        Paint()..color = primary,
      );
      canvas.drawRect(
        Rect.fromLTWH(w * 0.15, floorY - h * 0.22, w * 0.52, 6),
        Paint()..color = base,
      );
      canvas.drawRect(
        Rect.fromLTWH(w * 0.16, h * 0.22, w * 0.50, h * 0.17),
        Paint()..color = secondary,
      );
      canvas.drawLine(
        Offset(w * 0.16, floorY - h * 0.28),
        Offset(w * 0.66, floorY - h * 0.28),
        Paint()
          ..color = accent
          ..strokeWidth = 2.4,
      );
      return;
    }

    if (category == InteriorCategory.masterBedroom ||
        category == InteriorCategory.guestBedroom ||
        category == InteriorCategory.kidsBedroom ||
        category == InteriorCategory.hotelInterior) {
      // Upholstered headboard & bed
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.26, floorY - h * 0.24, w * 0.34, h * 0.24),
          const Radius.circular(6),
        ),
        Paint()..color = secondary,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.23, floorY - h * 0.08, w * 0.40, h * 0.20),
          const Radius.circular(8),
        ),
        Paint()..color = primary,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.24, floorY - h * 0.06, w * 0.38, h * 0.12),
          const Radius.circular(6),
        ),
        Paint()..color = Color.lerp(base, Colors.white, 0.45)!,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.27, floorY - h * 0.11, w * 0.13, h * 0.06),
          const Radius.circular(4),
        ),
        Paint()..color = accent,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.46, floorY - h * 0.11, w * 0.13, h * 0.06),
          const Radius.circular(4),
        ),
        Paint()..color = accent,
      );
      return;
    }

    if (category == InteriorCategory.tvUnit) {
      // Wall TV screen + floating console
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.27, h * 0.31, w * 0.30, h * 0.19),
          const Radius.circular(4),
        ),
        Paint()..color = const Color(0xFF0F172A),
      );
      canvas.drawRect(
        Rect.fromLTWH(w * 0.21, floorY - h * 0.11, w * 0.42, h * 0.09),
        Paint()..color = primary,
      );
      canvas.drawRect(
        Rect.fromLTWH(w * 0.21, floorY - h * 0.02, w * 0.42, 3),
        Paint()..color = accent,
      );
      return;
    }

    if (category == InteriorCategory.poojaRoom) {
      // Carved mandir frame with warm backlit core
      final mandir = Rect.fromLTWH(w * 0.31, h * 0.24, w * 0.22, floorY - h * 0.24);
      canvas.drawRRect(
        RRect.fromRectAndRadius(mandir, const Radius.circular(18)),
        Paint()..color = accent.withValues(alpha: 0.42),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(mandir, const Radius.circular(18)),
        Paint()
          ..color = primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4,
      );
      return;
    }

    // Default: Living / Office / Commercial lounge sofa + art + rug + coffee table
    // Framed art on back wall
    final art = Rect.fromLTWH(w * 0.31, h * 0.28, w * 0.22, h * 0.18);
    canvas.drawRect(art, Paint()..color = accent.withValues(alpha: 0.28));
    canvas.drawRect(
      art,
      Paint()
        ..color = primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.drawCircle(art.center, 12, Paint()..color = secondary);

    // Rug on floor
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.18, floorY + h * 0.06)
        ..lineTo(w * 0.72, floorY + h * 0.06)
        ..lineTo(w * 0.80, h * 0.90)
        ..lineTo(w * 0.10, h * 0.90)
        ..close(),
      Paint()..color = accent.withValues(alpha: 0.24),
    );

    // Sofa
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.22, floorY - h * 0.14, w * 0.40, h * 0.18),
        const Radius.circular(8),
      ),
      Paint()..color = primary,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.24, floorY - h * 0.11, w * 0.08, h * 0.09),
        const Radius.circular(4),
      ),
      Paint()..color = accent,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.52, floorY - h * 0.11, w * 0.08, h * 0.09),
        const Radius.circular(4),
      ),
      Paint()..color = accent,
    );
    // Coffee table
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.30, floorY + h * 0.07, w * 0.24, h * 0.06),
        const Radius.circular(4),
      ),
      Paint()..color = secondary,
    );
    // Accent floor plant
    canvas.drawRect(
      Rect.fromLTWH(w * 0.72, floorY - 22, 16, 22),
      Paint()..color = primary,
    );
    canvas.drawCircle(
      Offset(w * 0.72 + 8, floorY - 34),
      15,
      Paint()..color = const Color(0xFF4D7C5D),
    );
  }

  void _drawBadge(Canvas canvas, Offset offset, String label, Color bg) {
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final box = Rect.fromLTWH(offset.dx, offset.dy, tp.width + 14, tp.height + 6);
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(8)),
      Paint()..color = bg,
    );
    tp.paint(canvas, Offset(offset.dx + 7, offset.dy + 3));
  }

  @override
  bool shouldRepaint(covariant RoomVisualiserPainter oldDelegate) =>
      oldDelegate.category != category ||
      oldDelegate.style != style ||
      oldDelegate.showAfter != showAfter ||
      oldDelegate.variationIndex != variationIndex ||
      oldDelegate.lightingMode != lightingMode ||
      oldDelegate.splitFraction != splitFraction;
}

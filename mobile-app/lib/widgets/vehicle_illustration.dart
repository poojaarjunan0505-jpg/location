import 'package:material_ui/material_ui.dart';

import '../models/vehicle.dart';

/// Renders distinct, crisp vehicle graphics for Bus, Lorry, Car, Van, and Bike
/// without needing external image assets.
class VehicleIllustration extends StatelessWidget {
  const VehicleIllustration({
    super.key,
    required this.type,
    required this.bodyColor,
    required this.statusColor,
    this.width = 88,
    this.height = 50,
  });

  final VehicleType type;
  final Color bodyColor;
  final Color statusColor;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(width, height),
            painter: _VehiclePainter(type: type, color: bodyColor),
          ),
          Positioned(
            right: 2,
            top: 2,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: statusColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VehiclePainter extends CustomPainter {
  _VehiclePainter({required this.type, required this.color});

  final VehicleType type;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.14)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.5, h * 0.87), width: w * 0.82, height: 6),
      shadowPaint,
    );

    final bodyPaint = Paint()..color = color;
    final shadePaint = Paint()..color = Color.lerp(color, Colors.black, 0.22)!;
    final glassPaint = Paint()..color = const Color(0xFFD5EAF8);
    final wheelPaint = Paint()..color = const Color(0xFF262626);
    final rimPaint = Paint()..color = const Color(0xFFDADADA);
    final lightPaint = Paint()..color = const Color(0xFFFFF59D);

    void drawWheel(double cx, double cy, double r) {
      canvas.drawCircle(Offset(cx, cy), r, wheelPaint);
      canvas.drawCircle(Offset(cx, cy), r * 0.45, rimPaint);
    }

    switch (type) {
      case VehicleType.bus:
        final body = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.08, h * 0.20, w * 0.84, h * 0.58),
          const Radius.circular(7),
        );
        canvas.drawRRect(body, bodyPaint);
        canvas.drawRect(Rect.fromLTWH(w * 0.08, h * 0.62, w * 0.84, h * 0.10), shadePaint);
        for (var i = 0; i < 4; i++) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(w * (0.14 + i * 0.18), h * 0.28, w * 0.14, h * 0.23),
              const Radius.circular(2),
            ),
            glassPaint,
          );
        }
        canvas.drawCircle(Offset(w * 0.89, h * 0.66), 2.5, lightPaint);
        drawWheel(w * 0.25, h * 0.78, h * 0.13);
        drawWheel(w * 0.73, h * 0.78, h * 0.13);
        break;

      case VehicleType.lorry:
        // Cargo container
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.06, h * 0.18, w * 0.54, h * 0.56),
            const Radius.circular(4),
          ),
          Paint()..color = const Color(0xFFECEFF1),
        );
        canvas.drawRect(
          Rect.fromLTWH(w * 0.06, h * 0.18, w * 0.54, h * 0.11),
          bodyPaint,
        );
        // Cabin
        final cabin = Path()
          ..moveTo(w * 0.61, h * 0.30)
          ..lineTo(w * 0.80, h * 0.30)
          ..lineTo(w * 0.90, h * 0.50)
          ..lineTo(w * 0.90, h * 0.74)
          ..lineTo(w * 0.61, h * 0.74)
          ..close();
        canvas.drawPath(cabin, bodyPaint);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.66, h * 0.36, w * 0.16, h * 0.17),
            const Radius.circular(2),
          ),
          glassPaint,
        );
        canvas.drawRect(Rect.fromLTWH(w * 0.06, h * 0.70, w * 0.84, h * 0.07), shadePaint);
        canvas.drawCircle(Offset(w * 0.88, h * 0.64), 2.3, lightPaint);
        drawWheel(w * 0.22, h * 0.78, h * 0.125);
        drawWheel(w * 0.45, h * 0.78, h * 0.125);
        drawWheel(w * 0.76, h * 0.78, h * 0.125);
        break;

      case VehicleType.van:
        final van = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.10, h * 0.24, w * 0.78, h * 0.52),
          const Radius.circular(8),
        );
        canvas.drawRRect(van, bodyPaint);
        canvas.drawRect(Rect.fromLTWH(w * 0.10, h * 0.58, w * 0.78, h * 0.10), shadePaint);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.16, h * 0.32, w * 0.24, h * 0.19),
            const Radius.circular(2),
          ),
          glassPaint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.44, h * 0.32, w * 0.20, h * 0.19),
            const Radius.circular(2),
          ),
          glassPaint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.68, h * 0.32, w * 0.15, h * 0.19),
            const Radius.circular(2),
          ),
          glassPaint,
        );
        canvas.drawCircle(Offset(w * 0.85, h * 0.63), 2.3, lightPaint);
        drawWheel(w * 0.27, h * 0.77, h * 0.13);
        drawWheel(w * 0.73, h * 0.77, h * 0.13);
        break;

      case VehicleType.bike:
        final frame = Paint()
          ..color = color
          ..strokeWidth = 4.5
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;
        drawWheel(w * 0.27, h * 0.70, h * 0.18);
        drawWheel(w * 0.72, h * 0.70, h * 0.18);
        canvas.drawLine(Offset(w * 0.27, h * 0.70), Offset(w * 0.46, h * 0.48), frame);
        canvas.drawLine(Offset(w * 0.46, h * 0.48), Offset(w * 0.64, h * 0.48), frame);
        canvas.drawLine(Offset(w * 0.62, h * 0.38), Offset(w * 0.72, h * 0.70), frame);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.32, h * 0.40, w * 0.24, h * 0.11),
            const Radius.circular(5),
          ),
          shadePaint,
        );
        canvas.drawCircle(Offset(w * 0.69, h * 0.42), 3, lightPaint);
        break;

      case VehicleType.car:
        // Lower body
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.08, h * 0.46, w * 0.84, h * 0.28),
            const Radius.circular(9),
          ),
          bodyPaint,
        );
        // Cabin roof
        final roof = Path()
          ..moveTo(w * 0.23, h * 0.48)
          ..lineTo(w * 0.35, h * 0.24)
          ..lineTo(w * 0.64, h * 0.24)
          ..lineTo(w * 0.77, h * 0.48)
          ..close();
        canvas.drawPath(roof, bodyPaint);
        // Windows
        final win = Path()
          ..moveTo(w * 0.28, h * 0.46)
          ..lineTo(w * 0.37, h * 0.29)
          ..lineTo(w * 0.49, h * 0.29)
          ..lineTo(w * 0.49, h * 0.46)
          ..close();
        canvas.drawPath(win, glassPaint);
        final win2 = Path()
          ..moveTo(w * 0.52, h * 0.29)
          ..lineTo(w * 0.62, h * 0.29)
          ..lineTo(w * 0.72, h * 0.46)
          ..lineTo(w * 0.52, h * 0.46)
          ..close();
        canvas.drawPath(win2, glassPaint);
        canvas.drawRect(Rect.fromLTWH(w * 0.10, h * 0.64, w * 0.80, h * 0.06), shadePaint);
        canvas.drawCircle(Offset(w * 0.87, h * 0.58), 2.5, lightPaint);
        drawWheel(w * 0.26, h * 0.74, h * 0.14);
        drawWheel(w * 0.74, h * 0.74, h * 0.14);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _VehiclePainter oldDelegate) =>
      oldDelegate.type != type || oldDelegate.color != color;
}

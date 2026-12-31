import 'package:material_ui/material_ui.dart';

/// Professional PickupSafe vector logo combining a safety shield,
/// a location pin, and a school building, paired with the official tagline.
class PickupSafeLogo extends StatelessWidget {
  const PickupSafeLogo({
    super.key,
    this.size = 64,
    this.showTagline = true,
    this.onDark = true,
  });

  final double size;
  final bool showTagline;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final titleColor = onDark ? Colors.white : const Color(0xFF0A1931);
    final subtitleColor =
        onDark ? Colors.white70 : const Color(0xFF144272);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: CustomPaint(painter: _PickupSafeLogoPainter()),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              RichText(
                text: TextSpan(
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                  ),
                  children: [
                    TextSpan(text: 'Pickup', style: TextStyle(color: titleColor)),
                    const TextSpan(
                      text: 'Safe',
                      style: TextStyle(color: Color(0xFF19E2D1)),
                    ),
                  ],
                ),
              ),
              if (showTagline) ...[
                const SizedBox(height: 2),
                Text(
                  'Every Journey, Every Child, Every Time',
                  style: textTheme.labelSmall?.copyWith(
                    color: subtitleColor,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _PickupSafeLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Outer Safety Shield with Navy -> Electric Blue -> Turquoise gradient
    final shieldPath = Path()
      ..moveTo(w * 0.50, h * 0.04)
      ..lineTo(w * 0.90, h * 0.18)
      ..quadraticBezierTo(w * 0.90, h * 0.64, w * 0.50, h * 0.96)
      ..quadraticBezierTo(w * 0.10, h * 0.64, w * 0.10, h * 0.18)
      ..close();

    final shieldPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF0A1931),
          Color(0xFF1E88FF),
          Color(0xFF19E2D1),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(shieldPath, shieldPaint);

    // Subtle crisp white border around the shield
    canvas.drawPath(
      shieldPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.04
        ..color = Colors.white.withValues(alpha: 0.85),
    );

    // 2. Location Pin centered inside the shield
    final pinCenter = Offset(w * 0.50, h * 0.42);
    final pinRadius = w * 0.22;
    final pinPath = Path()
      ..addOval(Rect.fromCircle(center: pinCenter, radius: pinRadius))
      ..moveTo(pinCenter.dx - pinRadius * 0.72, pinCenter.dy + pinRadius * 0.55)
      ..quadraticBezierTo(
        w * 0.50,
        h * 0.82,
        w * 0.50,
        h * 0.82,
      )
      ..quadraticBezierTo(
        w * 0.50,
        h * 0.82,
        pinCenter.dx + pinRadius * 0.72,
        pinCenter.dy + pinRadius * 0.55,
      )
      ..close();

    canvas.drawPath(pinPath, Paint()..color = Colors.white);

    // 3. Minimalist School Building inside the pin head
    final schoolColor = Paint()..color = const Color(0xFF0A1931);
    final roofPath = Path()
      ..moveTo(w * 0.50, h * 0.28)
      ..lineTo(w * 0.65, h * 0.37)
      ..lineTo(w * 0.35, h * 0.37)
      ..close();
    canvas.drawPath(roofPath, schoolColor);

    // School body rectangle
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * 0.38, h * 0.37, w * 0.62, h * 0.52),
        Radius.circular(w * 0.02),
      ),
      schoolColor,
    );

    // School doorway in turquoise
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * 0.46, h * 0.43, w * 0.54, h * 0.52),
        Radius.circular(w * 0.015),
      ),
      Paint()..color = const Color(0xFF19E2D1),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

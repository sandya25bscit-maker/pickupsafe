import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

/// Animated 3D-inspired background featuring floating glass elements,
/// layered geometric shapes, subtle radial lighting, depth shadows,
/// and drifting particles in navy blue, electric blue, turquoise, and white.
class Background3D extends StatefulWidget {
  const Background3D({super.key, required this.child});

  final Widget child;

  static const Color navyBlue = Color(0xFF0A1931);
  static const Color electricBlue = Color(0xFF1E88FF);
  static const Color turquoise = Color(0xFF19E2D1);
  static const Color crispWhite = Color(0xFFFFFFFF);

  @override
  State<Background3D> createState() => _Background3DState();
}

class _Background3DState extends State<Background3D>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Base deep navy-to-electric-blue gradient
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? const [
                      Color(0xFF061021),
                      Background3D.navyBlue,
                      Color(0xFF0D2B52),
                    ]
                  : const [
                      Color(0xFF0F2C59),
                      Color(0xFF144272),
                      Color(0xFF1B5E8C),
                    ],
            ),
          ),
        ),
        // Subtle radial ambient lighting blobs + layered geometry + particles
        AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = _controller.value * 2 * math.pi;
            return CustomPaint(
              painter: _DepthGeometryPainter(progress: t),
              child: const SizedBox.expand(),
            );
          },
        ),
        // Floating 3D glass elements with depth shadows
        AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = _controller.value * 2 * math.pi;
            return IgnorePointer(
              child: Stack(
                children: [
                  Positioned(
                    top: 60 + math.sin(t) * 14,
                    right: -28 + math.cos(t) * 10,
                    child: _FloatingGlassTile(
                      width: 150,
                      height: 150,
                      angle: 0.24 + math.sin(t) * 0.05,
                      borderColor: Background3D.turquoise.withValues(alpha: 0.45),
                      tint: Background3D.electricBlue.withValues(alpha: 0.16),
                    ),
                  ),
                  Positioned(
                    top: 260 + math.cos(t + 1.2) * 18,
                    left: -36 + math.sin(t) * 12,
                    child: _FloatingGlassTile(
                      width: 120,
                      height: 120,
                      angle: -0.32 + math.cos(t) * 0.06,
                      borderColor: Background3D.crispWhite.withValues(alpha: 0.35),
                      tint: Background3D.turquoise.withValues(alpha: 0.14),
                    ),
                  ),
                  Positioned(
                    bottom: 120 + math.sin(t + 2.4) * 16,
                    right: 24 + math.cos(t + 0.8) * 14,
                    child: _FloatingGlassTile(
                      width: 96,
                      height: 96,
                      angle: 0.48 - math.sin(t) * 0.08,
                      borderColor:
                          Background3D.electricBlue.withValues(alpha: 0.45),
                      tint: Background3D.crispWhite.withValues(alpha: 0.10),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        // Foreground screen content
        widget.child,
      ],
    );
  }
}

class _FloatingGlassTile extends StatelessWidget {
  const _FloatingGlassTile({
    required this.width,
    required this.height,
    required this.angle,
    required this.borderColor,
    required this.tint,
  });

  final double width;
  final double height;
  final double angle;
  final Color borderColor;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.0015)
        ..rotateX(angle * 0.4)
        ..rotateY(-angle * 0.6)
        ..rotateZ(angle),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Background3D.crispWhite.withValues(alpha: 0.22),
                  tint,
                ],
              ),
              border: Border.all(color: borderColor, width: 1.4),
              boxShadow: [
                BoxShadow(
                  color: Background3D.navyBlue.withValues(alpha: 0.45),
                  blurRadius: 24,
                  offset: const Offset(0, 14),
                ),
                BoxShadow(
                  color: Background3D.turquoise.withValues(alpha: 0.12),
                  blurRadius: 18,
                  spreadRadius: -4,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DepthGeometryPainter extends CustomPainter {
  _DepthGeometryPainter({required this.progress});

  final double progress;

  static final List<_Particle> _particles = List.generate(28, (i) {
    final seed = i * 1.6180339;
    return _Particle(
      x: (math.sin(seed * 12.9898) * 43758.5453).abs() % 1.0,
      y: (math.sin(seed * 78.233) * 43758.5453).abs() % 1.0,
      radius: 1.4 + (i % 4) * 1.1,
      speed: 0.5 + (i % 5) * 0.25,
      useTurquoise: i % 3 == 0,
      useWhite: i % 5 == 0,
    );
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Subtle radial lighting orbs
    final orb1Center = Offset(
      size.width * 0.2 + math.sin(progress) * 28,
      size.height * 0.18 + math.cos(progress) * 22,
    );
    canvas.drawCircle(
      orb1Center,
      size.width * 0.45,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Background3D.electricBlue.withValues(alpha: 0.30),
            Background3D.electricBlue.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: orb1Center, radius: size.width * 0.45)),
    );

    final orb2Center = Offset(
      size.width * 0.85 + math.cos(progress) * 24,
      size.height * 0.72 + math.sin(progress) * 26,
    );
    canvas.drawCircle(
      orb2Center,
      size.width * 0.42,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Background3D.turquoise.withValues(alpha: 0.24),
            Background3D.turquoise.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: orb2Center, radius: size.width * 0.42)),
    );

    // 2. Layered geometric rings for depth
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Background3D.crispWhite.withValues(alpha: 0.08);
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.45),
      size.width * 0.38 + math.sin(progress) * 8,
      ringPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.45),
      size.width * 0.56 + math.cos(progress) * 10,
      ringPaint..color = Background3D.turquoise.withValues(alpha: 0.10),
    );

    // 3. Animated drifting particles
    for (final p in _particles) {
      final dx = (p.x * size.width + math.sin(progress * p.speed + p.y * 6) * 18) %
          size.width;
      final dy = (p.y * size.height - (progress / (2 * math.pi)) * 60 * p.speed) %
          size.height;
      final color = p.useWhite
          ? Background3D.crispWhite.withValues(alpha: 0.55)
          : p.useTurquoise
              ? Background3D.turquoise.withValues(alpha: 0.55)
              : Background3D.electricBlue.withValues(alpha: 0.50);
      canvas.drawCircle(
        Offset(dx < 0 ? dx + size.width : dx, dy < 0 ? dy + size.height : dy),
        p.radius,
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DepthGeometryPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _Particle {
  const _Particle({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.useTurquoise,
    required this.useWhite,
  });

  final double x;
  final double y;
  final double radius;
  final double speed;
  final bool useTurquoise;
  final bool useWhite;
}

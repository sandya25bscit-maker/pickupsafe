import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../widgets/background_3d.dart';
import '../widgets/pickupsafe_logo.dart';

/// Animated splash screen displaying the PickupSafe logo with a glowing
/// location pulse over the 3D glass background.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final AnimationController _pulseController;
  Timer? _autoTimer;

  @override
  void initState() {
    super.initState();
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();

    _autoTimer = Timer(const Duration(milliseconds: 2600), _finish);
  }

  void _finish() {
    _autoTimer?.cancel();
    if (mounted) {
      widget.onFinished();
    }
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _introController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fade = CurvedAnimation(
      parent: _introController,
      curve: Curves.easeOut,
    );
    final scale = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _introController, curve: Curves.easeOutBack),
    );

    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _finish,
        child: Background3D(
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Glowing location pulse rings + logo
                    SizedBox(
                      width: 220,
                      height: 220,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          AnimatedBuilder(
                            animation: _pulseController,
                            builder: (context, _) {
                              final p = _pulseController.value;
                              return Stack(
                                alignment: Alignment.center,
                                children: [
                                  _GlowRing(
                                    size: 110 + p * 95,
                                    opacity: (1.0 - p) * 0.45,
                                    color: Background3D.turquoise,
                                  ),
                                  _GlowRing(
                                    size: 90 + ((p + 0.5) % 1.0) * 95,
                                    opacity:
                                        (1.0 - ((p + 0.5) % 1.0)) * 0.35,
                                    color: Background3D.electricBlue,
                                  ),
                                ],
                              );
                            },
                          ),
                          ScaleTransition(
                            scale: scale,
                            child: FadeTransition(
                              opacity: fade,
                              child: Container(
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Background3D.navyBlue
                                      .withValues(alpha: 0.55),
                                  border: Border.all(
                                    color: Background3D.turquoise
                                        .withValues(alpha: 0.6),
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Background3D.turquoise
                                          .withValues(alpha: 0.35),
                                      blurRadius: 28,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: const PickupSafeLogo(
                                  size: 72,
                                  showTagline: false,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    FadeTransition(
                      opacity: fade,
                      child: Column(
                        children: [
                          const Text(
                            'PickupSafe',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Every Journey, Every Child, Every Time',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                    FadeTransition(
                      opacity: fade,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.location_on,
                            size: 16,
                            color: Background3D.turquoise,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Securing school routes...',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.72),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlowRing extends StatelessWidget {
  const _GlowRing({
    required this.size,
    required this.opacity,
    required this.color,
  });

  final double size;
  final double opacity;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: color.withValues(alpha: opacity),
          width: 2.2,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: opacity * 0.5),
            blurRadius: 16,
            spreadRadius: 1,
          ),
        ],
      ),
    );
  }
}

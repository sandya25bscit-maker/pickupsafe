import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Interactive GPS-based vehicle tracking screen for authorized parents
/// and school administrators during an active journey.
class LiveTrackingScreen extends StatefulWidget {
  const LiveTrackingScreen({super.key});

  @override
  State<LiveTrackingScreen> createState() => _LiveTrackingScreenState();
}

class _LiveTrackingScreenState extends State<LiveTrackingScreen> {
  Timer? _gpsTimer;
  bool _isTracking = true;
  double _progress = 0.25; // 0.0 (School) -> 1.0 (Final Stop)

  static const _stops = <Map<String, dynamic>>[
    {'name': 'School Main Gate', 'x': 0.14, 'y': 0.78},
    {'name': 'City Mall Junction', 'x': 0.36, 'y': 0.56},
    {'name': 'Green Park Stop', 'x': 0.62, 'y': 0.42},
    {'name': 'Sunrise Apartments', 'x': 0.84, 'y': 0.22},
  ];

  @override
  void initState() {
    super.initState();
    _startGpsStream();
  }

  void _startGpsStream() {
    _gpsTimer?.cancel();
    _gpsTimer = Timer.periodic(const Duration(milliseconds: 900), (_) {
      if (!mounted || !_isTracking) return;
      setState(() {
        _progress += 0.03;
        if (_progress > 1.0) _progress = 0.0;
      });
    });
  }

  @override
  void dispose() {
    _gpsTimer?.cancel();
    super.dispose();
  }

  double get _lat => 11.0168 + _progress * 0.0245;
  double get _lng => 76.9558 + _progress * 0.0312;

  String get _nextStop {
    if (_progress < 0.33) return 'City Mall Junction';
    if (_progress < 0.66) return 'Green Park Stop';
    if (_progress < 0.95) return 'Sunrise Apartments';
    return 'Journey Completed';
  }

  int get _etaMinutes => math.max(1, ((1.0 - _progress) * 18).round());

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live GPS Vehicle Tracking'),
        actions: [
          IconButton(
            tooltip: _isTracking ? 'Pause GPS' : 'Resume GPS',
            icon: Icon(_isTracking ? Icons.pause_circle : Icons.play_circle),
            onPressed: () => setState(() => _isTracking = !_isTracking),
          ),
        ],
      ),
      body: Column(
        children: [
          // Interactive zoomable / pannable route map
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: InteractiveViewer(
                  minScale: 1.0,
                  maxScale: 3.0,
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF0A1931),
                          Color(0xFF102A4C),
                          Color(0xFF134E6F),
                        ],
                      ),
                    ),
                    child: CustomPaint(
                      painter: _RouteMapPainter(
                        progress: _progress,
                        stops: _stops,
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Live telemetry card
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: colors.primaryContainer,
                          foregroundColor: colors.onPrimaryContainer,
                          child: const Icon(Icons.directions_bus),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'School Bus #12 • TN-37-PS-2048',
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Driver: Suresh Kumar • Route 1 (North Gate)',
                                style: textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Chip(
                          avatar: Icon(
                            Icons.gps_fixed,
                            size: 16,
                            color: _isTracking ? Colors.green : Colors.orange,
                          ),
                          label: Text(_isTracking ? 'LIVE' : 'PAUSED'),
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _Telemetry(
                          label: 'Next Stop',
                          value: _nextStop,
                        ),
                        _Telemetry(
                          label: 'ETA',
                          value: '$_etaMinutes min',
                        ),
                        _Telemetry(
                          label: 'GPS',
                          value:
                              '${_lat.toStringAsFixed(4)}, ${_lng.toStringAsFixed(4)}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Telemetry extends StatelessWidget {
  const _Telemetry({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textTheme.labelSmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _RouteMapPainter extends CustomPainter {
  _RouteMapPainter({required this.progress, required this.stops});

  final double progress;
  final List<Map<String, dynamic>> stops;

  @override
  void paint(Canvas canvas, Size size) {
    // Subtle map grid
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 36) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += 36) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Route path
    final routePath = Path();
    for (int i = 0; i < stops.length; i++) {
      final p = Offset(
        (stops[i]['x'] as double) * size.width,
        (stops[i]['y'] as double) * size.height,
      );
      if (i == 0) {
        routePath.moveTo(p.dx, p.dy);
      } else {
        routePath.lineTo(p.dx, p.dy);
      }
    }
    canvas.drawPath(
      routePath,
      Paint()
        ..color = const Color(0xFF19E2D1).withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );

    // Draw stop pins
    for (final stop in stops) {
      final p = Offset(
        (stop['x'] as double) * size.width,
        (stop['y'] as double) * size.height,
      );
      canvas.drawCircle(p, 8, Paint()..color = Colors.white);
      canvas.drawCircle(p, 4.5, Paint()..color = const Color(0xFF0A1931));
      final tp = TextPainter(
        text: TextSpan(
          text: stop['name'] as String,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(p.dx + 10, p.dy - 8));
    }

    // Interpolate live vehicle position
    final segCount = stops.length - 1;
    final scaled = (progress * segCount).clamp(0.0, segCount.toDouble());
    final idx = scaled.floor().clamp(0, segCount - 1);
    final localT = scaled - idx;
    final a = stops[idx];
    final b = stops[idx + 1];
    final busPos = Offset(
      ((a['x'] as double) + ((b['x'] as double) - (a['x'] as double)) * localT) *
          size.width,
      ((a['y'] as double) + ((b['y'] as double) - (a['y'] as double)) * localT) *
          size.height,
    );

    // Glowing pulse halo around bus
    canvas.drawCircle(
      busPos,
      20,
      Paint()..color = const Color(0xFF19E2D1).withValues(alpha: 0.25),
    );
    canvas.drawCircle(busPos, 11, Paint()..color = const Color(0xFF1E88FF));
    canvas.drawCircle(
      busPos,
      11,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(covariant _RouteMapPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

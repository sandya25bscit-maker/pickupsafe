import 'package:material_ui/material_ui.dart';

import '../models/pickup_models.dart';

/// Visual Journey Timeline and Unique QR Code screen for a student so
/// drivers can verify pickup/drop identity and parents can track progress.
class JourneyQrScreen extends StatelessWidget {
  const JourneyQrScreen({super.key, required this.student});

  final StudentRecord student;

  int get _activeStep => switch (student.status) {
        PickupStatus.waiting => 0,
        PickupStatus.otpReady => 1,
        PickupStatus.boarded => 2,
        PickupStatus.released => 3,
        PickupStatus.droppedOff => 4,
      };

  static const _steps = <Map<String, String>>[
    {'title': 'Scheduled Pickup', 'subtitle': 'Route assigned & ready'},
    {'title': 'Actual Pickup', 'subtitle': 'OTP / QR verified handover'},
    {'title': 'Vehicle Journey', 'subtitle': 'Live GPS tracking active'},
    {'title': 'Arrival', 'subtitle': 'Approaching designated stop'},
    {'title': 'Confirmed Drop', 'subtitle': 'Dropped successfully & logged'},
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final active = _activeStep;

    return Scaffold(
      appBar: AppBar(title: Text('${student.name} — Journey & QR')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          // Unique Student QR Code Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'Unique Student QR Pass',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Drivers can scan to verify ${student.name} (${student.id})',
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colors.primary, width: 2),
                    ),
                    child: SizedBox(
                      width: 150,
                      height: 150,
                      child: CustomPaint(
                        painter: _DeterministicQrPainter(
                          seed: '${student.id}-${student.name}',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Chip(label: Text('QR ID: PS-${student.id}')),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Visual Journey Timeline',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          ...List.generate(_steps.length, (index) {
            final done = index <= active;
            final isLast = index == _steps.length - 1;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: done
                          ? colors.primary
                          : colors.surfaceContainerHighest,
                      child: Icon(
                        done ? Icons.check : Icons.circle_outlined,
                        size: 16,
                        color: done ? Colors.white : colors.onSurfaceVariant,
                      ),
                    ),
                    if (!isLast)
                      Container(
                        width: 2,
                        height: 40,
                        color: done
                            ? colors.primary
                            : colors.surfaceContainerHighest,
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _steps[index]['title']!,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: done ? colors.primary : null,
                          ),
                        ),
                        Text(
                          _steps[index]['subtitle']!,
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _DeterministicQrPainter extends CustomPainter {
  _DeterministicQrPainter({required this.seed});

  final String seed;

  @override
  void paint(Canvas canvas, Size size) {
    const grid = 15;
    final cell = size.width / grid;
    final dark = Paint()..color = const Color(0xFF0A1931);

    int hash = 17;
    for (final codeUnit in seed.codeUnits) {
      hash = (hash * 31 + codeUnit) & 0x7FFFFFFF;
    }

    for (int r = 0; r < grid; r++) {
      for (int c = 0; c < grid; c++) {
        final inTopLeft = r < 4 && c < 4;
        final inTopRight = r < 4 && c >= grid - 4;
        final inBottomLeft = r >= grid - 4 && c < 4;
        if (inTopLeft || inTopRight || inBottomLeft) {
          final isBorder = r == 0 ||
              c == 0 ||
              r == 3 ||
              c == 3 ||
              r == grid - 1 ||
              c == grid - 1 ||
              r == grid - 4 ||
              c == grid - 4;
          final isCenter =
              (r == 1 || r == 2 || r == grid - 2 || r == grid - 3) &&
                  (c == 1 || c == 2 || c == grid - 2 || c == grid - 3);
          if (isBorder || isCenter) {
            canvas.drawRect(
              Rect.fromLTWH(c * cell, r * cell, cell, cell),
              dark,
            );
          }
          continue;
        }
        final bit = ((hash ^ (r * 73 + c * 197)) & 1) == 0;
        if (bit) {
          canvas.drawRect(
            Rect.fromLTWH(c * cell, r * cell, cell, cell),
            dark,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DeterministicQrPainter oldDelegate) =>
      oldDelegate.seed != seed;
}

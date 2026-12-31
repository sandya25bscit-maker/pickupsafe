import 'package:material_ui/material_ui.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          Text(
            'Rainwater Harvesting Guide',
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Quick reference for estimating roof rainwater collection offline.',
            style: textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          const _GuideCard(
            icon: Icons.functions,
            title: 'Calculation Formula',
            body:
                'Harvested Water (L) = Roof Area (m²) × Rainfall (mm) × Runoff Coefficient.',
          ),
          const SizedBox(height: 12),
          const _GuideCard(
            icon: Icons.layers_outlined,
            title: 'Common Runoff Coefficients',
            body:
                '• Metal / Tile Roof: 0.90\n• Concrete Roof: 0.85\n• Asphalt Shingles: 0.75\n• Gravel / Flat Roof: 0.65',
          ),
          const SizedBox(height: 12),
          const _GuideCard(
            icon: Icons.offline_pin_outlined,
            title: 'Offline-First Storage',
            body:
                'All saved estimates are stored locally on your device using SharedPreferences. No account or internet connection is required.',
          ),
          const SizedBox(height: 12),
          const _GuideCard(
            icon: Icons.dark_mode_outlined,
            title: 'Light & Dark Theme',
            body:
                'Tap the sun/moon icon in the top bar at any time to switch between Material 3 light and dark modes.',
          ),
        ],
      ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: colors.primaryContainer,
              foregroundColor: colors.onPrimaryContainer,
              child: Icon(icon),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    body,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

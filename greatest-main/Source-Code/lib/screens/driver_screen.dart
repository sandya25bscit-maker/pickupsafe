import 'package:material_ui/material_ui.dart';

import '../models/pickup_models.dart';
import '../providers/pickup_safe_provider.dart';

class DriverScreen extends StatelessWidget {
  const DriverScreen({super.key, required this.provider});

  final PickupSafeProvider provider;

  void _showOtpDialog(
    BuildContext context,
    StudentRecord student,
    PickupStatus targetStatus,
  ) {
    final controller = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Verify OTP — ${student.name}'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          maxLength: 4,
          decoration: const InputDecoration(
            labelText: 'Enter 4-digit Parent OTP',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final ok = provider.verifyOtpAndUpdate(
                student.id,
                controller.text,
                targetStatus,
                actorRole: 'Driver',
              );
              Navigator.of(dialogContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    ok
                        ? '${student.name} marked as ${targetStatus.label}'
                        : 'Invalid OTP. Please check with the parent.',
                  ),
                ),
              );
            },
            child: const Text('Verify & Update'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Card(
            color: colors.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.directions_bus,
                      size: 32, color: colors.onPrimaryContainer),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Driver Route Console',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                        Text(
                          'Verify OTP before boarding or safe drop-off.',
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          ...provider.students.map(
            (student) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  student.name,
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${student.busRoute} • ${student.stopName}',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Chip(label: Text(student.status.label)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton.tonalIcon(
                            onPressed: () => provider.updateStatus(
                              student.id,
                              PickupStatus.boarded,
                              actorRole: 'Driver',
                              note: 'Boarded school bus',
                            ),
                            icon: const Icon(Icons.directions_bus_outlined),
                            label: const Text('Mark On Bus'),
                          ),
                          FilledButton.icon(
                            onPressed: () => _showOtpDialog(
                              context,
                              student,
                              PickupStatus.droppedOff,
                            ),
                            icon: const Icon(Icons.verified_outlined),
                            label: const Text('Verify OTP & Drop'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

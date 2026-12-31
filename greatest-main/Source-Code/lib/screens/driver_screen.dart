import 'package:material_ui/material_ui.dart';

import '../models/pickup_models.dart';
import '../providers/pickup_safe_provider.dart';

/// Dedicated Driver Dashboard displaying vehicle information, route status,
/// assigned students, pickup status, and OTP-verified drop status.
class DriverScreen extends StatefulWidget {
  const DriverScreen({super.key, required this.provider});

  final PickupSafeProvider provider;

  @override
  State<DriverScreen> createState() => _DriverScreenState();
}

class _DriverScreenState extends State<DriverScreen> {
  String _routeStatus = 'On Schedule';

  static const _approvedCollectors = <Map<String, String>>[
    {'name': 'Rajesh Sharma', 'relationship': 'Grandfather'},
    {'name': 'Lakshmi Devi', 'relationship': 'Aunt'},
    {'name': 'Authorized Guardian', 'relationship': 'Guardian'},
  ];

  void _showCollectorHandoverDialog(
    BuildContext context,
    StudentRecord student,
  ) {
    final otpCtrl = TextEditingController();
    Map<String, String> selected = _approvedCollectors.first;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Authorized Collector — ${student.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<Map<String, String>>(
                initialValue: selected,
                decoration: const InputDecoration(
                  labelText: 'Select Approved Collector',
                  prefixIcon: Icon(Icons.badge_outlined),
                  border: OutlineInputBorder(),
                ),
                items: _approvedCollectors
                    .map(
                      (c) => DropdownMenuItem(
                        value: c,
                        child: Text('${c['name']} (${c['relationship']})'),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setDialogState(() => selected = v);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: otpCtrl,
                keyboardType: TextInputType.number,
                maxLength: 4,
                decoration: const InputDecoration(
                  labelText: 'Verify 4-digit Collector OTP',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final ok = widget.provider.verifyOtpAndUpdate(
                  student.id,
                  otpCtrl.text,
                  PickupStatus.droppedOff,
                  actorRole:
                      'Driver (Collector: ${selected['name']} - ${selected['relationship']})',
                );
                Navigator.of(dialogContext).pop();
                if (ok) {
                  widget.provider.updateStatus(
                    student.id,
                    PickupStatus.droppedOff,
                    actorRole: 'System Notify',
                    note:
                        'Handed to ${selected['name']} (${selected['relationship']}) • Verified. Parent & Class Teacher notified.',
                  );
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      ok
                          ? 'Verified ${selected['name']} (${selected['relationship']}). Parent & Class Teacher notified.'
                          : 'Invalid OTP. Collector handover blocked.',
                    ),
                  ),
                );
              },
              child: const Text('Verify & Notify'),
            ),
          ],
        ),
      ),
    );
  }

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
              final ok = widget.provider.verifyOtpAndUpdate(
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

  String _dropLabel(PickupStatus status) => switch (status) {
        PickupStatus.droppedOff => 'Dropped Safely',
        PickupStatus.boarded => 'In Transit',
        _ => 'Pending',
      };

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          // Vehicle Information & Route Status card
          Card(
            color: colors.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.directions_bus,
                        size: 32,
                        color: colors.onPrimaryContainer,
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
                                color: colors.onPrimaryContainer,
                              ),
                            ),
                            Text(
                              'Route 1 • North Gate • Capacity: 32 Seats',
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.onPrimaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: ['On Schedule', 'En Route', 'Completed'].map(
                      (status) => ChoiceChip(
                        label: Text(status),
                        selected: _routeStatus == status,
                        onSelected: (_) =>
                            setState(() => _routeStatus = status),
                      ),
                    ).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          // Prominent Emergency SOS button for drivers
          FilledButton.icon(
            onPressed: () {
              showDialog<void>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: const Row(
                    children: [
                      Icon(Icons.emergency, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Trigger Emergency SOS?'),
                    ],
                  ),
                  content: const Text(
                    'This will immediately notify School Administrators and emergency contacts with Driver identity (Suresh Kumar), Bus #12 (TN-37-PS-2048), and current GPS location (11.0284, 76.9712).',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        Navigator.of(dialogContext).pop();
                        if (widget.provider.students.isNotEmpty) {
                          widget.provider.updateStatus(
                            widget.provider.students.first.id,
                            widget.provider.students.first.status,
                            actorRole: 'EMERGENCY SOS',
                            note:
                                'EMERGENCY ALERT from Driver Suresh Kumar • Bus #12 (TN-37-PS-2048) • GPS: 11.0284, 76.9712. Admin & emergency contacts notified.',
                          );
                        }
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            backgroundColor: Colors.red,
                            content: Text(
                              'EMERGENCY SOS SENT to School Admin & Emergency Contacts!',
                            ),
                            duration: Duration(seconds: 5),
                          ),
                        );
                      },
                      child: const Text('Send SOS Alert'),
                    ),
                  ],
                ),
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: const Icon(Icons.emergency_outlined),
            label: const Text(
              'EMERGENCY SOS ALERT',
              style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.6),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Assigned Students (${widget.provider.students.length})',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          ...widget.provider.students.map(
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
                                  '${student.grade} • ${student.stopName}',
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
                      const SizedBox(height: 6),
                      Text(
                        'Pickup: ${student.status.label}  •  Drop: ${_dropLabel(student.status)}',
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton.tonalIcon(
                            onPressed: () => widget.provider.updateStatus(
                              student.id,
                              PickupStatus.boarded,
                              actorRole: 'Driver',
                              note: 'Boarded school bus #12',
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
                          OutlinedButton.icon(
                            onPressed: () =>
                                _showCollectorHandoverDialog(context, student),
                            icon: const Icon(Icons.badge_outlined),
                            label: const Text('Authorized Collector'),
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

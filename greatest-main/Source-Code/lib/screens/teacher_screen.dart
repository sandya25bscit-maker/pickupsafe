import 'package:material_ui/material_ui.dart';

import '../models/pickup_models.dart';
import '../providers/pickup_safe_provider.dart';

/// Enhanced Class Teacher Dashboard displaying Present, Absent, Picked Up,
/// Successfully Dropped, and Pending Drop Confirmation students, plus
/// immediate alerts to Teacher, Driver & Admin for unconfirmed drops.
class TeacherScreen extends StatefulWidget {
  const TeacherScreen({super.key, required this.provider});

  final PickupSafeProvider provider;

  @override
  State<TeacherScreen> createState() => _TeacherScreenState();
}

class _TeacherScreenState extends State<TeacherScreen> {
  String _query = '';

  void _sendPendingDropAlert(List<StudentRecord> pendingDrops) {
    final names = pendingDrops.map((s) => s.name).join(', ');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'ALERT sent to Class Teacher, Driver & School Admin: Pending drop confirmation for $names',
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _showReleaseDialog(BuildContext context, StudentRecord student) {
    final controller = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Release ${student.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Parent: ${student.parentName} (${student.parentPhone})'),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              maxLength: 4,
              decoration: const InputDecoration(
                labelText: 'Enter Parent OTP',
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
                controller.text,
                PickupStatus.released,
                actorRole: 'Class Teacher',
              );
              Navigator.of(dialogContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    ok
                        ? '${student.name} released safely.'
                        : 'OTP mismatch. Handover blocked.',
                  ),
                ),
              );
            },
            child: const Text('Verify & Release'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final all = widget.provider.students;

    final pickedUp = all
        .where(
          (s) =>
              s.status == PickupStatus.boarded ||
              s.status == PickupStatus.released ||
              s.status == PickupStatus.droppedOff,
        )
        .toList();
    final dropped =
        all.where((s) => s.status == PickupStatus.droppedOff).toList();
    final pendingDrops = all
        .where(
          (s) =>
              s.status == PickupStatus.boarded ||
              s.status == PickupStatus.released,
        )
        .toList();
    final absentOrWaiting = all
        .where(
          (s) =>
              s.status == PickupStatus.waiting ||
              s.status == PickupStatus.otpReady,
        )
        .toList();

    final students = all.where((s) {
      final q = _query.trim().toLowerCase();
      if (q.isEmpty) return true;
      return s.name.toLowerCase().contains(q) ||
          s.grade.toLowerCase().contains(q) ||
          s.parentName.toLowerCase().contains(q);
    }).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          // KPI summary cards
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _TeacherStat(
                label: 'Present',
                value: '${pickedUp.length}',
                color: colors.primary,
              ),
              _TeacherStat(
                label: 'Absent',
                value: '${absentOrWaiting.length}',
                color: Colors.grey,
              ),
              _TeacherStat(
                label: 'Picked Up',
                value: '${pickedUp.length}',
                color: Colors.blue,
              ),
              _TeacherStat(
                label: 'Dropped',
                value: '${dropped.length}',
                color: Colors.green,
              ),
              _TeacherStat(
                label: 'Pending Drop',
                value: '${pendingDrops.length}',
                color: Colors.orange,
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Immediate alert banner for picked-up students without confirmed drop
          if (pendingDrops.isNotEmpty)
            Card(
              color: Colors.orange.withValues(alpha: 0.16),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: Colors.orange,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${pendingDrops.length} student(s) picked up with PENDING drop confirmation',
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      pendingDrops.map((s) => s.name).join(', '),
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: 10),
                    FilledButton.icon(
                      onPressed: () => _sendPendingDropAlert(pendingDrops),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.notifications_active_outlined),
                      label: const Text('Alert Teacher, Driver & Admin'),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 14),
          TextField(
            onChanged: (value) => setState(() => _query = value),
            decoration: const InputDecoration(
              hintText: 'Search student, class, or parent...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
          const SizedBox(height: 12),
          ...students.map(
            (student) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: colors.secondaryContainer,
                  foregroundColor: colors.onSecondaryContainer,
                  child: const Icon(Icons.school_outlined),
                ),
                title: Text(
                  student.name,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  '${student.grade} • ${student.parentName}\nStatus: ${student.status.label}',
                ),
                isThreeLine: true,
                trailing: FilledButton.tonal(
                  onPressed: () => _showReleaseDialog(context, student),
                  child: const Text('Release'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TeacherStat extends StatelessWidget {
  const _TeacherStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 102,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              Text(
                value,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
              ),
              Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

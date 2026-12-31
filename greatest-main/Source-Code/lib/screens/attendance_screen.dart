import 'package:material_ui/material_ui.dart';

import '../models/pickup_models.dart';
import '../providers/pickup_safe_provider.dart';

/// Attendance & Exceptions Dashboard displaying live Present / Dropped
/// counts, separate Pickup and Drop records, and a teacher verification flow
/// for uncollected students (Absent / Pickup Not Completed).
class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key, required this.provider});

  final PickupSafeProvider provider;

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final Map<String, String> _exceptionClassification = {};

  void _showVerifyReasonDialog(StudentRecord student) {
    final reasonCtrl = TextEditingController();
    String classification = 'Absent';

    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Verify — ${student.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: classification,
                decoration: const InputDecoration(
                  labelText: 'Classify Student As',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  'Absent',
                  'Pickup Not Completed',
                ]
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setDialogState(() => classification = v);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: reasonCtrl,
                decoration: const InputDecoration(
                  labelText: 'Reason / Verification Note',
                  hintText: 'e.g., Parent called in sick',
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
                setState(() {
                  _exceptionClassification[student.id] =
                      reasonCtrl.text.trim().isEmpty
                          ? classification
                          : '$classification (${reasonCtrl.text.trim()})';
                });
                Navigator.of(dialogContext).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '${student.name} classified as $classification.',
                    ),
                  ),
                );
              },
              child: const Text('Save Verification'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final students = widget.provider.students;

    final presentCount = students
        .where(
          (s) =>
              s.status == PickupStatus.boarded ||
              s.status == PickupStatus.released ||
              s.status == PickupStatus.droppedOff,
        )
        .length;
    final droppedCount =
        students.where((s) => s.status == PickupStatus.droppedOff).length;
    final uncollected = students
        .where(
          (s) =>
              s.status == PickupStatus.waiting ||
              s.status == PickupStatus.otpReady,
        )
        .toList();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Attendance & Records'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Pickup Records'),
              Tab(text: 'Drop Records'),
              Tab(text: 'Uncollected'),
            ],
          ),
        ),
        body: Column(
          children: [
            // Live KPI strip
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  Expanded(
                    child: _AttStat(
                      label: 'Present (Picked Up)',
                      value: '$presentCount',
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _AttStat(
                      label: 'Dropped Successfully',
                      value: '$droppedCount',
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _AttStat(
                      label: 'Not Collected',
                      value: '${uncollected.length}',
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  // Tab 1: Separate Pickup Records
                  ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: students.length,
                    itemBuilder: (context, i) {
                      final s = students[i];
                      final pickedUp = s.status == PickupStatus.boarded ||
                          s.status == PickupStatus.released ||
                          s.status == PickupStatus.droppedOff;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: pickedUp
                                ? Colors.green.withValues(alpha: 0.16)
                                : Colors.orange.withValues(alpha: 0.16),
                            child: Icon(
                              pickedUp ? Icons.check_circle : Icons.schedule,
                              color: pickedUp ? Colors.green : Colors.orange,
                            ),
                          ),
                          title: Text(
                            s.name,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            pickedUp
                                ? 'Attendance: Present • ${s.updatedAt}'
                                : 'Awaiting pickup • ${s.busRoute}',
                          ),
                          trailing: Chip(
                            label: Text(pickedUp ? 'Present' : 'Pending'),
                          ),
                        ),
                      );
                    },
                  ),
                  // Tab 2: Separate Drop Records
                  ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: students.length,
                    itemBuilder: (context, i) {
                      final s = students[i];
                      final dropped = s.status == PickupStatus.droppedOff;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: dropped
                                ? Colors.green.withValues(alpha: 0.16)
                                : colors.surfaceContainerHighest,
                            child: Icon(
                              dropped ? Icons.home_outlined : Icons.pending,
                              color: dropped
                                  ? Colors.green
                                  : colors.onSurfaceVariant,
                            ),
                          ),
                          title: Text(
                            s.name,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            dropped
                                ? 'Dropped Successfully • ${s.stopName}'
                                : 'Status: ${s.status.label}',
                          ),
                          trailing: Chip(
                            label: Text(
                              dropped ? 'Dropped Successfully' : 'Pending',
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  // Tab 3: Expected but not collected (Teacher verification)
                  uncollected.isEmpty
                      ? Center(
                          child: Text(
                            'All expected students have been collected.',
                            style: textTheme.bodyMedium,
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: uncollected.length,
                          itemBuilder: (context, i) {
                            final s = uncollected[i];
                            final verified = _exceptionClassification[s.id];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: ListTile(
                                leading: const CircleAvatar(
                                  child: Icon(Icons.warning_amber_rounded),
                                ),
                                title: Text(
                                  s.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                subtitle: Text(
                                  verified == null
                                      ? '${s.grade} • Not collected yet'
                                      : 'Verified: $verified',
                                ),
                                trailing: FilledButton.tonal(
                                  onPressed: () => _showVerifyReasonDialog(s),
                                  child: Text(
                                    verified == null ? 'Verify' : 'Update',
                                  ),
                                ),
                              ),
                            );
                          },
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

class _AttStat extends StatelessWidget {
  const _AttStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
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
    );
  }
}

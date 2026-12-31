import 'package:material_ui/material_ui.dart';

import '../models/pickup_models.dart';
import '../providers/pickup_safe_provider.dart';

/// Student Management Module displaying complete student profiles:
/// name, admission number, class/section, avatar, parent details,
/// emergency contact, and assigned transportation details.
class StudentManagementScreen extends StatefulWidget {
  const StudentManagementScreen({super.key, required this.provider});

  final PickupSafeProvider provider;

  @override
  State<StudentManagementScreen> createState() =>
      _StudentManagementScreenState();
}

class _StudentManagementScreenState extends State<StudentManagementScreen> {
  String _query = '';

  void _showAddStudentDialog() {
    final nameCtrl = TextEditingController();
    final gradeCtrl = TextEditingController(text: 'Grade 4');
    final sectionCtrl = TextEditingController(text: 'A');
    final parentCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final routeCtrl = TextEditingController(text: 'Route 1 • North Gate');
    final stopCtrl = TextEditingController(text: 'Main Gate');

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add Student Record'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Student Name'),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: gradeCtrl,
                      decoration: const InputDecoration(labelText: 'Class'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: sectionCtrl,
                      decoration: const InputDecoration(labelText: 'Section'),
                    ),
                  ),
                ],
              ),
              TextField(
                controller: parentCtrl,
                decoration: const InputDecoration(labelText: 'Parent Name'),
              ),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Parent / Emergency Contact',
                ),
              ),
              TextField(
                controller: routeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Assigned Bus Route',
                ),
              ),
              TextField(
                controller: stopCtrl,
                decoration: const InputDecoration(labelText: 'Pickup Stop'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty ||
                  parentCtrl.text.trim().isEmpty) {
                return;
              }
              widget.provider.addStudent(
                name: nameCtrl.text,
                grade: '${gradeCtrl.text.trim()} - ${sectionCtrl.text.trim()}',
                parentName: parentCtrl.text,
                parentPhone: phoneCtrl.text,
                busRoute: routeCtrl.text,
                stopName: stopCtrl.text,
              );
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Save Student'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final students = widget.provider.students.where((s) {
      final q = _query.trim().toLowerCase();
      if (q.isEmpty) return true;
      return s.name.toLowerCase().contains(q) ||
          s.id.toLowerCase().contains(q) ||
          s.grade.toLowerCase().contains(q) ||
          s.parentName.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Student Management')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddStudentDialog,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add Student'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'Search by name, admission no., class or parent...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
              itemCount: students.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final student = students[index];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: colors.primaryContainer,
                              foregroundColor: colors.onPrimaryContainer,
                              child: Text(
                                student.name.substring(0, 1),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    student.name,
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    'Adm No: ${student.id} • ${student.grade}',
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
                        const Divider(height: 20),
                        _DetailRow(
                          icon: Icons.family_restroom,
                          label: 'Parent',
                          value: '${student.parentName} (${student.parentPhone})',
                        ),
                        const SizedBox(height: 6),
                        _DetailRow(
                          icon: Icons.emergency_outlined,
                          label: 'Emergency',
                          value: student.parentPhone,
                        ),
                        const SizedBox(height: 6),
                        _DetailRow(
                          icon: Icons.directions_bus_outlined,
                          label: 'Transport',
                          value: '${student.busRoute} • ${student.stopName}',
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 16, color: colors.primary),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
          ),
        ),
      ],
    );
  }
}

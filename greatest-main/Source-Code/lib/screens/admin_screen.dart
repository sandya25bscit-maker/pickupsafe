import 'package:material_ui/material_ui.dart';

import '../models/pickup_models.dart';
import '../providers/pickup_safe_provider.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key, required this.provider});

  final PickupSafeProvider provider;

  void _showAddStudentDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final gradeCtrl = TextEditingController(text: 'Grade 3 - A');
    final parentCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final routeCtrl = TextEditingController(text: 'Route 1 • North Gate');
    final stopCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Register Student'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Student Name'),
              ),
              TextField(
                controller: gradeCtrl,
                decoration: const InputDecoration(labelText: 'Class / Grade'),
              ),
              TextField(
                controller: parentCtrl,
                decoration: const InputDecoration(labelText: 'Parent Name'),
              ),
              TextField(
                controller: phoneCtrl,
                decoration: const InputDecoration(labelText: 'Parent Phone'),
              ),
              TextField(
                controller: routeCtrl,
                decoration: const InputDecoration(labelText: 'Bus Route / Gate'),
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
              provider.addStudent(
                name: nameCtrl.text,
                grade: gradeCtrl.text,
                parentName: parentCtrl.text,
                parentPhone: phoneCtrl.text,
                busRoute: routeCtrl.text,
                stopName: stopCtrl.text.isEmpty ? 'Main Gate' : stopCtrl.text,
              );
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Add'),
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
          Row(
            children: [
              Expanded(
                child: Text(
                  'School Admin Control',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              FilledButton.icon(
                onPressed: () => _showAddStudentDialog(context),
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('Add Student'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _AdminStat(
                label: 'Total',
                value: '${provider.students.length}',
                color: colors.primary,
              ),
              _AdminStat(
                label: 'Waiting',
                value: '${provider.countByStatus(PickupStatus.waiting)}',
                color: colors.tertiary,
              ),
              _AdminStat(
                label: 'On Bus',
                value: '${provider.countByStatus(PickupStatus.boarded)}',
                color: colors.secondary,
              ),
              _AdminStat(
                label: 'Safe Drop',
                value: '${provider.countByStatus(PickupStatus.droppedOff)}',
                color: Colors.green,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Security Audit Log',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          ...provider.logs.map(
            (log) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: colors.primaryContainer,
                  foregroundColor: colors.onPrimaryContainer,
                  child: const Icon(Icons.shield_outlined),
                ),
                title: Text(log.message),
                subtitle: Text('${log.role} • ${log.timestamp}'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminStat extends StatelessWidget {
  const _AdminStat({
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
      width: 155,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
              ),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

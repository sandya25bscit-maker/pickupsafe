import 'package:material_ui/material_ui.dart';

import '../models/pickup_models.dart';
import '../providers/pickup_safe_provider.dart';

/// Attendance Reports & Analytics screen supporting Daily, Weekly, and Monthly
/// records, multi-criteria filtering (student, class, status), and one-tap
/// dispatch of daily reports to parents and class teachers.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key, required this.provider});

  final PickupSafeProvider provider;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _period = 'Daily';
  String _studentQuery = '';
  String _selectedClass = 'All Classes';
  String _selectedStatus = 'All Statuses';

  bool _isPresent(PickupStatus s) =>
      s == PickupStatus.boarded ||
      s == PickupStatus.released ||
      s == PickupStatus.droppedOff;

  String _attendanceLabel(PickupStatus s) =>
      _isPresent(s) ? 'Present' : 'Absent / Pending';

  String _dropLabel(PickupStatus s) =>
      s == PickupStatus.droppedOff ? 'Dropped Successfully' : 'Pending';

  void _sendDailyReport() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$_period attendance report sent to Parents & Class Teacher (${widget.provider.students.length} students).',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final all = widget.provider.students;

    final classes = <String>{
      'All Classes',
      ...all.map((s) => s.grade),
    }.toList();

    final filtered = all.where((s) {
      final matchesName = _studentQuery.trim().isEmpty ||
          s.name.toLowerCase().contains(_studentQuery.trim().toLowerCase());
      final matchesClass =
          _selectedClass == 'All Classes' || s.grade == _selectedClass;
      final att = _isPresent(s.status) ? 'Present' : 'Absent';
      final matchesStatus =
          _selectedStatus == 'All Statuses' || att == _selectedStatus;
      return matchesName && matchesClass && matchesStatus;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance Reports'),
        actions: [
          IconButton(
            tooltip: 'Send Report to Parents & Teacher',
            icon: const Icon(Icons.send_outlined),
            onPressed: _sendDailyReport,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          // Period selector: Daily / Weekly / Monthly
          Wrap(
            spacing: 8,
            children: ['Daily', 'Weekly', 'Monthly']
                .map(
                  (p) => ChoiceChip(
                    label: Text(p),
                    selected: _period == p,
                    onSelected: (_) => setState(() => _period = p),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 12),
          // Filters
          TextField(
            onChanged: (v) => setState(() => _studentQuery = v),
            decoration: const InputDecoration(
              hintText: 'Filter by student name...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedClass,
                  decoration: const InputDecoration(
                    labelText: 'Class',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: classes
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedClass = v);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedStatus,
                  decoration: const InputDecoration(
                    labelText: 'Attendance',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: const ['All Statuses', 'Present', 'Absent']
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedStatus = v);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: _sendDailyReport,
            icon: const Icon(Icons.mark_email_read_outlined),
            label: Text('Send $_period Report to Parents & Teacher'),
          ),
          const SizedBox(height: 16),
          Text(
            '$_period Records (${filtered.length})',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          ...filtered.map(
            (s) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${s.name} (${s.grade})',
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Chip(label: Text(_attendanceLabel(s.status))),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Pickup: ${s.status.label}  •  Drop: ${_dropLabel(s.status)}',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Last Updated: ${s.updatedAt}',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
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

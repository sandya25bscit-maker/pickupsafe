import 'package:material_ui/material_ui.dart';

import '../providers/pickup_safe_provider.dart';

/// Real-Time Notification System & Teacher Communication Dashboard displaying
/// pickup/drop confirmations, attendance updates, authorized-person pickups,
/// missing/delayed drop alerts, and emergency messages chronologically.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, required this.provider});

  final PickupSafeProvider provider;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _filter = 'All';

  IconData _iconForMessage(String msg) {
    final lower = msg.toLowerCase();
    if (lower.contains('emergency') || lower.contains('sos')) {
      return Icons.emergency;
    }
    if (lower.contains('alert') || lower.contains('pending')) {
      return Icons.warning_amber_rounded;
    }
    if (lower.contains('drop')) return Icons.home_outlined;
    if (lower.contains('collector') || lower.contains('otp')) {
      return Icons.verified_user_outlined;
    }
    return Icons.notifications_active_outlined;
  }

  Color _colorForMessage(String msg, ColorScheme colors) {
    final lower = msg.toLowerCase();
    if (lower.contains('emergency') || lower.contains('sos')) {
      return Colors.red;
    }
    if (lower.contains('alert') || lower.contains('pending')) {
      return Colors.orange;
    }
    if (lower.contains('drop')) return Colors.green;
    return colors.primary;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final logs = widget.provider.logs.where((log) {
      if (_filter == 'All') return true;
      final lower = log.message.toLowerCase();
      return switch (_filter) {
        'Emergency' => lower.contains('emergency') || lower.contains('sos'),
        'Pickup' => lower.contains('pick') || lower.contains('board'),
        'Drop' => lower.contains('drop'),
        'Alerts' => lower.contains('alert') || lower.contains('notify'),
        _ => true,
      };
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Communication & Alerts')),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: ['All', 'Pickup', 'Drop', 'Alerts', 'Emergency']
                  .map(
                    (f) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(f),
                        selected: _filter == f,
                        onSelected: (_) => setState(() => _filter = f),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          Expanded(
            child: logs.isEmpty
                ? Center(
                    child: Text(
                      'No notifications in this category yet.',
                      style: textTheme.bodyMedium,
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: logs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final log = logs[index];
                      final accent = _colorForMessage(log.message, colors);
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: accent.withValues(alpha: 0.16),
                            child: Icon(
                              _iconForMessage(log.message),
                              color: accent,
                            ),
                          ),
                          title: Text(
                            log.message,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text('${log.role} • ${log.timestamp}'),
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

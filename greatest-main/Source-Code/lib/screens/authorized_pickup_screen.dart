import 'package:material_ui/material_ui.dart';

/// Represents an approved collector authorized by a parent to pick up a child.
class AuthorizedCollector {
  const AuthorizedCollector({
    required this.id,
    required this.name,
    required this.relationship,
    required this.phone,
    required this.isVerified,
  });

  final String id;
  final String name;
  final String relationship;
  final String phone;
  final bool isVerified;
}

/// Authorized Pickup Management Module where parents can register, view,
/// and remove approved collectors with name, relationship, and contact number.
class AuthorizedPickupScreen extends StatefulWidget {
  const AuthorizedPickupScreen({super.key});

  @override
  State<AuthorizedPickupScreen> createState() => _AuthorizedPickupScreenState();
}

class _AuthorizedPickupScreenState extends State<AuthorizedPickupScreen> {
  final List<AuthorizedCollector> _collectors = [
    const AuthorizedCollector(
      id: 'COL-1',
      name: 'Rajesh Sharma',
      relationship: 'Grandfather',
      phone: '+91 98450 55667',
      isVerified: true,
    ),
    const AuthorizedCollector(
      id: 'COL-2',
      name: 'Lakshmi Devi',
      relationship: 'Aunt',
      phone: '+91 98450 88990',
      isVerified: true,
    ),
  ];

  void _showAddCollectorDialog() {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    String relationship = 'Grandparent';

    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Approved Collector'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: relationship,
                  decoration: const InputDecoration(
                    labelText: 'Relationship',
                    prefixIcon: Icon(Icons.people_outline),
                  ),
                  items: const [
                    'Grandparent',
                    'Aunt / Uncle',
                    'Sibling (18+)',
                    'Guardian',
                    'Trusted Driver',
                  ]
                      .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => relationship = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Contact Number',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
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
                    phoneCtrl.text.trim().isEmpty) {
                  return;
                }
                setState(() {
                  _collectors.insert(
                    0,
                    AuthorizedCollector(
                      id: 'COL-${DateTime.now().microsecondsSinceEpoch}',
                      name: nameCtrl.text.trim(),
                      relationship: relationship,
                      phone: phoneCtrl.text.trim(),
                      isVerified: true,
                    ),
                  );
                });
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Authorize'),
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

    return Scaffold(
      appBar: AppBar(title: const Text('Authorized Pickup')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddCollectorDialog,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add Collector'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        children: [
          Card(
            color: colors.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.verified_user,
                    size: 30,
                    color: colors.onPrimaryContainer,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Only registered collectors listed below can pick up your child with a valid OTP.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          ..._collectors.map(
            (collector) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: colors.secondaryContainer,
                  foregroundColor: colors.onSecondaryContainer,
                  child: const Icon(Icons.badge_outlined),
                ),
                title: Text(
                  collector.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${collector.relationship} • ${collector.phone}',
                ),
                trailing: IconButton(
                  tooltip: 'Remove collector',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => setState(
                    () => _collectors.removeWhere((c) => c.id == collector.id),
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

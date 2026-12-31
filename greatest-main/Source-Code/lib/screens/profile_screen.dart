import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/pickup_models.dart';
import '../utils/responsive_layout.dart';

/// Profile & Account Settings screen allowing users to view and update
/// their display name, avatar/profile picture style, contact number,
/// and notification/security preferences offline.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.role,
    required this.initialName,
    this.onSignOut,
  });

  final UserRole role;
  final String initialName;
  final VoidCallback? onSignOut;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const _nameKey = 'pickupsafe_profile_name';
  static const _phoneKey = 'pickupsafe_profile_phone';
  static const _emailKey = 'pickupsafe_profile_email';
  static const _avatarKey = 'pickupsafe_profile_avatar';
  static const _notifKey = 'pickupsafe_setting_notifications';
  static const _otpAlertKey = 'pickupsafe_setting_otp_alerts';

  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();

  int _selectedAvatar = 0;
  bool _notificationsEnabled = true;
  bool _otpAlertsEnabled = true;

  static const _avatarColors = <Color>[
    Color(0xFF1E88FF),
    Color(0xFF19E2D1),
    Color(0xFF0A1931),
    Color(0xFF7B61FF),
  ];

  static const _avatarIcons = <IconData>[
    Icons.person,
    Icons.family_restroom,
    Icons.directions_bus,
    Icons.school,
  ];

  @override
  void initState() {
    super.initState();
    _nameCtrl.text = widget.initialName;
    _phoneCtrl.text = '+91 98450 11223';
    _emailCtrl.text = '${widget.role.name}@pickupsafe.edu';
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _nameCtrl.text = prefs.getString(_nameKey) ?? _nameCtrl.text;
      _phoneCtrl.text = prefs.getString(_phoneKey) ?? _phoneCtrl.text;
      _emailCtrl.text = prefs.getString(_emailKey) ?? _emailCtrl.text;
      _selectedAvatar = prefs.getInt(_avatarKey) ?? 0;
      _notificationsEnabled = prefs.getBool(_notifKey) ?? true;
      _otpAlertsEnabled = prefs.getBool(_otpAlertKey) ?? true;
    });
  }

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_nameKey, _nameCtrl.text.trim());
    await prefs.setString(_phoneKey, _phoneCtrl.text.trim());
    await prefs.setString(_emailKey, _emailCtrl.text.trim());
    await prefs.setInt(_avatarKey, _selectedAvatar);
    await prefs.setBool(_notifKey, _notificationsEnabled);
    await prefs.setBool(_otpAlertKey, _otpAlertsEnabled);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile & account settings saved.')),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile & Settings'),
      ),
      body: ResponsiveLayout.constrain(
        Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            children: [
              // Avatar & Role Header
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 42,
                        backgroundColor: _avatarColors[_selectedAvatar],
                        child: Icon(
                          _avatarIcons[_selectedAvatar],
                          size: 40,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _nameCtrl.text.isEmpty
                            ? widget.role.label
                            : _nameCtrl.text,
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Chip(label: Text(widget.role.label)),
                      const SizedBox(height: 12),
                      Text(
                        'Choose Profile Picture Style',
                        style: textTheme.labelMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          _avatarColors.length,
                          (index) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(24),
                              onTap: () =>
                                  setState(() => _selectedAvatar = index),
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: _selectedAvatar == index
                                        ? colors.primary
                                        : Colors.transparent,
                                    width: 2.5,
                                  ),
                                ),
                                child: CircleAvatar(
                                  radius: 18,
                                  backgroundColor: _avatarColors[index],
                                  child: Icon(
                                    _avatarIcons[index],
                                    size: 18,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Profile Information
              Text(
                'Personal Information',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Full Name',
                          prefixIcon: Icon(Icons.badge_outlined),
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v ?? '').trim().isEmpty
                            ? 'Enter your full name'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Contact Number',
                          prefixIcon: Icon(Icons.phone_outlined),
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v ?? '')
                                    .replaceAll(RegExp(r'\D'), '')
                                    .length <
                                10
                            ? 'Enter a valid contact number'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email Address',
                          prefixIcon: Icon(Icons.email_outlined),
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) =>
                            !(v ?? '').contains('@') ? 'Enter a valid email' : null,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Account Settings
              Text(
                'Account Settings',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const Icon(Icons.notifications_outlined),
                      title: const Text('Pickup & Drop Notifications'),
                      subtitle: const Text('Instant updates on route status'),
                      value: _notificationsEnabled,
                      onChanged: (v) =>
                          setState(() => _notificationsEnabled = v),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const Icon(Icons.verified_user_outlined),
                      title: const Text('Secure OTP Alerts'),
                      subtitle: const Text('Require OTP confirmation on handover'),
                      value: _otpAlertsEnabled,
                      onChanged: (v) => setState(() => _otpAlertsEnabled = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _saveProfile,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save Changes'),
              ),
              if (widget.onSignOut != null) ...[
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onSignOut?.call();
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('Sign Out'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

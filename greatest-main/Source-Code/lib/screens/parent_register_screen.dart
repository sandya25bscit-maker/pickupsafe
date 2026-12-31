import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../models/pickup_models.dart';
import '../utils/responsive_layout.dart';
import '../widgets/background_3d.dart';
import '../widgets/pickupsafe_logo.dart';

/// Dedicated Parent Registration Page featuring a premium 3D glassmorphism
/// card and smooth entrance animations over the PickupSafe animated backdrop.
class ParentRegisterScreen extends StatefulWidget {
  const ParentRegisterScreen({
    super.key,
    required this.onRegistered,
  });

  final ValueChanged<UserRole> onRegistered;

  @override
  State<ParentRegisterScreen> createState() => _ParentRegisterScreenState();
}

class _ParentRegisterScreenState extends State<ParentRegisterScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  // Child linking / registration fields
  final _emergencyCtrl = TextEditingController();
  final _studentNameCtrl = TextEditingController();
  final _admissionNoCtrl = TextEditingController();
  final _classCtrl = TextEditingController();
  final _sectionCtrl = TextEditingController();
  final List<Map<String, String>> _linkedChildren = [];
  String _relationship = 'Father';
  int _avatarIndex = 0;
  bool _avatarSaved = false;

  static const _relationships = <String>['Father', 'Mother', 'Guardian'];
  static const _avatarColors = <Color>[
    Color(0xFF1E88FF),
    Color(0xFF19E2D1),
    Color(0xFF0A1931),
    Color(0xFF7B61FF),
  ];
  static const _avatarIcons = <IconData>[
    Icons.person,
    Icons.family_restroom,
    Icons.favorite,
    Icons.verified_user,
  ];

  late final AnimationController _animController;
  late final Animation<double> _cardFade;
  late final Animation<Offset> _cardSlide;
  late final Animation<double> _logoScale;

  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..forward();

    _cardFade = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.1, 1.0, curve: Curves.easeOut),
    );
    _cardSlide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.1, 0.95, curve: Curves.easeOutCubic),
      ),
    );
    _logoScale = Tween<double>(begin: 0.78, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOutBack),
      ),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _mobileCtrl.dispose();
    _emergencyCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    _studentNameCtrl.dispose();
    _admissionNoCtrl.dispose();
    _classCtrl.dispose();
    _sectionCtrl.dispose();
    super.dispose();
  }

  void _addOrLinkChild() {
    final admission = _admissionNoCtrl.text.trim();
    final studentName = _studentNameCtrl.text.trim();
    final studentClass = _classCtrl.text.trim();
    final section = _sectionCtrl.text.trim();
    if (admission.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter an Admission Number to link a student.'),
        ),
      );
      return;
    }
    setState(() {
      _linkedChildren.add({
        'name': studentName.isEmpty ? 'Linked Student ($admission)' : studentName,
        'admissionNo': admission,
        'grade': studentClass.isEmpty
            ? 'Pending verification'
            : '$studentClass${section.isEmpty ? '' : ' - $section'}',
      });
      _studentNameCtrl.clear();
      _admissionNoCtrl.clear();
      _classCtrl.clear();
      _sectionCtrl.clear();
    });
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Welcome to PickupSafe, ${_nameCtrl.text.trim()}! Parent account created.',
        ),
      ),
    );
    widget.onRegistered(UserRole.parent);
  }

  InputDecoration _glassDecoration({
    required String label,
    required IconData icon,
    String? hint,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white70),
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white38),
      prefixIcon: Icon(icon, color: Background3D.turquoise),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.08),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.18)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Background3D.turquoise,
          width: 1.6,
        ),
      ),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Parent Registration'),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Background3D(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: ResponsiveLayout.isTablet(context) ? 470 : 410,
                ),
                child: SlideTransition(
                  position: _cardSlide,
                  child: FadeTransition(
                    opacity: _cardFade,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(30),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(30),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Background3D.navyBlue.withValues(alpha: 0.78),
                                const Color(0xFF10315E).withValues(alpha: 0.68),
                              ],
                            ),
                            border: Border.all(
                              color:
                                  Background3D.turquoise.withValues(alpha: 0.55),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.42),
                                blurRadius: 32,
                                offset: const Offset(0, 18),
                              ),
                              BoxShadow(
                                color: Background3D.turquoise
                                    .withValues(alpha: 0.14),
                                blurRadius: 24,
                                spreadRadius: -2,
                              ),
                            ],
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                ScaleTransition(
                                  scale: _logoScale,
                                  child: const Center(
                                    child: PickupSafeLogo(
                                      size: 56,
                                      onDark: true,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Text(
                                  'Parent Account',
                                  textAlign: TextAlign.center,
                                  style: textTheme.headlineSmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Track your child’s pickup & drop safely in real time',
                                  textAlign: TextAlign.center,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: Colors.white70,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                // Profile picture preview, change & save
                                Center(
                                  child: Column(
                                    children: [
                                      CircleAvatar(
                                        radius: 36,
                                        backgroundColor:
                                            _avatarColors[_avatarIndex],
                                        child: Icon(
                                          _avatarIcons[_avatarIndex],
                                          size: 34,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 8,
                                        alignment: WrapAlignment.center,
                                        children: [
                                          TextButton.icon(
                                            onPressed: () => setState(() {
                                              _avatarIndex = (_avatarIndex + 1) %
                                                  _avatarColors.length;
                                              _avatarSaved = false;
                                            }),
                                            icon: const Icon(
                                              Icons.photo_camera_outlined,
                                              size: 18,
                                              color: Background3D.turquoise,
                                            ),
                                            label: const Text(
                                              'Change Photo',
                                              style: TextStyle(
                                                color: Background3D.turquoise,
                                              ),
                                            ),
                                          ),
                                          TextButton.icon(
                                            onPressed: () {
                                              setState(
                                                () => _avatarSaved = true,
                                              );
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                    'Profile picture saved.',
                                                  ),
                                                ),
                                              );
                                            },
                                            icon: Icon(
                                              _avatarSaved
                                                  ? Icons.check_circle
                                                  : Icons.save_outlined,
                                              size: 18,
                                              color: Colors.white,
                                            ),
                                            label: Text(
                                              _avatarSaved
                                                  ? 'Saved'
                                                  : 'Save Photo',
                                              style: const TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),
                                DropdownButtonFormField<String>(
                                  initialValue: _relationship,
                                  dropdownColor: Background3D.navyBlue,
                                  style: const TextStyle(color: Colors.white),
                                  decoration: _glassDecoration(
                                    label: 'Relationship',
                                    icon: Icons.people_outline,
                                  ),
                                  items: _relationships
                                      .map(
                                        (rel) => DropdownMenuItem<String>(
                                          value: rel,
                                          child: Text(rel),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) {
                                    if (v != null) {
                                      setState(() => _relationship = v);
                                    }
                                  },
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _nameCtrl,
                                  style: const TextStyle(color: Colors.white),
                                  decoration: _glassDecoration(
                                    label: 'Parent Full Name',
                                    icon: Icons.family_restroom,
                                    hint: 'e.g., Priya Sharma',
                                  ),
                                  validator: (v) => (v ?? '').trim().length < 2
                                      ? 'Enter parent full name'
                                      : null,
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _emailCtrl,
                                  keyboardType: TextInputType.emailAddress,
                                  style: const TextStyle(color: Colors.white),
                                  decoration: _glassDecoration(
                                    label: 'Email Address',
                                    icon: Icons.email_outlined,
                                    hint: 'parent@example.com',
                                  ),
                                  validator: (v) {
                                    final s = (v ?? '').trim();
                                    return (!s.contains('@') || !s.contains('.'))
                                        ? 'Enter a valid email address'
                                        : null;
                                  },
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _mobileCtrl,
                                  keyboardType: TextInputType.phone,
                                  style: const TextStyle(color: Colors.white),
                                  decoration: _glassDecoration(
                                    label: 'Mobile Number',
                                    icon: Icons.phone_android_outlined,
                                    hint: '9845011223',
                                  ),
                                  validator: (v) => (v ?? '')
                                              .replaceAll(RegExp(r'\D'), '')
                                              .length <
                                          10
                                      ? 'Enter a valid 10-digit mobile number'
                                      : null,
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _emergencyCtrl,
                                  keyboardType: TextInputType.phone,
                                  style: const TextStyle(color: Colors.white),
                                  decoration: _glassDecoration(
                                    label: 'Emergency Contact Number',
                                    icon: Icons.emergency_outlined,
                                    hint: '9845099887',
                                  ),
                                  validator: (v) => (v ?? '')
                                              .replaceAll(RegExp(r'\D'), '')
                                              .length <
                                          10
                                      ? 'Enter a valid 10-digit emergency number'
                                      : null,
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _passwordCtrl,
                                  obscureText: _obscurePassword,
                                  style: const TextStyle(color: Colors.white),
                                  decoration: _glassDecoration(
                                    label: 'Password',
                                    icon: Icons.lock_outline,
                                    suffixIcon: IconButton(
                                      tooltip: _obscurePassword
                                          ? 'Show password'
                                          : 'Hide password',
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                        color: Colors.white70,
                                      ),
                                      onPressed: () => setState(
                                        () => _obscurePassword =
                                            !_obscurePassword,
                                      ),
                                    ),
                                  ),
                                  validator: (v) => (v ?? '').length < 6
                                      ? 'Minimum 6 characters required'
                                      : null,
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _confirmCtrl,
                                  obscureText: _obscureConfirm,
                                  style: const TextStyle(color: Colors.white),
                                  decoration: _glassDecoration(
                                    label: 'Confirm Password',
                                    icon: Icons.lock_reset_outlined,
                                    suffixIcon: IconButton(
                                      tooltip: _obscureConfirm
                                          ? 'Show password'
                                          : 'Hide password',
                                      icon: Icon(
                                        _obscureConfirm
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                        color: Colors.white70,
                                      ),
                                      onPressed: () => setState(
                                        () =>
                                            _obscureConfirm = !_obscureConfirm,
                                      ),
                                    ),
                                  ),
                                  validator: (v) => v != _passwordCtrl.text
                                      ? 'Passwords do not match'
                                      : null,
                                ),
                                const SizedBox(height: 18),
                                Divider(
                                  color: Colors.white.withValues(alpha: 0.2),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'Link Student(s) by Admission Number',
                                  style: textTheme.titleSmall?.copyWith(
                                    color: Background3D.turquoise,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                TextFormField(
                                  controller: _studentNameCtrl,
                                  style: const TextStyle(color: Colors.white),
                                  decoration: _glassDecoration(
                                    label: 'Student Full Name',
                                    icon: Icons.child_care_outlined,
                                    hint: 'e.g., Aarav Sharma',
                                  ),
                                ),
                                const SizedBox(height: 10),
                                TextFormField(
                                  controller: _admissionNoCtrl,
                                  style: const TextStyle(color: Colors.white),
                                  decoration: _glassDecoration(
                                    label: 'Admission Number',
                                    icon: Icons.confirmation_number_outlined,
                                    hint: 'e.g., STU-101',
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        controller: _classCtrl,
                                        style:
                                            const TextStyle(color: Colors.white),
                                        decoration: _glassDecoration(
                                          label: 'Class',
                                          icon: Icons.school_outlined,
                                          hint: 'Grade 4',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: TextFormField(
                                        controller: _sectionCtrl,
                                        style:
                                            const TextStyle(color: Colors.white),
                                        decoration: _glassDecoration(
                                          label: 'Section',
                                          icon: Icons.grid_view_outlined,
                                          hint: 'A',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                OutlinedButton.icon(
                                  onPressed: _addOrLinkChild,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Background3D.turquoise,
                                    side: const BorderSide(
                                      color: Background3D.turquoise,
                                    ),
                                  ),
                                  icon: const Icon(Icons.add_link),
                                  label: const Text('Add / Link Another Child'),
                                ),
                                if (_linkedChildren.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  ..._linkedChildren.asMap().entries.map(
                                        (entry) => Card(
                                          color: Colors.white
                                              .withValues(alpha: 0.10),
                                          margin:
                                              const EdgeInsets.only(bottom: 6),
                                          child: ListTile(
                                            dense: true,
                                            leading: const Icon(
                                              Icons.person_outline,
                                              color: Background3D.turquoise,
                                            ),
                                            title: Text(
                                              entry.value['name'] ?? '',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            subtitle: Text(
                                              '${entry.value['admissionNo']} • ${entry.value['grade']}',
                                              style: const TextStyle(
                                                color: Colors.white70,
                                              ),
                                            ),
                                            trailing: IconButton(
                                              icon: const Icon(
                                                Icons.close,
                                                color: Colors.white70,
                                                size: 18,
                                              ),
                                              onPressed: () => setState(
                                                () => _linkedChildren
                                                    .removeAt(entry.key),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                ],
                                const SizedBox(height: 22),
                                FilledButton.icon(
                                  onPressed: _submit,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: Background3D.electricBlue,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 15,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  icon: const Icon(Icons.verified_user),
                                  label: const Text(
                                    'Create Parent Account',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'dart:math';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../utils/responsive_layout.dart';
import '../widgets/background_3d.dart';
import '../widgets/pickupsafe_logo.dart';

/// 3-step functional password recovery flow supporting secure 6-digit OTP
/// or email verification over the PickupSafe 3D glass background.
class PasswordRecoveryScreen extends StatefulWidget {
  const PasswordRecoveryScreen({super.key, this.initialIdentifier = ''});

  final String initialIdentifier;

  @override
  State<PasswordRecoveryScreen> createState() => _PasswordRecoveryScreenState();
}

class _PasswordRecoveryScreenState extends State<PasswordRecoveryScreen> {
  final _random = Random();
  final _step1Key = GlobalKey<FormState>();
  final _step2Key = GlobalKey<FormState>();
  final _step3Key = GlobalKey<FormState>();

  late final TextEditingController _identifierCtrl;
  final _otpCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();

  int _step = 0; // 0 = Request, 1 = Verify OTP, 2 = Set New Password
  String _channel = 'OTP'; // 'OTP' or 'Email'
  String _generatedCode = '';
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void initState() {
    super.initState();
    _identifierCtrl = TextEditingController(text: widget.initialIdentifier);
  }

  @override
  void dispose() {
    _identifierCtrl.dispose();
    _otpCtrl.dispose();
    _newPassCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  String _createOtp() => (100000 + _random.nextInt(900000)).toString();

  void _sendVerificationCode() {
    if (!(_step1Key.currentState?.validate() ?? false)) return;
    final code = _createOtp();
    setState(() {
      _generatedCode = code;
      _step = 1;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$_channel verification code sent: $code (offline demo)',
        ),
        duration: const Duration(seconds: 5),
      ),
    );
  }

  void _verifyCode() {
    if (!(_step2Key.currentState?.validate() ?? false)) return;
    if (_otpCtrl.text.trim() != _generatedCode) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid verification code. Please try again.'),
        ),
      );
      return;
    }
    setState(() => _step = 2);
  }

  void _resetPassword() {
    if (!(_step3Key.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Password reset successful. Please sign in.'),
      ),
    );
  }

  InputDecoration _dec(String label, IconData icon, {Widget? suffixIcon}) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white70),
      prefixIcon: Icon(icon, color: Background3D.turquoise),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.08),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Password Recovery'),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Background3D(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: ResponsiveLayout.isTablet(context) ? 450 : 400,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        color: Background3D.navyBlue.withValues(alpha: 0.72),
                        border: Border.all(
                          color: Background3D.turquoise.withValues(alpha: 0.45),
                          width: 1.4,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Center(
                            child: PickupSafeLogo(size: 50, onDark: true),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _step == 0
                                ? 'Recover Your Account'
                                : _step == 1
                                    ? 'Verify $_channel Code'
                                    : 'Set New Password',
                            textAlign: TextAlign.center,
                            style: textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Step ${_step + 1} of 3',
                            textAlign: TextAlign.center,
                            style: textTheme.bodySmall?.copyWith(
                              color: Background3D.turquoise,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 20),
                          if (_step == 0) _buildStep1(),
                          if (_step == 1) _buildStep2(),
                          if (_step == 2) _buildStep3(),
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
    );
  }

  Widget _buildStep1() {
    return Form(
      key: _step1Key,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            alignment: WrapAlignment.center,
            children: ['OTP', 'Email'].map((mode) {
              return ChoiceChip(
                label: Text(mode == 'OTP' ? 'SMS OTP' : 'Email Verification'),
                selected: _channel == mode,
                onSelected: (_) => setState(() => _channel = mode),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _identifierCtrl,
            keyboardType: TextInputType.emailAddress,
            style: const TextStyle(color: Colors.white),
            decoration: _dec(
              _channel == 'OTP' ? 'Registered Mobile Number' : 'Registered Email',
              _channel == 'OTP' ? Icons.phone_outlined : Icons.email_outlined,
            ),
            validator: (v) {
              final s = (v ?? '').trim();
              if (s.isEmpty) return 'Required field';
              if (_channel == 'Email' && !s.contains('@')) {
                return 'Enter a valid email address';
              }
              if (_channel == 'OTP' &&
                  s.replaceAll(RegExp(r'\D'), '').length < 10) {
                return 'Enter a valid 10-digit mobile number';
              }
              return null;
            },
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _sendVerificationCode,
            style: FilledButton.styleFrom(
              backgroundColor: Background3D.electricBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: const Icon(Icons.send_outlined),
            label: Text('Send $_channel Code'),
          ),
        ],
      ),
    );
  }

  Widget _buildStep2() {
    return Form(
      key: _step2Key,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Enter the 6-digit code sent to ${_identifierCtrl.text.trim()}',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _otpCtrl,
            keyboardType: TextInputType.number,
            maxLength: 6,
            style: const TextStyle(
              color: Colors.white,
              letterSpacing: 6,
              fontWeight: FontWeight.w700,
            ),
            decoration: _dec('6-Digit Verification Code', Icons.pin_outlined),
            validator: (v) =>
                (v ?? '').trim().length != 6 ? 'Enter the 6-digit code' : null,
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: _verifyCode,
            style: FilledButton.styleFrom(
              backgroundColor: Background3D.electricBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: const Icon(Icons.verified_outlined),
            label: const Text('Verify Code'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _sendVerificationCode,
            child: const Text(
              'Resend Code',
              style: TextStyle(color: Background3D.turquoise),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep3() {
    return Form(
      key: _step3Key,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _newPassCtrl,
            obscureText: _obscureNew,
            style: const TextStyle(color: Colors.white),
            decoration: _dec(
              'New Password',
              Icons.lock_outline,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureNew
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: Colors.white70,
                ),
                onPressed: () => setState(() => _obscureNew = !_obscureNew),
              ),
            ),
            validator: (v) =>
                (v ?? '').length < 6 ? 'Minimum 6 characters' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _confirmPassCtrl,
            obscureText: _obscureConfirm,
            style: const TextStyle(color: Colors.white),
            decoration: _dec(
              'Confirm New Password',
              Icons.lock_reset_outlined,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirm
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: Colors.white70,
                ),
                onPressed: () =>
                    setState(() => _obscureConfirm = !_obscureConfirm),
              ),
            ),
            validator: (v) =>
                v != _newPassCtrl.text ? 'Passwords do not match' : null,
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _resetPassword,
            style: FilledButton.styleFrom(
              backgroundColor: Background3D.electricBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: const Icon(Icons.check_circle_outline),
            label: const Text('Update Password'),
          ),
        ],
      ),
    );
  }
}

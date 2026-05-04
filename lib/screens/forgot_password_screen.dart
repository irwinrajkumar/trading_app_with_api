import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen>
    with TickerProviderStateMixin {
  final _emailCtrl = TextEditingController();
  final _otpCtrls = List.generate(6, (_) => TextEditingController());
  final _newPassCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();

  // steps: 0 = email, 1 = otp, 2 = new password, 3 = success
  int _step = 0;
  bool _loading = false;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  int _resendSeconds = 0;

  late AnimationController _fadeCtrl;
  late AnimationController _shakeCtrl;
  late Animation<double> _fadeAnim;
  late Animation<double> _shakeAnim;

  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _shakeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _shakeAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -8.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -8.0, end: 8.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 8.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.elasticOut));
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _shakeCtrl.dispose();
    _emailCtrl.dispose();
    _newPassCtrl.dispose();
    _confirmPassCtrl.dispose();
    for (final c in _otpCtrls) c.dispose();
    for (final f in _otpFocusNodes) f.dispose();
    super.dispose();
  }

  void _animateStep(int next) {
    _fadeCtrl.reverse().then((_) {
      setState(() => _step = next);
      _fadeCtrl.forward();
    });
  }

  Future<void> _sendOtp() async {
    if (_emailCtrl.text.isEmpty) {
      _shakeCtrl.forward(from: 0);
      return;
    }
    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 1, milliseconds: 500));
    if (!mounted) return;
    setState(() {
      _loading = false;
      _resendSeconds = 60;
    });
    _startResendTimer();
    _animateStep(1);
  }

  void _startResendTimer() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return false;
      setState(() => _resendSeconds--);
      return _resendSeconds > 0;
    });
  }

  Future<void> _verifyOtp() async {
    final otp = _otpCtrls.map((c) => c.text).join();
    if (otp.length < 6) {
      _shakeCtrl.forward(from: 0);
      return;
    }
    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() => _loading = false);
    _animateStep(2);
  }

  Future<void> _resetPassword() async {
    if (_newPassCtrl.text != _confirmPassCtrl.text) {
      _shakeCtrl.forward(from: 0);
      return;
    }
    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 1, milliseconds: 500));
    if (!mounted) return;
    setState(() => _loading = false);
    _animateStep(3);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0A0E1A), Color(0xFF0D1B2A), Color(0xFF060B14)],
          ),
        ),
        child: SafeArea(
          child: Column(children: [
            // Back button
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
              child: Row(children: [
                if (_step < 3)
                  IconButton(
                    onPressed: _step == 0
                        ? () => Navigator.pop(context)
                        : () => _animateStep(_step - 1),
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: Colors.white),
                  ),
                const Spacer(),
                // Progress dots
                Row(
                    children: List.generate(
                        3,
                        (i) => AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              margin: const EdgeInsets.only(left: 6),
                              width: _step == i ? 24 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: i <= _step
                                    ? AppTheme.accentBlue
                                    : AppTheme.borderColor,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ))),
                const SizedBox(width: 8),
              ]),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: FadeTransition(
                  opacity: _fadeAnim,
                  child: _buildCurrentStep(),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_step) {
      case 0:
        return _buildEmailStep();
      case 1:
        return _buildOtpStep();
      case 2:
        return _buildNewPasswordStep();
      case 3:
        return _buildSuccessStep();
      default:
        return const SizedBox();
    }
  }

  // ── STEP 0: Email Entry ───────────────────────────────────────────────────
  Widget _buildEmailStep() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 32),
      _StepHeader(
        icon: Icons.lock_reset_rounded,
        iconColor: AppTheme.accentBlue,
        iconBg: const Color(0xFF1A2A5E),
        title: 'Forgot Password?',
        subtitle:
            "No worries! Enter your email and we'll send a\nverification code to reset it.",
      ),
      const SizedBox(height: 36),

      AnimatedBuilder(
        animation: _shakeAnim,
        builder: (_, child) => Transform.translate(
            offset: Offset(_shakeAnim.value, 0), child: child),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: _cardDecoration(),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const _FieldLabel('Email Address'),
            const SizedBox(height: 8),
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              style: const TextStyle(color: Colors.white),
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Enter your registered email',
                prefixIcon: Icon(Icons.email_outlined,
                    color: AppTheme.textSecondary, size: 20),
              ),
            ),
            const SizedBox(height: 24),
            _ActionButton(
              label: 'Send Reset Code',
              icon: Icons.send_rounded,
              loading: _loading,
              color: AppTheme.accentBlue,
              onTap: _sendOtp,
            ),
          ]),
        ),
      ),

      const SizedBox(height: 24),

      // Security note
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.accentGreen.withOpacity(0.07),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.accentGreen.withOpacity(0.2)),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.security_rounded,
              color: AppTheme.accentGreen, size: 18),
          const SizedBox(width: 10),
          Expanded(
              child: Text(
            'For your security, the reset link is valid for 10 minutes only.',
            style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontSize: 12,
                height: 1.5),
          )),
        ]),
      ),
      const SizedBox(height: 24),

      Center(
          child: RichText(
              text: TextSpan(
        style: const TextStyle(color: AppTheme.textMuted, fontSize: 14),
        children: [
          const TextSpan(text: 'Remember your password? '),
          TextSpan(
            text: 'Sign In',
            style: const TextStyle(
                color: AppTheme.accentBlue, fontWeight: FontWeight.w700),
            recognizer: TapGestureRecognizer()
              ..onTap = () => Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => const LoginScreen())),
          ),
        ],
      ))),
      const SizedBox(height: 32),
    ]);
  }

  // ── STEP 1: OTP Verification ──────────────────────────────────────────────
  Widget _buildOtpStep() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 32),
      _StepHeader(
        icon: Icons.mark_email_read_rounded,
        iconColor: AppTheme.accentOrange,
        iconBg: const Color(0xFF2A1A08),
        title: 'Check Your Email',
        subtitle: 'We sent a 6-digit code to\n${_emailCtrl.text}',
      ),
      const SizedBox(height: 36),
      AnimatedBuilder(
        animation: _shakeAnim,
        builder: (_, child) => Transform.translate(
            offset: Offset(_shakeAnim.value, 0), child: child),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: _cardDecoration(),
          child: Column(children: [
            const Align(
              alignment: Alignment.centerLeft,
              child: _FieldLabel('Enter Verification Code'),
            ),
            const SizedBox(height: 20),

            // OTP boxes
            Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(6, (i) {
                  return SizedBox(
                    width: 46,
                    height: 56,
                    child: TextField(
                      controller: _otpCtrls[i],
                      focusNode: _otpFocusNodes[i],
                      textAlign: TextAlign.center,
                      maxLength: 1,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800),
                      buildCounter: (_,
                              {required currentLength,
                              required isFocused,
                              maxLength}) =>
                          null,
                      onChanged: (v) {
                        setState(() {});
                        if (v.isNotEmpty && i < 5) {
                          FocusScope.of(context)
                              .requestFocus(_otpFocusNodes[i + 1]);
                        } else if (v.isEmpty && i > 0) {
                          FocusScope.of(context)
                              .requestFocus(_otpFocusNodes[i - 1]);
                        }
                      },
                      decoration: InputDecoration(
                        counterText: '',
                        contentPadding: EdgeInsets.zero,
                        filled: true,
                        fillColor: _otpCtrls[i].text.isNotEmpty
                            ? AppTheme.accentBlue.withOpacity(0.15)
                            : AppTheme.cardBg,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: _otpCtrls[i].text.isNotEmpty
                                ? AppTheme.accentBlue
                                : AppTheme.borderColor,
                            width: _otpCtrls[i].text.isNotEmpty ? 1.5 : 1,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                              color: AppTheme.accentBlue, width: 2),
                        ),
                      ),
                    ),
                  );
                })),

            const SizedBox(height: 24),
            _ActionButton(
              label: 'Verify Code',
              icon: Icons.verified_rounded,
              loading: _loading,
              color: AppTheme.accentOrange,
              onTap: _verifyOtp,
            ),
            const SizedBox(height: 20),

            // Resend timer
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(
                _resendSeconds > 0
                    ? "Didn't receive it? Resend in ${_resendSeconds}s"
                    : "Didn't receive the code?",
                style: const TextStyle(
                    color: AppTheme.textSecondary, fontSize: 13),
              ),
              if (_resendSeconds == 0) ...[
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: _sendOtp,
                  child: const Text('Resend',
                      style: TextStyle(
                          color: AppTheme.accentBlue,
                          fontWeight: FontWeight.w700,
                          fontSize: 13)),
                ),
              ],
            ]),
          ]),
        ),
      ),
      const SizedBox(height: 32),
    ]);
  }

  // ── STEP 2: New Password ──────────────────────────────────────────────────
  Widget _buildNewPasswordStep() {
    final passMatch = _confirmPassCtrl.text.isNotEmpty &&
        _confirmPassCtrl.text == _newPassCtrl.text;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 32),
      _StepHeader(
        icon: Icons.key_rounded,
        iconColor: const Color(0xFF8B5CF6),
        iconBg: const Color(0xFF1A1230),
        title: 'Create New Password',
        subtitle:
            'Your new password must be different\nfrom your previous password.',
      ),
      const SizedBox(height: 36),
      AnimatedBuilder(
        animation: _shakeAnim,
        builder: (_, child) => Transform.translate(
            offset: Offset(_shakeAnim.value, 0), child: child),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: _cardDecoration(),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const _FieldLabel('New Password'),
            const SizedBox(height: 8),
            TextField(
              controller: _newPassCtrl,
              obscureText: _obscureNew,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Enter new password',
                prefixIcon: const Icon(Icons.lock_outline,
                    color: AppTheme.textSecondary, size: 20),
                suffixIcon: IconButton(
                  icon: Icon(
                      _obscureNew
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppTheme.textSecondary,
                      size: 20),
                  onPressed: () => setState(() => _obscureNew = !_obscureNew),
                ),
              ),
            ),
            const SizedBox(height: 8),
            // Password requirements
            _PasswordRequirements(password: _newPassCtrl.text),
            const SizedBox(height: 16),

            const _FieldLabel('Confirm New Password'),
            const SizedBox(height: 8),
            TextField(
              controller: _confirmPassCtrl,
              obscureText: _obscureConfirm,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Re-enter new password',
                prefixIcon: const Icon(Icons.lock_outline,
                    color: AppTheme.textSecondary, size: 20),
                suffixIcon: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (_confirmPassCtrl.text.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: Icon(
                        passMatch
                            ? Icons.check_circle_rounded
                            : Icons.cancel_rounded,
                        size: 18,
                        color: passMatch
                            ? AppTheme.accentGreen
                            : AppTheme.accentRed,
                      ),
                    ),
                  IconButton(
                    icon: Icon(
                        _obscureConfirm
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: AppTheme.textSecondary,
                        size: 20),
                    onPressed: () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
                  ),
                ]),
              ),
            ),
            if (_confirmPassCtrl.text.isNotEmpty && !passMatch)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 2),
                child: Text('Passwords do not match',
                    style: TextStyle(color: AppTheme.accentRed, fontSize: 11)),
              ),
            const SizedBox(height: 24),

            _ActionButton(
              label: 'Reset Password',
              icon: Icons.check_circle_rounded,
              loading: _loading,
              color: const Color(0xFF8B5CF6),
              onTap: _resetPassword,
            ),
          ]),
        ),
      ),
      const SizedBox(height: 32),
    ]);
  }

  // ── STEP 3: Success ───────────────────────────────────────────────────────
  Widget _buildSuccessStep() {
    return Column(children: [
      const SizedBox(height: 80),
      Center(
          child: Column(children: [
        // Animated success ring
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 800),
          curve: Curves.elasticOut,
          builder: (_, v, child) => Transform.scale(scale: v, child: child),
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.accentGreen.withOpacity(0.1),
              border: Border.all(
                  color: AppTheme.accentGreen.withOpacity(0.4), width: 2),
              boxShadow: [
                BoxShadow(
                    color: AppTheme.accentGreen.withOpacity(0.2),
                    blurRadius: 40,
                    spreadRadius: 10)
              ],
            ),
            child: const Icon(Icons.check_circle_rounded,
                size: 64, color: AppTheme.accentGreen),
          ),
        ),
        const SizedBox(height: 32),
        const Text(
          'Password Reset!',
          style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.5),
        ),
        const SizedBox(height: 12),
        Text(
          'Your password has been successfully\nreset. You can now sign in.',
          textAlign: TextAlign.center,
          style: TextStyle(
              color: Colors.white.withOpacity(0.5), fontSize: 14, height: 1.6),
        ),
        const SizedBox(height: 48),

        // Tips card
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppTheme.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.borderColor),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Security Tips',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            ...[
              'Never share your password with anyone',
              'Enable two-factor authentication',
              'Use a unique password for TradePro',
            ].map((tip) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(children: [
                    const Icon(Icons.tips_and_updates_rounded,
                        size: 14, color: AppTheme.accentOrange),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(tip,
                            style: const TextStyle(
                                color: AppTheme.textSecondary, fontSize: 12))),
                  ]),
                )),
          ]),
        ),
        const SizedBox(height: 40),

        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: () => Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
              (_) => false,
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentBlue,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Back to Sign In',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  SizedBox(width: 8),
                  Icon(Icons.login_rounded, size: 18),
                ]),
          ),
        ),
      ])),
      const SizedBox(height: 40),
    ]);
  }

  BoxDecoration _cardDecoration() => BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderColor),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 30,
              offset: const Offset(0, 10))
        ],
      );
}

// ─── Shared Widgets ───────────────────────────────────────────────────────────

class _StepHeader extends StatelessWidget {
  final IconData icon;
  final Color iconColor, iconBg;
  final String title, subtitle;
  const _StepHeader(
      {required this.icon,
      required this.iconColor,
      required this.iconBg,
      required this.title,
      required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: iconColor.withOpacity(0.3))),
        child: Icon(icon, color: iconColor, size: 32),
      ),
      const SizedBox(height: 20),
      Text(title,
          style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.5)),
      const SizedBox(height: 8),
      Text(subtitle,
          style: TextStyle(
              color: Colors.white.withOpacity(0.5), fontSize: 14, height: 1.6)),
    ]);
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);
  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w500),
      );
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool loading;
  final Color color;
  final VoidCallback onTap;
  const _ActionButton(
      {required this.label,
      required this.icon,
      required this.loading,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: loading ? null : onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          disabledBackgroundColor: color.withOpacity(0.5),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 0,
        ),
        child: loading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2.5))
            : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(width: 8),
                Icon(icon, size: 18),
              ]),
      ),
    );
  }
}

class _PasswordRequirements extends StatelessWidget {
  final String password;
  const _PasswordRequirements({required this.password});

  @override
  Widget build(BuildContext context) {
    final rules = [
      {'label': 'At least 8 characters', 'met': password.length >= 8},
      {
        'label': 'One uppercase letter (A-Z)',
        'met': password.contains(RegExp(r'[A-Z]'))
      },
      {'label': 'One number (0-9)', 'met': password.contains(RegExp(r'[0-9]'))},
      {
        'label': 'One special character (!@#\$)',
        'met': password.contains(RegExp(r'[!@#\$%^&*]'))
      },
    ];
    return Column(
        children: rules.map((r) {
      final met = r['met'] as bool;
      return Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Row(children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Icon(
              met
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              key: ValueKey(met),
              size: 14,
              color: met ? AppTheme.accentGreen : AppTheme.textMuted,
            ),
          ),
          const SizedBox(width: 6),
          Text(r['label'] as String,
              style: TextStyle(
                color: met ? AppTheme.accentGreen : AppTheme.textMuted,
                fontSize: 11,
                fontWeight: met ? FontWeight.w600 : FontWeight.w400,
              )),
        ]),
      );
    }).toList());
  }
}

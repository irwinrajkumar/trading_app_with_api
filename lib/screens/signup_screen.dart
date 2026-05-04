import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';
import 'main_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen>
    with TickerProviderStateMixin {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _referralCtrl = TextEditingController();

  bool _obscurePass = true;
  bool _obscureConfirm = true;
  bool _loading = false;
  bool _agreeTerms = false;
  String? _selectedAccountType = 'Individual';
  int _currentStep = 0; // 0 = personal, 1 = security, 2 = verify

  late AnimationController _fadeCtrl;
  late AnimationController _slideCtrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  final _formKey = GlobalKey<FormState>();

  // Password strength
  String get _password => _passCtrl.text;
  int get _passStrength {
    int score = 0;
    if (_password.length >= 8) score++;
    if (_password.contains(RegExp(r'[A-Z]'))) score++;
    if (_password.contains(RegExp(r'[0-9]'))) score++;
    if (_password.contains(RegExp(r'[!@#\$%^&*]'))) score++;
    return score;
  }

  Color get _strengthColor {
    if (_passStrength <= 1) return AppTheme.accentRed;
    if (_passStrength <= 2) return AppTheme.accentOrange;
    if (_passStrength == 3) return const Color(0xFFEAB308);
    return AppTheme.accentGreen;
  }

  String get _strengthLabel {
    if (_passStrength <= 1) return 'Weak';
    if (_passStrength <= 2) return 'Fair';
    if (_passStrength == 3) return 'Good';
    return 'Strong';
  }

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _slideCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOut));
    _fadeCtrl.forward();
    _slideCtrl.forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _slideCtrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    _referralCtrl.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    if (!_agreeTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please agree to Terms & Privacy Policy'),
          backgroundColor: AppTheme.accentRed,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }
    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const MainScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FadeTransition(
        opacity: _fadeAnim,
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0A0E1A), Color(0xFF0D1B2A), Color(0xFF060B14)],
            ),
          ),
          child: SafeArea(
            child: Column(children: [
              // Top bar
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
                child: Row(children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: Colors.white),
                  ),
                  const Spacer(),
                  // Step indicators
                  Row(
                      children: List.generate(
                          3,
                          (i) => AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                margin: const EdgeInsets.only(left: 6),
                                width: _currentStep == i ? 24 : 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: i <= _currentStep
                                      ? AppTheme.accentBlue
                                      : AppTheme.borderColor,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ))),
                ]),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: SlideTransition(
                    position: _slideAnim,
                    child: Form(
                      key: _formKey,
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 24),

                            // Logo + Title
                            Center(
                                child: Column(children: [
                              Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      AppTheme.accentBlue,
                                      Color(0xFF8B5CF6)
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(22),
                                  boxShadow: [
                                    BoxShadow(
                                        color: AppTheme.accentBlue
                                            .withOpacity(0.4),
                                        blurRadius: 24,
                                        spreadRadius: 0),
                                  ],
                                ),
                                child: const Icon(
                                    Icons.candlestick_chart_rounded,
                                    size: 36,
                                    color: Colors.white),
                              ),
                              const SizedBox(height: 18),
                              const Text(
                                'Create Account',
                                style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    letterSpacing: -0.8),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Join 10M+ traders on TradePro',
                                style: TextStyle(
                                    color: Colors.white.withOpacity(0.5),
                                    fontSize: 14),
                              ),
                            ])),
                            const SizedBox(height: 32),

                            // Benefits strip
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 14, horizontal: 16),
                              decoration: BoxDecoration(
                                color: AppTheme.accentBlue.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                    color:
                                        AppTheme.accentBlue.withOpacity(0.2)),
                              ),
                              child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  children: [
                                    _BenefitChip(
                                        icon: Icons.lock_rounded,
                                        label: 'Secure'),
                                    _VertDivider(),
                                    _BenefitChip(
                                        icon: Icons.flash_on_rounded,
                                        label: 'Fast'),
                                    _VertDivider(),
                                    _BenefitChip(
                                        icon: Icons.verified_rounded,
                                        label: 'Regulated'),
                                  ]),
                            ),
                            const SizedBox(height: 28),

                            // ── Form Card ──────────────────────────────
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: AppTheme.cardBg,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: AppTheme.borderColor),
                                boxShadow: [
                                  BoxShadow(
                                      color: Colors.black.withOpacity(0.3),
                                      blurRadius: 30,
                                      offset: const Offset(0, 10)),
                                ],
                              ),
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // ── Account Type selector ──
                                    _SectionLabel('Account Type'),
                                    const SizedBox(height: 10),
                                    Row(
                                        children: ['Individual', 'Business']
                                            .map((type) {
                                      final selected =
                                          _selectedAccountType == type;
                                      return Expanded(
                                          child: GestureDetector(
                                        onTap: () => setState(
                                            () => _selectedAccountType = type),
                                        child: AnimatedContainer(
                                          duration:
                                              const Duration(milliseconds: 200),
                                          margin: EdgeInsets.only(
                                              right:
                                                  type == 'Individual' ? 8 : 0),
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 12),
                                          decoration: BoxDecoration(
                                            color: selected
                                                ? AppTheme.accentBlue
                                                    .withOpacity(0.15)
                                                : Colors.transparent,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            border: Border.all(
                                                color: selected
                                                    ? AppTheme.accentBlue
                                                    : AppTheme.borderColor,
                                                width: selected ? 1.5 : 1),
                                          ),
                                          child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  type == 'Individual'
                                                      ? Icons.person_rounded
                                                      : Icons.business_rounded,
                                                  size: 16,
                                                  color: selected
                                                      ? AppTheme.accentBlue
                                                      : AppTheme.textMuted,
                                                ),
                                                const SizedBox(width: 6),
                                                Text(type,
                                                    style: TextStyle(
                                                      color: selected
                                                          ? AppTheme.accentBlue
                                                          : AppTheme
                                                              .textSecondary,
                                                      fontWeight: selected
                                                          ? FontWeight.w700
                                                          : FontWeight.w500,
                                                      fontSize: 13,
                                                    )),
                                              ]),
                                        ),
                                      ));
                                    }).toList()),
                                    const SizedBox(height: 22),

                                    // ── Full Name ──
                                    _FieldLabel('Full Name'),
                                    const SizedBox(height: 8),
                                    _buildTextField(
                                      controller: _nameCtrl,
                                      hint: 'Enter your full name',
                                      icon: Icons.person_outline_rounded,
                                      textCapitalization:
                                          TextCapitalization.words,
                                    ),
                                    const SizedBox(height: 16),

                                    // ── Email ──
                                    _FieldLabel('Email Address'),
                                    const SizedBox(height: 8),
                                    _buildTextField(
                                      controller: _emailCtrl,
                                      hint: 'Enter your email',
                                      icon: Icons.email_outlined,
                                      keyboardType: TextInputType.emailAddress,
                                    ),
                                    const SizedBox(height: 16),

                                    // ── Password ──
                                    _FieldLabel('Password'),
                                    const SizedBox(height: 8),
                                    TextField(
                                      controller: _passCtrl,
                                      obscureText: _obscurePass,
                                      onChanged: (_) => setState(() {}),
                                      style:
                                          const TextStyle(color: Colors.white),
                                      decoration: InputDecoration(
                                        hintText: 'Create a strong password',
                                        prefixIcon: const Icon(
                                            Icons.lock_outline,
                                            color: AppTheme.textSecondary,
                                            size: 20),
                                        suffixIcon: IconButton(
                                          icon: Icon(
                                              _obscurePass
                                                  ? Icons
                                                      .visibility_off_outlined
                                                  : Icons.visibility_outlined,
                                              color: AppTheme.textSecondary,
                                              size: 20),
                                          onPressed: () => setState(() =>
                                              _obscurePass = !_obscurePass),
                                        ),
                                      ),
                                    ),
                                    // Strength bar
                                    if (_passCtrl.text.isNotEmpty) ...[
                                      const SizedBox(height: 10),
                                      _PasswordStrengthBar(
                                          strength: _passStrength,
                                          color: _strengthColor,
                                          label: _strengthLabel),
                                    ],
                                    const SizedBox(height: 16),

                                    // ── Confirm Password ──
                                    _FieldLabel('Confirm Password'),
                                    const SizedBox(height: 8),
                                    TextField(
                                      controller: _confirmCtrl,
                                      obscureText: _obscureConfirm,
                                      onChanged: (_) => setState(() {}),
                                      style:
                                          const TextStyle(color: Colors.white),
                                      decoration: InputDecoration(
                                        hintText: 'Re-enter your password',
                                        prefixIcon: const Icon(
                                            Icons.lock_outline,
                                            color: AppTheme.textSecondary,
                                            size: 20),
                                        suffixIcon: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              if (_confirmCtrl.text.isNotEmpty)
                                                Icon(
                                                  _confirmCtrl.text ==
                                                          _passCtrl.text
                                                      ? Icons
                                                          .check_circle_rounded
                                                      : Icons.cancel_rounded,
                                                  size: 18,
                                                  color: _confirmCtrl.text ==
                                                          _passCtrl.text
                                                      ? AppTheme.accentGreen
                                                      : AppTheme.accentRed,
                                                ),
                                              IconButton(
                                                icon: Icon(
                                                    _obscureConfirm
                                                        ? Icons
                                                            .visibility_off_outlined
                                                        : Icons
                                                            .visibility_outlined,
                                                    color:
                                                        AppTheme.textSecondary,
                                                    size: 20),
                                                onPressed: () => setState(() =>
                                                    _obscureConfirm =
                                                        !_obscureConfirm),
                                              ),
                                            ]),
                                      ),
                                    ),
                                    const SizedBox(height: 16),

                                    // ── Referral Code (optional) ──
                                    _FieldLabel('Referral Code (optional)'),
                                    const SizedBox(height: 8),
                                    _buildTextField(
                                      controller: _referralCtrl,
                                      hint: 'Enter referral code',
                                      icon: Icons.card_giftcard_rounded,
                                    ),
                                    const SizedBox(height: 24),

                                    // ── Terms checkbox ──
                                    GestureDetector(
                                      onTap: () => setState(
                                          () => _agreeTerms = !_agreeTerms),
                                      child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            AnimatedContainer(
                                              duration: const Duration(
                                                  milliseconds: 200),
                                              width: 22,
                                              height: 22,
                                              decoration: BoxDecoration(
                                                color: _agreeTerms
                                                    ? AppTheme.accentBlue
                                                    : Colors.transparent,
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                                border: Border.all(
                                                    color: _agreeTerms
                                                        ? AppTheme.accentBlue
                                                        : AppTheme.borderColor,
                                                    width: 1.5),
                                              ),
                                              child: _agreeTerms
                                                  ? const Icon(
                                                      Icons.check_rounded,
                                                      size: 14,
                                                      color: Colors.white)
                                                  : null,
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                                child: RichText(
                                              text: TextSpan(
                                                style: TextStyle(
                                                    color: Colors.white
                                                        .withOpacity(0.6),
                                                    fontSize: 13,
                                                    height: 1.5),
                                                children: [
                                                  const TextSpan(
                                                      text: 'I agree to the '),
                                                  TextSpan(
                                                    text: 'Terms of Service',
                                                    style: const TextStyle(
                                                        color:
                                                            AppTheme.accentBlue,
                                                        fontWeight:
                                                            FontWeight.w600),
                                                    recognizer:
                                                        TapGestureRecognizer()
                                                          ..onTap = () {},
                                                  ),
                                                  const TextSpan(text: ' and '),
                                                  TextSpan(
                                                    text: 'Privacy Policy',
                                                    style: const TextStyle(
                                                        color:
                                                            AppTheme.accentBlue,
                                                        fontWeight:
                                                            FontWeight.w600),
                                                    recognizer:
                                                        TapGestureRecognizer()
                                                          ..onTap = () {},
                                                  ),
                                                ],
                                              ),
                                            )),
                                          ]),
                                    ),
                                    const SizedBox(height: 24),

                                    // ── Create Account Button ──
                                    SizedBox(
                                      width: double.infinity,
                                      height: 54,
                                      child: ElevatedButton(
                                        onPressed: _loading ? null : _signUp,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppTheme.accentBlue,
                                          disabledBackgroundColor: AppTheme
                                              .accentBlue
                                              .withOpacity(0.5),
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(14)),
                                          elevation: 0,
                                        ),
                                        child: _loading
                                            ? const SizedBox(
                                                width: 24,
                                                height: 24,
                                                child:
                                                    CircularProgressIndicator(
                                                        color: Colors.white,
                                                        strokeWidth: 2.5))
                                            : const Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                    Text('Create Account',
                                                        style: TextStyle(
                                                            fontSize: 16,
                                                            fontWeight:
                                                                FontWeight
                                                                    .w700)),
                                                    SizedBox(width: 8),
                                                    Icon(
                                                        Icons
                                                            .arrow_forward_rounded,
                                                        size: 18),
                                                  ]),
                                      ),
                                    ),
                                    const SizedBox(height: 16),

                                    // ── Divider ──
                                    Row(children: [
                                      Expanded(
                                          child: Divider(
                                              color: AppTheme.borderColor)),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12),
                                        child: Text('or sign up with',
                                            style: TextStyle(
                                                color: AppTheme.textMuted,
                                                fontSize: 12)),
                                      ),
                                      Expanded(
                                          child: Divider(
                                              color: AppTheme.borderColor)),
                                    ]),
                                    const SizedBox(height: 16),

                                    // ── Social buttons ──
                                    Row(children: [
                                      Expanded(
                                          child: _SocialButton(
                                        icon: Icons.g_mobiledata_rounded,
                                        label: 'Google',
                                        onTap: () {},
                                      )),
                                      const SizedBox(width: 12),
                                      Expanded(
                                          child: _SocialButton(
                                        icon: Icons.apple_rounded,
                                        label: 'Apple',
                                        onTap: () {},
                                      )),
                                    ]),
                                  ]),
                            ),

                            const SizedBox(height: 24),

                            // ── Bottom sign in link ──
                            Center(
                                child: RichText(
                              text: TextSpan(
                                style: TextStyle(
                                    color: AppTheme.textMuted, fontSize: 14),
                                children: [
                                  const TextSpan(
                                      text: 'Already have an account? '),
                                  TextSpan(
                                    text: 'Sign In',
                                    style: const TextStyle(
                                        color: AppTheme.accentBlue,
                                        fontWeight: FontWeight.w700),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () => Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                              builder: (_) =>
                                                  const LoginScreen())),
                                  ),
                                ],
                              ),
                            )),
                            const SizedBox(height: 32),
                          ]),
                    ),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: AppTheme.textSecondary, size: 20),
      ),
    );
  }
}

// ─── Helper Widgets ───────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5),
      );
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

class _VertDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 28, color: AppTheme.borderColor);
}

class _BenefitChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _BenefitChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Icon(icon, color: AppTheme.accentBlue, size: 20),
      const SizedBox(height: 4),
      Text(label,
          style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600)),
    ]);
  }
}

class _PasswordStrengthBar extends StatelessWidget {
  final int strength;
  final Color color;
  final String label;
  const _PasswordStrengthBar(
      {required this.strength, required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(
          children: List.generate(
              4,
              (i) => Expanded(
                    child: Container(
                      margin: EdgeInsets.only(right: i < 3 ? 4 : 0),
                      height: 3,
                      decoration: BoxDecoration(
                        color: i < strength ? color : AppTheme.borderColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ))),
      const SizedBox(height: 4),
      Text('Password strength: $label',
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.w600)),
    ]);
  }
}

class _SocialButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _SocialButton(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.borderColor),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: Colors.white, size: 22),
          const SizedBox(width: 8),
          Text(label,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14)),
        ]),
      ),
    );
  }
}

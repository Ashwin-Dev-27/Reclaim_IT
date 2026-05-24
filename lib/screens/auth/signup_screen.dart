import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:pinput/pinput.dart';
import '../../controllers/auth_controller.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen>
    with TickerProviderStateMixin {
  final AuthController _auth = Get.find<AuthController>();
  late final AnimationController _fadeCtrl;
  late final Animation<double> _fade;

  // Step controllers
  final PageController _pageCtrl = PageController();
  int _currentStep = 0;

  // Step 1 – Personal Info
  final _nameCtrl = TextEditingController();
  final _batchCtrl = TextEditingController();
  final _regCtrl = TextEditingController();
  final _branchCtrl = TextEditingController();

  // Step 2 – Account
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _obscureConfirm = true;

  // Step 3 – Phone OTP
  final _phoneCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();

  final _step1Key = GlobalKey<FormState>();
  final _step2Key = GlobalKey<FormState>();

  static const _indigo = Color(0xFF4F46E5);
  static const _darkIndigo = Color(0xFF1E1B4B);
  static const _violet = Color(0xFF7C3AED);

  @override
  void initState() {
    super.initState();
    _fadeCtrl =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _fade = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeIn);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _pageCtrl.dispose();
    _nameCtrl.dispose();
    _batchCtrl.dispose();
    _regCtrl.dispose();
    _branchCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmPassCtrl.dispose();
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep == 0) {
      if (!_step1Key.currentState!.validate()) return;
    } else if (_currentStep == 1) {
      if (!_step2Key.currentState!.validate()) return;
    }
    setState(() => _currentStep++);
    _pageCtrl.animateToPage(_currentStep,
        duration: const Duration(milliseconds: 350), curve: Curves.easeInOut);
  }

  void _prevStep() {
    if (_currentStep == 0) {
      Get.back();
      return;
    }
    setState(() => _currentStep--);
    _pageCtrl.animateToPage(_currentStep,
        duration: const Duration(milliseconds: 350), curve: Curves.easeInOut);
  }

  Future<void> _createAccount() async {
    // Phone is optional if OTP was sent; signup proceeds
    await _auth.signUpWithEmail(
      email: _emailCtrl.text.trim(),
      password: _passCtrl.text.trim(),
      name: _nameCtrl.text.trim(),
      regNumber: _regCtrl.text.trim(),
      batchYear: _batchCtrl.text.trim(),
      branch: _branchCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_darkIndigo, _indigo, _violet],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fade,
            child: Column(
              children: [
                // ── Header ──
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: _prevStep,
                        child: const Icon(Icons.arrow_back_ios,
                            color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Create Account',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                    ],
                  ),
                ),

                // ── Step indicator ──
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: List.generate(3, (i) {
                      final active = i <= _currentStep;
                      return Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          height: 4,
                          decoration: BoxDecoration(
                            color: active
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _stepLabel('Personal Info', 0),
                      _stepLabel('Account', 1),
                      _stepLabel('Phone OTP', 2),
                    ],
                  ),
                ),

                // ── Page content ──
                Expanded(
                  child: PageView(
                    controller: _pageCtrl,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildStep1(),
                      _buildStep2(),
                      _buildStep3(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _stepLabel(String text, int step) {
    final active = step <= _currentStep;
    return Text(
      text,
      style: TextStyle(
        fontSize: 11,
        color: active ? Colors.white : Colors.white.withValues(alpha: 0.45),
        fontWeight: active ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }

  // ── STEP 1: Personal Information ──────────────────────────────────
  Widget _buildStep1() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      child: Form(
        key: _step1Key,
        child: Column(
          children: [
            _card(children: [
              _sectionTitle('Personal Information'),
              const SizedBox(height: 16),
              _formField(
                controller: _nameCtrl,
                label: 'Full Name',
                icon: Icons.person,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Name is required' : null,
              ),
              const SizedBox(height: 14),
              _formField(
                controller: _regCtrl,
                label: 'Registration Number',
                icon: Icons.badge,
                maxLength: 11,
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Registration number is required'
                    : null,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _batchCtrl.text.isEmpty ? null : _batchCtrl.text,
                decoration: _inputDecoration('Batch Year', Icons.calendar_today),
                items: List.generate(10, (index) => (DateTime.now().year - 4 + index).toString())
                    .map((year) => DropdownMenuItem(value: year, child: Text(year)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) _batchCtrl.text = val;
                },
                validator: (v) => v == null || v.isEmpty ? 'Batch year required' : null,
              ),
              const SizedBox(height: 14),
              _formField(
                controller: _branchCtrl,
                label: 'Branch / Department',
                icon: Icons.school,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Branch is required' : null,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _nextStep,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _indigo,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Continue',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white)),
                ),
              ),
            ]),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () => Get.back(),
              child: Text('Already have an account? Sign In',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      decoration: TextDecoration.underline,
                      decorationColor: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  // ── STEP 2: Account ───────────────────────────────────────────────
  Widget _buildStep2() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      child: Form(
        key: _step2Key,
        child: _card(children: [
          _sectionTitle('Account Details'),
          const SizedBox(height: 16),
          _formField(
            controller: _emailCtrl,
            label: 'Email Address',
            icon: Icons.email,
            inputType: TextInputType.emailAddress,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Email is required';
              if (!GetUtils.isEmail(v.trim())) return 'Enter a valid email';
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _passCtrl,
            obscureText: _obscurePass,
            decoration: _inputDecoration('Password', Icons.lock).copyWith(
              suffixIcon: IconButton(
                icon: Icon(_obscurePass
                    ? Icons.visibility_off
                    : Icons.visibility),
                onPressed: () =>
                    setState(() => _obscurePass = !_obscurePass),
              ),
            ),
            onChanged: (val) => setState(() {}),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Password is required';
              if (v.length < 8) return 'Minimum 8 characters';
              if (!RegExp(r'(?=.*[A-Za-z])').hasMatch(v)) return 'Must contain at least 1 letter';
              if (!RegExp(r'(?=.*\d)').hasMatch(v)) return 'Must contain at least 1 number';
              if (!RegExp(r'(?=.*[@$!%*#?&_\-])').hasMatch(v)) return 'Must contain at least 1 special char';
              if (RegExp(r'^(123|abc|qwe|zxc)').hasMatch(v.toLowerCase())) return 'Password is too simple';
              return null;
            },
          ),
          if (_passCtrl.text.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _strengthIndicator()),
              ],
            ),
          ],
          const SizedBox(height: 14),
          TextFormField(
            controller: _confirmPassCtrl,
            obscureText: _obscureConfirm,
            decoration:
                _inputDecoration('Confirm Password', Icons.lock_outline)
                    .copyWith(
              suffixIcon: IconButton(
                icon: Icon(_obscureConfirm
                    ? Icons.visibility_off
                    : Icons.visibility),
                onPressed: () =>
                    setState(() => _obscureConfirm = !_obscureConfirm),
              ),
            ),
            validator: (v) {
              if (v != _passCtrl.text) return 'Passwords do not match';
              return null;
            },
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _nextStep,
              style: ElevatedButton.styleFrom(
                backgroundColor: _indigo,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Continue',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white)),
            ),
          ),
        ]),
      ),
    );
  }

  // ── STEP 3: Phone OTP ─────────────────────────────────────────────
  Widget _buildStep3() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      child: Obx(() {
        final otpSent = _auth.otpSent.value;
        return _card(children: [
          _sectionTitle('Phone Verification'),
          const SizedBox(height: 8),
          Text(
            'Enter your mobile number to receive a verification code.',
            style: TextStyle(fontSize: 13, color: Colors.grey[600]),
          ),
          const SizedBox(height: 20),

          // Phone number field
          TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            enabled: !otpSent,
            decoration: _inputDecoration(
                    'Phone Number (e.g. +91XXXXXXXXXX)', Icons.phone)
                .copyWith(
              suffixIcon: otpSent
                  ? const Icon(Icons.check_circle, color: Colors.green)
                  : null,
            ),
          ),
          const SizedBox(height: 12),

          if (!otpSent)
            SizedBox(
              width: double.infinity,
              child: Obx(() => OutlinedButton.icon(
                    onPressed: _auth.isLoading.value
                        ? null
                        : () => _auth.sendPhoneOtp(_phoneCtrl.text.trim()),
                    icon: _auth.isLoading.value
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child:
                                CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.send),
                    label: const Text('Send OTP'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      side: const BorderSide(color: _indigo),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  )),
            ),

          if (otpSent) ...[
            const SizedBox(height: 20),
            const Text(
              'Enter the 6-digit code sent to your phone:',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 16),
            Center(
              child: Pinput(
                controller: _otpCtrl,
                length: 6,
                defaultPinTheme: PinTheme(
                  width: 46,
                  height: 54,
                  textStyle: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                focusedPinTheme: PinTheme(
                  width: 46,
                  height: 54,
                  textStyle: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                  decoration: BoxDecoration(
                    border: Border.all(color: _indigo, width: 2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onCompleted: (pin) => _verifyAndCreate(pin),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                _auth.otpSent.value = false;
                _otpCtrl.clear();
              },
              child: const Text('Change phone number',
                  style: TextStyle(color: _indigo)),
            ),
          ],

          // OTP error display
          Obx(() {
            if (_auth.otpError.value.isNotEmpty) {
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_auth.otpError.value,
                    style: const TextStyle(color: Colors.red, fontSize: 12)),
              );
            }
            return const SizedBox.shrink();
          }),

          const SizedBox(height: 20),
          // Skip phone and create account directly
          SizedBox(
            width: double.infinity,
            child: Obx(() => ElevatedButton(
                  onPressed: _auth.isLoading.value ? null : _createAccount,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _indigo,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _auth.isLoading.value
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : const Text('Create Account',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white)),
                )),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'Phone OTP is optional but recommended',
              style:
                  TextStyle(fontSize: 11, color: Colors.grey[500]),
            ),
          ),
        ]);
      }),
    );
  }

  Future<void> _verifyAndCreate(String pin) async {
    final verified = await _auth.verifyPhoneOtp(pin);
    if (verified) {
      await _createAccount();
    }
  }

  Widget _card({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 24,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: _darkIndigo),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon, {int? maxLength}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.grey),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _indigo, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red),
      ),
      filled: true,
      fillColor: Colors.grey[50],
      counterText: maxLength != null ? null : '',
    );
  }

  Widget _formField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscure = false,
    TextInputType? inputType,
    List<TextInputFormatter>? formatters,
    String? Function(String?)? validator,
    int? maxLength,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: inputType,
      inputFormatters: formatters,
      validator: validator,
      maxLength: maxLength,
      decoration: _inputDecoration(label, icon, maxLength: maxLength),
    );
  }

  Widget _strengthIndicator() {
    final pass = _passCtrl.text;
    double strength = 0;
    if (pass.length >= 8) strength += 0.25;
    if (RegExp(r'[A-Z]').hasMatch(pass)) strength += 0.25;
    if (RegExp(r'[0-9]').hasMatch(pass)) strength += 0.25;
    if (RegExp(r'[!@#\$&*~]').hasMatch(pass)) strength += 0.25;

    Color color = Colors.red;
    String text = 'Weak';
    if (strength > 0.5) {
      color = Colors.orange;
      text = 'Fair';
    }
    if (strength > 0.75) {
      color = Colors.green;
      text = 'Strong';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinearProgressIndicator(
          value: strength,
          backgroundColor: Colors.grey[300],
          color: color,
          minHeight: 4,
          borderRadius: BorderRadius.circular(2),
        ),
        const SizedBox(height: 4),
        Text('Password Strength: $text', style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

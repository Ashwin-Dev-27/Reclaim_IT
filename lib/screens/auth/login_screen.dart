import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pinput/pinput.dart';
import '../../controllers/auth_controller.dart';
import '../../services/connectivity_service.dart';
import '../home/home_screen.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();

  bool _obscurePass = true;
  bool _isAdminMode = false;
  // 0 = email/pass tab, 1 = phone OTP tab
  int _loginTab = 0;

  final AuthController _auth = Get.find<AuthController>();
  late final AnimationController _fadeCtrl;
  late final Animation<double> _fade;

  static const _indigo = Color(0xFF4F46E5);
  static const _darkIndigo = Color(0xFF1E1B4B);
  static const _violet = Color(0xFF7C3AED);

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _fade = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeIn);
    _fadeCtrl.forward();
    // Check internet on load
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkInternet());
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  void _checkInternet() {
    final conn = Get.find<ConnectivityService>();
    if (!conn.isConnected.value) {
      _showNoInternetDialog();
    }
  }

  void _showNoInternetDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Obx(() {
        final conn = Get.find<ConnectivityService>();
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.wifi_off, color: Colors.red, size: 28),
              SizedBox(width: 10),
              Text('No Internet'),
            ],
          ),
          content: const Text(
            'ReclaimIt requires an internet connection to keep your data synced and secure.\n\nPlease connect to WiFi or mobile data and try again.',
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                if (conn.isConnected.value) {
                  Navigator.pop(ctx);
                } else {
                  Get.snackbar('Still Offline',
                      'Please check your internet connection.',
                      snackPosition: SnackPosition.BOTTOM);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: _indigo),
              child: const Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      }),
    );
  }

  void _onToggleMode(bool admin) {
    setState(() {
      _isAdminMode = admin;
      _loginTab = 0; // always email mode for admin
      if (admin) {
        _emailCtrl.text = 'admin@reclaimit.com';
      } else {
        _emailCtrl.clear();
      }
    });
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
            child: SingleChildScrollView(
              padding:
                  const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 24),

                  // ── Logo ──
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 6),
                        )
                      ],
                    ),
                    child: const Center(
                      child: Text('🔍', style: TextStyle(fontSize: 38)),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text('ReclaimIt',
                      style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 1.0)),
                  const SizedBox(height: 6),
                  Obx(() {
                    final conn = Get.find<ConnectivityService>();
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          conn.isConnected.value ? Icons.wifi : Icons.wifi_off,
                          size: 14,
                          color: conn.isConnected.value
                              ? Colors.greenAccent
                              : Colors.redAccent,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          conn.isConnected.value
                              ? (_isAdminMode ? 'Admin Dashboard' : 'Welcome back!')
                              : 'No internet connection',
                          style: TextStyle(
                              fontSize: 13,
                              color: conn.isConnected.value
                                  ? Colors.white.withValues(alpha: 0.75)
                                  : Colors.redAccent),
                        ),
                      ],
                    );
                  }),

                  const SizedBox(height: 28),

                  // ── Role Toggle (Student / Admin) ──
                  if (!_isAdminMode || true)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.all(4),
                      child: Row(
                        children: [
                          _roleTab('Student', Icons.person, false),
                          _roleTab(
                              'Admin', Icons.admin_panel_settings, true),
                        ],
                      ),
                    ),

                  const SizedBox(height: 20),

                  // ── Login Method Tabs (Email / Phone OTP) – only for students ──
                  if (!_isAdminMode)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.all(3),
                      child: Row(
                        children: [
                          _loginTabBtn('Email & Password', Icons.email, 0),
                          _loginTabBtn('Phone OTP', Icons.phone, 1),
                        ],
                      ),
                    ),

                  const SizedBox(height: 20),

                  // ── Form card ──
                  Container(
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
                      children: [
                        Text(
                          _isAdminMode
                              ? 'Admin Login'
                              : (_loginTab == 0
                                  ? 'Sign In'
                                  : 'Sign In with Phone'),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: _darkIndigo,
                          ),
                        ),
                        const SizedBox(height: 20),

                        if (!_isAdminMode && _loginTab == 1)
                          _buildPhoneOtpForm()
                        else
                          _buildEmailForm(),
                      ],
                    ),
                  ),

                  // ── Google Sign-In (student only) ──
                  if (!_isAdminMode) ...[
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                            child: Divider(
                                color: Colors.white.withValues(alpha: 0.3))),
                        Padding(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 12),
                          child: Text('OR',
                              style: TextStyle(
                                  color:
                                      Colors.white.withValues(alpha: 0.6),
                                  fontWeight: FontWeight.w600)),
                        ),
                        Expanded(
                            child: Divider(
                                color: Colors.white.withValues(alpha: 0.3))),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Obx(() => OutlinedButton.icon(
                          onPressed: _auth.isLoading.value
                              ? null
                              : _auth.signInWithGoogle,
                          icon: Image.network(
                            'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c1/Google_%22G%22_logo.svg/120px-Google_%22G%22_logo.svg.png',
                            height: 24,
                            errorBuilder: (_, __, ___) => const Text('G',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    color: Color(0xFF4285F4))),
                          ),
                          label: const Text('Continue with Google',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600)),
                          style: OutlinedButton.styleFrom(
                            padding:
                                const EdgeInsets.symmetric(vertical: 13),
                            side: BorderSide(
                                color:
                                    Colors.white.withValues(alpha: 0.5)),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        )),
                  ],

                  // ── Sign Up link ──
                  if (!_isAdminMode) ...[
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("Don't have an account? ",
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.75))),
                        GestureDetector(
                          onTap: () => Get.to(() => const SignupScreen()),
                          child: const Text('Sign Up',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.underline,
                                  decorationColor: Colors.white)),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Email / Password form ─────────────────────────────────────────
  Widget _buildEmailForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _emailCtrl,
          keyboardType: TextInputType.emailAddress,
          decoration: _inputDecoration('Email', Icons.email),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _passCtrl,
          obscureText: _obscurePass,
          decoration: _inputDecoration('Password', Icons.lock).copyWith(
            suffixIcon: IconButton(
              icon: Icon(
                  _obscurePass ? Icons.visibility_off : Icons.visibility),
              onPressed: () =>
                  setState(() => _obscurePass = !_obscurePass),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Obx(() => ElevatedButton(
              onPressed: _auth.isLoading.value
                  ? null
                  : () =>
                      _auth.loginWithEmail(_emailCtrl.text, _passCtrl.text),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    _isAdminMode ? _violet : _indigo,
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
                  : Text(
                      _isAdminMode ? 'Login as Admin' : 'Sign In',
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white)),
            )),
      ],
    );
  }

  // ── Phone OTP form ────────────────────────────────────────────────
  Widget _buildPhoneOtpForm() {
    return Obx(() {
      final otpSent = _auth.otpSent.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            enabled: !otpSent,
            decoration:
                _inputDecoration('Phone (+91XXXXXXXXXX)', Icons.phone).copyWith(
              suffixIcon: otpSent
                  ? const Icon(Icons.check_circle, color: Colors.green)
                  : null,
            ),
          ),
          const SizedBox(height: 12),
          if (!otpSent)
            Obx(() => OutlinedButton.icon(
                  onPressed: _auth.isLoading.value
                      ? null
                      : () => _auth.sendPhoneOtp(_phoneCtrl.text.trim()),
                  icon: _auth.isLoading.value
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.send, color: _indigo),
                  label: const Text('Send OTP',
                      style: TextStyle(color: _indigo)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    side: const BorderSide(color: _indigo),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                )),
          if (otpSent) ...[
            const SizedBox(height: 20),
            const Text('Enter 6-digit OTP:',
                style:
                    TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            const SizedBox(height: 14),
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
                onCompleted: (pin) async {
                  final ok = await _auth.verifyPhoneOtp(pin);
                  if (ok) {
                    Get.offAll(() => const HomeScreen());
                  }
                },
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () {
                _auth.otpSent.value = false;
                _otpCtrl.clear();
              },
              child: const Text('Change number',
                  style: TextStyle(color: _indigo)),
            ),
          ],
          if (_auth.otpError.value.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_auth.otpError.value,
                  style: const TextStyle(color: Colors.red, fontSize: 12)),
            ),
        ],
      );
    });
  }

  // ── Helper widgets ────────────────────────────────────────────────
  Widget _roleTab(String label, IconData icon, bool isAdmin) {
    final active = _isAdminMode == isAdmin;
    return Expanded(
      child: GestureDetector(
        onTap: () => _onToggleMode(isAdmin),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 18,
                  color: active ? _indigo : Colors.white),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: active ? _indigo : Colors.white)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _loginTabBtn(String label, IconData icon, int tab) {
    final active = _loginTab == tab;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() {
          _loginTab = tab;
          _auth.otpSent.value = false;
          _otpCtrl.clear();
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 15,
                  color: active
                      ? _indigo
                      : Colors.white.withValues(alpha: 0.8)),
              const SizedBox(width: 5),
              Text(label,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: active
                          ? _indigo
                          : Colors.white.withValues(alpha: 0.8))),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: _indigo),
      border:
          OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _indigo, width: 2),
      ),
      filled: true,
      fillColor: const Color(0xFFF9FAFB),
    );
  }
}



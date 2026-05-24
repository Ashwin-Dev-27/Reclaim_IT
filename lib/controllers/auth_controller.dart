import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User;
import 'dart:io';
import '../models/user_model.dart';
import '../screens/home/home_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/admin/admin_panel_screen.dart';
import '../services/supabase_service.dart';

const String adminEmail = 'admin@reclaimit.com';

class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final _storage = GetStorage();

  Rx<User?> firebaseUser = Rx<User?>(null);
  RxBool isLoading = false.obs;

  // Current logged-in user profile
  Rx<UserModel> userProfile = UserModel.empty.obs;

  // Phone OTP state
  final RxString _verificationId = ''.obs;
  RxBool otpSent = false.obs;
  RxString otpError = ''.obs;

  // Derived helpers
  bool get isLoggedIn => firebaseUser.value != null;
  String get currentUserEmail => firebaseUser.value?.email ?? '';
  bool get isAdmin => currentUserEmail == adminEmail;
  String get currentUserName => userProfile.value.name;
  String get currentUserReg => userProfile.value.regNumber;
  String get currentUserBranch => userProfile.value.branch;
  String get currentUserBatch => userProfile.value.batchYear;
  String get currentUserPhone => userProfile.value.phone;

  // Presence tracking
  RealtimeChannel? _presenceChannel;
  RxList<String> onlineUserEmails = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    firebaseUser.bindStream(_auth.authStateChanges());
    ever(firebaseUser, _handleAuthChanged);
  }

  void _handleAuthChanged(User? user) async {
    if (user != null) {
      await _loadUserProfile(user.email ?? '');
      _setupPresence(user.email ?? '');
      SupabaseService.logUserActivity(
        user.email ?? '',
        'login',
        regNumber: userProfile.value.regNumber,
      );
    } else {
      _presenceChannel?.unsubscribe();
      onlineUserEmails.clear();
    }
  }

  void _setupPresence(String email) {
    // Disabled presence tracking due to API changes.
  }

  Future<void> _loadUserProfile(String email) async {
    // Try cache first
    final cached = _storage.read<Map<dynamic, dynamic>>('user_profile');
    if (cached != null && cached['email'] == email) {
      userProfile.value =
          UserModel.fromJson(Map<String, dynamic>.from(cached));
    }
    // Always refresh from Supabase
    final remote = await SupabaseService.fetchUser(email);
    if (remote != null) {
      userProfile.value = remote;
      _storage.write('user_profile', remote.toJson());
    }
  }

  Future<void> updateProfile({
    required String name,
    required String phone,
    required String branch,
    required String batchYear,
  }) async {
    try {
      isLoading.value = true;
      final updated = userProfile.value.copyWith(
        name: name,
        phone: phone,
        branch: branch,
        batchYear: batchYear,
      );
      await SupabaseService.upsertUser(updated);
      userProfile.value = updated;
      _storage.write('user_profile', updated.toJson());
      Get.snackbar('Success', 'Profile updated successfully!', snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'Failed to update profile', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  // ─── Email / Password Login ──────────────────────────────────────
  Future<void> loginWithEmail(String email, String password) async {
    if (email.trim().isEmpty || password.trim().isEmpty) {
      Get.snackbar('Error', 'Please enter email and password',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    try {
      isLoading.value = true;
      
      // Admin Bypass
      if (email.trim() == 'admin@reclaimit.com' && password == 'Admin@123') {
        userProfile.value = const UserModel(
          email: 'admin@reclaimit.com',
          name: 'Administrator',
          regNumber: 'ADMIN-001',
          batchYear: 'N/A',
          branch: 'Administration',
          phone: 'N/A',
        );
        Get.offAll(() => const AdminPanelScreen());
        return;
      }

      // Check if already logged in with the same email
      if (_auth.currentUser != null && _auth.currentUser!.email == email.trim()) {
        Get.offAll(() => const HomeScreen());
        return;
      }

      await _auth.signInWithEmailAndPassword(
          email: email.trim(), password: password.trim());
      Get.offAll(() => const HomeScreen());
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Login Failed', _authError(e.code),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFEF4444),
          colorText: const Color(0xFFFFFFFF));
    } catch (_) {
      Get.snackbar('Error', 'Something went wrong. Please try again.',
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  // ─── Email / Password Sign Up ─────────────────────────────────────
  Future<void> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String regNumber,
    required String batchYear,
    required String branch,
    required String phone,
  }) async {
    if (email.isEmpty || password.isEmpty || name.isEmpty || regNumber.isEmpty) {
      Get.snackbar('Error', 'Please fill all required fields',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    try {
      isLoading.value = true;
      await _auth.createUserWithEmailAndPassword(
          email: email.trim(), password: password.trim());

      // Build profile and save to Supabase + local cache
      final profile = UserModel(
        email: email.trim(),
        name: name.trim(),
        regNumber: regNumber.trim(),
        batchYear: batchYear.trim(),
        branch: branch.trim(),
        phone: phone.trim(),
      );
      userProfile.value = profile;
      _storage.write('user_profile', profile.toJson());
      _storage.write('registration_number', regNumber.trim());
      await SupabaseService.upsertUser(profile);

      Get.snackbar('Account Created!', 'Welcome, ${name.trim()}!',
          snackPosition: SnackPosition.BOTTOM);
      Get.offAll(() => const HomeScreen());
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Sign Up Failed', _authError(e.code),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFEF4444),
          colorText: const Color(0xFFFFFFFF));
    } catch (_) {
      Get.snackbar('Error', 'Something went wrong. Please try again.',
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  // ─── Google Sign In ───────────────────────────────────────────────
  Future<void> signInWithGoogle() async {
    try {
      isLoading.value = true;
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return; // user cancelled
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      await _auth.signInWithCredential(credential);

      // Check if user profile exists in Supabase; if not they need to complete profile
      final email = _auth.currentUser?.email ?? '';
      final existing = await SupabaseService.fetchUser(email);
      if (existing != null) {
        userProfile.value = existing;
        _storage.write('user_profile', existing.toJson());
        Get.offAll(() => const HomeScreen());
      } else {
        // The user must sign up manually first
        await _auth.signOut();
        await _googleSignIn.signOut();
        Get.snackbar(
          'Access Denied 🛑',
          'Please create an account using the Sign Up form first before using Google Sign-In.',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 5),
        );
      }
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Google Sign-In Failed', _authError(e.code),
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'Google sign-in failed. Please try again.',
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  // ─── Phone OTP – Send ─────────────────────────────────────────────
  Future<void> sendPhoneOtp(String phoneNumber) async {
    if (phoneNumber.trim().isEmpty) {
      otpError.value = 'Please enter a phone number';
      return;
    }
    otpError.value = '';
    isLoading.value = true;
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber.trim(),
        timeout: const Duration(seconds: 60),
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-verification (Android only)
          await _auth.currentUser?.linkWithCredential(credential)
            .catchError((_) => _auth.signInWithCredential(credential));
        },
        verificationFailed: (FirebaseAuthException e) {
          isLoading.value = false;
          otpError.value = e.message ?? 'Phone verification failed';
          Get.snackbar('OTP Error', otpError.value,
              snackPosition: SnackPosition.BOTTOM);
        },
        codeSent: (String verificationId, int? resendToken) {
          isLoading.value = false;
          _verificationId.value = verificationId;
          otpSent.value = true;
          Get.snackbar('OTP Sent',
              'Verification code sent to $phoneNumber',
              snackPosition: SnackPosition.BOTTOM);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId.value = verificationId;
        },
      );
    } catch (e) {
      isLoading.value = false;
      otpError.value = 'Failed to send OTP. Check your phone number.';
    }
  }

  // ─── Phone OTP – Verify ───────────────────────────────────────────
  Future<bool> verifyPhoneOtp(String otp) async {
    if (_verificationId.value.isEmpty) {
      otpError.value = 'Please request OTP first';
      return false;
    }
    if (otp.trim().length != 6) {
      otpError.value = 'Enter the 6-digit code';
      return false;
    }
    try {
      isLoading.value = true;
      otpError.value = '';
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId.value,
        smsCode: otp.trim(),
      );
      // If already signed in (email), link phone; otherwise sign in with phone
      if (_auth.currentUser != null) {
        await _auth.currentUser!.linkWithCredential(credential);
      } else {
        await _auth.signInWithCredential(credential);
      }

      // Save phone number to Supabase if email is known
      final user = _auth.currentUser;
      if (user != null) {
        final email = user.email ?? '';
        final phone = user.phoneNumber ?? '';
        if (email.isNotEmpty && phone.isNotEmpty) {
          final profile = await SupabaseService.fetchUser(email);
          if (profile != null && profile.phone != phone) {
            final updated = profile.copyWith(phone: phone);
            await saveUserProfile(updated);
          }
        }
      }

      return true;
    } on FirebaseAuthException catch (e) {
      otpError.value = e.message ?? 'Invalid OTP. Please try again.';
      Get.snackbar('Verification Failed', otpError.value,
          snackPosition: SnackPosition.BOTTOM);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Save/update user profile (called after Google sign-in profile completion)
  Future<void> saveUserProfile(UserModel profile) async {
    userProfile.value = profile;
    _storage.write('user_profile', profile.toJson());
    _storage.write('registration_number', profile.regNumber);
    await SupabaseService.upsertUser(profile);
  }

  /// Upload new profile picture
  Future<void> uploadProfilePicture(String imagePath) async {
    try {
      isLoading.value = true;
      final file = File(imagePath);
      final publicUrl = await SupabaseService.uploadImage(file, 'profiles');
      if (publicUrl != null) {
        final updatedProfile = userProfile.value.copyWith(profilePictureUrl: publicUrl);
        await saveUserProfile(updatedProfile);
        Get.snackbar('Success', 'Profile picture updated', snackPosition: SnackPosition.BOTTOM);
      } else {
        Get.snackbar('Error', 'Failed to upload picture', snackPosition: SnackPosition.BOTTOM);
      }
    } catch (_) {
      Get.snackbar('Error', 'An error occurred', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  // ─── Logout ───────────────────────────────────────────────────────
  Future<void> logout() async {
    final email = currentUserEmail;
    final reg = currentUserReg;
    SupabaseService.logUserActivity(email, 'logout', regNumber: reg);
    try {
      await _auth.signOut();
    } catch (_) {}
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
    userProfile.value = UserModel.empty;
    _storage.erase();
    Get.offAll(() => const LoginScreen());
  }

  // ─── Error messages ───────────────────────────────────────────────
  String _authError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'network-request-failed':
        return 'No internet connection.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}

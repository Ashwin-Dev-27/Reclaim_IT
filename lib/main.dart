import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:permission_handler/permission_handler.dart';
import 'controllers/auth_controller.dart';
import 'controllers/item_controller.dart';
import 'controllers/chat_controller.dart';
import 'controllers/notification_controller.dart';
import 'controllers/theme_controller.dart';
import 'screens/splash/splash_screen.dart';
import 'services/supabase_service.dart';
import 'services/connectivity_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Lock to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  await GetStorage.init();

  // Initialize Firebase and refresh token only on mobile platforms
  if (!kIsWeb) {
    try {
      await Firebase.initializeApp();
      if (FirebaseAuth.instance.currentUser != null) {
        await FirebaseAuth.instance.currentUser!.reload();
      }
    } catch (e) {
      debugPrint('Firebase setup failed: $e');
    }
  }

  // Initialize Supabase
  try {
    await SupabaseService.init();
  } catch (_) {}

  // Removed early permission request from main() to prevent crash on Android release mode

  // Register controllers & services
  Get.put(ConnectivityService());
  Get.put(AuthController());
  Get.put(ItemController());
  Get.put(ChatController());
  Get.put(NotificationController());
  final themeCtrl = Get.put(ThemeController());

  runApp(MyApp(themeCtrl: themeCtrl));
}

// Moved permission request to Splash Screen

class MyApp extends StatelessWidget {
  final ThemeController themeCtrl;
  const MyApp({super.key, required this.themeCtrl});

  @override
  Widget build(BuildContext context) {
    return Obx(() => GetMaterialApp(
      title: 'ReclaimIt',
      debugShowCheckedModeBanner: false,
      themeMode: themeCtrl.themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
        ),
      ),
      darkTheme: ThemeData.dark(useMaterial3: true).copyWith(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo, brightness: Brightness.dark),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.grey.shade900,
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
        ),
      ),
      home: const SplashScreen(),
    ));
  }
}

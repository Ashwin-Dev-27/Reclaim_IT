import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';

class ConnectivityService extends GetxController {
  final RxBool isConnected = true.obs;

  @override
  void onInit() {
    super.onInit();
    // Check initial state
    _checkConnectivity();
    // Listen for changes
    Connectivity().onConnectivityChanged.listen((results) {
      isConnected.value = results.any((r) => r != ConnectivityResult.none);
    });
  }

  Future<void> _checkConnectivity() async {
    final results = await Connectivity().checkConnectivity();
    isConnected.value = results.any((r) => r != ConnectivityResult.none);
  }
}

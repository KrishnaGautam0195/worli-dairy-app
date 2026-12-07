import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/services/shared_pref_service.dart';


class Initializer {
  static Future<void> init() async {
    try {
      WidgetsFlutterBinding.ensureInitialized();

      /// Manage status bar
      // SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      /// Manage status bar

      await SharedPrefService.init();

      // _initFirebase();
      _initScreenPreference();
    } catch (err) {
      rethrow;
    }
  }

  static void _initScreenPreference() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  /*static Future<void> _initFirebase() async {
    await Firebase.initializeApp(
      name: "Worli Dairy",
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    await PushNotificationService().init();
  }*/
}

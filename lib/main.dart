import 'package:dinedrop/app/app.dart';
import 'package:dinedrop/app/app_locator.dart';
import 'package:dinedrop/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    if (kIsWeb) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } else {
      await Firebase.initializeApp();
    }
  } catch (error, stackTrace) {
    if (kDebugMode) {
      debugPrint('Firebase init skipped: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  await setupLocator();
  runApp(const DineDropApp());
}

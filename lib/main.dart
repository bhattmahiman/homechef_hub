import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/chef_list_screen.dart';
import 'screens/firebase_status_screen.dart';
import 'screens/splash_screen.dart';

// Change to true for testing Firebase failure
const bool simulateFailure = false;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  bool isFirebaseConnected = false;

  try {
    // Simulate Firebase initialization failure
    if (simulateFailure) {
      throw Exception("Simulated Firebase failure");
    }

    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    isFirebaseConnected = true;

    debugPrint("Firebase initialized successfully");
    debugPrint("Project ID: ${Firebase.app().options.projectId}");
    debugPrint("App ID: ${Firebase.app().options.appId}");
  } catch (e) {
    isFirebaseConnected = false;

    debugPrint("Firebase initialization failed: $e");
  }

  runApp(MyApp(isFirebaseConnected: isFirebaseConnected));
}

class MyApp extends StatelessWidget {
  final bool isFirebaseConnected;

  const MyApp({super.key, required this.isFirebaseConnected});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "HomeChef Hub",

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFD94005)),
        scaffoldBackgroundColor: const Color(0xFFF8F8F8),
        useMaterial3: true,
      ),

      initialRoute: "/splash",

      routes: {
        "/splash": (context) => const SplashScreen(),

        "/home": (context) =>
            ChefListScreen(isFirebaseConnected: isFirebaseConnected),

        "/firebase-status": (context) =>
            FirebaseStatusScreen(isFirebaseConnected: isFirebaseConnected),
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:homechef_hub/screens/my_orders_screen.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';

import 'providers/session_provider.dart';

import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/chef_list_screen.dart';
import 'screens/cloud_plan_screen.dart';
import 'screens/firebase_status_screen.dart';
import 'screens/meal_list_screen.dart';
import 'screens/add_meal_screen.dart';
import 'screens/profile_photo_screen.dart';
import 'screens/profile_screen.dart';

const bool simulateFailure = false;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  bool isFirebaseConnected = false;

  try {
    if (simulateFailure) {
      throw Exception("Simulated Firebase failure");
    }

    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    isFirebaseConnected = true;

    debugPrint("Firebase initialized successfully");
  } catch (e) {
    debugPrint("Firebase initialization failed: $e");
  }

  runApp(
    ChangeNotifierProvider(
      lazy: false,

      create: (context) =>
          SessionProvider(isFirebaseConnected: isFirebaseConnected),

      child: MyApp(isFirebaseConnected: isFirebaseConnected),
    ),
  );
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

        "/login": (context) => const LoginScreen(),

        "/signup": (context) => const SignupScreen(),

        "/home": (context) => isFirebaseConnected
            ? const MealListScreen()
            : const ChefListScreen(isFirebaseConnected: false),

        "/add-meal": (context) => const AddMealScreen(),

        "/chefs": (context) =>
            ChefListScreen(isFirebaseConnected: isFirebaseConnected),

        "/cloud-plan": (context) => const CloudPlanScreen(),

        "/firebase-status": (context) =>
            FirebaseStatusScreen(isFirebaseConnected: isFirebaseConnected),

        "/profile-photo": (context) => const ProfilePhotoScreen(),

        "/profile": (context) => const ProfileScreen(),

        "/my-orders": (context) => const MyOrdersScreen(),
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/session_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool delayCompleted = false;
  bool hasNavigated = false;

  @override
  void initState() {
    super.initState();

    startSplash();
  }

  Future<void> startSplash() async {
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    setState(() {
      delayCompleted = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();

    if (delayCompleted && session.initialised && !hasNavigated) {
      hasNavigated = true;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        final currentSession = context.read<SessionProvider>();

        if (!currentSession.isFirebaseConnected) {
          Navigator.pushReplacementNamed(context, "/home");
          return;
        }

        if (currentSession.user != null) {
          Navigator.pushReplacementNamed(context, "/home");
        } else {
          Navigator.pushReplacementNamed(context, "/login");
        }
      });
    }

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,

        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFF7043), Color(0xFFD94005), Color(0xFFBF360C)],

            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              const Spacer(),

              Container(
                height: 120,
                width: 120,

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(32),
                ),

                child: const Icon(
                  Icons.restaurant_menu_rounded,
                  size: 70,
                  color: Color(0xFFD94005),
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                "HomeChef Hub",
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                "Homemade food, delivered with love.",
                style: TextStyle(fontSize: 15, color: Colors.white70),
              ),

              const SizedBox(height: 40),

              const CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 3,
              ),

              const Spacer(),

              const Text(
                "Made with love by Mahiman",
                style: TextStyle(color: Colors.white70),
              ),

              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }
}

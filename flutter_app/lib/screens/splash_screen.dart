import "package:flutter/material.dart";
import "package:flutter_animate/flutter_animate.dart";

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) Navigator.pushReplacementNamed(context, "/login");
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.school,
              size: 100,
              color: Colors.white,
            ).animate().scale(duration: 600.ms),
            const SizedBox(height: 24),
            const Text(
              "VidyaAI",
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ).animate().fadeIn(delay: 400.ms),
            const SizedBox(height: 8),
            const Text(
              "Learn in your language. At your pace.",
              style: TextStyle(fontSize: 16, color: Color(0xFFBBDEFB)),
            ).animate().fadeIn(delay: 700.ms),
            const SizedBox(height: 48),
            const CircularProgressIndicator(color: Color(0xFF34A853))
                .animate()
                .fadeIn(delay: 1000.ms),
          ],
        ),
      ),
    );
  }
}

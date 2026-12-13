import "package:flutter/material.dart";
import "package:provider/provider.dart";
import "package:google_fonts/google_fonts.dart";
import "services/api_service.dart";
import "screens/splash_screen.dart";
import "screens/login_screen.dart";
import "screens/home_screen.dart";
import "screens/quiz_screen.dart";

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => StudentProvider()),
      ],
      child: const VidyaAIApp(),
    ),
  );
}

class VidyaAIApp extends StatelessWidget {
  const VidyaAIApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "VidyaAI",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A73E8),
          brightness: Brightness.light,
        ),
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      initialRoute: "/",
      routes: {
        "/":       (_) => const SplashScreen(),
        "/login":  (_) => const LoginScreen(),
        "/home":   (_) => const HomeScreen(),
        "/quiz":   (_) => const QuizScreen(),
      },
    );
  }
}

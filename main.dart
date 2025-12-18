// lib/main.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/main_navigation.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: '/login',
   theme: ThemeData(
  textTheme:GoogleFonts.tajawalTextTheme()


),

      routes: {
        '/login': (context) => const LoginScreen(),
        'signup': (context) => const SignUpScreen(),
        '/main': (context) => const MainNavigation(),
      },
    );
  }
}

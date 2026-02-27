import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/home.dart';
import 'screens/about.dart';
import 'screens/proj.dart';
import 'screens/contact.dart';

void main() {
  runApp(const MyApp());
}

Route<dynamic> _fadeRoute(Widget page) {
  return PageRouteBuilder(
    pageBuilder: (context, animation, _) => page,
    transitionsBuilder: (context, animation, _, child) {
      return FadeTransition(
        opacity: CurvedAnimation(
          parent: animation,
          curve: Curves.easeInOut,
        ),
        child: child,
      );
    },
    transitionDuration: const Duration(milliseconds: 400),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kier Studios',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.black,
        textTheme: GoogleFonts.poppinsTextTheme().apply(
          bodyColor: Colors.white,
          displayColor: Colors.white,
        ),
      ),
      initialRoute: '/',
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/':
            return _fadeRoute(const HomeScreen());
          case '/about':
            return _fadeRoute(const AboutScreen());
          case '/project':
            return _fadeRoute(const ProjScreen());
          case '/contact':
            return _fadeRoute(const ContactScreen());
          default:
            return _fadeRoute(const HomeScreen());
        }
      },
    );
  }
}
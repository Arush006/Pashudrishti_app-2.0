import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'state/app_state.dart';
import 'screens/main_layout.dart';
import 'screens/login_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/new_case_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => AppState(),
      child: const PashudrishtiApp(),
    ),
  );
}

class PashudrishtiApp extends StatelessWidget {
  const PashudrishtiApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return MaterialApp(
      title: 'Pashudrishti',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF185ADB),
          primary: const Color(0xFF185ADB),
          secondary: const Color(0xFF0F3D99),
          surface: Colors.white,
          background: const Color(0xFFF7F9FC),
        ),
        textTheme: GoogleFonts.outfitTextTheme(
          Theme.of(context).textTheme,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF185ADB),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        drawerTheme: const DrawerThemeData(
          backgroundColor: Color(0xFF185ADB),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      home: appState.isLoading && !appState.isLoggedIn
          ? const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            )
          : appState.isLoggedIn
              ? const MainLayout()
              : const LoginScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/main': (context) => const MainLayout(),
        '/forgot-password': (context) => const ForgotPasswordScreen(),
        '/new-case': (context) => const NewCaseScreen(),
      },
    );
  }
}

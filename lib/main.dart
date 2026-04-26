import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_provider.dart';
import 'theme/app_theme.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/home/home_screen.dart';

// Beta flag: skip auth and go straight to HomeScreen with mock data
const bool kBetaSkipAuth = true;

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppProvider(skipAuth: kBetaSkipAuth),
      child: const KittyPrestamosApp(),
    ),
  );
}

class KittyPrestamosApp extends StatelessWidget {
  const KittyPrestamosApp({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    return MaterialApp(
      title: 'KittyPréstamos',
      debugShowCheckedModeBanner: false,
      theme: lightTheme(),
      darkTheme: darkTheme(),
      themeMode: provider.themeMode,
      home: provider.isAuthenticated ? const HomeScreen() : const AuthScreen(),
    );
  }
}

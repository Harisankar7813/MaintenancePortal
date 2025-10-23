import 'package:flutter/material.dart';
import 'login_page.dart';
import 'plant_profile_page.dart';
import 'notification_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Maintenance Portal',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E3A8A),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          filled: true,
          fillColor: const Color(0xFFF9FAFB),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
  routes: {
    '/notifications': (context) => const NotificationPage(werks: ''), // Werks should be passed directly in navigation
    '/workorders': (context) => Scaffold(
      appBar: AppBar(title: const Text('Work Orders'), backgroundColor: const Color(0xFF1E3A8A)),
      body: const Center(child: Text('Work Orders Page')), // Placeholder
    ),
  },
  home: const LoginPage(),
    );
  }
}

// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(
    [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown],
  );
  runApp(const AmeliaApp());
}

class AmeliaApp extends StatelessWidget {
  const AmeliaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Amelia',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF7F3EF),
        useMaterial3: false,
      ),
      home: const AppShell(),
    );
  }
}
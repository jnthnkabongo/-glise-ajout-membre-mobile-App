import 'package:flutter/material.dart';
import 'package:mobile_eglise/authentification.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Marcel Gestion',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFF5F7FA)),
      ),
      debugShowCheckedModeBanner: false,
      home: const LoginPage(),
    );
  }
}
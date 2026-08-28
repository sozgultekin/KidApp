import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const KidApp());
}

class KidApp extends StatelessWidget {
  const KidApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KidApp',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/home_screen.dart';
import 'providers/photobook_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PhotobookProvider()),
      ],
      child: const PhotobookApp(),
    ),
  );
}

class PhotobookApp extends StatelessWidget {
  const PhotobookApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Photobook Maker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFFE30613), // Ekin Red
        scaffoldBackgroundColor: const Color(0xFFF4F4F4), // Light gray background
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black, // Ekin Black
          elevation: 1,
          centerTitle: true,
        ),
        colorScheme: ColorScheme.light(
          primary: const Color(0xFFE30613),
          secondary: const Color(0xFF000000),
          background: const Color(0xFFF4F4F4),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFE30613),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

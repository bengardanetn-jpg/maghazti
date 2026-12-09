import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MaghaztiApp());
}

class MaghaztiApp extends StatelessWidget {
  const MaghaztiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مغازتي - Maghazti',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.teal,
        useMaterial3: true,
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: HomeScreen(),
      ),
    );
  }
}

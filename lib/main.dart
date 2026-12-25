import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const TvBoliviaApp());
}

class TvBoliviaApp extends StatelessWidget {
  const TvBoliviaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TV Bolivia',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.red,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

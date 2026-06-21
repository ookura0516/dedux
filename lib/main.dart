import 'package:flutter/material.dart';
import 'theme.dart';
import 'ui/home_screen.dart';

void main() {
  runApp(const DeduxApp());
}

class DeduxApp extends StatelessWidget {
  const DeduxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DEDUX: MYSTERY FILES',
      debugShowCheckedModeBanner: false,
      theme: buildDeduxTheme(),
      home: const HomeScreen(),
    );
  }
}

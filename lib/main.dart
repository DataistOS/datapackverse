// lib/main.dart
import 'package:flutter/material.dart';
import 'screens/dashboard_screen.dart';

void main() {
  runApp(const DatapackverseApp());
}

class DatapackverseApp extends StatelessWidget {
  const DatapackverseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: MaterialApp(
        title: 'Datapackverse',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          fontFamily: 'vazir',
          useMaterial3: true,
        ),
        home: const DashboardScreen(),
      ),
    );
  }
}
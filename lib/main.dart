import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:productlists/providers/product_provider.dart';
import 'package:productlists/uiscreen/uihome.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => ProductProvider())],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Premium Marketplace',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF311B92)),
        useMaterial3: true,
        fontFamily: 'Inter', // Note: Ensure font is added to pubspec if desired
      ),
      home: const UIHomeScreen(),
    );
  }
}

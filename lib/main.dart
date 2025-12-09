import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'samrat_yantra.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Samrat Yantra',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        textTheme: GoogleFonts.cinzelDecorativeTextTheme(Theme.of(context).textTheme),
      ),
      home: const SamratScreen(),
    );
  }
}

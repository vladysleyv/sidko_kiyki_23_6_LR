import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // Імпорт шрифтів
import 'package:sidko_kiyki_23_6/widgets/tabs.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      // Налаштування темної теми згідно Лаб 3
      darkTheme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color.fromARGB(255, 18, 18, 18),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 6, 17, 102),
          brightness: Brightness.dark,
          surface: const Color(0xFF1E1E1E),
        ),
        textTheme: GoogleFonts.latoTextTheme().apply( // Шрифт Lato
          bodyColor: Colors.white,
          displayColor: Colors.white,
        ), 
      ),
      home: const TabsScreen(),
    );
  }
}
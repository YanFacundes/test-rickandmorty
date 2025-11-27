import 'package:flutter/material.dart';
import 'package:rickandmortyapi/features/characters/presentation/pages/page_listcharacter.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: PageListCharatter()
    );
  }
}

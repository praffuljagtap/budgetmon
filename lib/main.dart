import 'package:flutter/material.dart';

void main() {
  runApp(const BudgetMonApp());
}

class BudgetMonApp extends StatelessWidget {
  const BudgetMonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BudgetMon',
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
      ),
    );
  }
}
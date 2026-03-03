import 'package:flutter/material.dart';

class Sorties extends StatefulWidget {
  const Sorties({super.key});

  @override
  State<Sorties> createState() => _SortiesState();
}

class _SortiesState extends State<Sorties> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[700],
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.green[100]!, Colors.green[300]!, Colors.green[500]!, Colors.green[700]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: const Center(
          child: Text(
            'Sorties Screen',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
        ),
     ),
    );
  }
}
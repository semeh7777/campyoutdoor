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
      body: Container(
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
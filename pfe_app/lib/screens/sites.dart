import 'package:flutter/material.dart';

class Sites extends StatefulWidget {
  const Sites({super.key});

  @override
  State<Sites> createState() => _SitesState();
}

class _SitesState extends State<Sites> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
     body: Container(
        
        child: const Center(
          child: Text(
            'Sites Screen',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
        ),
     ),
    );
  }
}
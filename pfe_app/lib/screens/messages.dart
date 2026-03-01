import 'package:flutter/material.dart';

class Message extends StatefulWidget {
  const Message({super.key});

  @override
  State<Message> createState() => _MessageState();
}

class _MessageState extends State<Message> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        child: const Center(
          child: Text(
            'Messages Screen',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
        ),
     ),
    );
  }
}
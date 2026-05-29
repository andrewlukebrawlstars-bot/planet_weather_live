import 'package:flutter/material.dart';

class MoonARScreen extends StatelessWidget {
  const MoonARScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Moon AR Pro'),
      ),
      body: const Center(
        child: Text(
          '🌕 Moon AR Pro',
          style: TextStyle(
            fontSize: 40,
          ),
        ),
      ),
    );
  }
}
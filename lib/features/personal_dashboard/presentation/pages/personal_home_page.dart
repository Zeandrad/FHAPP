import 'package:flutter/material.dart';

class PersonalHomePage extends StatelessWidget {
  const PersonalHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Center(
          child: Text('Home do Personal'),
        ),
      ),
    );
  }
}

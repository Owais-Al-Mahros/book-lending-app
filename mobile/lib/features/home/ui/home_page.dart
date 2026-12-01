import 'package:flutter/material.dart';
import 'package:mobile/models/user.dart';

// شاشة مؤقتة، منبدلها لاحقاً بالشاشة الرئيسية الحقيقية
class HomePage extends StatelessWidget {
  final User user;

  const HomePage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الرئيسية')),
      body: Center(child: Text('أهلاً ${user.name}')),
    );
  }
}

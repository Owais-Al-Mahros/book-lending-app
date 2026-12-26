import 'package:flutter/material.dart';

class AppColors {
  //from mobile
  static const Color pink = Color(0xFFF7CBCA);
  static const Color sand = Color(0xFFDDD3D3);
  static const Color mist = Color(0xFFF1F7F7);
  static const Color aqua = Color(0xFFD5E5E5);
  static const Color teal = Color(0xFFB0D7D8);
  static const Color slate = Color(0xFF5D6B6B);

  //new for dash board
  static const Color ink = Color(0xFF2F3A3A);
  static const Color preparingText = Color(0xFF6B2A2A);
  static const Color sentText = Color(0xFF1D4A4D);
  static const Color cancelledText = Color(0xFF4A4040);
  static const Color overdue = Color(0xFF8A2F2F);

  //for background
  static const LinearGradient pageGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [teal, mist, pink],
    stops: [0.0, 0.5, 1.0],
  );

  //side bar in dash board
  static const LinearGradient sidebarGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [aqua, mist, Colors.white],
    stops: [0.0, 0.45, 1.0],
  );
}

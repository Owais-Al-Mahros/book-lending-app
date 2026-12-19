import 'package:flutter/material.dart';

class MyColors {
  static const Color color1 = Color(0xFFF7CBCA);
  static const Color color2 = Color(0xFFDDD3D3);
  static const Color color3 = Color(0xFFF1F7F7);
  static const Color color4 = Color(0xFFD5E5E5);
  static const Color color5 = Color(0xFFB0D7D8);
  static const Color basicColor = Color(0xFF5D6B6B);
  static const Color hintColor = Color.fromARGB(255, 129, 128, 128);
  static const LinearGradient backgroundColor = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [MyColors.color5, MyColors.color3, MyColors.color1],
    stops: [0.0, 0.5, 1.0],
  );
}

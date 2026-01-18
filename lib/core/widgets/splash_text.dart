import 'package:flutter/material.dart';

class SplashText extends Text {
  final String text;

  const SplashText(this.text, {super.key}) : super('');

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(fontSize: 60, fontWeight: FontWeight.w300),
      textAlign: TextAlign.center,
    );
  }
}

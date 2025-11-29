import 'package:flutter/material.dart';

class ErrorText extends StatelessWidget {
  final String? error;
  final double fontSize;

  const ErrorText({super.key, required this.error, this.fontSize = 12});

  @override
  Widget build(BuildContext context) {
    if (error == null) return SizedBox.shrink(); // no error, no widget
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        error!,
        style: TextStyle(color: Colors.red, fontSize: fontSize),
      ),
    );
  }
}

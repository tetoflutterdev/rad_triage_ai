// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

class ConfidenceIndicator extends StatelessWidget {
  final double value;
  final Color color;

  const ConfidenceIndicator({
    super.key,
    required this.value,
    this.color = const Color(0xFF36D6C3),
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: LinearProgressIndicator(
        value: value.clamp(0, 1),
        minHeight: 7,
        backgroundColor: Colors.white.withOpacity(.08),
        valueColor: AlwaysStoppedAnimation<Color>(color),
      ),
    );
  }
}

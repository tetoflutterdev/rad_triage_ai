// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'confidence_indicator.dart';

class DiseaseCard extends StatelessWidget {
  final String name;
  final String description;
  final double score;

  const DiseaseCard({
    super.key,
    required this.name,
    required this.description,
    required this.score,
  });

  @override
  Widget build(BuildContext context) {
    final percent = (score * 100).toStringAsFixed(1);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF121D2E),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15)),
              ),
              Text('$percent%',
                  style: const TextStyle(
                      color: Color(0xFF36D6C3), fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 6),
          Text(description,
              style: const TextStyle(color: Color(0xFF91A1B7), fontSize: 12)),
          const SizedBox(height: 12),
          ConfidenceIndicator(value: score),
        ],
      ),
    );
  }
}

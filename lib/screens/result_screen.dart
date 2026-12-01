// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../data/models/scan_record.dart';

class ResultScreen extends StatelessWidget {
  final ScanRecord record;

  const ResultScreen({
    super.key,
    required this.record,
  });

  @override
  Widget build(BuildContext context) {
    final results = record.results;

    return Scaffold(
      appBar: AppBar(title: const Text('AI Analysis Results')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.file(
              record.image,
              height: 250,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const SizedBox(
                height: 200,
                child: Center(
                  child: Icon(Icons.broken_image, size: 50),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          _InfoRow(label: 'Modality', value: record.modality),
          _InfoRow(
            label: 'Selected at',
            value: record.createdAt.toLocal().toString().substring(0, 16),
          ),
          const SizedBox(height: 22),
          if (results.isEmpty)
            const _WarningCard(
              title: 'No analysis results',
              message: 'No model results are available for this scan.',
            )
          else ...[
            const Text(
              'Selected model scores',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            const Text(
              'Five selected model scores. These are not confirmed findings.',
              style: TextStyle(color: AppTheme.muted, fontSize: 12),
            ),
            const SizedBox(height: 16),
            ...results.asMap().entries.map((entry) {
              final index = entry.key;
              final finding = entry.value;
              final percent = finding.score * 100;

              return Container(
                margin: const EdgeInsets.only(bottom: 11),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: AppTheme.panel,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: index == 0
                        ? AppTheme.teal.withOpacity(.45)
                        : Colors.white.withOpacity(.06),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            finding.label,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        Text(
                          '${percent.toStringAsFixed(1)}%',
                          style: const TextStyle(
                            color: AppTheme.teal,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 11),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: LinearProgressIndicator(
                        value: finding.score.clamp(0.0, 1.0),
                        minHeight: 8,
                        backgroundColor: Colors.white10,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppTheme.teal,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 10),
            const _WarningCard(
              title: 'Research use only',
              message: 'These are model scores, not confirmed diagnoses or '
                  'calibrated clinical probabilities. They must not be used '
                  'to make medical decisions. A qualified radiologist must '
                  'interpret the study.',
            ),
          ],
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Back to scan'),
          ),
        ],
      ),
    );
  }
}

class _WarningCard extends StatelessWidget {
  final String title;
  final String message;

  const _WarningCard({
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: const Color(0xFF332A1B),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF80612A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline, color: Color(0xFFFFC66D)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFFFFD99A),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            message,
            style: const TextStyle(
              color: Color(0xFFFFD99A),
              height: 1.5,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          SizedBox(
            width: 105,
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.muted,
                fontSize: 12,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

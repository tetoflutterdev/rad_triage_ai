import 'dart:convert';
import 'dart:io';

import '../../services/inference_service.dart';

class ScanRecord {
  final int? id;
  final String modality;
  final String patientName;
  final int patientAge;
  final String clinicalCondition;
  final DateTime createdAt;
  final File image;
  final List<DiseaseScore> results;

  const ScanRecord({
    this.id,
    required this.modality,
    required this.patientName,
    required this.patientAge,
    required this.clinicalCondition,
    required this.createdAt,
    required this.image,
    this.results = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'modality': modality,
      'patient_name': patientName,
      'patient_age': patientAge,
      'clinical_condition': clinicalCondition,
      'created_at': createdAt.toIso8601String(),
      'image_path': image.path,
      'results_json': jsonEncode(
        results
            .map((e) => {'label': e.label, 'score': e.score})
            .toList(growable: false),
      ),
    };
  }

  factory ScanRecord.fromMap(Map<String, dynamic> map) {
    final rawJson = map['results_json'] as String?;
    final List<DiseaseScore> parsedResults = [];

    if (rawJson != null && rawJson.isNotEmpty) {
      final decoded = jsonDecode(rawJson) as List<dynamic>;
      for (final item in decoded) {
        final obj = item as Map<String, dynamic>;
        parsedResults.add(
          DiseaseScore(
            label: obj['label'] as String,
            score: (obj['score'] as num).toDouble(),
          ),
        );
      }
    }

    return ScanRecord(
      id: map['id'] as int?,
      modality: map['modality'] as String,
      patientName: (map['patient_name'] as String?) ?? 'Unknown',
      patientAge: (map['patient_age'] as num?)?.toInt() ?? 0,
      clinicalCondition: (map['clinical_condition'] as String?) ?? '',
      createdAt: DateTime.parse(map['created_at'] as String),
      image: File(map['image_path'] as String),
      results: parsedResults,
    );
  }
}

import 'dart:io';

import '../../services/inference_service.dart';

class ScanRecord {
  final String modality;
  final DateTime createdAt;
  final File image;
  final List<DiseaseScore> results;

  const ScanRecord({
    required this.modality,
    required this.createdAt,
    required this.image,
    this.results = const [],
  });
}

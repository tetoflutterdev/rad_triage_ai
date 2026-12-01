import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class InferenceService {
  static const String _modelPath = 'assets/models/chest_chexpert.tflite';

  // The five selected findings. Indices refer to the original model output.
  static const Map<int, String> selectedLabels = {
    2: 'Cardiomegaly',
    5: 'Edema',
    8: 'Atelectasis',
    9: 'Pneumothorax',
    10: 'Pleural Effusion',
  };

  Interpreter? _interpreter;

  bool isModelAvailable(String modality) {
    return modality == 'Chest X-Ray';
  }

  Future<void> _loadModel() async {
    if (_interpreter != null) return;

    try {
      _interpreter = await Interpreter.fromAsset(_modelPath);
      _interpreter!.allocateTensors();

      final inputShape = _interpreter!.getInputTensor(0).shape;
      final outputShape = _interpreter!.getOutputTensor(0).shape;

      if (inputShape.length != 4 ||
          inputShape[0] != 1 ||
          inputShape[1] != 224 ||
          inputShape[2] != 224 ||
          inputShape[3] != 3 ||
          outputShape.length != 2 ||
          outputShape[0] != 1 ||
          outputShape[1] != 14) {
        throw StateError(
          'Unexpected model tensor shapes: '
          'input=$inputShape, output=$outputShape',
        );
      }
    } catch (e) {
      _interpreter?.close();
      _interpreter = null;
      throw StateError('Could not load the Chest X-Ray model: $e');
    }
  }

  Future<List<DiseaseScore>> analyze({
    required String modality,
    required String imagePath,
  }) async {
    if (!isModelAvailable(modality)) {
      throw StateError(
        'The installed AI model currently supports Chest X-Ray only.',
      );
    }

    await _loadModel();

    final file = File(imagePath);

    if (!await file.exists()) {
      throw StateError('The selected image file does not exist.');
    }

    final bytes = await file.readAsBytes();
    final decoded = img.decodeImage(bytes);

    if (decoded == null) {
      throw StateError('The selected image could not be decoded.');
    }

    final oriented = img.bakeOrientation(decoded);

    final resized = img.copyResize(
      oriented,
      width: 224,
      height: 224,
      interpolation: img.Interpolation.linear,
    );

    final input = List.generate(
      1,
      (_) => List.generate(
        224,
        (y) => List.generate(
          224,
          (x) {
            final pixel = resized.getPixel(x, y);

            return <double>[
              (pixel.r / 255.0 - 0.485) / 0.229,
              (pixel.g / 255.0 - 0.456) / 0.224,
              (pixel.b / 255.0 - 0.406) / 0.225,
            ];
          },
        ),
      ),
    );

    final output = List.generate(
      1,
      (_) => List<double>.filled(14, 0.0),
    );

    _interpreter!.run(input, output);

    final results = <DiseaseScore>[];

    for (final entry in selectedLabels.entries) {
      final logit = output[0][entry.key];

      if (!logit.isFinite) {
        throw StateError('The model returned an invalid output.');
      }

      final score = logit >= 0
          ? 1.0 / (1.0 + math.exp(-logit))
          : math.exp(logit) / (1.0 + math.exp(logit));

      results.add(
        DiseaseScore(
          label: entry.value,
          score: score,
        ),
      );
    }

    results.sort((a, b) => b.score.compareTo(a.score));

    return results;
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
  }
}

class DiseaseScore {
  final String label;
  final double score;

  const DiseaseScore({
    required this.label,
    required this.score,
  });
}

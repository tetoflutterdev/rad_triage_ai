import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import '../core/constants/app_constants.dart';

class InferenceService {
  static const String _modelPath = AppConstants.modelAsset;
  static const String _classifierPath = AppConstants.classifierAsset;

  // الحد الأدنى لثقة المصنف لاعتبار الصورة أشعة صدر صحيحة
  static const double _xrayThreshold = 0.70;

  // اجعل هذه القيمة true فقط إذا كان اسم مجلد الأشعة في التدريب يبدأ بحرف قبل 'n' (مثل chest_xray)
  // أما إذا كان اسمه (xray) مقابل (non_xray) فأبقها false
  static const bool _invertSingleOutputClass = false;

  // في حال كان المصنّف يضم مخرجين (Softmax)، حدد مؤشر فئة أشعة الصدر (0 أو 1)
  static const int _chestXrayClassIndex = 1;

  static const Map<int, String> selectedLabels = {
    2: 'Cardiomegaly',
    5: 'Edema',
    8: 'Atelectasis',
    9: 'Pneumothorax',
    10: 'Pleural Effusion',
  };

  Interpreter? _interpreter;
  Interpreter? _classifierInterpreter;

  bool isModelAvailable(String modality) => modality == AppConstants.modality;

  Future<void> _loadClassifierModel() async {
    if (_classifierInterpreter != null) return;

    try {
      _classifierInterpreter = await Interpreter.fromAsset(_classifierPath);
      _classifierInterpreter!.allocateTensors();
    } catch (error) {
      _classifierInterpreter?.close();
      _classifierInterpreter = null;
      throw StateError('Could not load the X-ray classifier model: $error');
    }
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
          'Unexpected model tensor shapes: input=$inputShape, output=$outputShape',
        );
      }
    } catch (error) {
      _interpreter?.close();
      _interpreter = null;
      throw StateError('Could not load the Chest X-Ray model: $error');
    }
  }

  /// تجهيز الإدخال لمصنّف الأشعة (MobileNetV3 Keras يتوقع قيماً في النطاق [0.0, 255.0])
  List<List<List<List<double>>>> _buildClassifierInput(
    img.Image oriented, {
    required int width,
    required int height,
  }) {
    final resized = img.copyResize(
      oriented,
      width: width,
      height: height,
      interpolation: img.Interpolation.linear,
    );

    return List.generate(
      1,
      (_) => List.generate(
        height,
        (y) => List.generate(
          width,
          (x) {
            final pixel = resized.getPixel(x, y);
            return <double>[
              pixel.r.toDouble(),
              pixel.g.toDouble(),
              pixel.b.toDouble(),
            ];
          },
        ),
      ),
    );
  }

  /// تجهيز الإدخال لنموذج التشخيص CheXpert (تطبيع ImageNet القياسي)
  List<List<List<List<double>>>> _buildChexpertNormalizedInput(
    img.Image oriented, {
    required int width,
    required int height,
  }) {
    final resized = img.copyResize(
      oriented,
      width: width,
      height: height,
      interpolation: img.Interpolation.linear,
    );

    return List.generate(
      1,
      (_) => List.generate(
        height,
        (y) => List.generate(
          width,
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
  }

  double _sigmoid(double x) {
    if (!x.isFinite) return 0.0;
    return x >= 0
        ? 1.0 / (1.0 + math.exp(-x))
        : math.exp(x) / (1.0 + math.exp(x));
  }

  List<double> _ensureMultiClassProbabilities(List<double> raw) {
    final allIn01 = raw.every((v) => v >= 0.0 && v <= 1.0);
    final sum = raw.fold<double>(0.0, (a, b) => a + b);
    if (allIn01 && (sum - 1.0).abs() < 0.05) {
      return raw;
    }

    final maxVal = raw.reduce(math.max);
    final exps = raw.map((v) => math.exp(v - maxVal)).toList();
    final expSum = exps.fold<double>(0.0, (a, b) => a + b);
    if (expSum > 0 && expSum.isFinite) {
      return exps.map((e) => e / expSum).toList();
    }
    return raw.map(_sigmoid).toList();
  }

  Future<bool> _verifyIsChestXray(img.Image oriented) async {
    await _loadClassifierModel();
    final classifier = _classifierInterpreter!;

    final inputShape = classifier.getInputTensor(0).shape;
    final outputShape = classifier.getOutputTensor(0).shape;

    if (inputShape.length != 4 || outputShape.length < 2) {
      throw StateError(
        'Unexpected classifier tensor shapes: input=$inputShape, output=$outputShape',
      );
    }

    final height = inputShape[1];
    final width = inputShape[2];
    final outputSize = outputShape.last;

    final input = _buildClassifierInput(
      oriented,
      width: width,
      height: height,
    );
    final output =
        List.generate(1, (_) => List<double>.filled(outputSize, 0.0));

    classifier.run(input, output);

    final raw = output[0];
    if (raw.isEmpty) return false;

    double chestProb;
    if (outputSize == 1) {
      // الموديل يحتوي على activation='sigmoid' في الطبقة الأخيرة، لذا القيمة جاهزة في [0, 1]
      final val = raw[0];
      final prob = (val >= 0.0 && val <= 1.0) ? val : _sigmoid(val);
      chestProb = _invertSingleOutputClass ? (1.0 - prob) : prob;
    } else {
      final probs = _ensureMultiClassProbabilities(raw);
      chestProb = probs[_chestXrayClassIndex.clamp(0, probs.length - 1)];
    }

    debugPrint(
      'X-Ray Classifier raw=$raw | chestProb=${chestProb.toStringAsFixed(4)} | threshold=$_xrayThreshold',
    );

    return chestProb >= _xrayThreshold;
  }

  Future<List<DiseaseScore>> analyze({
    required String modality,
    required String imagePath,
  }) async {
    if (!isModelAvailable(modality)) {
      throw StateError('This app currently supports Chest X-Ray only.');
    }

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

    // الخطوة 1: التحقق عبر xray_classifier.tflite أن الصورة أشعة صدر فقط
    final isChestXray = await _verifyIsChestXray(oriented);
    if (!isChestXray) {
      throw StateError(
        'Only chest X-ray images are allowed. Please select a valid chest X-ray.',
      );
    }

    // الخطوة 2: تشغيل نموذج تشخيص أشعة الصدر بعد اجتياز التحقق
    await _loadModel();

    final input = _buildChexpertNormalizedInput(
      oriented,
      width: 224,
      height: 224,
    );
    final output = List.generate(1, (_) => List<double>.filled(14, 0.0));
    _interpreter!.run(input, output);

    final results = <DiseaseScore>[];
    for (final entry in selectedLabels.entries) {
      final logit = output[0][entry.key];
      if (!logit.isFinite) {
        throw StateError('The model returned an invalid output.');
      }

      final score = _sigmoid(logit);
      results.add(DiseaseScore(label: entry.value, score: score));
    }

    results.sort((a, b) => b.score.compareTo(a.score));
    return results;
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _classifierInterpreter?.close();
    _classifierInterpreter = null;
  }
}

class DiseaseScore {
  final String label;
  final double score;

  const DiseaseScore({required this.label, required this.score});
}

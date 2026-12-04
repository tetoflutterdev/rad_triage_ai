import 'dart:io';

import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/database/local_db_service.dart';
import '../core/theme/app_theme.dart';
import '../data/models/scan_record.dart';
import '../services/image_service.dart';
import '../services/inference_service.dart';
import 'result_screen.dart';

class ScanScreen extends StatefulWidget {
  final ValueChanged<ScanRecord> onScanSelected;

  const ScanScreen({super.key, required this.onScanSelected});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _conditionController = TextEditingController();

  final ImageService _imageService = ImageService();
  final InferenceService _inferenceService = InferenceService();

  static const List<String> _quickConditions = [
    'Shortness of breath',
    'Chest pain',
    'Persistent cough',
    'Fever / Follow-up',
  ];

  File? _image;
  bool _busy = false;

  Future<void> _pickImage({required bool fromCamera}) async {
    if (_busy) return;
    setState(() => _busy = true);

    try {
      final file = fromCamera
          ? await _imageService.captureFromCamera()
          : await _imageService.pickFromGallery();

      if (!mounted) return;
      if (file != null) setState(() => _image = file);
    } catch (error) {
      if (!mounted) return;
      _showMessage('Could not load image: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _analyze() async {
    final selectedImage = _image;
    if (selectedImage == null || _busy) return;

    if (!(_formKey.currentState?.validate() ?? false)) {
      _showMessage('Please enter patient name, age, and clinical condition.');
      return;
    }

    final patientName = _nameController.text.trim();
    final patientAge = int.parse(_ageController.text.trim());
    final clinicalCondition = _conditionController.text.trim();

    // مسح الصورة من السيليكتور فوراً عند الضغط على Run لمنع الضغط المتكرر أو تكرار المريض
    setState(() {
      _busy = true;
      _image = null;
    });

    try {
      final results = await _inferenceService.analyze(
        modality: AppConstants.modality,
        imagePath: selectedImage.path,
      );

      final draftRecord = ScanRecord(
        modality: AppConstants.modality,
        patientName: patientName,
        patientAge: patientAge,
        clinicalCondition: clinicalCondition,
        createdAt: DateTime.now(),
        image: selectedImage,
        results: results,
      );

      final savedRecord =
          await LocalDbService.instance.saveScanRecord(draftRecord);

      if (!mounted) return;

      _nameController.clear();
      _ageController.clear();
      _conditionController.clear();

      widget.onScanSelected(savedRecord);

      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ResultScreen(record: savedRecord),
        ),
      );
    } catch (error) {
      if (mounted) {
        final rawError = error.toString();
        final cleanedMessage = rawError.startsWith('Bad state: ')
            ? rawError.replaceFirst('Bad state: ', '')
            : rawError;
        _showMessage(cleanedMessage, seconds: 6);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showMessage(String message, {int seconds = 4}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: Duration(seconds: seconds),
        ),
      );
  }

  void _removeImage() {
    if (_busy) return;
    setState(() => _image = null);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _conditionController.dispose();
    _inferenceService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
        children: [
          const Text(
            'New chest X-ray scan',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          const Text(
            'Enter patient details and upload a chest radiograph.',
            style: TextStyle(color: AppTheme.muted, height: 1.4),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.panel,
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: AppTheme.teal.withOpacity(.20)),
            ),
            child: const Row(
              children: [
                Icon(Icons.monitor_heart_outlined,
                    color: AppTheme.teal, size: 25),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Chest X-Ray',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Only supported imaging type',
                        style: TextStyle(color: AppTheme.muted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.verified_rounded, color: AppTheme.teal, size: 20),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Patient details',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: TextFormField(
                  controller: _nameController,
                  enabled: !_busy,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Patient name',
                    hintText: 'e.g. Ahmed Mohamed',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Required';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: TextFormField(
                  controller: _ageController,
                  enabled: !_busy,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Age',
                    hintText: 'Years',
                    prefixIcon: Icon(Icons.cake_outlined),
                  ),
                  validator: (v) {
                    final parsed = int.tryParse((v ?? '').trim());
                    if (parsed == null || parsed <= 0 || parsed > 130) {
                      return 'Invalid age';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _conditionController,
            enabled: !_busy,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Clinical condition / Reason for visit',
              hintText: 'e.g. Shortness of breath, chest pain...',
              prefixIcon: Icon(Icons.medical_information_outlined),
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'Please enter the reason for visit';
              }
              return null;
            },
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: _quickConditions.map((cond) {
              return ActionChip(
                label: Text(cond, style: const TextStyle(fontSize: 11)),
                backgroundColor: AppTheme.panel2,
                side: BorderSide(color: AppTheme.teal.withOpacity(.25)),
                onPressed: _busy
                    ? null
                    : () => setState(() => _conditionController.text = cond),
              );
            }).toList(),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              const Text(
                '01',
                style: TextStyle(
                  color: AppTheme.teal,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'Select X-ray image',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              if (_image != null)
                TextButton.icon(
                  onPressed: _busy ? null : _removeImage,
                  icon: const Icon(Icons.close, size: 16),
                  label: const Text('Remove'),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            height: 250,
            decoration: BoxDecoration(
              color: AppTheme.panel,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppTheme.teal.withOpacity(.28)),
            ),
            clipBehavior: Clip.antiAlias,
            child: _busy
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: AppTheme.teal),
                        SizedBox(height: 12),
                        Text(
                          'Analyzing & saving...',
                          style: TextStyle(color: AppTheme.muted),
                        ),
                      ],
                    ),
                  )
                : _image == null
                    ? InkWell(
                        onTap: () => _pickImage(fromCamera: false),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 48,
                              color: AppTheme.teal,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'Tap to choose an X-ray image',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Supported formats: JPG, JPEG, PNG',
                              style: TextStyle(
                                color: AppTheme.muted,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      )
                    : Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.file(_image!, fit: BoxFit.contain),
                          Positioned(
                            right: 10,
                            top: 10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.navy.withOpacity(.85),
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: const Text(
                                'IMAGE SELECTED',
                                style: TextStyle(
                                  color: AppTheme.teal,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : () => _pickImage(fromCamera: false),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Gallery'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : () => _pickImage(fromCamera: true),
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('Camera'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 54,
            child: FilledButton.icon(
              onPressed: _image == null || _busy ? null : _analyze,
              icon: _busy
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppTheme.navy,
                      ),
                    )
                  : const Icon(Icons.analytics_outlined),
              label: Text(_busy ? 'Analyzing...' : 'Run AI analysis'),
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.teal,
                foregroundColor: AppTheme.navy,
                disabledBackgroundColor: AppTheme.panel2,
                disabledForegroundColor: AppTheme.muted,
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Results are saved locally on this device and remain available across restarts.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.muted,
              fontSize: 11,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

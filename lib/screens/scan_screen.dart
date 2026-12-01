// ignore_for_file: deprecated_member_use

import 'dart:io';

import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../data/models/scan_record.dart';
import '../services/image_service.dart';
import '../services/inference_service.dart';
import 'result_screen.dart';

class ScanScreen extends StatefulWidget {
  final ValueChanged<ScanRecord> onScanSelected;

  const ScanScreen({
    super.key,
    required this.onScanSelected,
  });

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final ImageService _imageService = ImageService();
  final InferenceService _inferenceService = InferenceService();

  String _modality = AppConstants.modalities.first;
  File? _image;
  bool _busy = false;

  Future<void> _pick(bool camera) async {
    setState(() => _busy = true);

    try {
      final file = camera
          ? await _imageService.captureFromCamera()
          : await _imageService.pickFromGallery();

      if (!mounted) return;

      if (file != null) {
        setState(() => _image = file);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not load image: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _continue() async {
    final image = _image;
    if (image == null || _busy) return;

    if (!_inferenceService.isModelAvailable(_modality)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'The installed AI model currently supports Chest X-Ray only.',
          ),
        ),
      );
      return;
    }

    setState(() => _busy = true);

    try {
      final results = await _inferenceService.analyze(
        modality: _modality,
        imagePath: image.path,
      );

      if (!mounted) return;

      final record = ScanRecord(
        modality: _modality,
        createdAt: DateTime.now(),
        image: image,
        results: results,
      );

      widget.onScanSelected(record);

      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ResultScreen(record: record),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Analysis failed: $e'),
            duration: const Duration(seconds: 6),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  void dispose() {
    _inferenceService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
      children: [
        const Text(
          'New scan',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        const Text(
          'Select imaging type and upload a study image.',
          style: TextStyle(color: AppTheme.muted),
        ),
        const SizedBox(height: 25),
        const _SectionLabel(number: '01', title: 'Imaging modality'),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          value: _modality,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.medical_information_outlined),
          ),
          dropdownColor: AppTheme.panel2,
          items: AppConstants.modalities
              .map((m) => DropdownMenuItem(value: m, child: Text(m)))
              .toList(),
          onChanged: _busy
              ? null
              : (value) => setState(() => _modality = value ?? _modality),
        ),
        const SizedBox(height: 24),
        const _SectionLabel(number: '02', title: 'Upload radiology image'),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: _busy ? null : () => _pick(false),
          child: Container(
            height: 235,
            decoration: BoxDecoration(
              color: AppTheme.panel,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: AppTheme.teal.withOpacity(.35),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: _busy
                ? const Center(child: CircularProgressIndicator())
                : _image == null
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.cloud_upload_outlined,
                            size: 48,
                            color: AppTheme.teal,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Tap to browse images',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'JPG, PNG',
                            style: TextStyle(
                              color: AppTheme.muted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      )
                    : Image.file(_image!, fit: BoxFit.contain),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _busy ? null : () => _pick(false),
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
                onPressed: _busy ? null : () => _pick(true),
                icon: const Icon(Icons.camera_alt_outlined),
                label: const Text('Camera'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _image == null || _busy ? null : _continue,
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
          label: Text(_busy ? 'Analyzing image...' : 'Run AI analysis'),
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.teal,
            foregroundColor: AppTheme.navy,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Offline research prototype. Currently supports Chest X-Ray only. '
          'Results are not intended for clinical diagnosis.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppTheme.muted,
            fontSize: 11,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String number;
  final String title;

  const _SectionLabel({
    required this.number,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          number,
          style: const TextStyle(
            color: AppTheme.teal,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(width: 10),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    );
  }
}

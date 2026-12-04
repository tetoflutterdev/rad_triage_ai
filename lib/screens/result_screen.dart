import 'dart:io';

import 'package:flutter/material.dart';

import '../core/database/local_db_service.dart';
import '../core/theme/app_theme.dart';
import '../data/models/scan_record.dart';
import '../widgets/disease_card.dart';

class ResultScreen extends StatefulWidget {
  final ScanRecord record;

  const ResultScreen({super.key, required this.record});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late ScanRecord _record;
  bool _hasChanges = false;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    _record = widget.record;
  }

  Future<void> _openEditDialog() async {
    if (_isDeleting) return;

    final updatedRecord = await showDialog<ScanRecord>(
      context: context,
      builder: (dialogContext) => _EditPatientDialog(record: _record),
    );

    if (updatedRecord == null || !mounted) return;

    final saved = await LocalDbService.instance.updateScanRecord(updatedRecord);
    if (!mounted) return;

    setState(() {
      _record = saved;
      _hasChanges = true;
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Patient info updated'),
          duration: Duration(seconds: 2),
        ),
      );
  }

  Future<void> _deleteEntireRecord() async {
    if (_isDeleting) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.panel,
        title: const Text(
          'Delete scan?',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: const Text(
          'This will permanently delete this patient scan, its X-ray image, and its analysis results.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isDeleting = true);

    try {
      if (_record.id != null) {
        await LocalDbService.instance.deleteScanRecord(_record.id!);
      }

      try {
        if (await _record.image.exists()) {
          await _record.image.delete();
        }
      } catch (_) {
        // تجاهل خطأ حذف الملف إذا كان مستخدماً أو محذوفاً مسبقاً
      }

      if (!mounted) return;
      Navigator.of(context).pop(_ScanNavigationResult.deleted(_record));
    } finally {
      if (mounted) {
        setState(() => _isDeleting = false);
      }
    }
  }

  void _popWithResult() {
    if (_hasChanges) {
      Navigator.of(context).pop(_ScanNavigationResult.updated(_record));
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final results = _record.results;
    final conditionDisplay = _record.clinicalCondition.trim().isEmpty
        ? '—'
        : _record.clinicalCondition.trim();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _popWithResult();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Analysis results'),
          actions: [
            IconButton(
              tooltip: 'Edit patient info',
              icon: const Icon(Icons.edit_outlined, color: AppTheme.teal),
              onPressed: _isDeleting ? null : _openEditDialog,
            ),
            IconButton(
              tooltip: 'Delete scan',
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: _isDeleting ? null : _deleteEntireRecord,
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(19),
              child: Container(
                color: AppTheme.panel,
                child: Image.file(
                  _record.image,
                  height: 230,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const SizedBox(
                    height: 180,
                    child: Center(
                      child: Icon(Icons.broken_image_outlined, size: 48),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 17),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: AppTheme.panel,
                borderRadius: BorderRadius.circular(17),
              ),
              child: Column(
                children: [
                  _InfoRow(label: 'Patient', value: _record.patientName),
                  const Divider(height: 18, color: Colors.white10),
                  _InfoRow(label: 'Age', value: '${_record.patientAge} yrs'),
                  const Divider(height: 18, color: Colors.white10),
                  _InfoRow(label: 'Condition', value: conditionDisplay),
                  const Divider(height: 18, color: Colors.white10),
                  _InfoRow(label: 'Study type', value: _record.modality),
                  const Divider(height: 18, color: Colors.white10),
                  _InfoRow(
                    label: 'Analyzed',
                    value: _formatDate(_record.createdAt),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Model output',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            const Text(
              'Scores for the five selected findings from the model.',
              style: TextStyle(color: AppTheme.muted, fontSize: 12),
            ),
            const SizedBox(height: 15),
            if (results.isEmpty)
              const Text(
                'No model results are available for this scan.',
                style: TextStyle(color: AppTheme.muted),
              )
            else
              ...results.map(
                (finding) => Padding(
                  padding: const EdgeInsets.only(bottom: 11),
                  child: DiseaseCard(
                    name: finding.label,
                    description: 'Model output score',
                    score: finding.score,
                  ),
                ),
              ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: _popWithResult,
              icon: const Icon(Icons.arrow_back_rounded),
              label: const Text('Back'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day/$month/${local.year}  $hour:$minute';
  }
}

class _ScanNavigationResult {
  final bool isDeleted;
  final ScanRecord record;

  const _ScanNavigationResult._({
    required this.isDeleted,
    required this.record,
  });

  factory _ScanNavigationResult.updated(ScanRecord record) =>
      _ScanNavigationResult._(isDeleted: false, record: record);

  factory _ScanNavigationResult.deleted(ScanRecord record) =>
      _ScanNavigationResult._(isDeleted: true, record: record);
}

class _EditPatientDialog extends StatefulWidget {
  final ScanRecord record;

  const _EditPatientDialog({required this.record});

  @override
  State<_EditPatientDialog> createState() => _EditPatientDialogState();
}

class _EditPatientDialogState extends State<_EditPatientDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _ageCtrl;
  late final TextEditingController _conditionCtrl;

  static const List<String> _quickConditions = [
    'Shortness of breath',
    'Chest pain',
    'Persistent cough',
    'Fever / Follow-up',
  ];

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.record.patientName);
    _ageCtrl = TextEditingController(
      text: widget.record.patientAge > 0
          ? widget.record.patientAge.toString()
          : '',
    );
    _conditionCtrl =
        TextEditingController(text: widget.record.clinicalCondition);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _conditionCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.panel,
      title: const Row(
        children: [
          Icon(Icons.edit_outlined, color: AppTheme.teal, size: 20),
          SizedBox(width: 8),
          Text(
            'Edit patient info',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameCtrl,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Patient name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _ageCtrl,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Age (yrs)',
                  prefixIcon: Icon(Icons.cake_outlined),
                ),
                validator: (v) {
                  final age = int.tryParse((v ?? '').trim());
                  if (age == null || age <= 0 || age > 130) {
                    return 'Invalid age';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _conditionCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Condition',
                  hintText: 'Cleared / None',
                  prefixIcon: Icon(Icons.medical_information_outlined),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _quickConditions.map((cond) {
                  return ActionChip(
                    label: Text(cond, style: const TextStyle(fontSize: 11)),
                    backgroundColor: AppTheme.panel2,
                    side: BorderSide(color: AppTheme.teal.withOpacity(.25)),
                    onPressed: () {
                      setState(() {
                        _conditionCtrl.text = cond;
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      _conditionCtrl.clear();
                    });
                  },
                  icon: const Icon(
                    Icons.delete_sweep_outlined,
                    size: 18,
                    color: Colors.redAccent,
                  ),
                  label: const Text(
                    'مسح الحالة (Clear condition)',
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.redAccent.withOpacity(.4)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!(_formKey.currentState?.validate() ?? false)) return;
            final nextRecord = ScanRecord(
              id: widget.record.id,
              modality: widget.record.modality,
              patientName: _nameCtrl.text.trim(),
              patientAge: int.parse(_ageCtrl.text.trim()),
              clinicalCondition: _conditionCtrl.text.trim(),
              createdAt: widget.record.createdAt,
              image: widget.record.image,
              results: widget.record.results,
            );
            Navigator.pop(context, nextRecord);
          },
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.teal,
            foregroundColor: AppTheme.navy,
          ),
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 95,
          child: Text(
            label,
            style: const TextStyle(color: AppTheme.muted, fontSize: 12),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
          ),
        ),
      ],
    );
  }
}

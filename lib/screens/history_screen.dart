import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../data/models/scan_record.dart';
import 'result_screen.dart';

class HistoryScreen extends StatelessWidget {
  final List<ScanRecord> records;
  final ValueChanged<ScanRecord>? onRecordUpdated;
  final ValueChanged<ScanRecord>? onRecordDeleted;

  const HistoryScreen({
    super.key,
    required this.records,
    this.onRecordUpdated,
    this.onRecordDeleted,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
      children: [
        const Text(
          'Scan history',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        const Text(
          'Saved chest X-ray analyses stored locally on this device.',
          style: TextStyle(color: AppTheme.muted),
        ),
        const SizedBox(height: 22),
        if (records.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(
              vertical: 48,
              horizontal: 20,
            ),
            decoration: BoxDecoration(
              color: AppTheme.panel,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.history_toggle_off,
                  size: 48,
                  color: AppTheme.muted,
                ),
                SizedBox(height: 14),
                Text(
                  'No scans yet',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 6),
                Text(
                  'Completed analyses will remain saved here even after restarting the app.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.muted, fontSize: 12),
                ),
              ],
            ),
          )
        else
          ...records.map((record) {
            final conditionText = record.clinicalCondition.trim().isEmpty
                ? 'No condition'
                : record.clinicalCondition.trim();

            return Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child: Material(
                color: AppTheme.panel,
                borderRadius: BorderRadius.circular(17),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(11),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: Image.file(
                      record.image,
                      width: 54,
                      height: 54,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 54,
                        height: 54,
                        color: AppTheme.panel2,
                        child: const Icon(Icons.broken_image_outlined),
                      ),
                    ),
                  ),
                  title: Text(
                    '${record.patientName} (${record.patientAge} yrs)',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '$conditionText • ${_formatDate(record.createdAt)}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.muted,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppTheme.muted,
                  ),
                  onTap: () async {
                    final result = await Navigator.push<dynamic>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ResultScreen(record: record),
                      ),
                    );
                    if (result == null) return;
                    final isDeleted = (result as dynamic).isDeleted as bool;
                    final targetRecord =
                        (result as dynamic).record as ScanRecord;
                    if (isDeleted) {
                      onRecordDeleted?.call(targetRecord);
                    } else {
                      onRecordUpdated?.call(targetRecord);
                    }
                  },
                ),
              ),
            );
          }),
      ],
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

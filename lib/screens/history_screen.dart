import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../data/models/scan_record.dart';
import 'result_screen.dart';

class HistoryScreen extends StatelessWidget {
  final List<ScanRecord> records;
  const HistoryScreen({super.key, required this.records});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
      children: [
        const Text('Scan history',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Text('Your recent image reviews on this session.',
            style: TextStyle(color: AppTheme.muted)),
        const SizedBox(height: 22),
        if (records.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
            decoration: BoxDecoration(
                color: AppTheme.panel, borderRadius: BorderRadius.circular(20)),
            child: const Column(children: [
              Icon(Icons.history_toggle_off, size: 48, color: AppTheme.muted),
              SizedBox(height: 14),
              Text('No scans yet',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              SizedBox(height: 6),
              Text('Your selected studies will appear here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.muted, fontSize: 12)),
            ]),
          )
        else
          ...records.map((record) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                    color: AppTheme.panel,
                    borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: Image.file(record.image,
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.image_not_supported)),
                  ),
                  title: Text(record.modality,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(record.createdAt.toLocal().toString()),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => ResultScreen(record: record)),
                  ),
                ),
              )),
      ],
    );
  }
}

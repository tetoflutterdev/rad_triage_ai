import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/database/local_db_service.dart';
import '../core/theme/app_theme.dart';
import '../data/models/scan_record.dart';
import '../widgets/team_credits_dialog.dart';
import 'history_screen.dart';
import 'scan_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  List<ScanRecord> _records = [];

  @override
  void initState() {
    super.initState();
    _loadSavedRecords();
  }

  Future<void> _loadSavedRecords() async {
    final saved = await LocalDbService.instance.getScanRecords();
    if (!mounted) return;
    setState(() => _records = saved);
  }

  void _addRecord(ScanRecord record) {
    setState(() {
      _records.removeWhere((item) => item.id != null && item.id == record.id);
      _records.insert(0, record);
    });
  }

  void _updateRecord(ScanRecord updated) {
    setState(() {
      final index = _records.indexWhere(
        (item) =>
            (updated.id != null && item.id == updated.id) ||
            (item.createdAt == updated.createdAt &&
                item.image.path == updated.image.path),
      );
      if (index != -1) {
        _records[index] = updated;
      }
    });
  }

  void _deleteRecord(ScanRecord deleted) {
    setState(() {
      _records.removeWhere(
        (item) =>
            (deleted.id != null && item.id == deleted.id) ||
            (item.createdAt == deleted.createdAt &&
                item.image.path == deleted.image.path),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _Dashboard(
        records: _records,
        onStart: () => setState(() => _tab = 1),
        onOpenHistory: () => setState(() => _tab = 2),
      ),
      ScanScreen(onScanSelected: _addRecord),
      HistoryScreen(
        records: _records,
        onRecordUpdated: _updateRecord,
        onRecordDeleted: _deleteRecord,
      ),
    ];

    return Scaffold(
      body: SafeArea(child: IndexedStack(index: _tab, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (value) => setState(() => _tab = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view_rounded),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.document_scanner_outlined),
            selectedIcon: Icon(Icons.document_scanner_rounded),
            label: 'New Scan',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_rounded),
            label: 'History',
          ),
        ],
      ),
    );
  }
}

class _Dashboard extends StatelessWidget {
  final List<ScanRecord> records;
  final VoidCallback onStart;
  final VoidCallback onOpenHistory;

  const _Dashboard({
    required this.records,
    required this.onStart,
    required this.onOpenHistory,
  });

  void _openTeamCreditsDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => const TeamCreditsDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final latest = records.isEmpty ? null : records.first;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Row(
          children: [
            Container(
              height: 44,
              width: 44,
              decoration: BoxDecoration(
                color: AppTheme.teal.withOpacity(.13),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.monitor_heart_outlined,
                color: AppTheme.teal,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: InkWell(
                onTap: () => _openTeamCreditsDialog(context),
                borderRadius: BorderRadius.circular(10),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppConstants.appName,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'Chest X-Ray workspace',
                        style: TextStyle(color: AppTheme.muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: AppTheme.teal.withOpacity(.10),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: AppTheme.teal.withOpacity(.25)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.wifi_off_rounded, size: 13, color: AppTheme.teal),
                  SizedBox(width: 5),
                  Text(
                    'OFFLINE',
                    style: TextStyle(
                      color: AppTheme.teal,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: .5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 26),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            gradient: const LinearGradient(
              colors: [Color(0xFF174A55), Color(0xFF1A3150)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.teal.withOpacity(.08),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.10),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Text(
                  'ON-DEVICE AI  •  CHEST RADIOGRAPHY',
                  style: TextStyle(fontSize: 9, letterSpacing: .8),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Chest X-Ray\nAI analysis',
                style: TextStyle(
                  fontSize: 29,
                  fontWeight: FontWeight.w800,
                  height: 1.12,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Run an on-device research analysis of a chest X-ray image. '
                'Your image is processed locally on this device.',
                style: TextStyle(color: Colors.white70, height: 1.5),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onStart,
                icon: const Icon(Icons.add_a_photo_outlined),
                label: const Text('Start new analysis'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.teal,
                  foregroundColor: AppTheme.navy,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 25),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Overview',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            TextButton(
              onPressed: onOpenHistory,
              child: const Text('View history'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.folder_copy_outlined,
                label: 'Total scans',
                value: '${records.length}',
                accent: AppTheme.blue,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: _StatCard(
                icon: Icons.memory_rounded,
                label: 'AI model',
                value: 'Ready',
                accent: AppTheme.teal,
              ),
            ),
          ],
        ),
        const SizedBox(height: 25),
        const Text(
          'Supported study',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 11),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: AppTheme.panel,
            borderRadius: BorderRadius.circular(19),
            border: Border.all(color: AppTheme.teal.withOpacity(.22)),
          ),
          child: Row(
            children: [
              Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  color: AppTheme.teal.withOpacity(.11),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.monitor_heart_outlined,
                  color: AppTheme.teal,
                  size: 23,
                ),
              ),
              const SizedBox(width: 13),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Chest X-Ray',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Thoracic radiography • 2D image',
                      style: TextStyle(color: AppTheme.muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.check_circle, color: AppTheme.teal, size: 20),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Latest activity',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 11),
        if (latest == null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 18),
            decoration: BoxDecoration(
              color: AppTheme.panel,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              children: [
                Icon(Icons.history_rounded, color: AppTheme.muted, size: 30),
                SizedBox(height: 9),
                Text(
                  'No scans yet',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 4),
                Text(
                  'Your recent analyses will appear here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.muted, fontSize: 12),
                ),
              ],
            ),
          )
        else
          _LatestScanTile(record: latest, onTap: onOpenHistory),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.panel,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accent),
          const SizedBox(height: 13),
          Text(
            value,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
          ),
          Text(
            label,
            style: const TextStyle(color: AppTheme.muted, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _LatestScanTile extends StatelessWidget {
  final ScanRecord record;
  final VoidCallback onTap;

  const _LatestScanTile({required this.record, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final conditionText = record.clinicalCondition.trim().isEmpty
        ? 'No condition'
        : record.clinicalCondition.trim();

    return Material(
      color: AppTheme.panel,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  record.image,
                  width: 54,
                  height: 54,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 54,
                    height: 54,
                    color: AppTheme.panel2,
                    child: const Icon(Icons.image_not_supported_outlined),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${record.patientName} • $conditionText',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${record.patientAge} yrs • ${_formatDate(record.createdAt)}',
                      style: const TextStyle(
                        color: AppTheme.muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppTheme.muted),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final d = local.day.toString().padLeft(2, '0');
    final m = local.month.toString().padLeft(2, '0');
    return '$d/$m/${local.year}  ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }
}

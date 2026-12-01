// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../data/models/scan_record.dart';
import 'history_screen.dart';
import 'scan_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  final List<ScanRecord> _records = [];

  void _addRecord(ScanRecord record) {
    setState(() => _records.insert(0, record));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _Dashboard(onStart: () => setState(() => _tab = 1)),
      ScanScreen(onScanSelected: _addRecord),
      HistoryScreen(records: _records),
    ];
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: _tab, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (value) => setState(() => _tab = value),
        backgroundColor: AppTheme.panel,
        indicatorColor: AppTheme.teal.withOpacity(.16),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.grid_view_rounded), label: 'Dashboard'),
          NavigationDestination(
              icon: Icon(Icons.document_scanner_outlined), label: 'New Scan'),
          NavigationDestination(
              icon: Icon(Icons.history_rounded), label: 'History'),
        ],
      ),
    );
  }
}

class _Dashboard extends StatelessWidget {
  final VoidCallback onStart;
  const _Dashboard({required this.onStart});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      children: [
        Row(
          children: [
            Container(
              height: 44,
              width: 44,
              decoration: BoxDecoration(
                  color: AppTheme.teal.withOpacity(.13),
                  borderRadius: BorderRadius.circular(14)),
              child: const Icon(Icons.monitor_heart_outlined,
                  color: AppTheme.teal),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppConstants.appName,
                      style:
                          TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  Text('Radiology AI workspace',
                      style: TextStyle(color: AppTheme.muted, fontSize: 12)),
                ],
              ),
            ),
            IconButton(
                onPressed: () {},
                icon: const Icon(Icons.notifications_none_rounded)),
          ],
        ),
        const SizedBox(height: 26),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              colors: [Color(0xFF174A55), Color(0xFF1A3150)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                    color: Colors.white.withOpacity(.10),
                    borderRadius: BorderRadius.circular(30)),
                child: const Text('OFFLINE-READY PLATFORM',
                    style: TextStyle(fontSize: 10, letterSpacing: 1.1)),
              ),
              const SizedBox(height: 18),
              const Text('Medical imaging,\nsmarter workflow.',
                  style: TextStyle(
                      fontSize: 26, fontWeight: FontWeight.w800, height: 1.15)),
              const SizedBox(height: 10),
              const Text(
                'Review radiology images with on-device AI models. '
                'Designed for research and educational use.',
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
                        horizontal: 18, vertical: 14)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text('Workspace overview',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        const Row(
          children: [
            Expanded(
                child: _StatCard(
                    icon: Icons.folder_copy_outlined,
                    label: 'Total scans',
                    value: '0',
                    accent: Color(0xFF70A9FF))),
            SizedBox(width: 12),
            Expanded(
                child: _StatCard(
                    icon: Icons.memory_rounded,
                    label: 'AI models',
                    value: 'Active',
                    accent: AppTheme.teal)),
          ],
        ),
        const SizedBox(height: 24),
        const Text('Supported imaging types',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        const _ModalityTile(
            icon: Icons.airline_seat_flat,
            title: 'Chest X-Ray',
            subtitle: 'Thoracic radiography'),
        const _ModalityTile(
            icon: Icons.psychology_outlined,
            title: 'Brain MRI',
            subtitle: 'Magnetic resonance imaging'),
        const _ModalityTile(
            icon: Icons.view_in_ar_outlined,
            title: 'CT Scan',
            subtitle: 'Computed tomography'),
        const _ModalityTile(
            icon: Icons.accessibility_new_rounded,
            title: 'Musculoskeletal X-Ray',
            subtitle: 'Bones and joints'),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF332A1B),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF80612A).withOpacity(.5)),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: Color(0xFFFFC66D)),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Research prototype: Chest X-Ray AI model is installed.\n'
                  'Results are for research and educational use only, not clinical decisions.',
                  style: TextStyle(
                      color: Color(0xFFFFD99A), fontSize: 12, height: 1.45),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accent;
  const _StatCard(
      {required this.icon,
      required this.label,
      required this.value,
      required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: AppTheme.panel, borderRadius: BorderRadius.circular(18)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: accent),
        const SizedBox(height: 14),
        Text(value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        Text(label,
            style: const TextStyle(color: AppTheme.muted, fontSize: 11)),
      ]),
    );
  }
}

class _ModalityTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _ModalityTile(
      {required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
          color: AppTheme.panel, borderRadius: BorderRadius.circular(15)),
      child: Row(children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
              color: AppTheme.teal.withOpacity(.10),
              borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: AppTheme.teal, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(subtitle,
              style: const TextStyle(color: AppTheme.muted, fontSize: 11)),
        ])),
        const Icon(Icons.chevron_right, color: AppTheme.muted),
      ]),
    );
  }
}

import 'package:flutter/material.dart';

class TeamMemberEntry {
  final String name;
  final String id;
  final Offset startOffset; // اتجاه الدخول من الزوايا

  const TeamMemberEntry({
    required this.name,
    required this.id,
    required this.startOffset,
  });
}

class TeamCreditsDialog extends StatefulWidget {
  final String? backgroundAsset;

  const TeamCreditsDialog({
    super.key,
    this.backgroundAsset,
  });

  /// دالة مساعدة سريعة للاستدعاء من أي زرار في التطبيق
  static Future<void> show(
    BuildContext context, {
    String? backgroundAsset,
  }) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'TeamCredits',
      barrierColor: Colors.black.withValues(alpha: 0.65),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (ctx, anim1, anim2) {
        return Center(
          child: TeamCreditsDialog(
            backgroundAsset: backgroundAsset,
          ),
        );
      },
      transitionBuilder: (ctx, anim1, anim2, child) {
        return FadeTransition(
          opacity: anim1,
          child: ScaleTransition(
            scale: CurvedAnimation(parent: anim1, curve: Curves.easeOutBack),
            child: child,
          ),
        );
      },
    );
  }

  @override
  State<TeamCreditsDialog> createState() => _TeamCreditsDialogState();
}

class _TeamCreditsDialogState extends State<TeamCreditsDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  static const List<TeamMemberEntry> _members = [
    TeamMemberEntry(
      name: 'Menna Allah Mohsen Elkhadragy',
      id: '10251416',
      startOffset: Offset(-1.2, -1.2), // أعلى اليسار
    ),
    TeamMemberEntry(
      name: 'Rahma Mohamed kosber',
      id: '10251927',
      startOffset: Offset(1.2, -1.2), // أعلى اليمين
    ),
    TeamMemberEntry(
      name: 'Alaa alaa adel elkoot',
      id: '10251420',
      startOffset: Offset(-1.2, 0.0), // منتصف اليسار
    ),
    TeamMemberEntry(
      name: 'Ahmed Abdelaleim Ibrahim',
      id: '10251747',
      startOffset: Offset(-1.2, 1.2), // أسفل اليسار
    ),
    TeamMemberEntry(
      name: 'Shahd Ahmed',
      id: '10251748',
      startOffset: Offset(1.2, 1.2), // أسفل اليمين
    ),
  ];

  @override
  void initState() {
    super.initState();
    // مدة الأنيميشن الكلية: 1.8 ثانية (1.1s للأسماء + 0.7s للأرقام) وبيثبت بعدها
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Material(
      color: Colors.transparent,
      child: Container(
        width: screenSize.width * 0.90,
        height: screenSize.height * 0.50, // نص شاشة بالظبط
        constraints: const BoxConstraints(maxWidth: 440, minHeight: 340),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xFF061326),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: const Color(0xFFFFD700).withValues(alpha: 0.35),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.6),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
          image: DecorationImage(
            image: AssetImage(widget.backgroundAsset ?? 'assets/images/bg.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: Stack(
          children: [
            // 1. طبقة التعتيم + قائمة الأسماء متوسّطة في نص المساحة
            Container(
              width: double.infinity,
              height: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              decoration: BoxDecoration(
                color: const Color(0xFF040C1A).withValues(alpha: 0.72),
              ),
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(_members.length, (index) {
                      final member = _members[index];

                      // توقيت حركة الاسم من الزاوية (من 0.0 إلى 0.65 من مدة الأنيميشن)
                      final nameStart = index * 0.06;
                      final nameEnd = (nameStart + 0.42).clamp(0.0, 1.0);
                      final nameCurve = CurvedAnimation(
                        parent: _controller,
                        curve: Interval(
                          nameStart,
                          nameEnd,
                          curve: Curves.easeOutCubic,
                        ),
                      );

                      // توقيت ظهور الرقم تحت الاسم (من 0.62 إلى 1.0 من مدة الأنيميشن)
                      final idStart = 0.62 + (index * 0.05);
                      final idEnd = (idStart + 0.18).clamp(0.0, 1.0);
                      final idCurve = CurvedAnimation(
                        parent: _controller,
                        curve: Interval(
                          idStart,
                          idEnd,
                          curve: Curves.easeOut,
                        ),
                      );

                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: index == _members.length - 1 ? 0 : 14,
                        ),
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: member.startOffset,
                            end: Offset.zero,
                          ).animate(nameCurve),
                          child: FadeTransition(
                            opacity: nameCurve,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  member.name,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black87,
                                        blurRadius: 6,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 3),
                                FadeTransition(
                                  opacity: idCurve,
                                  child: SlideTransition(
                                    position: Tween<Offset>(
                                      begin: const Offset(0, 0.4),
                                      end: Offset.zero,
                                    ).animate(idCurve),
                                    child: Text(
                                      member.id,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Color(0xFFFFD700),
                                        fontSize: 13.5,
                                        fontFamily: 'monospace',
                                        fontWeight: FontWeight.w600,
                                        shadows: [
                                          Shadow(
                                            color: Colors.black87,
                                            blurRadius: 4,
                                            offset: Offset(0, 1),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),

            // 2. زرار الـ X الحمراء في الزاوية لإغلاق الـ Dialog
            Positioned(
              top: 12,
              right: 12,
              child: Material(
                color: Colors.red.withValues(alpha: 0.18),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.redAccent.withValues(alpha: 0.7),
                        width: 1.2,
                      ),
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      color: Colors.redAccent,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'confidence_indicator.dart';

class DiseaseCard extends StatelessWidget {
  final String name;
  final String description;
  final double score;

  const DiseaseCard({
    super.key,
    required this.name,
    required this.description,
    required this.score,
  });

  @override
  Widget build(BuildContext context) {
    final percent = (score * 100).toStringAsFixed(1);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.panel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => DiseaseInfoScreen(
                              diseaseName: name,
                              score: score,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: AppTheme.teal.withOpacity(.14),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppTheme.teal.withOpacity(.45),
                          ),
                        ),
                        child: const Icon(
                          Icons.info_outline,
                          size: 14,
                          color: AppTheme.teal,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$percent%',
                style: const TextStyle(
                  color: AppTheme.teal,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: const TextStyle(color: AppTheme.muted, fontSize: 11),
          ),
          const SizedBox(height: 12),
          ConfidenceIndicator(value: score),
        ],
      ),
    );
  }
}

class _DiseaseDetails {
  final String arabicTitle;
  final String summary;
  final String xrayAppearance;
  final String commonSymptoms;

  const _DiseaseDetails({
    required this.arabicTitle,
    required this.summary,
    required this.xrayAppearance,
    required this.commonSymptoms,
  });
}

class DiseaseInfoScreen extends StatelessWidget {
  final String diseaseName;
  final double score;

  const DiseaseInfoScreen({
    super.key,
    required this.diseaseName,
    required this.score,
  });

  static const Map<String, _DiseaseDetails> _catalog = {
    'Pneumothorax': _DiseaseDetails(
      arabicTitle: 'استرواح الصدر (تجمع هواء في الغشاء البلوري)',
      summary:
          'وجود هواء أو غاز في الحيز البلوري بين الرئة وجدار الصدر، مما قد يؤدي إلى انكماش جزئي أو كلي للرئة المصابة.',
      xrayAppearance:
          'ظهور منطقة داكنة خالية من الأوعية الرئوية على الطرف الخارجي للرئة مع انزياح حافة الرئة للداخل.',
      commonSymptoms:
          'ألم مفاجئ حاد في الصدر وضيق مفاجئ في التنفس، وقد تختلف شدته حسب حجم الهواء المتجمع.',
    ),
    'Cardiomegaly': _DiseaseDetails(
      arabicTitle: 'تضخم القلب',
      summary:
          'زيادة حجم القلب عن المعدل الطبيعي، وغالباً ما يكون علامة على حالة مرضية كامنة مثل ارتفاع ضغط الدم أو أمراض الصمامات أو عضلة القلب.',
      xrayAppearance:
          'زيادة عرض ظل القلب مقارنة بعرض القفص الصدري في تصوير الصدر.',
      commonSymptoms:
          'نهجان مع المجهود أو الاستلقاء، تورم في القدمين أو الكاحلين، أو شعور بالإرهاق وخفقان القلب.',
    ),
    'Pleural Effusion': _DiseaseDetails(
      arabicTitle: 'انصباب بلوري (تجمع سوائل حول الرئة)',
      summary:
          'تراكم غير طبيعي للسوائل داخل التجويف البلوري المحيط بالرئة نتيجة التهاب أو قصور القلب أو أسباب أخرى.',
      xrayAppearance:
          'كثافة بيضاء متجانسة غالباً في قاعدة الرئة مع انطماس الزاوية الضلعية الحجابية.',
      commonSymptoms:
          'ضيق تدريجي أو مفاجئ في التنفس، ألم صدري يزداد مع التنفس العميق، أو سعال.',
    ),
    'Atelectasis': _DiseaseDetails(
      arabicTitle: 'انخماص الرئة',
      summary:
          'انكماش أو عدم تمدد كامل لجزء من نسيج الرئة أو فص رئوي نتيجة انسداد مجرى هوائي أو ضغط خارجي على الرئة.',
      xrayAppearance:
          'زيادة كثافة موضعية أو خطية في جزء من الرئة مع احتمالية سحب طفيف للتراكيب المجاورة نحو جهة الانخماص.',
      commonSymptoms:
          'صعوبة في التنفس أو سعال خفيف، وقد تكون الحالات المحدودة بدون أعراض واضحة.',
    ),
    'Edema': _DiseaseDetails(
      arabicTitle: 'الوذمة الرئوية (تجمع سوائل داخل الحويصلات الرئوية)',
      summary:
          'تراكم السوائل داخل الأكياس الهوائية والأنسجة الخلالية للرئة، ويرتبط غالباً بمشكلات قلبية أو احتباس السوائل.',
      xrayAppearance:
          'ارتشاحات أو زيادة في الكثافة حول السرة الرئوية أو في القاعدتين مع خطوط خلالية في الحالات المميزة.',
      commonSymptoms:
          'ضيق شديد في التنفس خاصة عند الاستلقاء أو ليلاً، وصفير أو كحة قد تصحبها إفرازات.',
    ),
  };

  @override
  Widget build(BuildContext context) {
    final details = _catalog[diseaseName] ??
        _DiseaseDetails(
          arabicTitle: diseaseName,
          summary:
              'أحد التصنيفات الخمسة المستخرجة من نموذج تحليل أشعة الصدر ضمن التطبيق.',
          xrayAppearance:
              'يتم تقييم المظهر الإشعاعي من خلال الفحص المباشر لصورة الأشعة بواسطة المختص.',
          commonSymptoms:
              'ترتبط الأعراض الإكلينيكية بالحالة العامة للمريض وتُقيّم طبياً.',
        );

    final percent = (score * 100).toStringAsFixed(1);

    return Scaffold(
      appBar: AppBar(title: Text(diseaseName)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.panel,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.teal.withOpacity(.25)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  diseaseName,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  details.arabicTitle,
                  style: const TextStyle(
                    color: AppTheme.teal,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Text(
                      'Model output score:',
                      style: TextStyle(color: AppTheme.muted, fontSize: 12),
                    ),
                    const Spacer(),
                    Text(
                      '$percent%',
                      style: const TextStyle(
                        color: AppTheme.teal,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ConfidenceIndicator(value: score),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _InfoSectionCard(
            title: 'نبذة عن الحالة',
            icon: Icons.medical_information_outlined,
            content: details.summary,
          ),
          const SizedBox(height: 12),
          _InfoSectionCard(
            title: 'المظهر العام في أشعة الصدر',
            icon: Icons.image_search_outlined,
            content: details.xrayAppearance,
          ),
          const SizedBox(height: 12),
          _InfoSectionCard(
            title: 'أعراض شائعة مرتبطة',
            icon: Icons.monitor_heart_outlined,
            content: details.commonSymptoms,
          ),
        ],
      ),
    );
  }
}

class _InfoSectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final String content;

  const _InfoSectionCard({
    required this.title,
    required this.icon,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.panel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppTheme.teal),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}

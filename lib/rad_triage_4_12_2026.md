# 🚀 Blueprint: rad_triage

## 🌳 Directory Tree
```text
=== Directory Tree ===

📁 rad_triage
├── lib
│   ├── core
│   │   ├── constants
│   │   │   ├── app_constants.dart
│   │   │   └── radiology_constants.dart
│   │   ├── database
│   │   │   └── local_db_service.dart
│   │   ├── theme
│   │   │   └── app_theme.dart
│   │   └── utils
│   │       └── xray_ocr_service.dart
│   ├── data
│   │   └── models
│   │       └── scan_record.dart
│   ├── features
│   │   ├── archive
│   │   │   ├── data
│   │   │   ├── domain
│   │   │   └── presentation
│   │   │       ├── pages
│   │   │       │   └── archive_page.dart
│   │   │       └── widgets
│   │   ├── patient_form
│   │   │   ├── data
│   │   │   ├── domain
│   │   │   └── presentation
│   │   │       ├── pages
│   │   │       │   └── patient_form_page.dart
│   │   │       └── widgets
│   │   ├── physics_analyzer
│   │   │   ├── data
│   │   │   ├── domain
│   │   │   │   └── radiology_physics_engine.dart
│   │   │   └── presentation
│   │   │       ├── pages
│   │   │       │   └── physics_analyzer_page.dart
│   │   │       └── widgets
│   │   │           ├── exposure_control_panel.dart
│   │   │           ├── physics_metrics_header.dart
│   │   │           ├── physics_recommendations_card.dart
│   │   │           └── study_source_banner.dart
│   │   └── scanner
│   │       ├── data
│   │       │   └── xray_vision_service.dart
│   │       ├── domain
│   │       │   └── frame_analysis_result.dart
│   │       └── presentation
│   │           ├── pages
│   │           │   └── scanner_page.dart
│   │           └── widgets
│   │               └── quad_overlay_painter.dart
│   ├── screens
│   │   ├── history_screen.dart
│   │   ├── home_screen.dart
│   │   ├── result_screen.dart
│   │   ├── scan_screen.dart
│   │   └── splash_screen.dart
│   ├── services
│   │   ├── image_service.dart
│   │   └── inference_service.dart
│   ├── shared
│   │   ├── models
│   │   │   └── xray_study_model.dart
│   │   └── widgets
│   ├── widgets
│   │   ├── confidence_indicator.dart
│   │   └── disease_card.dart
│   └── main.dart
├── pubspec.lock
└── pubspec.yaml


⚠️ ASSETS MEDIA
-----------------------------------------
🖼️ assets/images/اشعه.jpg (47.9 KB)
🖼️ assets/models/.venv_tflite/lib/site-packages/sympy/plotting/tests/test_region_and.png (6.7 KB)
🖼️ assets/models/.venv_tflite/lib/site-packages/sympy/plotting/tests/test_region_not.png (7.8 KB)
🖼️ assets/models/.venv_tflite/lib/site-packages/sympy/plotting/tests/test_region_or.png (8.6 KB)
🖼️ assets/models/.venv_tflite/lib/site-packages/sympy/plotting/tests/test_region_xor.png (9.8 KB)
🖼️ assets/models/.venv_tflite/lib/site-packages/werkzeug/debug/shared/console.png (507 B)
🖼️ assets/models/.venv_tflite/lib/site-packages/werkzeug/debug/shared/less.png (191 B)
🖼️ assets/models/.venv_tflite/lib/site-packages/werkzeug/debug/shared/more.png (200 B)
🖼️ assets/models/ml_models/source/chest_chexpert/training_history.png (44.3 KB)
-----------------------------------------
📊 Total media files: 9 | Total Size: 125.9 KB
```

## 💻 Source Code

### 📄 lib/core/constants/app_constants.dart
```dart
class AppConstants {
  static const appName = 'RAD TRIAGE AI';
  static const tagline = 'Chest X-Ray Intelligence, On Device';
  static const modality = 'Chest X-Ray';
  static const modelAsset = 'assets/models/chest_chexpert.tflite';
  static const classifierAsset = 'assets/models/xray_classifier.tflite';
}

```

### 📄 lib/core/constants/radiology_constants.dart
```dart
class AnatomicalProtocol {
  final String id;
  final String arabicName;
  final String englishName;
  final double minKvp;
  final double maxKvp;
  final double optimalKvp;
  final double minMas;
  final double maxMas;
  final double optimalMas;
  final double standardSidCm;
  final double typicalOidCm;
  final String clinicalNote;

  const AnatomicalProtocol({
    required this.id,
    required this.arabicName,
    required this.englishName,
    required this.minKvp,
    required this.maxKvp,
    required this.optimalKvp,
    required this.minMas,
    required this.maxMas,
    required this.optimalMas,
    required this.standardSidCm,
    required this.typicalOidCm,
    required this.clinicalNote,
  });
}

class RadiologyConstants {
  // الأس الرياضي الدقيق المكافئ لقاعدة الـ 15%: ln(2) / ln(1.15) ≈ 4.959
  static const double kvpExposureExponent = 4.959;
  static const double kvpSkinDoseExponent = 2.0;

  static const List<AnatomicalProtocol> protocols = [
    AnatomicalProtocol(
      id: 'chest_pa',
      arabicName: 'صدر خلفي أمامي (Chest PA)',
      englishName: 'Chest PA',
      minKvp: 110,
      maxKvp: 125,
      optimalKvp: 115,
      minMas: 2.0,
      maxMas: 5.0,
      optimalMas: 3.2,
      standardSidCm: 180,
      typicalOidCm: 5,
      clinicalNote:
          'يُستخدم kVp مرتفع لاختراق الضلوع وإظهار نسيج الرئة، و SID = 180cm لتقليل تكبير القلب.',
    ),
    AnatomicalProtocol(
      id: 'extremity_hand',
      arabicName: 'اليد أو الرسغ (Hand / Wrist)',
      englishName: 'Hand / Wrist',
      minKvp: 50,
      maxKvp: 60,
      optimalKvp: 55,
      minMas: 1.5,
      maxMas: 3.2,
      optimalMas: 2.0,
      standardSidCm: 100,
      typicalOidCm: 1,
      clinicalNote:
          'يتطلب kVp منخفض للحصول على تباين عالٍ (Short Scale) يوضح تفاصيل العظام الدقيقة.',
    ),
    AnatomicalProtocol(
      id: 'extremity_knee',
      arabicName: 'الركبة أو الكاحل (Knee / Ankle)',
      englishName: 'Knee / Ankle',
      minKvp: 60,
      maxKvp: 70,
      optimalKvp: 65,
      minMas: 4.0,
      maxMas: 8.0,
      optimalMas: 6.0,
      standardSidCm: 100,
      typicalOidCm: 3,
      clinicalNote:
          'توازن بين اختراق المفصل والحفاظ على تباين حواف الغضاريف والعظام.',
    ),
    AnatomicalProtocol(
      id: 'abdomen_kub',
      arabicName: 'البطن والمسالك (Abdomen KUB)',
      englishName: 'Abdomen AP',
      minKvp: 75,
      maxKvp: 85,
      optimalKvp: 80,
      minMas: 20.0,
      maxMas: 40.0,
      optimalMas: 30.0,
      standardSidCm: 100,
      typicalOidCm: 8,
      clinicalNote:
          'kVp متوسط لإظهار الفروق الطفيفة في كثافة الأنسجة الرخوة والغازات.',
    ),
    AnatomicalProtocol(
      id: 'lumbar_spine',
      arabicName: 'الفقرات القطنية (Lumbar Spine)',
      englishName: 'Lumbar Spine AP',
      minKvp: 75,
      maxKvp: 85,
      optimalKvp: 80,
      minMas: 30.0,
      maxMas: 50.0,
      optimalMas: 40.0,
      standardSidCm: 100,
      typicalOidCm: 10,
      clinicalNote:
          'سُمك المنطقة مرتفع ويتطلب mAs كافٍ لتقليل التشويش الكمي (Quantum Mottle).',
    ),
    AnatomicalProtocol(
      id: 'skull_pa',
      arabicName: 'الجمجمة (Skull PA / Lat)',
      englishName: 'Skull',
      minKvp: 70,
      maxKvp: 80,
      optimalKvp: 75,
      minMas: 15.0,
      maxMas: 25.0,
      optimalMas: 20.0,
      standardSidCm: 100,
      typicalOidCm: 7,
      clinicalNote:
          'يحتاج اختراقاً عالياً لعظام القحف مع الحفاظ على تفاصيل الجيوب الأنفية.',
    ),
  ];
}

```

### 📄 lib/core/database/local_db_service.dart
```dart
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../../data/models/scan_record.dart';
import '../../features/physics_analyzer/domain/radiology_physics_engine.dart';
import '../../shared/models/xray_study_model.dart';
import '../constants/radiology_constants.dart';

class PatientSummary {
  final String patientKey;
  final String displayName;
  final int age;
  final String gender;
  final int visitCount;
  final DateTime lastVisitAt;
  final String latestImagePath;

  const PatientSummary({
    required this.patientKey,
    required this.displayName,
    required this.age,
    required this.gender,
    required this.visitCount,
    required this.lastVisitAt,
    required this.latestImagePath,
  });
}

class PeriodicComparisonReport {
  final XrayStudyRecord olderVisit;
  final XrayStudyRecord newerVisit;
  final int daysBetween;
  final double kvpDelta;
  final double masDelta;
  final double sidDelta;
  final double? brightnessDelta;
  final PhysicsSimulationResult physicsShift;

  const PeriodicComparisonReport({
    required this.olderVisit,
    required this.newerVisit,
    required this.daysBetween,
    required this.kvpDelta,
    required this.masDelta,
    required this.sidDelta,
    required this.brightnessDelta,
    required this.physicsShift,
  });
}

class LocalDbService {
  LocalDbService._();
  static final LocalDbService instance = LocalDbService._();

  static const String _createScanRecordsTableSql = '''
    CREATE TABLE IF NOT EXISTS scan_records (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      modality TEXT NOT NULL,
      patient_name TEXT NOT NULL,
      patient_age INTEGER NOT NULL,
      clinical_condition TEXT NOT NULL,
      created_at TEXT NOT NULL,
      image_path TEXT NOT NULL,
      results_json TEXT NOT NULL
    )
  ''';

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbDir = await getDatabasesPath();
    final dbPath = p.join(dbDir, 'expo_rad_studies.db');

    _db = await openDatabase(
      dbPath,
      version: 2,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE patients (
            patient_key TEXT PRIMARY KEY,
            display_name TEXT NOT NULL,
            age INTEGER NOT NULL,
            gender TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE studies (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            patient_key TEXT NOT NULL,
            image_path TEXT NOT NULL,
            protocol_id TEXT NOT NULL,
            kvp REAL NOT NULL,
            mas REAL NOT NULL,
            sid_cm REAL NOT NULL,
            oid_cm REAL NOT NULL,
            exposure_index REAL,
            dap_value TEXT,
            mean_brightness REAL,
            created_at TEXT NOT NULL,
            FOREIGN KEY (patient_key) REFERENCES patients (patient_key) ON DELETE CASCADE
          )
        ''');

        await db.execute(
          'CREATE INDEX idx_studies_patient_date ON studies (patient_key, created_at DESC)',
        );

        await db.execute(_createScanRecordsTableSql);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(_createScanRecordsTableSql);
        }
      },
    );
    return _db!;
  }

  /// حفظ نتيجة تحليل جديدة في الكاش المحلي الدائم وإرجاع السجل مرفقاً بـ id
  Future<ScanRecord> saveScanRecord(ScanRecord record) async {
    final db = await database;
    final insertedId = await db.insert('scan_records', record.toMap());
    return ScanRecord(
      id: insertedId,
      modality: record.modality,
      patientName: record.patientName,
      patientAge: record.patientAge,
      clinicalCondition: record.clinicalCondition,
      createdAt: record.createdAt,
      image: record.image,
      results: record.results,
    );
  }

  /// تحديث بيانات المريض والحالة لسجل محفوظ
  Future<ScanRecord> updateScanRecord(ScanRecord record) async {
    final db = await database;
    if (record.id != null) {
      await db.update(
        'scan_records',
        record.toMap(),
        where: 'id = ?',
        whereArgs: [record.id],
      );
    } else {
      await db.update(
        'scan_records',
        record.toMap(),
        where: 'created_at = ? AND image_path = ?',
        whereArgs: [record.createdAt.toIso8601String(), record.image.path],
      );
    }
    return record;
  }

  /// جلب جميع نتائج التحليلات المحفوظة مرتبة من الأحدث للأقدم
  Future<List<ScanRecord>> getScanRecords() async {
    final db = await database;
    final rows = await db.query(
      'scan_records',
      orderBy: 'created_at DESC, id DESC',
    );
    return rows.map(ScanRecord.fromMap).toList();
  }

  Future<void> deleteScanRecord(int id) async {
    final db = await database;
    await db.delete('scan_records', where: 'id = ?', whereArgs: [id]);
  }

  /// توحيد معرف المريض لربط الزيارات المتكررة تلقائياً حتى مع اختلاف حالة الأحرف أو المسافات
  static String normalizeKey(String rawId) {
    return rawId.trim().toUpperCase().replaceAll(RegExp(r'\s+'), '');
  }

  /// حفظ زيارة جديدة وربطها بملف المريض تلقائياً (Upsert Patient + Insert Study)
  Future<int> saveStudy(XrayStudyRecord record) async {
    final db = await database;
    final key = normalizeKey(record.patientNameOrId);

    // حساب متوسط سطوع الصورة مرة واحدة عند الحفظ لتسريع المقارنة الدورية لاحقاً
    double? brightness = record.meanBrightness;
    if (brightness == null) {
      final hist = RadiologyPhysicsEngine.analyzeImageExposure(
        record.imagePath,
      );
      brightness = hist?.meanBrightness;
    }

    final enriched = XrayStudyRecord(
      id: record.id,
      imagePath: record.imagePath,
      patientNameOrId: record.patientNameOrId.trim(),
      age: record.age,
      gender: record.gender,
      protocolId: record.protocolId,
      parameters: record.parameters,
      exposureIndex: record.exposureIndex,
      dapValue: record.dapValue,
      meanBrightness: brightness,
      createdAt: record.createdAt,
    );

    return await db.transaction((txn) async {
      await txn.insert(
          'patients',
          {
            'patient_key': key,
            'display_name': enriched.patientNameOrId,
            'age': enriched.age,
            'gender': enriched.gender,
            'updated_at': enriched.createdAt.toIso8601String(),
          },
          conflictAlgorithm: ConflictAlgorithm.replace);

      return await txn.insert('studies', enriched.toSqliteMap(key));
    });
  }

  /// جلب قائمة المرضى مع عدد زيارات كل مريض وتاريخ آخر أشعة
  Future<List<PatientSummary>> getPatientsList() async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT 
        p.patient_key,
        p.display_name,
        p.age,
        p.gender,
        COUNT(s.id) AS visit_count,
        MAX(s.created_at) AS last_visit_at,
        (
          SELECT image_path FROM studies 
          WHERE patient_key = p.patient_key 
          ORDER BY created_at DESC LIMIT 1
        ) AS latest_image_path
      FROM patients p
      INNER JOIN studies s ON s.patient_key = p.patient_key
      GROUP BY p.patient_key
      ORDER BY last_visit_at DESC
    ''');

    return rows.map((r) {
      return PatientSummary(
        patientKey: r['patient_key'] as String,
        displayName: r['display_name'] as String,
        age: r['age'] as int,
        gender: r['gender'] as String,
        visitCount: r['visit_count'] as int,
        lastVisitAt: DateTime.parse(r['last_visit_at'] as String),
        latestImagePath: r['latest_image_path'] as String,
      );
    }).toList();
  }

  /// جلب السجل الزمني الكامل لزيارات مريض محدد مرتباً من الأحدث للأقدم
  Future<List<XrayStudyRecord>> getPatientTimeline(String patientKey) async {
    final db = await database;
    final rows = await db.rawQuery(
      '''
      SELECT s.*, p.display_name, p.age, p.gender
      FROM studies s
      INNER JOIN patients p ON p.patient_key = s.patient_key
      WHERE s.patient_key = ?
      ORDER BY s.created_at DESC
    ''',
      [patientKey],
    );

    return rows.map(XrayStudyRecord.fromJoinedMap).toList();
  }

  /// مقارنة دورية بين زيارتين لنفس المريض باستخدام محرك الفيزياء الإشعاعية
  static PeriodicComparisonReport compareVisits({
    required XrayStudyRecord first,
    required XrayStudyRecord second,
  }) {
    final bool firstIsOlder = !first.createdAt.isAfter(second.createdAt);
    final older = firstIsOlder ? first : second;
    final newer = firstIsOlder ? second : first;

    final protocol = RadiologyConstants.protocols.firstWhere(
      (p) => p.id == newer.protocolId,
      orElse: () => RadiologyConstants.protocols.first,
    );

    final physicsShift = RadiologyPhysicsEngine.simulate(
      baseline: older.parameters,
      current: newer.parameters,
      protocol: protocol,
    );

    final double? brightDiff =
        (older.meanBrightness != null && newer.meanBrightness != null)
            ? (newer.meanBrightness! - older.meanBrightness!)
            : null;

    return PeriodicComparisonReport(
      olderVisit: older,
      newerVisit: newer,
      daysBetween: newer.createdAt.difference(older.createdAt).inDays,
      kvpDelta: newer.parameters.kvp - older.parameters.kvp,
      masDelta: newer.parameters.mas - older.parameters.mas,
      sidDelta: newer.parameters.sidCm - older.parameters.sidCm,
      brightnessDelta: brightDiff,
      physicsShift: physicsShift,
    );
  }

  Future<void> deleteStudy(int studyId) async {
    final db = await database;
    await db.delete('studies', where: 'id = ?', whereArgs: [studyId]);
    // تنظيف المريض تلقائياً إذا لم يعد لديه أي زيارات متبقية
    await db.execute('''
      DELETE FROM patients 
      WHERE patient_key NOT IN (SELECT DISTINCT patient_key FROM studies)
    ''');
  }
}

```

### 📄 lib/core/theme/app_theme.dart
```dart
import 'package:flutter/material.dart';

class AppTheme {
  static const navy = Color(0xFF0B1220);
  static const panel = Color(0xFF121D2E);
  static const panel2 = Color(0xFF19283B);
  static const teal = Color(0xFF36D6C3);
  static const muted = Color(0xFF91A1B7);
  static const blue = Color(0xFF70A9FF);

  static ThemeData get dark {
    final scheme = ColorScheme.fromSeed(
      seedColor: teal,
      brightness: Brightness.dark,
      surface: panel,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme.copyWith(
        primary: teal,
        secondary: blue,
        surface: panel,
      ),
      scaffoldBackgroundColor: navy,
      cardColor: panel,
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: panel2,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: panel,
        indicatorColor: teal.withOpacity(.15),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 11,
            color: states.contains(WidgetState.selected) ? teal : muted,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

```

### 📄 lib/core/utils/xray_ocr_service.dart
```dart
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../../shared/models/xray_study_model.dart';

class XrayOcrService {
  static Future<CapturedXrayBundle> extractFromImage(String imagePath) async {
    final inputImage = InputImage.fromFilePath(imagePath);
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);

    try {
      final recognized = await recognizer.processImage(inputImage);
      final text = recognized.text;

      final double? kvp = _extractKvp(text);
      final double? mas = _extractMas(text);
      final double? sid = _extractSid(text);
      final double? ei = _extractExposureIndex(text);
      final String? dap = _extractDap(text);
      final String? patientId = _extractPatientId(text);
      final (int? age, String? gender) = _extractAgeAndGender(text);
      final String protocolId = _detectProtocol(text);

      return CapturedXrayBundle(
        imagePath: imagePath,
        patientId: patientId,
        patientAge: age,
        patientGender: gender,
        extractedKvp: kvp,
        extractedMas: mas,
        extractedSidCm: sid,
        exposureIndex: ei,
        dapValue: dap,
        suggestedProtocolId: protocolId,
        rawOcrText: text,
        capturedAt: DateTime.now(),
      );
    } finally {
      await recognizer.close();
    }
  }

  /// يدعم: "kVp: 80" و "117 KV" ويتجاهل "kV:" الفارغة (باستخدام [ \t]* لمنع القفز للسطر التالي)
  static double? _extractKvp(String text) {
    final labelFirst = RegExp(
      r'\bkVp?\s*:[ \t]*(\d{2,3}(?:\.\d+)?)\b',
      caseSensitive: false,
    );
    final m1 = labelFirst.firstMatch(text);
    if (m1 != null) return double.tryParse(m1.group(1)!);

    final unitAfter = RegExp(
      r'\b(\d{2,3}(?:\.\d+)?)\s*kVp?\b',
      caseSensitive: false,
    );
    final m2 = unitAfter.firstMatch(text);
    if (m2 != null) return double.tryParse(m2.group(1)!);

    return null;
  }

  /// يدعم: "mAs: 1" و "2.5 mAs" ويتجاهل "microAs: 908" بفضل حدود الكلمة \b
  static double? _extractMas(String text) {
    final labelFirst = RegExp(
      r'\bmAs\s*:[ \t]*(\d+(?:\.\d+)?)\b',
      caseSensitive: false,
    );
    final m1 = labelFirst.firstMatch(text);
    if (m1 != null) return double.tryParse(m1.group(1)!);

    final unitAfter = RegExp(
      r'\b(\d+(?:\.\d+)?)\s*mAs\b',
      caseSensitive: false,
    );
    final m2 = unitAfter.firstMatch(text);
    if (m2 != null) return double.tryParse(m2.group(1)!);

    return null;
  }

  static double? _extractSid(String text) {
    final match = RegExp(
      r'\bSID\s*:?[ \t]*(\d{2,3})\s*(?:cm)?\b',
      caseSensitive: false,
    ).firstMatch(text);
    return match != null ? double.tryParse(match.group(1)!) : null;
  }

  static double? _extractExposureIndex(String text) {
    final match = RegExp(
      r'\bEI\s*:[ \t]*(\d+(?:\.\d+)?)\b',
      caseSensitive: false,
    ).firstMatch(text);
    return match != null ? double.tryParse(match.group(1)!) : null;
  }

  static String? _extractDap(String text) {
    final match = RegExp(
      r'\bDAP[^:\n]*:[ \t]*([0-9.E+-]+)\b',
      caseSensitive: false,
    ).firstMatch(text);
    return match?.group(1);
  }

  /// يدعم: "ID: PROV001824363367" أو "ATL - 1543"
  static String? _extractPatientId(String text) {
    final m1 = RegExp(
      r'\b(?:ID|MRN)\s*:[ \t]*([A-Z0-9-]{4,})\b',
      caseSensitive: false,
    ).firstMatch(text);
    if (m1 != null) return m1.group(1);

    final m2 = RegExp(r'\b([A-Z]{2,5}\s*-\s*\d{3,8})\b').firstMatch(text);
    if (m2 != null) return m2.group(1)?.replaceAll(' ', '');

    return null;
  }

  /// يدعم: "23 YRS / M" أو يحسب السن تلقائياً من "DOB: 15/08/2010" و "StDt: 14/04/2011"
  static (int?, String?) _extractAgeAndGender(String text) {
    final direct = RegExp(
      r'\b(\d{1,3})\s*(?:YRS?|Y)\s*/\s*([MF])\b',
      caseSensitive: false,
    ).firstMatch(text);
    if (direct != null) {
      return (int.tryParse(direct.group(1)!), direct.group(2)!.toUpperCase());
    }

    final dobMatch = RegExp(
      r'\bDOB\s*:[ \t]*(\d{2})/(\d{2})/(\d{4})\b',
      caseSensitive: false,
    ).firstMatch(text);
    if (dobMatch != null) {
      final dob = DateTime(
        int.parse(dobMatch.group(3)!),
        int.parse(dobMatch.group(2)!),
        int.parse(dobMatch.group(1)!),
      );
      DateTime refDate = DateTime.now();
      final stDtMatch = RegExp(
        r'\bStDt\s*:[ \t]*(\d{2})/(\d{2})/(\d{4})\b',
        caseSensitive: false,
      ).firstMatch(text);
      if (stDtMatch != null) {
        refDate = DateTime(
          int.parse(stDtMatch.group(3)!),
          int.parse(stDtMatch.group(2)!),
          int.parse(stDtMatch.group(1)!),
        );
      }
      final years = (refDate.difference(dob).inDays / 365.25).floor();
      return (years >= 0 ? years : 0, null);
    }

    return (null, null);
  }

  static String _detectProtocol(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('chest') ||
        lower.contains('thorax') ||
        lower.contains('lung')) {
      return 'chest_pa';
    }
    if (lower.contains('hand') || lower.contains('wrist')) {
      return 'extremity_hand';
    }
    if (lower.contains('knee') || lower.contains('ankle')) {
      return 'extremity_knee';
    }
    if (lower.contains('abdomen') || lower.contains('kub')) {
      return 'abdomen_kub';
    }
    if (lower.contains('lumbar') || lower.contains('spine')) {
      return 'lumbar_spine';
    }
    if (lower.contains('skull')) return 'skull_pa';
    return 'chest_pa'; // الافتراضي في حال عدم وجود نص تشريحي
  }
}

```

### 📄 lib/data/models/scan_record.dart
```dart
import 'dart:convert';
import 'dart:io';

import '../../services/inference_service.dart';

class ScanRecord {
  final int? id;
  final String modality;
  final String patientName;
  final int patientAge;
  final String clinicalCondition;
  final DateTime createdAt;
  final File image;
  final List<DiseaseScore> results;

  const ScanRecord({
    this.id,
    required this.modality,
    required this.patientName,
    required this.patientAge,
    required this.clinicalCondition,
    required this.createdAt,
    required this.image,
    this.results = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'modality': modality,
      'patient_name': patientName,
      'patient_age': patientAge,
      'clinical_condition': clinicalCondition,
      'created_at': createdAt.toIso8601String(),
      'image_path': image.path,
      'results_json': jsonEncode(
        results
            .map((e) => {'label': e.label, 'score': e.score})
            .toList(growable: false),
      ),
    };
  }

  factory ScanRecord.fromMap(Map<String, dynamic> map) {
    final rawJson = map['results_json'] as String?;
    final List<DiseaseScore> parsedResults = [];

    if (rawJson != null && rawJson.isNotEmpty) {
      final decoded = jsonDecode(rawJson) as List<dynamic>;
      for (final item in decoded) {
        final obj = item as Map<String, dynamic>;
        parsedResults.add(
          DiseaseScore(
            label: obj['label'] as String,
            score: (obj['score'] as num).toDouble(),
          ),
        );
      }
    }

    return ScanRecord(
      id: map['id'] as int?,
      modality: map['modality'] as String,
      patientName: (map['patient_name'] as String?) ?? 'Unknown',
      patientAge: (map['patient_age'] as num?)?.toInt() ?? 0,
      clinicalCondition: (map['clinical_condition'] as String?) ?? '',
      createdAt: DateTime.parse(map['created_at'] as String),
      image: File(map['image_path'] as String),
      results: parsedResults,
    );
  }
}

```

### 📄 lib/features/archive/presentation/pages/archive_page.dart
```dart
import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../core/constants/radiology_constants.dart';
import '../../../../core/database/local_db_service.dart';
import '../../../../shared/models/xray_study_model.dart';

class ArchivePage extends StatefulWidget {
  final int refreshTrigger;
  final VoidCallback onGoToScanner;
  final ValueChanged<XrayStudyRecord> onLoadStudyToAnalyzer;

  const ArchivePage({
    super.key,
    required this.refreshTrigger,
    required this.onGoToScanner,
    required this.onLoadStudyToAnalyzer,
  });

  @override
  State<ArchivePage> createState() => _ArchivePageState();
}

class _ArchivePageState extends State<ArchivePage> {
  List<PatientSummary> _patients = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPatients();
  }

  @override
  void didUpdateWidget(covariant ArchivePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshTrigger != oldWidget.refreshTrigger) {
      _loadPatients();
    }
  }

  Future<void> _loadPatients() async {
    setState(() => _loading = true);
    final list = await LocalDbService.instance.getPatientsList();
    if (!mounted) return;
    setState(() {
      _patients = list;
      _loading = false;
    });
  }

  void _openPatientComparison(PatientSummary patient) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PatientPeriodicComparisonView(
          patient: patient,
          onLoadToAnalyzer: (study) {
            Navigator.of(context).pop();
            widget.onLoadStudyToAnalyzer(study);
          },
        ),
      ),
    );
    _loadPatients();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_patients.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.folder_shared_outlined,
                size: 64,
                color: Colors.cyanAccent,
              ),
              const SizedBox(height: 16),
              const Text(
                'الأرشيف المحلي فارغ حالياً\nاحفظ أول حالة من التابة الثانية لبدء التتبع الدوري للمرضى',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, height: 1.5),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: widget.onGoToScanner,
                icon: const Icon(Icons.camera_alt),
                label: const Text('التقاط أول أشعة'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadPatients,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _patients.length,
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final p = _patients[index];
          final bool hasMultiple = p.visitCount > 1;
          final dateStr =
              '${p.lastVisitAt.year}-${p.lastVisitAt.month.toString().padLeft(2, '0')}-${p.lastVisitAt.day.toString().padLeft(2, '0')}';

          return Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 54,
                  height: 54,
                  child: File(p.latestImagePath).existsSync()
                      ? Image.file(File(p.latestImagePath), fit: BoxFit.cover)
                      : const Icon(Icons.broken_image),
                ),
              ),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      p.displayName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color:
                          (hasMultiple ? Colors.greenAccent : Colors.cyanAccent)
                              .withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      hasMultiple
                          ? '${p.visitCount} زيارات (مقارنة)'
                          : 'زيارة واحدة',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: hasMultiple
                            ? Colors.greenAccent
                            : Colors.cyanAccent,
                      ),
                    ),
                  ),
                ],
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'السن: ${p.age} | النوع: ${p.gender == 'M' ? 'ذكر' : 'أنثى'} • آخر زيارة: $dateStr',
                  style: const TextStyle(fontSize: 12.5),
                ),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _openPatientComparison(p),
            ),
          );
        },
      ),
    );
  }
}

/// شاشة الخط الزمني والمقارنة الدورية بين زيارتين لنفس المريض
class PatientPeriodicComparisonView extends StatefulWidget {
  final PatientSummary patient;
  final ValueChanged<XrayStudyRecord> onLoadToAnalyzer;

  const PatientPeriodicComparisonView({
    super.key,
    required this.patient,
    required this.onLoadToAnalyzer,
  });

  @override
  State<PatientPeriodicComparisonView> createState() =>
      _PatientPeriodicComparisonViewState();
}

class _PatientPeriodicComparisonViewState
    extends State<PatientPeriodicComparisonView> {
  List<XrayStudyRecord> _visits = [];
  XrayStudyRecord? _visitA; // الزيارة الأحدث افتراضياً
  XrayStudyRecord? _visitB; // الزيارة السابقة افتراضياً
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTimeline();
  }

  Future<void> _loadTimeline() async {
    final timeline = await LocalDbService.instance.getPatientTimeline(
      widget.patient.patientKey,
    );
    if (!mounted) return;
    setState(() {
      _visits = timeline;
      _visitA = timeline.isNotEmpty ? timeline[0] : null;
      _visitB = timeline.length > 1 ? timeline[1] : null;
      _loading = false;
    });
  }

  String _formatDate(DateTime dt) {
    return '${dt.year}/${dt.month.toString().padLeft(2, '0')}/${dt.day.toString().padLeft(2, '0')} '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('سجل المريض: ${widget.patient.displayName}')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_visits.length >= 2 && _visitA != null && _visitB != null)
                  _buildComparisonSection(_visitB!, _visitA!)
                else
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: const [
                          Icon(Icons.info_outline, color: Colors.amberAccent),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'توجد زيارة واحدة فقط لهذا المريض. عند تصوير زيارة ثانية بنفس رقم المريض ستُفعّل المقارنة الدورية تلقائياً.',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 18),
                Text(
                  'الخط الزمني للزيارات (${_visits.length})',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 10),
                ..._visits.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final v = entry.value;
                  final proto = RadiologyConstants.protocols.firstWhere(
                    (p) => p.id == v.protocolId,
                    orElse: () => RadiologyConstants.protocols.first,
                  );

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text('#${_visits.length - idx}'),
                      ),
                      title: Text(
                        '${proto.englishName} • ${_formatDate(v.createdAt)}',
                      ),
                      subtitle: Text(
                        '${v.parameters.kvp.round()} kVp | ${v.parameters.mas} mAs | SID ${v.parameters.sidCm.round()} cm'
                        '${v.meanBrightness != null ? ' | سطوع: ${v.meanBrightness!.round()}' : ''}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'فتح في المحلل الفيزيائي',
                            icon: const Icon(
                              Icons.science,
                              color: Colors.cyanAccent,
                            ),
                            onPressed: () => widget.onLoadToAnalyzer(v),
                          ),
                          if (v.id != null)
                            IconButton(
                              tooltip: 'حذف الزيارة',
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.redAccent,
                              ),
                              onPressed: () async {
                                await LocalDbService.instance.deleteStudy(
                                  v.id!,
                                );
                                _loadTimeline();
                              },
                            ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
    );
  }

  Widget _buildComparisonSection(XrayStudyRecord v1, XrayStudyRecord v2) {
    final report = LocalDbService.compareVisits(first: v1, second: v2);
    final doseChangePct =
        (report.physicsShift.relativePatientSkinDose - 1.0) * 100;
    final expChangePct =
        (report.physicsShift.relativeReceptorExposure - 1.0) * 100;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.cyanAccent.withValues(alpha: 0.45)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'المقارنة الدورية بين زيارتين',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                Chip(label: Text('الفاصل: ${report.daysBetween} يوم')),
              ],
            ),
            const SizedBox(height: 10),
            // اختيار الزيارتين للمقارنة
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<XrayStudyRecord>(
                    initialValue: _visitB,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'الزيارة المرجعية (قبل)',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: _visits
                        .map(
                          (v) => DropdownMenuItem(
                            value: v,
                            child: Text(
                              _formatDate(v.createdAt),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _visitB = val);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<XrayStudyRecord>(
                    initialValue: _visitA,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'زيارة المتابعة (بعد)',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: _visits
                        .map(
                          (v) => DropdownMenuItem(
                            value: v,
                            child: Text(
                              _formatDate(v.createdAt),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _visitA = val);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // عرض الصورتين جنباً إلى جنب
            Row(
              children: [
                Expanded(child: _visitImageBox('قبل', report.olderVisit)),
                const SizedBox(width: 8),
                Expanded(child: _visitImageBox('بعد', report.newerVisit)),
              ],
            ),
            const Divider(height: 22),
            // ملخص الفروقات الفيزيائية
            Text(
              '• فرق الجهد (Δ kVp): ${_signed(report.kvpDelta)} kVp  |  فرق الكمية (Δ mAs): ${_signed(report.masDelta, decimals: 1)} mAs',
            ),
            const SizedBox(height: 6),
            Text(
              '• التغير في جرعة المريض (ESD): ${_signed(doseChangePct)}%  |  تغير تعريض الصورة: ${_signed(expChangePct)}%',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: doseChangePct <= 0
                    ? Colors.greenAccent
                    : Colors.amberAccent,
              ),
            ),
            if (report.brightnessDelta != null) ...[
              const SizedBox(height: 6),
              Text(
                '• فرق كثافة/سطوع الصورة: ${_signed(report.brightnessDelta!)} درجة رمادي',
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _visitImageBox(String tag, XrayStudyRecord visit) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Container(
            height: 140,
            width: double.infinity,
            color: Colors.black,
            child: File(visit.imagePath).existsSync()
                ? Image.file(File(visit.imagePath), fit: BoxFit.contain)
                : const Icon(Icons.broken_image),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$tag: ${visit.parameters.kvp.round()} kVp / ${visit.parameters.mas} mAs',
          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  String _signed(double val, {int decimals = 0}) {
    final formatted = val.toStringAsFixed(decimals);
    return val > 0 ? '+$formatted' : formatted;
  }
}

```

### 📄 lib/features/patient_form/presentation/pages/patient_form_page.dart
```dart
import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../core/constants/radiology_constants.dart';
import '../../../../shared/models/xray_study_model.dart';
import '../../../physics_analyzer/domain/radiology_physics_engine.dart';

class PatientFormPage extends StatefulWidget {
  final CapturedXrayBundle? capturedBundle;
  final ValueChanged<XrayStudyRecord> onStudyConfirmed;
  final VoidCallback onGoToScanner;

  const PatientFormPage({
    required this.onGoToScanner,
    super.key,
    required this.capturedBundle,
    required this.onStudyConfirmed,
  });

  @override
  State<PatientFormPage> createState() => _PatientFormPageState();
}

class _PatientFormPageState extends State<PatientFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _idCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _kvpCtrl = TextEditingController();
  final _masCtrl = TextEditingController();
  final _sidCtrl = TextEditingController();

  String _gender = 'M';
  late AnatomicalProtocol _selectedProtocol;
  DateTime? _lastSyncedCaptureTime;

  @override
  void initState() {
    super.initState();
    _selectedProtocol = RadiologyConstants.protocols.first;
    _applyAutoFill();
  }

  @override
  void didUpdateWidget(covariant PatientFormPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.capturedBundle != null &&
        widget.capturedBundle!.capturedAt != _lastSyncedCaptureTime) {
      _applyAutoFill();
    }
  }

  void _applyAutoFill() {
    final b = widget.capturedBundle;
    if (b == null) return;
    _lastSyncedCaptureTime = b.capturedAt;

    _selectedProtocol = RadiologyConstants.protocols.firstWhere(
      (p) => p.id == b.suggestedProtocolId,
      orElse: () => RadiologyConstants.protocols.first,
    );

    _idCtrl.text =
        b.patientId ?? 'PT-${DateTime.now().millisecondsSinceEpoch % 10000}';
    _ageCtrl.text = b.patientAge?.toString() ?? '25';
    if (b.patientGender != null) _gender = b.patientGender!;

    // تعبئة عوامل التعريض من الـ OCR أو من القيم القياسية للبروتوكول المكتشف
    _kvpCtrl.text = (b.extractedKvp ?? _selectedProtocol.optimalKvp).toString();
    _masCtrl.text = (b.extractedMas ?? _selectedProtocol.optimalMas).toString();
    _sidCtrl.text = (b.extractedSidCm ?? _selectedProtocol.standardSidCm)
        .round()
        .toString();
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate() || widget.capturedBundle == null) {
      return;
    }

    final record = XrayStudyRecord(
      imagePath: widget.capturedBundle!.imagePath,
      patientNameOrId: _idCtrl.text.trim(),
      age: int.tryParse(_ageCtrl.text.trim()) ?? 25,
      gender: _gender,
      protocolId: _selectedProtocol.id,
      parameters: ExposureParameters(
        kvp: double.parse(_kvpCtrl.text.trim()),
        mas: double.parse(_masCtrl.text.trim()),
        sidCm: double.parse(_sidCtrl.text.trim()),
        oidCm: _selectedProtocol.typicalOidCm,
      ),
      exposureIndex: widget.capturedBundle!.exposureIndex,
      dapValue: widget.capturedBundle!.dapValue,
      createdAt: DateTime.now(),
    );

    widget.onStudyConfirmed(record);
  }

  @override
  void dispose() {
    _idCtrl.dispose();
    _ageCtrl.dispose();
    _kvpCtrl.dispose();
    _masCtrl.dispose();
    _sidCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bundle = widget.capturedBundle;
    if (bundle == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.add_a_photo_outlined,
              size: 60,
              color: Colors.amberAccent,
            ),
            const SizedBox(height: 14),
            const Text('التقط صورة الأشعة أولاً لملء الاستمارة تلقائياً'),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: widget.onGoToScanner,
              icon: const Icon(Icons.camera_alt),
              label: const Text('الذهاب للكاميرا'),
            ),
          ],
        ),
      );
    }

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 1. معاينة الصورة المفرودة من التابة الأولى
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              height: 190,
              color: Colors.black,
              child: Image.file(File(bundle.imagePath), fit: BoxFit.contain),
            ),
          ),

          // 2. شارة المؤشرات الإضافية المستخرجة من الفيلم (EI / DAP) إن وجدت
          if (bundle.exposureIndex != null || bundle.dapValue != null) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                if (bundle.exposureIndex != null)
                  Chip(
                    avatar: const Icon(
                      Icons.auto_awesome,
                      size: 16,
                      color: Colors.greenAccent,
                    ),
                    label: Text('EI المستخرج: ${bundle.exposureIndex}'),
                  ),
                if (bundle.dapValue != null)
                  Chip(
                    avatar: const Icon(
                      Icons.radar,
                      size: 16,
                      color: Colors.cyanAccent,
                    ),
                    label: Text('DAP: ${bundle.dapValue} dGy·cm²'),
                  ),
              ],
            ),
          ],

          const SizedBox(height: 14),

          // 3. بيانات المريض
          Row(
            children: [
              Expanded(
                flex: 2,
                child: _buildField(
                  controller: _idCtrl,
                  label: 'رقم / اسم المريض',
                  isAutoExtracted: bundle.patientId != null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildField(
                  controller: _ageCtrl,
                  label: 'السن',
                  isNumber: true,
                  isAutoExtracted: bundle.patientAge != null,
                ),
              ),
              const SizedBox(width: 10),
              DropdownButton<String>(
                value: _gender,
                items: const [
                  DropdownMenuItem(value: 'M', child: Text('ذكر')),
                  DropdownMenuItem(value: 'F', child: Text('أنثى')),
                ],
                onChanged: (v) => setState(() => _gender = v ?? 'M'),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // 4. البروتوكول التشريحي المكتشف
          DropdownButtonFormField<AnatomicalProtocol>(
            isExpanded: true,
            key: ValueKey(_selectedProtocol.id),
            initialValue: _selectedProtocol,
            decoration: const InputDecoration(
              labelText: 'نوع الفحص / العضو (تم التحديد تلقائياً)',
              border: OutlineInputBorder(),
            ),
            items: RadiologyConstants.protocols
                .map(
                  (p) => DropdownMenuItem(
                    value: p,
                    child: Text(p.arabicName, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            onChanged: (val) {
              if (val != null) setState(() => _selectedProtocol = val);
            },
          ),

          const SizedBox(height: 14),
          const Text(
            'عوامل التعريض الإشعاعي (قابلة للتعديل قبل التحليل)',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          // 5. حقول kVp و mAs و SID
          Row(
            children: [
              Expanded(
                child: _buildField(
                  controller: _kvpCtrl,
                  label: 'kVp',
                  isNumber: true,
                  isAutoExtracted: bundle.extractedKvp != null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildField(
                  controller: _masCtrl,
                  label: 'mAs',
                  isNumber: true,
                  isAutoExtracted: bundle.extractedMas != null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildField(
                  controller: _sidCtrl,
                  label: 'SID (cm)',
                  isNumber: true,
                  isAutoExtracted: bundle.extractedSidCm != null,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          FilledButton.icon(
            onPressed: _submitForm,
            icon: const Icon(Icons.science),
            label: const Text('تأكيد البيانات والانتقال للتحليل الفيزيائي'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    bool isNumber = false,
    bool isAutoExtracted = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumber
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        suffixIcon: isAutoExtracted
            ? const Tooltip(
                message: 'تم استخراجه تلقائياً من الفيلم عبر OCR',
                child: Icon(
                  Icons.verified,
                  color: Colors.greenAccent,
                  size: 18,
                ),
              )
            : null,
      ),
    );
  }
}

```

### 📄 lib/features/physics_analyzer/domain/radiology_physics_engine.dart
```dart
import 'dart:io';
import 'dart:math';
import 'package:opencv_dart/opencv_dart.dart' as cv;
import '../../../core/constants/radiology_constants.dart';

class ExposureParameters {
  final double kvp;
  final double mas;
  final double sidCm;
  final double oidCm;
  final double focalSpotMm;

  const ExposureParameters({
    required this.kvp,
    required this.mas,
    required this.sidCm,
    this.oidCm = 5.0,
    this.focalSpotMm = 0.6,
  });

  ExposureParameters copyWith({
    double? kvp,
    double? mas,
    double? sidCm,
    double? oidCm,
    double? focalSpotMm,
  }) {
    return ExposureParameters(
      kvp: kvp ?? this.kvp,
      mas: mas ?? this.mas,
      sidCm: sidCm ?? this.sidCm,
      oidCm: oidCm ?? this.oidCm,
      focalSpotMm: focalSpotMm ?? this.focalSpotMm,
    );
  }
}

class PhysicsSimulationResult {
  final double relativeReceptorExposure; // 1.0 = تعريض مطابق للأصل
  final double relativePatientSkinDose; // 1.0 = جرعة مطابقة للأصل
  final double magnificationFactor; // معامل التكبير الهندسي (M)
  final double geometricUnsharpnessMm; // عدم الوضوح الهندسي بالمليمتر (Ug)
  final double compensatedMasForDistance; // mAs المطلوب لتعويض تغيير SID
  final double compensatedMasFor15PercentRule; // mAs المطلوب لتعويض تغيير kVp
  final String contrastEffect;
  final String noiseEffect;
  final List<String> clinicalRecommendations;

  const PhysicsSimulationResult({
    required this.relativeReceptorExposure,
    required this.relativePatientSkinDose,
    required this.magnificationFactor,
    required this.geometricUnsharpnessMm,
    required this.compensatedMasForDistance,
    required this.compensatedMasFor15PercentRule,
    required this.contrastEffect,
    required this.noiseEffect,
    required this.clinicalRecommendations,
  });
}

enum ImageExposureStatus { underExposed, optimal, overExposed }

class ImageHistogramReport {
  final ImageExposureStatus status;
  final double meanBrightness; // 0 .. 255
  final double contrastStdDev;
  final double darkClippedPercent;
  final double brightClippedPercent;
  final String summary;

  const ImageHistogramReport({
    required this.status,
    required this.meanBrightness,
    required this.contrastStdDev,
    required this.darkClippedPercent,
    required this.brightClippedPercent,
    required this.summary,
  });
}

class RadiologyPhysicsEngine {
  /// محاكاة تأثير تغيير عوامل التعريض مقارنة بالقيم المرجعية أو الأولية
  static PhysicsSimulationResult simulate({
    required ExposureParameters baseline,
    required ExposureParameters current,
    required AnatomicalProtocol protocol,
  }) {
    // 1. معامل تغير التعريض على المستقبل (EI_rel)
    final double masRatio = current.mas / baseline.mas;
    final double kvpExposureRatio = pow(
      current.kvp / baseline.kvp,
      RadiologyConstants.kvpExposureExponent,
    ).toDouble();
    final double distanceInverseSquareRatio = pow(
      baseline.sidCm / current.sidCm,
      2,
    ).toDouble();

    final double receptorExposure =
        masRatio * kvpExposureRatio * distanceInverseSquareRatio;

    // 2. معامل تغير جرعة الجلد للمريض (ESD_rel)
    final double kvpDoseRatio = pow(
      current.kvp / baseline.kvp,
      RadiologyConstants.kvpSkinDoseExponent,
    ).toDouble();
    final double patientDose =
        masRatio * kvpDoseRatio * distanceInverseSquareRatio;

    // 3. التكبير الهندسي وعدم الوضوح (Geometric Magnification & Penumbra)
    final double safeSid = max(current.sidCm, current.oidCm + 5.0);
    final double sod = safeSid - current.oidCm;
    final double magnification = safeSid / sod;
    final double unsharpnessMm = current.focalSpotMm * (magnification - 1.0);

    // 4. حسابات التعويض التلقائي للحفاظ على ثبات التعريض (mAs Compensation)
    final double compensatedMasDistance =
        baseline.mas * pow(current.sidCm / baseline.sidCm, 2);
    final double compensatedMasKvp = baseline.mas / kvpExposureRatio;

    // 5. تحليل التباين والتشويش بناءً على التغير الفيزيائي
    final double kvpDiff = current.kvp - baseline.kvp;
    final String contrastEffect;
    if (kvpDiff > 4) {
      contrastEffect =
          'انخفاض التباين (Long Gray Scale) بسبب زيادة تشتت كومبتون';
    } else if (kvpDiff < -4) {
      contrastEffect =
          'ارتفاع التباين (Short Gray Scale) لسيادة الامتصاص الكهروضوئي';
    } else {
      contrastEffect = 'تباين مستقر مقارب للحالة المرجعية';
    }

    final String noiseEffect;
    if (receptorExposure < 0.70) {
      noiseEffect =
          'ارتفاع التشويش الكمي (Quantum Mottle) لنقص الفوتونات الواصلة';
    } else if (receptorExposure > 1.45) {
      noiseEffect = 'تشويش منخفض جداً، لكن يوجد خطر تشبع الصورة (Saturation)';
    } else {
      noiseEffect = 'نسبة إشارة إلى تشويش (SNR) ضمن النطاق التشخيصي الآمن';
    }

    // 6. توليد التوصيات الإكلينيكية مقارنة بالبروتوكول القياسي للعضو
    final List<String> recommendations = [];

    if (current.kvp < protocol.minKvp) {
      recommendations.add(
        'الجهد (${current.kvp.round()} kVp) أقل من الحد الأدنى لفحص ${protocol.englishName} (${protocol.minKvp.round()}–${protocol.maxKvp.round()} kVp)؛ قد يسبب ضعف اختراق الأنسجة.',
      );
    } else if (current.kvp > protocol.maxKvp) {
      recommendations.add(
        'الجهد (${current.kvp.round()} kVp) أعلى من الموصى به؛ سيؤدي لبهتان التباين الإشعاعي.',
      );
    }

    if (current.mas < protocol.minMas) {
      recommendations.add(
        'كمية الإشعاع (${current.mas.toStringAsFixed(1)} mAs) منخفضة؛ ارفعها نحو ${protocol.optimalMas} mAs لتجنب تحبب الصورة.',
      );
    } else if (current.mas > protocol.maxMas) {
      recommendations.add(
        'كمية الإشعاع (${current.mas.toStringAsFixed(1)} mAs) مرتفعة وتزيد الجرعة على المريض دون فائدة تشخيصية.',
      );
    }

    if ((current.sidCm - protocol.standardSidCm).abs() >= 15) {
      recommendations.add(
        'المسافة القياسية لهذا الفحص هي ${protocol.standardSidCm.round()} cm؛ المسافة الحالية (${current.sidCm.round()} cm) تغيّر التكبير والشدة.',
      );
    }

    if (magnification > 1.15) {
      recommendations.add(
        'معامل التكبير مرتفع (${magnification.toStringAsFixed(2)}x)؛ قرّب العضو من المستقبل لتقليل OID.',
      );
    }

    if (recommendations.isEmpty) {
      recommendations.add(
        'العوامل الفيزيائية متوافقة تماماً مع البروتوكول القياسي وتحقق معادلة ALARA.',
      );
    }

    return PhysicsSimulationResult(
      relativeReceptorExposure: receptorExposure,
      relativePatientSkinDose: patientDose,
      magnificationFactor: magnification,
      geometricUnsharpnessMm: unsharpnessMm,
      compensatedMasForDistance: compensatedMasDistance,
      compensatedMasFor15PercentRule: compensatedMasKvp,
      contrastEffect: contrastEffect,
      noiseEffect: noiseEffect,
      clinicalRecommendations: recommendations,
    );
  }

  /// تحليل توزيع مستويات الإضاءة (Histogram) لصورة الأشعة الملتقطة
  static ImageHistogramReport? analyzeImageExposure(String? imagePath) {
    if (imagePath == null || !File(imagePath).existsSync()) return null;

    cv.Mat? gray;
    cv.Mat? darkMask;
    cv.Mat? brightMask;

    try {
      gray = cv.imread(imagePath, flags: cv.IMREAD_GRAYSCALE);
      if (gray.isEmpty) return null;

      final (meanScalar, stdScalar) = cv.meanStdDev(gray);
      final double meanVal = meanScalar.val[0];
      final double stdVal = stdScalar.val[0];
      final double totalPixels = (gray.rows * gray.cols).toDouble();

      (_, darkMask) = cv.threshold(gray, 20, 255, cv.THRESH_BINARY_INV);
      (_, brightMask) = cv.threshold(gray, 235, 255, cv.THRESH_BINARY);

      final double darkPct = (cv.countNonZero(darkMask) / totalPixels) * 100.0;
      final double brightPct =
          (cv.countNonZero(brightMask) / totalPixels) * 100.0;

      if (meanVal < 75 || darkPct > 45.0) {
        return ImageHistogramReport(
          status: ImageExposureStatus.underExposed,
          meanBrightness: meanVal,
          contrastStdDev: stdVal,
          darkClippedPercent: darkPct,
          brightClippedPercent: brightPct,
          summary:
              'مؤشر بصري: الصورة تميل لنقص التعريض (داكنة/عالية الكثافة) — يُنصح بزيادة kVp بنسبة 15% أو رفع mAs.',
        );
      } else if (meanVal > 185 || brightPct > 35.0) {
        return ImageHistogramReport(
          status: ImageExposureStatus.overExposed,
          meanBrightness: meanVal,
          contrastStdDev: stdVal,
          darkClippedPercent: darkPct,
          brightClippedPercent: brightPct,
          summary:
              'مؤشر بصري: الصورة تميل لزيادة التعريض أو سطوع الإضاءة الخلفية — يُنصح بخفض mAs للنصف.',
        );
      }

      return ImageHistogramReport(
        status: ImageExposureStatus.optimal,
        meanBrightness: meanVal,
        contrastStdDev: stdVal,
        darkClippedPercent: darkPct,
        brightClippedPercent: brightPct,
        summary:
            'مؤشر بصري: توزيع درجات الرمادي متوازن ويحافظ على تفاصيل الأنسجة والعظام.',
      );
    } finally {
      gray?.dispose();
      darkMask?.dispose();
      brightMask?.dispose();
    }
  }
}

```

### 📄 lib/features/physics_analyzer/presentation/pages/physics_analyzer_page.dart
```dart
import 'package:flutter/material.dart';
import '../../../../core/constants/radiology_constants.dart';
import '../../../../shared/models/xray_study_model.dart';
import '../../domain/radiology_physics_engine.dart';
import '../widgets/exposure_control_panel.dart';
import '../widgets/physics_metrics_header.dart';
import '../widgets/physics_recommendations_card.dart';
import '../widgets/study_source_banner.dart';

class PhysicsAnalyzerPage extends StatefulWidget {
  final CapturedXrayBundle? capturedBundle;
  final XrayStudyRecord? confirmedStudy;
  final VoidCallback onGoToScanner;

  const PhysicsAnalyzerPage({
    super.key,
    this.capturedBundle,
    this.confirmedStudy,
    required this.onGoToScanner,
  });

  @override
  State<PhysicsAnalyzerPage> createState() => _PhysicsAnalyzerPageState();
}

class _PhysicsAnalyzerPageState extends State<PhysicsAnalyzerPage> {
  late AnatomicalProtocol _selectedProtocol;
  ExposureParameters? _scanBaseline;
  ExposureParameters? _current;

  ImageHistogramReport? _histogramReport;
  String? _analyzedImagePath;
  DateTime? _lastSyncedBundleTime;
  DateTime? _lastSyncedStudyTime;

  @override
  void initState() {
    super.initState();
    _selectedProtocol = RadiologyConstants.protocols.first;
    _syncWithIncomingData();
  }

  @override
  void didUpdateWidget(covariant PhysicsAnalyzerPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncWithIncomingData();
  }

  /// مزامنة ديناميكية مع أحدث إجراء فعلي (استمارة مؤكدة أو مسح ضوئي جديد) بدون أي قيم ثابتة
  void _syncWithIncomingData() {
    final bundle = widget.capturedBundle;
    final study = widget.confirmedStudy;

    if (bundle == null && study == null) {
      _scanBaseline = null;
      _current = null;
      _histogramReport = null;
      _analyzedImagePath = null;
      _lastSyncedBundleTime = null;
      _lastSyncedStudyTime = null;
      return;
    }

    final bool hasNewStudy =
        study != null && study.createdAt != _lastSyncedStudyTime;
    final bool hasNewBundle =
        bundle != null && bundle.capturedAt != _lastSyncedBundleTime;

    if (hasNewStudy &&
        (bundle == null || !study.createdAt.isBefore(bundle.capturedAt))) {
      _lastSyncedStudyTime = study.createdAt;
      _selectedProtocol = RadiologyConstants.protocols.firstWhere(
        (p) => p.id == study.protocolId,
        orElse: () => RadiologyConstants.protocols.first,
      );
      _scanBaseline = study.parameters;
      _current = study.parameters;
      _analyzeImageIfChanged(study.imagePath);
    } else if (hasNewBundle) {
      _lastSyncedBundleTime = bundle.capturedAt;
      _selectedProtocol = RadiologyConstants.protocols.firstWhere(
        (p) => p.id == bundle.suggestedProtocolId,
        orElse: () => RadiologyConstants.protocols.first,
      );
      final extracted = ExposureParameters(
        kvp: bundle.extractedKvp ?? _selectedProtocol.optimalKvp,
        mas: bundle.extractedMas ?? _selectedProtocol.optimalMas,
        sidCm: bundle.extractedSidCm ?? _selectedProtocol.standardSidCm,
        oidCm: _selectedProtocol.typicalOidCm,
      );
      _scanBaseline = extracted;
      _current = extracted;
      _analyzeImageIfChanged(bundle.imagePath);
    }
  }

  void _analyzeImageIfChanged(String imagePath) {
    if (_analyzedImagePath == imagePath) return;
    _analyzedImagePath = imagePath;
    _histogramReport = RadiologyPhysicsEngine.analyzeImageExposure(imagePath);
  }

  void _apply15PercentRule() {
    if (_current == null) return;
    setState(() {
      final newKvp = (_current!.kvp * 1.15).clamp(40.0, 140.0);
      final newMas = (_current!.mas * 0.5).clamp(0.5, 100.0);
      _current = _current!.copyWith(kvp: newKvp, mas: newMas);
    });
  }

  void _restoreScanBaseline() {
    if (_scanBaseline == null) return;
    setState(() {
      _current = _scanBaseline;
    });
  }

  @override
  Widget build(BuildContext context) {
    if ((widget.capturedBundle == null && widget.confirmedStudy == null) ||
        _scanBaseline == null ||
        _current == null) {
      return _buildEmptyScanGuard();
    }

    final baseline = _scanBaseline!;
    final current = _current!;

    final simulation = RadiologyPhysicsEngine.simulate(
      baseline: baseline,
      current: current,
      protocol: _selectedProtocol,
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        StudySourceBanner(
          bundle: widget.capturedBundle,
          confirmedStudy: widget.confirmedStudy,
          baseline: baseline,
          selectedProtocol: _selectedProtocol,
          onProtocolChanged: (protocol) {
            setState(() => _selectedProtocol = protocol);
          },
        ),
        const SizedBox(height: 12),
        PhysicsMetricsHeader(
          simulation: simulation,
          histogramReport: _histogramReport,
        ),
        const SizedBox(height: 14),
        ExposureControlPanel(
          baseline: baseline,
          current: current,
          protocol: _selectedProtocol,
          simulation: simulation,
          onChanged: (updated) => setState(() => _current = updated),
          onApply15PercentRule: _apply15PercentRule,
          onRestoreScanBaseline: _restoreScanBaseline,
        ),
        const SizedBox(height: 8),
        PhysicsRecommendationsCard(simulation: simulation),
      ],
    );
  }

  Widget _buildEmptyScanGuard() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.document_scanner_outlined,
              size: 64,
              color: Colors.cyanAccent,
            ),
            const SizedBox(height: 16),
            const Text(
              'لا توجد بيانات أشعة لتحليلها بعد\nالتقط صورة الأشعة أولاً لاستخراج العوامل تلقائياً',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, height: 1.5),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: widget.onGoToScanner,
              icon: const Icon(Icons.camera_alt),
              label: const Text('الذهاب للكاميرا والتقاط الأشعة'),
            ),
          ],
        ),
      ),
    );
  }
}

```

### 📄 lib/features/physics_analyzer/presentation/widgets/exposure_control_panel.dart
```dart
import 'package:flutter/material.dart';
import '../../../../core/constants/radiology_constants.dart';
import '../../domain/radiology_physics_engine.dart';

class ExposureControlPanel extends StatelessWidget {
  final ExposureParameters baseline;
  final ExposureParameters current;
  final AnatomicalProtocol protocol;
  final PhysicsSimulationResult simulation;
  final ValueChanged<ExposureParameters> onChanged;
  final VoidCallback onApply15PercentRule;
  final VoidCallback onRestoreScanBaseline;

  const ExposureControlPanel({
    super.key,
    required this.baseline,
    required this.current,
    required this.protocol,
    required this.simulation,
    required this.onChanged,
    required this.onApply15PercentRule,
    required this.onRestoreScanBaseline,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: onApply15PercentRule,
                icon: const Icon(Icons.bolt),
                label: const Text('قاعدة +15% kVp'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onRestoreScanBaseline,
                icon: const Icon(Icons.settings_backup_restore),
                label: Text(
                  'قيم الأشعة (${baseline.kvp.round()}/${baseline.mas})',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _buildSliderCard(
          title: 'جهد الأنبوب (kVp)',
          subtitle:
              'الأصلي: ${baseline.kvp.round()} kVp | القياسي: ${protocol.minKvp.round()}–${protocol.maxKvp.round()} kVp',
          value: current.kvp.clamp(40, 140),
          min: 40,
          max: 140,
          divisions: 100,
          unit: 'kVp',
          onChanged: (v) => onChanged(current.copyWith(kvp: v)),
        ),
        _buildSliderCard(
          title: 'كمية الإشعاع (mAs)',
          subtitle:
              'الأصلي: ${baseline.mas} mAs | تعويض المسافة: ${simulation.compensatedMasForDistance.toStringAsFixed(1)} mAs',
          value: current.mas.clamp(0.5, 80.0),
          min: 0.5,
          max: 80.0,
          divisions: 159,
          unit: 'mAs',
          onChanged: (v) => onChanged(current.copyWith(mas: v)),
        ),
        _buildSliderCard(
          title: 'مسافة المصدر للمستقبل (SID)',
          subtitle:
              'الأصلي: ${baseline.sidCm.round()} cm | القياسي: ${protocol.standardSidCm.round()} cm',
          value: current.sidCm.clamp(70, 200),
          min: 70,
          max: 200,
          divisions: 130,
          unit: 'cm',
          onChanged: (v) => onChanged(current.copyWith(sidCm: v)),
        ),
        _buildSliderCard(
          title: 'بُعد العضو عن المستقبل (OID)',
          subtitle:
              'عدم الوضوح الهندسي (Ug): ${simulation.geometricUnsharpnessMm.toStringAsFixed(3)} mm',
          value: current.oidCm.clamp(0, 30),
          min: 0,
          max: 30,
          divisions: 30,
          unit: 'cm',
          onChanged: (v) => onChanged(current.copyWith(oidCm: v)),
        ),
      ],
    );
  }

  Widget _buildSliderCard({
    required String title,
    required String subtitle,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required String unit,
    required ValueChanged<double> onChanged,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${unit == 'mAs' ? value.toStringAsFixed(1) : value.round()} $unit',
                  style: const TextStyle(
                    color: Colors.cyanAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Text(
              subtitle,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
            ),
            Slider(
              value: value,
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}

```

### 📄 lib/features/physics_analyzer/presentation/widgets/physics_metrics_header.dart
```dart
import 'package:flutter/material.dart';
import '../../domain/radiology_physics_engine.dart';

class PhysicsMetricsHeader extends StatelessWidget {
  final PhysicsSimulationResult simulation;
  final ImageHistogramReport? histogramReport;

  const PhysicsMetricsHeader({
    super.key,
    required this.simulation,
    required this.histogramReport,
  });

  @override
  Widget build(BuildContext context) {
    final double exposurePct = simulation.relativeReceptorExposure * 100;
    final double dosePct = simulation.relativePatientSkinDose * 100;

    return Column(
      children: [
        if (histogramReport != null) ...[
          _buildHistogramCard(histogramReport!),
          const SizedBox(height: 12),
        ],
        Row(
          children: [
            Expanded(
              child: _metricTile(
                label: 'تعريض الصورة (EI)',
                value: '${exposurePct.round()}%',
                color: (exposurePct >= 80 && exposurePct <= 125)
                    ? Colors.greenAccent
                    : Colors.amberAccent,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _metricTile(
                label: 'جرعة المريض (ESD)',
                value: '${dosePct.round()}%',
                color: dosePct <= 105 ? Colors.cyanAccent : Colors.redAccent,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _metricTile(
                label: 'التكبير الهندسي',
                value: '${simulation.magnificationFactor.toStringAsFixed(2)}x',
                color: simulation.magnificationFactor <= 1.15
                    ? Colors.greenAccent
                    : Colors.orangeAccent,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHistogramCard(ImageHistogramReport report) {
    final Color statusColor = switch (report.status) {
      ImageExposureStatus.optimal => Colors.greenAccent,
      ImageExposureStatus.underExposed => Colors.amberAccent,
      ImageExposureStatus.overExposed => Colors.redAccent,
    };

    return Card(
      shape: RoundedRectangleBorder(
        side: BorderSide(color: statusColor.withValues(alpha: 0.6)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.analytics, color: statusColor, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'كثافة الصورة الملتقطة (السطوع: ${report.meanBrightness.round()}/255)',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(report.summary, style: const TextStyle(fontSize: 12.5)),
          ],
        ),
      ),
    );
  }

  Widget _metricTile({
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11),
          ),
        ],
      ),
    );
  }
}

```

### 📄 lib/features/physics_analyzer/presentation/widgets/physics_recommendations_card.dart
```dart
import 'package:flutter/material.dart';
import '../../domain/radiology_physics_engine.dart';

class PhysicsRecommendationsCard extends StatelessWidget {
  final PhysicsSimulationResult simulation;

  const PhysicsRecommendationsCard({super.key, required this.simulation});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'التحليل الفيزيائي والتوصيات الإكلينيكية',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const Divider(),
            Text('• التباين: ${simulation.contrastEffect}'),
            const SizedBox(height: 6),
            Text('• التشويش: ${simulation.noiseEffect}'),
            const SizedBox(height: 6),
            Text(
              '• تعويض قاعدة 15%: ${simulation.compensatedMasFor15PercentRule.toStringAsFixed(2)} mAs للحفاظ على نفس التعريض',
            ),
            const SizedBox(height: 10),
            ...simulation.clinicalRecommendations.map(
              (rec) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline,
                      size: 18,
                      color: Colors.cyanAccent,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(rec)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

```

### 📄 lib/features/physics_analyzer/presentation/widgets/study_source_banner.dart
```dart
import 'package:flutter/material.dart';
import '../../../../core/constants/radiology_constants.dart';
import '../../../../shared/models/xray_study_model.dart';
import '../../domain/radiology_physics_engine.dart';

class StudySourceBanner extends StatelessWidget {
  final CapturedXrayBundle? bundle;
  final XrayStudyRecord? confirmedStudy;
  final ExposureParameters baseline;
  final AnatomicalProtocol selectedProtocol;
  final ValueChanged<AnatomicalProtocol> onProtocolChanged;

  const StudySourceBanner({
    super.key,
    required this.bundle,
    required this.confirmedStudy,
    required this.baseline,
    required this.selectedProtocol,
    required this.onProtocolChanged,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasLiveScan = confirmedStudy != null || bundle != null;
    final bool isConfirmed = confirmedStudy != null;
    final bool hasOcrParams =
        bundle?.extractedKvp != null || bundle?.extractedMas != null;

    final String sourceTitle;
    final Color badgeColor;
    final IconData badgeIcon;

    if (isConfirmed) {
      sourceTitle =
          'مرتبط بالاستمارة المؤكدة: ${confirmedStudy!.patientNameOrId}';
      badgeColor = Colors.greenAccent;
      badgeIcon = Icons.verified;
    } else if (bundle != null) {
      sourceTitle = hasOcrParams
          ? 'بيانات مسحوبة تلقائياً من الأشعة (OCR Live)'
          : 'أشعة ملتقطة (استكمال القيم الفارغة من البروتوكول)';
      badgeColor = Colors.cyanAccent;
      badgeIcon = Icons.document_scanner;
    } else {
      sourceTitle = 'وضع المحاكاة الحرة (التقط أشعة لربط البيانات تلقائياً)';
      badgeColor = Colors.amberAccent;
      badgeIcon = Icons.tune;
    }

    final double? ei = confirmedStudy?.exposureIndex ?? bundle?.exposureIndex;
    final String? dap = confirmedStudy?.dapValue ?? bundle?.dapValue;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: badgeColor.withValues(alpha: 0.45)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(badgeIcon, color: badgeColor, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    sourceTitle,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: badgeColor,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            if (hasLiveScan) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _infoChip(
                    'المرجع الفعلي: ${baseline.kvp.round()} kVp | ${baseline.mas} mAs \vert{}${baseline.sidCm.round()} cm',
                  ),
                  if (ei != null) _infoChip('EI: $ei'),
                  if (dap != null) _infoChip('DAP: $dap'),
                ],
              ),
            ],
            const SizedBox(height: 12),
            DropdownButtonFormField<AnatomicalProtocol>(
              isExpanded: true,
              key: ValueKey(selectedProtocol.id),
              initialValue: selectedProtocol,
              decoration: const InputDecoration(
                labelText: 'البروتوكول التشريحي المرجعي',
                border: OutlineInputBorder(),
                isDense: true,
                prefixIcon: Icon(Icons.accessibility_new),
              ),
              items: RadiologyConstants.protocols
                  .map(
                    (p) => DropdownMenuItem(
                      value: p,
                      child: Text(
                        p.arabicName,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) onProtocolChanged(val);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }
}

```

### 📄 lib/features/scanner/data/xray_vision_service.dart
```dart
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';
import 'package:camera/camera.dart';
import 'package:opencv_dart/opencv_dart.dart' as cv;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../domain/frame_analysis_result.dart';

class XrayVisionService {
  // تحليل إطار البث المباشر (أصفر أم أخضر)
  FrameAnalysisResult analyzeLiveFrame(CameraImage cameraImage, int sensorOrientation) {
    cv.Mat? grayMat;
    cv.Mat? rotatedMat;
    cv.Mat? resizedMat;
    cv.Mat? blurred;
    cv.Mat? edges;
    cv.Mat? laplacian;

    try {
      grayMat = _extractGrayPlane(cameraImage);
      rotatedMat = _rotateForDisplay(grayMat, sensorOrientation);

      // تصغير العرض لـ 480px لتسريع كشف الحواف في أقل من 5ms
      const int targetW = 480;
      final double scale = targetW / rotatedMat.cols;
      final int targetH = (rotatedMat.rows * scale).round();
      resizedMat = cv.resize(rotatedMat, (targetW, targetH));

      blurred = cv.gaussianBlur(resizedMat, (5, 5), 0);
      edges = cv.canny(blurred, 50, 150);

      final (contours, _) = cv.findContours(
        edges,
        cv.RETR_EXTERNAL,
        cv.CHAIN_APPROX_SIMPLE,
      );

      final double totalArea = (targetW * targetH).toDouble();
      List<cv.Point>? bestQuad;
      double maxArea = 0;

      for (final contour in contours) {
        final double area = cv.contourArea(contour);
        if (area < totalArea * 0.22) continue;

        final double peri = cv.arcLength(contour, true);
        final approx = cv.approxPolyDP(contour, 0.02 * peri, true);

        if (approx.length == 4 && cv.isContourConvex(approx) && area > maxArea) {
          maxArea = area;
          bestQuad = approx.toList();
        }
      }

      if (bestQuad == null) {
        return FrameAnalysisResult.searching();
      }

      // قياس حدة الصورة (Sharpness) عبر تباين لابلاس
      laplacian = cv.laplacian(resizedMat, cv.MatType.CV_64F);
      final (_, stdDev) = cv.meanStdDev(laplacian);
      final double sharpness = pow(stdDev.val[0], 2).toDouble();

      // تحويل النقاط إلى Offsets مطبعة ثم ترتيبها
      final rawOffsets = bestQuad
          .map((pt) => Offset(pt.x / targetW, pt.y / targetH))
          .toList();
      final ordered = _orderCorners(rawOffsets);

      final bool isAreaGood =
          maxArea >= (totalArea * 0.32) && maxArea <= (totalArea * 0.92);
      final bool isSharp = sharpness > 85.0;

      String hint = 'مثالي.. اثبت لالتقاط الأشعة تلقائياً';
      if (!isAreaGood) {
        hint = maxArea < (totalArea * 0.32)
            ? 'اقترب قليلاً من فيلم الأشعة'
            : 'ابتعد قليلاً لإظهار الحواف الأربع';
      } else if (!isSharp) {
        hint = 'ثبّت يدك، الصورة مهزوزة';
      }

      return FrameAnalysisResult(
        isQuadDetected: true,
        isIdealCondition: isAreaGood && isSharp,
        normalizedCorners: ordered,
        guidanceHint: hint,
        sharpnessScore: sharpness,
      );
    } catch (_) {
      return FrameAnalysisResult.searching();
    } finally {
      grayMat?.dispose();
      rotatedMat?.dispose();
      resizedMat?.dispose();
      blurred?.dispose();
      edges?.dispose();
      laplacian?.dispose();
    }
  }

  // فرد الصورة عالية الدقة وحفظها محلياً بدون تغيير قيم السطوع الفيزيائية
  Future<String> warpAndSaveHighRes({
    required String rawImagePath,
    required List<Offset> normalizedCorners,
  }) async {
    cv.Mat? src;
    cv.Mat? matrix;
    cv.Mat? warped;

    try {
      src = cv.imread(rawImagePath);
      final double w = src.cols.toDouble();
      final double h = src.rows.toDouble();

      final ordered = _orderCorners(normalizedCorners);
      final pts = ordered.map((o) => cv.Point2f(o.dx * w, o.dy * h)).toList();

      final double widthTop = _dist(pts[0], pts[1]);
      final double widthBottom = _dist(pts[3], pts[2]);
      final int outW = max(widthTop, widthBottom).round();

      final double heightLeft = _dist(pts[0], pts[3]);
      final double heightRight = _dist(pts[1], pts[2]);
      final int outH = max(heightLeft, heightRight).round();

      final srcVec = cv.VecPoint2f.fromList(pts);
      final dstVec = cv.VecPoint2f.fromList([
        cv.Point2f(0, 0),
        cv.Point2f(outW - 1.0, 0),
        cv.Point2f(outW - 1.0, outH - 1.0),
        cv.Point2f(0, outH - 1.0),
      ]);

      matrix = cv.getPerspectiveTransform2f(srcVec, dstVec);
      warped = cv.warpPerspective(src, matrix, (outW, outH));

      final dir = await getApplicationDocumentsDirectory();
      final outPath = p.join(
        dir.path,
        'xray_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      cv.imwrite(outPath, warped);

      // حذف الملف الخام المؤقت لتوفير المساحة
      final rawFile = File(rawImagePath);
      if (await rawFile.exists()) await rawFile.delete();

      return outPath;
    } finally {
      src?.dispose();
      matrix?.dispose();
      warped?.dispose();
    }
  }

  cv.Mat _extractGrayPlane(CameraImage image) {
    final plane = image.planes[0];
    final int width = image.width;
    final int height = image.height;
    final int stride = plane.bytesPerRow;

    if (stride == width) {
      return cv.Mat.fromList(height, width, cv.MatType.CV_8UC1, plane.bytes);
    }

    // إزالة الحشو الإضافي (Row Padding) إن وجد في مستشعر الكاميرا
    final Uint8List tightBytes = Uint8List(width * height);
    for (int row = 0; row < height; row++) {
      tightBytes.setRange(
        row * width,
        (row + 1) * width,
        plane.bytes,
        row * stride,
      );
    }
    return cv.Mat.fromList(height, width, cv.MatType.CV_8UC1, tightBytes);
  }

  cv.Mat _rotateForDisplay(cv.Mat src, int sensorOrientation) {
    switch (sensorOrientation) {
      case 90:
        return cv.rotate(src, cv.ROTATE_90_CLOCKWISE);
      case 180:
        return cv.rotate(src, cv.ROTATE_180);
      case 270:
        return cv.rotate(src, cv.ROTATE_90_COUNTERCLOCKWISE);
      default:
        return src.clone();
    }
  }

  // ترتيب الزوايا: [0] أعلى-يسار، [1] أعلى-يمين، [2] أسفل-يمين، [3] أسفل-يسار
  List<Offset> _orderCorners(List<Offset> pts) {
    final sortedBySum = List<Offset>.from(pts)
      ..sort((a, b) => (a.dx + a.dy).compareTo(b.dx + b.dy));
    final topLeft = sortedBySum.first;
    final bottomRight = sortedBySum.last;

    final remaining = pts.where((p) => p != topLeft && p != bottomRight).toList()
      ..sort((a, b) => (a.dy - a.dx).compareTo(b.dy - b.dx));
    final topRight = remaining.first;
    final bottomLeft = remaining.last;

    return [topLeft, topRight, bottomRight, bottomLeft];
  }

  double _dist(cv.Point2f a, cv.Point2f b) {
    return sqrt(pow(a.x - b.x, 2) + pow(a.y - b.y, 2));
  }
}
```

### 📄 lib/features/scanner/domain/frame_analysis_result.dart
```dart
import 'dart:ui';

class FrameAnalysisResult {
  final bool isQuadDetected;
  final bool isIdealCondition; // true = أخضر، false = أصفر
  final List<Offset> normalizedCorners; // 4 زوايا مرتبة (0.0 .. 1.0)
  final String guidanceHint;
  final double sharpnessScore;

  const FrameAnalysisResult({
    required this.isQuadDetected,
    required this.isIdealCondition,
    required this.normalizedCorners,
    required this.guidanceHint,
    required this.sharpnessScore,
  });

  factory FrameAnalysisResult.searching() {
    return const FrameAnalysisResult(
      isQuadDetected: false,
      isIdealCondition: false,
      normalizedCorners: [],
      guidanceHint: 'وجّه الكاميرا نحو إطار الأشعة بالكامل',
      sharpnessScore: 0.0,
    );
  }
}

```

### 📄 lib/features/scanner/presentation/pages/scanner_page.dart
```dart
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:rad_triage/core/utils/xray_ocr_service.dart';
import 'package:rad_triage/shared/models/xray_study_model.dart';
import '../../data/xray_vision_service.dart';
import '../../domain/frame_analysis_result.dart';
import '../widgets/quad_overlay_painter.dart';

class ScannerPage extends StatefulWidget {
  final List<CameraDescription> cameras;
  final ValueChanged<CapturedXrayBundle> onXrayCaptured;

  const ScannerPage({
    super.key,
    required this.cameras,
    required this.onXrayCaptured,
  });

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  DateTime _lastProcessed = DateTime.fromMillisecondsSinceEpoch(0);
  final XrayVisionService _visionService = XrayVisionService();
  CameraController? _controller;

  FrameAnalysisResult _analysisResult = FrameAnalysisResult.searching();
  bool _isProcessingFrame = false;
  bool _isCapturing = false;
  int _stableFrames = 0;
  static const int _requiredStableFrames = 10; // ~0.35 ثانية من الثبات الأخضر

  String? _lastWarpedImagePath;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    if (widget.cameras.isEmpty) return;

    final backCamera = widget.cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.back,
      orElse: () => widget.cameras.first,
    );

    _controller = CameraController(
      backCamera,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );

    await _controller!.initialize();
    await _controller!.setFlashMode(
      FlashMode.off,
    ); // منع انعكاس الفلاش على فيلم الأشعة
    if (!mounted) return;

    setState(() {});
    _startLiveAnalysis();
  }

  void _startLiveAnalysis() {
    if (_controller == null || !_controller!.value.isInitialized) return;

    _controller!.startImageStream((CameraImage image) {
      final now = DateTime.now();
      if (_isProcessingFrame ||
          _isCapturing ||
          now.difference(_lastProcessed).inMilliseconds < 120) {
        return;
      }
      _lastProcessed = now;
      if (_isProcessingFrame || _isCapturing) return;
      _isProcessingFrame = true;

      final sensorOrientation = _controller!.description.sensorOrientation;
      final res = _visionService.analyzeLiveFrame(image, sensorOrientation);

      if (res.isIdealCondition) {
        _stableFrames++;
      } else {
        _stableFrames = 0;
      }

      if (mounted) {
        if (mounted &&
            (res.isIdealCondition != _analysisResult.isIdealCondition ||
                res.guidanceHint != _analysisResult.guidanceHint ||
                res.isQuadDetected != _analysisResult.isQuadDetected)) {
          setState(() => _analysisResult = res);
        }
        setState(() => _analysisResult = res);
      }

      _isProcessingFrame = false;

      if (_stableFrames >= _requiredStableFrames && !_isCapturing) {
        _triggerAutoCapture(res.normalizedCorners);
      }
    });
  }

  Future<void> _triggerAutoCapture(List<Offset> corners) async {
    if (_controller == null || _isCapturing) return;
    setState(() => _isCapturing = true);

    try {
      await _controller!.stopImageStream();
      final XFile rawFile = await _controller!.takePicture();

      final warpedPath = await _visionService.warpAndSaveHighRes(
        rawImagePath: rawFile.path,
        normalizedCorners: corners,
      );

      if (!mounted) return;
      setState(() {
        _lastWarpedImagePath = warpedPath;
        _stableFrames = 0;
        _isCapturing = false;
      });

      final bundle = await XrayOcrService.extractFromImage(warpedPath);
      widget.onXrayCaptured(bundle);
    } catch (e) {
      if (mounted) {
        setState(() {
          _isCapturing = false;
          _stableFrames = 0;
        });
        _startLiveAnalysis();
      }
    }
  }

  void _retake() {
    setState(() {
      _lastWarpedImagePath = null;
      _analysisResult = FrameAnalysisResult.searching();
      _stableFrames = 0;
    });
    _startLiveAnalysis();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // عرض نتيجة الفرد فور الالتقاط مع زر إعادة التصوير
    if (_lastWarpedImagePath != null) {
      return Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(_lastWarpedImagePath!),
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: FilledButton.icon(
              onPressed: _retake,
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة تصوير الأشعة'),
            ),
          ),
        ],
      );
    }

    if (_controller == null || !_controller!.value.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }

    final bool isGreen = _analysisResult.isIdealCondition;

    return Stack(
      fit: StackFit.expand,
      children: [
        CameraPreview(_controller!),
        CustomPaint(
          painter: QuadOverlayPainter(
            result: _analysisResult,
            stabilityProgress: (_stableFrames / _requiredStableFrames).clamp(
              0.0,
              1.0,
            ),
          ),
        ),
        Positioned(
          bottom: 28,
          left: 20,
          right: 20,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isGreen ? Colors.greenAccent : Colors.amberAccent,
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isGreen ? Icons.check_circle : Icons.crop_free,
                  color: isGreen ? Colors.greenAccent : Colors.amberAccent,
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    _isCapturing
                        ? 'جاري فرد وضبط أبعاد الأشعة...'
                        : _analysisResult.guidanceHint,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

```

### 📄 lib/features/scanner/presentation/widgets/quad_overlay_painter.dart
```dart
import 'package:flutter/material.dart';
import '../../domain/frame_analysis_result.dart';

class QuadOverlayPainter extends CustomPainter {
  final FrameAnalysisResult result;
  final double stabilityProgress; // 0.0 -> 1.0

  QuadOverlayPainter({required this.result, required this.stabilityProgress});

  @override
  void paint(Canvas canvas, Size size) {
    final Color activeColor = result.isIdealCondition
        ? Colors.greenAccent
        : Colors.amberAccent;

    // إذا لم يتم رصد إطار بعد، ارسم مربع توجيه مركزي متقطع باللون الأصفر
    if (!result.isQuadDetected || result.normalizedCorners.length != 4) {
      _drawDefaultGuide(canvas, size);
      return;
    }

    final points = result.normalizedCorners
        .map((o) => Offset(o.dx * size.width, o.dy * size.height))
        .toList();

    final path = Path()..addPolygon(points, true);

    // تعبئة شفافة خفيفة داخل إطار الأشعة
    final fillPaint = Paint()
      ..color = activeColor.withValues(
        alpha: result.isIdealCondition ? 0.18 : 0.08,
      )
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    // حدود المربع الأساسية
    final borderPaint = Paint()
      ..color = activeColor
      ..strokeWidth = result.isIdealCondition ? 4.0 : 2.5
      ..style = PaintingStyle.stroke;
    canvas.drawPath(path, borderPaint);

    // دوائر بارزة عند الزوايا الأربع
    final cornerPaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.fill;
    for (final pt in points) {
      canvas.drawCircle(pt, 7.0, cornerPaint);
    }

    // شريط تقدم الثبات أعلى الشاشة عند تحول الإطار للأخضر
    if (result.isIdealCondition && stabilityProgress > 0) {
      final barPaint = Paint()
        ..color = Colors.greenAccent
        ..strokeWidth = 6.0
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(size.width * 0.2, 24),
        Offset(size.width * (0.2 + 0.6 * stabilityProgress), 24),
        barPaint,
      );
    }
  }

  void _drawDefaultGuide(Canvas canvas, Size size) {
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: size.width * 0.78,
      height: size.height * 0.58,
    );
    final paint = Paint()
      ..color = Colors.amberAccent.withValues(alpha: 0.7)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(12)),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant QuadOverlayPainter oldDelegate) {
    return oldDelegate.result != result ||
        oldDelegate.stabilityProgress != stabilityProgress;
  }
}

```

### 📄 lib/screens/history_screen.dart
```dart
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

```

### 📄 lib/screens/home_screen.dart
```dart
import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/database/local_db_service.dart';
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
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppConstants.appName,
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                  Text(
                    'Chest X-Ray workspace',
                    style: TextStyle(color: AppTheme.muted, fontSize: 12),
                  ),
                ],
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

```

### 📄 lib/screens/result_screen.dart
```dart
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

```

### 📄 lib/screens/scan_screen.dart
```dart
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

```

### 📄 lib/screens/splash_screen.dart
```dart
import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 650), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.navy, Color(0xFF142B3B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.monitor_heart_outlined, color: AppTheme.teal, size: 68),
            SizedBox(height: 18),
            Text(
              AppConstants.appName,
              style: TextStyle(
                fontSize: 25,
                letterSpacing: 2,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 8),
            Text(
              AppConstants.tagline,
              style: TextStyle(color: AppTheme.muted, fontSize: 12),
            ),
            SizedBox(height: 28),
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ],
        ),
      ),
    );
  }
}

```

### 📄 lib/services/image_service.dart
```dart
import 'dart:io';

import 'package:image_picker/image_picker.dart';

class ImageService {
  final ImagePicker _picker = ImagePicker();

  Future<File?> pickFromGallery() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 95,
    );
    return file == null ? null : File(file.path);
  }

  Future<File?> captureFromCamera() async {
    final file = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 95,
    );
    return file == null ? null : File(file.path);
  }
}

```

### 📄 lib/services/inference_service.dart
```dart
import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import '../core/constants/app_constants.dart';

class InferenceService {
  static const String _modelPath = AppConstants.modelAsset;
  static const String _classifierPath = AppConstants.classifierAsset;

  // الحد الأدنى لثقة المصنف لاعتبار الصورة أشعة صدر صحيحة
  static const double _xrayThreshold = 0.70;

  // في حال كان المخرج يضم فئتين، حدد مؤشر فئة أشعة الصدر (0 أو 1)
  static const int _chestXrayClassIndex = 0;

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

  List<List<List<List<double>>>> _buildNormalizedInput(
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

  List<double> _normalizeOutputProbabilities(List<double> raw) {
    if (raw.isEmpty) return const [];

    // إذا كانت القيم بالفعل احتمالات في المجال [0, 1] ومجموعها قريب من 1
    final allIn01 = raw.every((v) => v >= 0.0 && v <= 1.0);
    final sum = raw.fold<double>(0.0, (a, b) => a + b);
    if (allIn01 && (sum - 1.0).abs() < 0.05 && raw.length > 1) {
      return raw;
    }

    // تطبيق softmax للمخرجات المتعددة
    if (raw.length > 1) {
      final maxVal = raw.reduce(math.max);
      final exps = raw.map((v) => math.exp(v - maxVal)).toList();
      final expSum = exps.fold<double>(0.0, (a, b) => a + b);
      if (expSum > 0 && expSum.isFinite) {
        return exps.map((e) => e / expSum).toList();
      }
    }

    // مخرج أحادي عبر sigmoid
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

    final input = _buildNormalizedInput(
      oriented,
      width: width,
      height: height,
    );
    final output = List.generate(1, (_) => List<double>.filled(outputSize, 0));

    classifier.run(input, output);

    final probs = _normalizeOutputProbabilities(output[0]);
    if (probs.isEmpty) return false;

    final chestProb = outputSize == 1
        ? probs[0]
        : probs[_chestXrayClassIndex.clamp(0, probs.length - 1)];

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

    final input = _buildNormalizedInput(
      oriented,
      width: 224,
      height: 224,
    );
    final output = List.generate(1, (_) => List<double>.filled(14, 0));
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

```

### 📄 lib/shared/models/xray_study_model.dart
```dart
import '../../features/physics_analyzer/domain/radiology_physics_engine.dart';

/// حزمة البيانات الخارجة من التابة الأولى (الصورة المفرودة + نتائج الـ OCR)
class CapturedXrayBundle {
  final String imagePath;
  final String? patientId;
  final int? patientAge;
  final String? patientGender; // 'M' أو 'F'
  final double? extractedKvp;
  final double? extractedMas;
  final double? extractedSidCm;
  final double? exposureIndex; // EI
  final String? dapValue; // DAP
  final String suggestedProtocolId;
  final String rawOcrText;
  final DateTime capturedAt;

  const CapturedXrayBundle({
    required this.imagePath,
    this.patientId,
    this.patientAge,
    this.patientGender,
    this.extractedKvp,
    this.extractedMas,
    this.extractedSidCm,
    this.exposureIndex,
    this.dapValue,
    required this.suggestedProtocolId,
    required this.rawOcrText,
    required this.capturedAt,
  });
}

class XrayStudyRecord {
  final int? id; // <-- أضف السطر ده
  final String imagePath;
  final String patientNameOrId;
  final int age;
  final String gender;
  final String protocolId;
  final ExposureParameters parameters;
  final double? exposureIndex;
  final String? dapValue;
  final double? meanBrightness; // <-- أضف السطر ده
  final DateTime createdAt;

  const XrayStudyRecord({
    this.id, // <-- أضف ده
    required this.imagePath,
    required this.patientNameOrId,
    required this.age,
    required this.gender,
    required this.protocolId,
    required this.parameters,
    this.exposureIndex,
    this.dapValue,
    this.meanBrightness, // <-- أضف ده
    required this.createdAt,
  });

  Map<String, dynamic> toSqliteMap(String normalizedPatientKey) {
    return {
      if (id != null) 'id': id,
      'patient_key': normalizedPatientKey,
      'image_path': imagePath,
      'protocol_id': protocolId,
      'kvp': parameters.kvp,
      'mas': parameters.mas,
      'sid_cm': parameters.sidCm,
      'oid_cm': parameters.oidCm,
      'exposure_index': exposureIndex,
      'dap_value': dapValue,
      'mean_brightness': meanBrightness,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory XrayStudyRecord.fromJoinedMap(Map<String, dynamic> map) {
    return XrayStudyRecord(
      id: map['id'] as int?,
      imagePath: map['image_path'] as String,
      patientNameOrId: map['display_name'] as String,
      age: map['age'] as int,
      gender: map['gender'] as String,
      protocolId: map['protocol_id'] as String,
      parameters: ExposureParameters(
        kvp: (map['kvp'] as num).toDouble(),
        mas: (map['mas'] as num).toDouble(),
        sidCm: (map['sid_cm'] as num).toDouble(),
        oidCm: (map['oid_cm'] as num?)?.toDouble() ?? 5.0,
      ),
      exposureIndex: (map['exposure_index'] as num?)?.toDouble(),
      dapValue: map['dap_value'] as String?,
      meanBrightness: (map['mean_brightness'] as num?)?.toDouble(),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}

```

### 📄 lib/widgets/confidence_indicator.dart
```dart
import 'package:flutter/material.dart';

class ConfidenceIndicator extends StatelessWidget {
  final double value;
  final Color color;

  const ConfidenceIndicator({
    super.key,
    required this.value,
    this.color = const Color(0xFF36D6C3),
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: 7,
        backgroundColor: Colors.white.withOpacity(.08),
        valueColor: AlwaysStoppedAnimation<Color>(color),
      ),
    );
  }
}

```

### 📄 lib/widgets/disease_card.dart
```dart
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

```

### 📄 lib/main.dart
```dart
import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const RadTriageApp());
}

class RadTriageApp extends StatelessWidget {
  const RadTriageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RAD TRIAGE AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const SplashScreen(),
    );
  }
}

```

### 📄 pubspec.yaml
```yaml
name: rad_triage
description: Offline-first radiology research assistant UI.
publish_to: "none"
version: 1.0.0+1

environment:
  sdk: ">=3.3.0 <4.0.0"

dependencies:
  camera: ^0.12.2
  flutter:
    sdk: flutter
  google_mlkit_text_recognition: ^1.0.3
  image: ^4.13.1
  image_picker: ^1.1.2
  opencv_dart: ^2.2.2
  path: ^1.9.1
  path_provider: ^2.1.6
  sqflite: ^2.4.6
  tflite_flutter: ^0.12.1

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0

flutter:
  uses-material-design: true
  assets:
    - assets/models/chest_chexpert.tflite
    - assets/models/xray_classifier.tflite

```


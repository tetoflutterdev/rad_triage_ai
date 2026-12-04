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

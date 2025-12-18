import 'package:flutter/material.dart';
import 'mood_model.dart';
import 'sqflitedb.dart';

class MoodRepository {
  final SqlDb _sqlDb = SqlDb();

  String _format(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<Map<DateTime, Mood>> getLast30DaysMoods() async {
    final now = DateTime.now();
    final start = now.subtract(const Duration(days: 30));

    final startStr = _format(start);
    final endStr = _format(now);

    final sql = '''
      SELECT * FROM "moods"
      WHERE date BETWEEN '$startStr' AND '$endStr'
      ORDER BY date ASC
    ''';

    final List<Map> rows = await _sqlDb.selectData(sql);

    final Map<DateTime, Mood> map = {};

    for (final row in rows) {
      final parts = (row['date'] as String).split('-');
      final d = DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );

      map[d] = Mood(
        title: row['title'] as String,
        icon: row['icon'] as String,
        color: Color(row['color'] as int),
        score: row['score'] as int,
        quranVerse: '',
        tips: const [],
      );
    }

    return map;
  }

  Future<String> getThisWeekStatus() async {
    final now = DateTime.now(); //تاخذ تاريخ وقت الحالي 
    final startOfWeek = now.subtract(Duration(days: now.weekday % 7));
    //now.weekday يعطي رقم اليوم في الأسبوع (1 = الإثنين ... 7 = الأحد).
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    //endOfWeek = بداية الأسبوع + 6 أيام → آخر يوم في الأسبوع

    final startStr = _format(startOfWeek);
    final endStr = _format(endOfWeek);
//تحويل التاريخين إلى نص بصيغة معيّنة (مثلاً 2025-12-18) باستخدام دالة _format 
    final sql = '''
      SELECT score FROM "moods"
      WHERE date BETWEEN '$startStr' AND '$endStr'
    ''';

    final List<Map> rows = await _sqlDb.selectData(sql);

    if (rows.isEmpty) {
      return 'You have not logged any moods this week yet.';
    }

    final scores =
        rows.map((row) => row['score'] as int).toList(growable: false);
    final avg =
        scores.reduce((a, b) => a + b) / scores.length.toDouble();

    if (avg >= 1.5) {
      return 'Your mental state this week: Good 🌸';
    } else if (avg >= 0) {
      return 'Your mental state this week: Good🙂';
    } else {
      return 'Your mental state this week: Not good 💔';
    }
  }

  Future<Map<String, int>> getThisWeekStats() async {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday % 7));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));

    final startStr = _format(startOfWeek);
    final endStr = _format(endOfWeek);

    final sql = '''
      SELECT score FROM "moods"
      WHERE date BETWEEN '$startStr' AND '$endStr'
    ''';

    final List<Map> rows = await _sqlDb.selectData(sql);

    int good = 0;
    int medium = 0;
    int bad = 0;

    for (final row in rows) {
      final score = row['score'] as int;
      if (score >= 2) {
        good++;
      } else if (score >= 0) {
        medium++;
      } else {
        bad++;
      }
    }

    return {
      'good': good,
      'medium': medium,
      'bad': bad,
      'total': rows.length,
    };
  }

  // الدالة الجديدة: تحفظ/تحدّث مزاج اليوم
  Future<void> saveMoodForToday(Mood mood) async {
    final now = DateTime.now();
    final todayStr = _format(now);

    // هل يوجد مزاج مسجل لهذا اليوم؟
    final checkSql = '''
      SELECT id FROM "moods"
      WHERE date = '$todayStr'
      LIMIT 1
    ''';

    final rows = await _sqlDb.selectData(checkSql);

    if (rows.isNotEmpty) {
      // تحديث السجل الحالي
      final int id = rows.first['id'] as int;
      final updateSql = '''
        UPDATE "moods"
        SET title = '${mood.title}',
            icon = '${mood.icon}',
            color = ${mood.color.value},
            score = ${mood.score}
        WHERE id = $id
      ''';
      await _sqlDb.updateData(updateSql);
    } else {
      // إضافة سجل جديد
      final insertSql = '''
        INSERT INTO "moods" (date, title, icon, color, score)
        VALUES (
          '$todayStr',
          '${mood.title}',
          '${mood.icon}',
          ${mood.color.value},
          ${mood.score}
        )
      ''';
      await _sqlDb.insertData(insertSql);
    }
  }
}

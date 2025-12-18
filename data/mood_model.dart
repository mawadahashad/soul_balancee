// lib/data/mood_model.dart
import 'package:flutter/material.dart';
import 'sqflitedb.dart';

class Mood {
  final String title;
  final String icon;
  final Color color;
  final int score;
  final String quranVerse;
  final List<String> tips;

  Mood({
    required this.title,
    required this.icon,
    required this.color,
    required this.score,
    required this.quranVerse,
    required this.tips,
  });
}

List<Mood> moodOptions = [
  Mood(
    title: "Very happy",
    icon: "😍",
    color: const Color(0xFFF96690),
    score: 3,
    quranVerse: "وَإِن تَعُدُّوا نِعْمَةَ اللَّهِ لَا تُحْصُوهَا ۗ",
    tips: [
      "اشكر الله واحمده على هذه النعم والرحمة.",
      "شارك سعادتك مع شخص آخر فمشاركة الفرح تضاعفه.",
      "اجعل هذه الطاقة الإيجابية دافعاً لعبادة أو عمل خير.",
      "دوّن الأشياء الجميلة التي حدثت اليوم حتى لا تنساها.",
      "ارسِل رسالة لطيفة لشخص تحبه تشاركه شعورك الإيجابي.",
      "خطط لعمل خير صغير غداً (صدقة، مساعدة، زيارة قريب).",
    ],
  ),
  Mood(
    title: "Excited",
    icon: "🤩",
    color: const Color(0xFFFFA726),
    score: 2,
    quranVerse: "قُلْ بِفَضْلِ اللَّهِ وَبِرَحْمَتِهِ فَبِذَٰلِكَ فَلْيَفْرَحُوا.",
    tips: [
      "وجّه هذا الحماس نحو هدف سامٍ: ابدأ مشروعاً مؤجلاً.",
      "استغل نشاطك في الطاعة مثل صيام تطوع أو قيام ليل.",
      "اكتب خطة عمل واضحة حتى لا يضيع حماسك.",
      "قسّم هدفك الكبير إلى خطوات صغيرة وقابلة للتنفيذ.",
      "شارك أحد أصدقائك بهذا الهدف ليشجعك على الاستمرار.",
    ],
  ),
  Mood(
    title: "Calm",
    icon: "😌",
    color: const Color(0xFF64B5F6),
    score: 1,
    quranVerse: "هُوَ الَّذِي أَنزَلَ السَّكِينَةَ فِي قُلُوبِ الْمُؤْمِنِينَ.",
    tips: [
      "استمتع بهذه السكينة في الذكر وقراءة القرآن بتدبر.",
      "خذ نفساً عميقاً وتأمل في نعم الله حولك.",
      "احفظ هذا الإحساس بكتابة ما يجعلك هادئاً لتكرره لاحقاً.",
      "اقضِ وقتاً هادئاً بعيداً عن الهاتف ووسائل التواصل.",
      "امشِ مشياً خفيفاً مع أذكار أو تلاوة خفيفة.",
    ],
  ),
  Mood(
    title: "Stressed",
    icon: "😟",
    color: const Color(0xFF4DB6AC),
    score: 0,
    quranVerse: "وَمَن يَتَّقِ اللَّهَ يَجْعَل لَّهُ مَخْرَجًا.",
    tips: [
      "توضأ وصلِّ ركعتين بنية تفريج الكرب والراحة.",
      "أكثر من الاستغفار، ففيه فرج للهموم وتيسير للأمور.",
      "اكتب كل ما يقلقك على ورقة ثم رتّب الأولويات.",
      "قسّم المهام الكبيرة إلى أجزاء صغيرة يسهل إنجازها.",
      "خفّف من توقعاتك عن نفسك اليوم وركّز على أهم ٣ أشياء فقط.",
      "خذي استراحة قصيرة: تنفس عميق، كوب ماء، وتمرين تمدد بسيط.",
    ],
  ),
  Mood(
    title: "Sad",
    icon: "😔",
    color: const Color(0xFF7986CB),
    score: -1,
    quranVerse: "فَإِنَّ مَعَ الْعُسْرِ يُسْرًا * إِنَّ مَعَ الْعُسْرِ يُسْرًا.",
    tips: [
      "لا بأس أن تحزني، لكن لا تستسلمي للحزن طويلاً.",
      "افتحي قلبك بالدعاء بتفريج الكرب والاطمئنان.",
      "تجنبي العزلة التامة وتواصلي مع شخص تثقين به.",
      "استمعي إلى مقطع ديني أو كلمة قصيرة ترفع معنوياتك.",
      "اخرجي للمشي ولو 10 دقائق لتغيير جو الغرفة والمزاج.",
      "اكتبي مشاعرك على ورقة ثم اكتبي بجانبها ما تتمنين تغييره.",
    ],
  ),
  Mood(
    title: "Angry",
    icon: "😡",
    color: const Color.fromARGB(255, 175, 3, 0),
    score: -2,
    quranVerse: "وَالْكَاظِمِينَ الْغَيْظَ وَالْعَافِينَ عَنِ النَّاسِ.",
    tips: [
      "غيّري وضعيتك فوراً: إن كنتِ واقفة فاجلسي، وإن كنتِ جالسة فاضطجعي.",
      "استعيذي بالله من الشيطان، وخذي أنفاساً عميقة وبطيئة.",
      "توضئي فالغضب جمرة من الشيطان والماء يطفئها.",
      "ابتعدي عن سبب الغضب مؤقتاً حتى تهدئي ثم فكري بهدوء.",
      "لا تكتبي أو ترسلي رسائل وأنتِ غضبى، انتظري حتى تهدئي.",
      "اسألي نفسك: بعد يومين، هل هذا الموقف يستحق كل هذا الغضب؟",
    ],
  ),
];

Map<DateTime, Mood> savedMoods = {};

Future<void> saveMoodForToday(Mood mood) async {
  final sqlDb = SqlDb();
  final now = DateTime.now();
  final day = DateTime(now.year, now.month, now.day);
  final dateStr =
      '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

  final sql = '''
  INSERT OR REPLACE INTO "moods"
  ("date", "title", "icon", "color", "score")
  VALUES
  ('$dateStr', '${mood.title}', '${mood.icon}', ${mood.color.value}, ${mood.score})
  ''';

  await sqlDb.insertData(sql);
  savedMoods[day] = mood;
}

// lib/screens/calendar_screen.dart
import 'package:flutter/material.dart';
import '../data/mood_model.dart';
import '../data/mood_repository.dart';
import '../colors/app_colors.dart';
import '../utils/color_utils.dart';

class CalendarScreen extends StatefulWidget {
  final Mood? currentMood;

  const CalendarScreen({super.key, this.currentMood});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  bool _isLoading = true;

  String _weeklyStatus = '';
  int _goodCount = 0;
  int _mediumCount = 0;
  int _badCount = 0;
  int _totalCount = 0;

  final MoodRepository _repo = MoodRepository();

  Map<DateTime, Mood> savedMoods = {};

  @override
  void initState() {
    super.initState();
    _loadLast30Days();
  }

  Future<void> _loadLast30Days() async {
    final map = await _repo.getLast30DaysMoods();
    final status = await _repo.getThisWeekStatus();
    final stats = await _repo.getThisWeekStats();

    setState(() {
      savedMoods = map;
      _weeklyStatus = status;
      _goodCount = stats['good'] ?? 0;
      _mediumCount = stats['medium'] ?? 0;
      _badCount = stats['bad'] ?? 0;
      _totalCount = stats['total'] ?? 0;
      _isLoading = false;
    });
  }

  int get _weeklyScore {
    if (_totalCount == 0) return 0;
    final int weighted = (_goodCount * 2) + (_mediumCount * 1) + (_badCount * 0);
    //weighted = النقاط الفعلية للأسبوع)
    //اليوم الجيد: نقطتين (_goodCount * 2).
    //اليوم المتوسط: نقطة واحدة (_mediumCount * 1).
    //اليوم السيئ: صفر (_badCount * 0).
    final int maxWeighted = _totalCount * 2;// يمثل أعلى عدد نقاط ممكن لهذا الأسبوع.
    //_totalCount  إجمالي عدد الأيام اللي عندها تسجيل مزاج في هذا الأسبوع
    return ((weighted / maxWeighted) * 100).round();//النسبة المئوية 
  }

  @override
  Widget build(BuildContext context) {
    final Mood baseMood = widget.currentMood ?? 
        (savedMoods.isNotEmpty ? savedMoods.values.last : moodOptions[0]);
    final Color appBarColor = darken(baseMood.color, 0.25);//دالة تاخذ لون حسب المود و تخلي الاب بار و نافيقيشن اغمق بشوية

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Mood Calendar',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        backgroundColor: appBarColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        //خاصية في الاب بار تغير لون الايقونة وهي ايقونة الرجوع 
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                _buildWeeklyGaugeCard(),
                const SizedBox(height: 18),
                _buildCalendarCard(),
              ],
            ),
    );
  }

  
  Widget _buildWeeklyGaugeCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withOpacity(0.08),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: const [
              Icon(Icons.insights_outlined, color: Colors.blueGrey),
              SizedBox(width: 8),
              Text(
                'Weekly overview',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // السكور  
          Text(
            '${_weeklyScore}/100',//دالة تحسب السكور
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your weekly score',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          
          const SizedBox(height: 20),
          
          Text(
            _weeklyStatus.isNotEmpty
                ? _weeklyStatus
                : 'Keep tracking your mood to get a better summary.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          
          if (_totalCount > 0)
            Text(
              'Good days: $_goodCount • Neutral: $_mediumCount • Bad: $_badCount',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
              ),
            )
          else
            const Text(
              'No data for this week yet.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.black54,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCalendarCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.timeline_rounded, size: 20, color: Colors.black54),
              SizedBox(width: 6),
              Text(
                'Last 7 days timeline',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'A clean view of your moods day by day.',
            style: TextStyle(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 10),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 7,
            itemBuilder: (context, index) {
              final now = DateTime.now();
              final DateTime day = now.subtract(Duration(days: index));
              final DateTime key = DateTime(day.year, day.month, day.day);
              final Mood? mood = savedMoods[key];

              final bool isToday = day.year == now.year &&
                  day.month == now.month &&
                  day.day == now.day;

              return _DayTimelineItem(
                day: day,
                mood: mood,
                isToday: isToday,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DayTimelineItem extends StatelessWidget {
  final DateTime day;
  final Mood? mood;
  final bool isToday;

  const _DayTimelineItem({
    required this.day,
    required this.mood,
    required this.isToday,
  });

  String get _dayLabel {
    const weekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return weekdayNames[day.weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    final bool hasMood = mood != null;
    final Color color = hasMood ? mood!.color : Colors.grey.shade400;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: hasMood ? mood!.color.withOpacity(0.08) : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isToday ? Colors.black87 : Colors.grey.shade300,
          width: isToday ? 1.4 : 0.6,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withOpacity(0.18),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: hasMood
                  ? Text(
                      mood!.icon,
                      style: const TextStyle(fontSize: 20),
                    )
                  : const Icon(
                      Icons.circle_outlined,
                      size: 18,
                      color: Colors.grey,
                    ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '${day.day}/${day.month}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _dayLabel,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                    if (isToday) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Today',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  hasMood ? mood!.title : 'No entry for this day',
                  style: TextStyle(
                    fontSize: 13,
                    color: hasMood ? color : Colors.black54,
                    fontWeight: hasMood ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import '../data/mood_model.dart';
import '../data/mood_repository.dart';
import 'tips_screen.dart';
import '../utils/color_utils.dart';

class HomeScreen extends StatefulWidget {
  final Function(Mood)? onMoodChanged; // لتغيير لون البارات حسب المود
  final VoidCallback? onMoodSaved;     // لتحديث التقويم بعد Select

  const HomeScreen({
    super.key,
    this.onMoodChanged,
    this.onMoodSaved,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();
  final MoodRepository _repo = MoodRepository();

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
    // نرسل المود الحالي لـ MainNavigation ليغيّر AppBar + BottomNav فقط [web:597]
    widget.onMoodChanged?.call(moodOptions[index]);
  }

  void _showQuranicAlert(Mood selectedMood) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text(
              'Message for your heart',
              textAlign: TextAlign.center,
            ),
            content: Text(
              selectedMood.quranVerse,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            actionsAlignment: MainAxisAlignment.spaceBetween,
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text('Done'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.push(
                    context,
                    MaterialPageRoute( //يعطي تأثير انتقال سلس:
                      builder: (context) => TipsScreen(
                        moodTitle: selectedMood.title,
                        tipsList: selectedMood.tips,
                        moodColor: selectedMood.color,
                      ),
                    ),
                  );
                },
                child: const Text('Show tips'),
              ),
            ],
          ),
        );
      },
    );
  }

  // زر Select: يحفظ فقط ويحدّث التقويم، لا يغيّر الألوان
  //هذه الدالة تنفذ لما تضغطي على زر "حفظ المزاج"، 
  //تحفظ المود في قاعدة البيانات وتبلغ الشاشات الأخرى.
  void _onSelect() async {
    final Mood selectedMood = moodOptions[_currentIndex];
    //تأخذ المود الحالي من القائمة حسب الـ _currentIndex (الصفحة اللي واقفة عليها).
    //Mood = كلاس يحتوي على icon، color، title

    await _repo.saveMoodForToday(selectedMood); // حفظ مزاج اليوم في SQLite [web:522]

    widget.onMoodSaved?.call();  //?.call() تناديه لو موجود، عشان يعيد تحميل التقويم ويظهر المود الجديد فيه.

    _showQuranicAlert(selectedMood);
    //تظهر نافذة popup قرآنية خاصة بالمود المختار  ).
  }
  //_repo = كائن Repository يتعامل مع SQLite.
//saveMoodForToday تحفظ المود في جدول التقويم لليوم الحالي

  @override
  Widget build(BuildContext context) {
    final Color bgColor = moodOptions[_currentIndex].color;
    final Color appBarColor = darken(bgColor, 0.25);
    final Color moodButtonColor = darken(bgColor, 0.2);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: appBarColor, // نفس منطق الـ BottomNav في MainNavigation
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              Navigator.of(context).pushNamedAndRemoveUntil(
                '/login',
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        color: bgColor, // لون الخلفية يتغيّر مع المود
        child: SafeArea(
          top: false,
          child: PageView.builder( //ويدجت تعرض مجموعة صفحات يمكن السحب بينها (Swipe)، ونسخة builder تبني كل صفحة عند الحاجة حسب index.​
            controller: _pageController,//تربط الـ PageView بـ PageController اسمه _pageController باش تقدري تتحكمي فيه برمجياً لو تبي  (تمشي لصفحة معيّنة مثلًا)
            scrollDirection: Axis.vertical, //اتجاه السحب عموديا
            itemCount: moodOptions.length,//عدد الصفحات = عدد العناصر في قائمة moodOptions.(الموجودة في mood_model.dart)
            onPageChanged: _onPageChanged,//كل ما المستخدم يدير سكرول لصفحة جديدة ينادي على هذه الدالة اللي هي يحدث قيمة المتغير (_currentIndex = index.)  ,
            // تنادي widget.onMoodChanged?.call(moodOptions[index]); باش تغيّر لون الـ AppBar و BottomNav حسب المود الحالي.
            itemBuilder: (context, index) {//دالة تبني شكل الصفحة
              final mood = moodOptions[index];//تاخذ المود المناسب حسب الاندكس من الليست modOptions  متغير   
              //مثلًا لو index = 0 → mood = أول مود (Happy مثلًا)

              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),
                  const Text(
                    "How do you feel today?",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    mood.icon,
                    style: const TextStyle(fontSize: 120),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    mood.title,
                    style: const TextStyle(
                      fontSize: 24,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 30),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: SizedBox(
                      width: 220,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _onSelect,//ElevatedButton هو زر Select، وعند الضغط ينادي دالة _onSelect()
                        style: ElevatedButton.styleFrom(
                          backgroundColor: moodButtonColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text(
                          "Select",
                          style: TextStyle(
                            fontSize: 20,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

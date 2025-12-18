// lib/screens/main_navigation.dart
import 'package:flutter/material.dart';

import '../data/mood_model.dart';
import '../utils/color_utils.dart';
import 'calendar_screen.dart';
import 'home_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;


  Mood currentUiMood = moodOptions[0];


  int _calendarVersion = 0;

 
  void updateUiMood(Mood mood) {
    setState(() {
      currentUiMood = mood;
    
    });
  }


  void refreshCalendar() {
    setState(() {
      _calendarVersion++; 
    });
  }

  @override
  Widget build(BuildContext context) {
    final Color barColor = darken(currentUiMood.color, 0.25);

    final List<Widget> screens = [
      HomeScreen(
        onMoodChanged: updateUiMood,
        onMoodSaved: refreshCalendar,
      ),

     
      CalendarScreen(
        key: ValueKey('calendar_$_calendarVersion'),
        currentMood: currentUiMood,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month),
            label: "Calendar",
          ),
        ],
        backgroundColor: barColor,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
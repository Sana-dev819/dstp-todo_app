
import 'package:flutter/material.dart';
import 'colors.dart';
import 'profile_screen.dart';
import 'todo_screen.dart';
import 'model/user_model.dart';
import 'model/todo_model.dart';

class HomePageScreen extends StatefulWidget {
  const HomePageScreen({
    super.key,
    required this.user,
  });

  final User user;

  @override
  State<HomePageScreen> createState() => _HomePageScreenState();
}

class _HomePageScreenState extends State<HomePageScreen> {
  int _currentIndex = 0;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();

    _screens = [
      TodoScreen(
        userEmailKey: widget.user.email,
      ),
      ProfileScreen(
        user: widget.user,
      ),
    ];
  }

  void addTodo(Todo newTask) {
    setState(() {
      widget.user.userTodo.add(newTask);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,

      body: _screens[_currentIndex],

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: AppColors.appbarColor.withValues(alpha: 1),
              blurRadius: 50,
              spreadRadius: 0.2,
            ),
          ],

          border: const Border(
            top: BorderSide(
              color: AppColors.completedText,
            ),
          ),
        ),

        child: BottomNavigationBar(
          selectedFontSize: 17,
          unselectedFontSize: 14,
          iconSize: 28,
          currentIndex: _currentIndex,

          onTap: (value) {
            setState(() {
              _currentIndex = value;
            });
          },

          selectedItemColor: AppColors.fabColor,
          unselectedItemColor: AppColors.inputHintTextColor,
          backgroundColor: AppColors.bottomSheetBgColor,

          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'HOME',
            ),

            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'PROFILE',
            ),
          ],
        ),
      ),
    );
  }
}

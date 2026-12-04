import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'colors.dart';
import 'login_screen.dart';
import 'home_page_screen.dart';
import 'data/user_data.dart';
import 'constants/app_constants.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    checkUser();
  }

  Future<void> checkUser() async {
    await Future.delayed(const Duration(seconds: 4));

    final prefs = await SharedPreferences.getInstance();

    bool rememberMe =
        prefs.getBool(AppConstants.rememberMeFlag) ?? false;

    String savedEmail =
        prefs.getString(AppConstants.savedEmail) ?? '';

    String savedPassword =
        prefs.getString(AppConstants.savedPassword) ?? '';

    if (!mounted) return;

    if (rememberMe) {
      for (var user in users) {
        if (user.email == savedEmail &&
            user.password == savedPassword) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => HomePageScreen(user: user),
            ),
          );

          return;
        }
      }
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.task_alt,
                  color: AppColors.appbarColor,
                  size: 45,
                ),
                const SizedBox(width: 10),
                Text(
                  'DSTP-Todo',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryText,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(
              color: AppColors.appbarColor,
            ),
          ],
        ),
      ),
    );
  }
}
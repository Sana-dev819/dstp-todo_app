import 'package:flutter/material.dart';
import 'package:flutter_application_5/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'model/user_model.dart';
import 'colors.dart';
import 'constants/app_constants.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.user,
  });

  final User user;

  Future<void> logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(AppConstants.rememberMeFlag, false);
    await prefs.remove(AppConstants.savedEmail);
    await prefs.remove(AppConstants.savedPassword);

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,

      appBar: AppBar(
        backgroundColor: AppColors.appbarColor,
        centerTitle: true,
        elevation: 0,
        title: const Text(
          "Profile",
          style: TextStyle(
            color: AppColors.primaryText,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 15,
        ),

        child: Column(
          children: [

            CircleAvatar(
              radius: 40,
              backgroundColor: AppColors.fabColor,
              child: Text(
                () {
                  String name = user.name.trim();
                  List<String> myname = name.split(" ");

                  if (myname.length >= 2) {
                    return "${myname[0][0]}${myname[1][0]}";
                  }

                  return myname[0][0];
                }(),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryText,
                ),
              ),
            ),

            const SizedBox(height: 8),

            Text(
              user.name,
              style: const TextStyle(
                color: AppColors.primaryText,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 2),

            const Text(
              "Grade 8 • Section B",
              style: TextStyle(
                color: AppColors.secondaryText,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                // Quizzes Container

                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.taskCardBgColor,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.taskCardBorderColor,
                      ),
                    ),
                    child: const Column(
                      children: [
                        Text(
                          "12",
                          style: TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          "Quizzes",
                          style: TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.taskCardBgColor,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.taskCardBorderColor,
                      ),
                    ),
                    child: const Column(
                      children: [
                        Text(
                          "82%",
                          style: TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          "Avg score",
                          style: TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.taskCardBgColor,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.taskCardBorderColor,
                      ),
                    ),
                    child: const Column(
                      children: [
                        Text(
                          "#5",
                          style: TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          "Class rank",
                          style: TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.taskCardBgColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.taskCardBorderColor,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Email

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(
                        width: 65,
                        child: Text(
                          "Email:",
                          style: TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 14,
                          ),
                        ),
                      ),

                      Expanded(
                        child: Text(
                          user.email,
                          style: const TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 65,
                        child: Text(
                          "School:",
                          style: TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 14,
                          ),
                        ),
                      ),

                      Expanded(
                        child: Text(
                          "City Public School",
                          style: TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  const Row(
                    children: [
                      SizedBox(
                        width: 65,
                        child: Text(
                          "Joined:",
                          style: TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 14,
                          ),
                        ),
                      ),

                      Expanded(
                        child: Text(
                          "March 2026",
                          style: TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.taskCardBgColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.taskCardBorderColor,
                ),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Actions",
                    style: TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      const Icon(
                        Icons.notifications,
                        color: AppColors.secondaryText,
                        size: 20,
                      ),

                      const SizedBox(width: 12),

                      const Expanded(
                        child: Text(
                          "Notifications",
                          style: TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 15,
                          ),
                        ),
                      ),

                      const Icon(
                        Icons.chevron_right,
                        color: AppColors.secondaryText,
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  Row(
                    children: [
                      const Icon(
                        Icons.logout,
                        color: Colors.red,
                        size: 20,
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: TextButton(
                          onPressed: () {
                            logout(context);
                          },
                          child: const Text(
                            "Log out",
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';
import 'home_page_screen.dart';
import 'model/user_model.dart';
import 'data/user_data.dart';
import 'constants/app_constants.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();

  final TextEditingController passwordController = TextEditingController();

  final FocusNode emailFocus = FocusNode();
  final FocusNode passwordFocus = FocusNode();

  bool isProtected = true;
  bool isLoading = false;
  bool rememberMe = false;
  User? loggedInUser;

  @override
  void initState() {
    super.initState();
    loadRememberMe();
  }

  Future<void> loadRememberMe() async {
    final prefs = await SharedPreferences.getInstance();

    bool savedRememberMe = prefs.getBool(AppConstants.rememberMeFlag) ?? false;

    if (!mounted) return;

    setState(() {
      rememberMe = savedRememberMe;

      if (rememberMe) {
        emailController.text = prefs.getString(AppConstants.savedEmail) ?? '';
        passwordController.text = prefs.getString(AppConstants.savedPassword) ?? '';
      }
    });
  }

 Future<void> loginUser() async {
  setState(() {
    isLoading = true;
  });

  String email = emailController.text;
  String password = passwordController.text;

  User? userFound;

  for (var user in users) {
    if (user.email == email && user.password == password) {
      userFound = user;
      break;
    }
  }

  if (userFound == null) {
    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Invalid email or password'),
      ),
    );
    return;
  }

  final prefs = await SharedPreferences.getInstance();

  if (rememberMe) {
    await prefs.setBool(AppConstants.rememberMeFlag, true);
    await prefs.setString(AppConstants.savedEmail, email);
    await prefs.setString(AppConstants.savedPassword, password);
  } else {
    await prefs.setBool(AppConstants.rememberMeFlag, false);
    await prefs.remove(AppConstants.savedEmail);
    await prefs.remove(AppConstants.savedPassword);
  }

  if (!mounted) return;

  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (context) => HomePageScreen(user: userFound!),
    ),
  );
}

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    emailFocus.dispose();
    passwordFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            keyboardDismissBehavior:ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.symmetric(horizontal: 25, ),
            child: Column(mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 30),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.task_alt,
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

                const SizedBox(height: 48),

                Text(
                  'Welcome Back',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryText,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Sign in to continue your journey',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    color: AppColors.secondaryText,
                  ),
                ),

                const SizedBox(height: 55),

                TextField(
                  controller: emailController,
                  focusNode: emailFocus,
                  keyboardType: TextInputType.emailAddress,
                  style: GoogleFonts.poppins(
                    color: AppColors.primaryText,
                    fontSize: 13,
                  ),
                  cursorColor: AppColors.primaryText,
                  textInputAction: TextInputAction.next,
                  onSubmitted: (_) {
                    passwordFocus.requestFocus();
                  },
                  decoration: InputDecoration(
                    prefixIcon: const Icon(
                      Icons.mail_outline,
                    ),
                    hintText: 'Email Address',
                    hintStyle: GoogleFonts.poppins(
                      color: AppColors.secondaryText,
                      fontSize: 13,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: AppColors.taskCardBorderColor,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: AppColors.appbarColor,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                TextField(
                  controller: passwordController,
                  focusNode: passwordFocus,
                  obscureText: isProtected,
                  style: GoogleFonts.poppins(
                    color: AppColors.primaryText,
                    fontSize: 13,
                  ),
                  cursorColor: AppColors.primaryText,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) {
                    loginUser();
                  },
                  decoration: InputDecoration(
                    prefixIcon: const Icon(
                      Icons.lock_outline,
                    ),
                    hintText: 'Password',
                    hintStyle: GoogleFonts.poppins(
                      color: AppColors.secondaryText,
                      fontSize: 13,
                    ),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          isProtected = !isProtected;
                        });
                      },
                      icon: Icon(
                        isProtected
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: AppColors.taskCardBorderColor,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: AppColors.appbarColor,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        horizontalTitleGap: 0,
                        controlAffinity:ListTileControlAffinity.leading,
                        title: Text('Remember me',
                          style: GoogleFonts.acme(
                            color: AppColors.appbarColor,fontSize: 18,),
                        ),
                        value: rememberMe,activeColor: AppColors.appbarColor,
                        onChanged: (value) {
                          setState(() {
                            rememberMe = value ?? false;
                          });
                        },
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        print(
                          'Forgot Password clicked',
                        );
                      },
                      child: Text(
                        'Forgot Password?',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          color: AppColors.appbarColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 42),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : loginUser,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.appbarColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: isLoading? const CircularProgressIndicator(
                            color: Colors.white,
                          ): Text('Login',
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 18),

                Row( mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Don't have an account?",
                      style: GoogleFonts.poppins(
                        color: AppColors.secondaryText,
                        fontSize: 12,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        debugPrint('Sign Up clicked');
                      },
                      child: Text('Sign Up',
                        style: GoogleFonts.poppins(
                          color: AppColors.appbarColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
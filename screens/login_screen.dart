// lib/screens/login_screen.dart
import 'package:flutter/material.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import '../data/user_repository.dart';
import '../colors/app_colors.dart';
import '../widgets/primary_button.dart';
import '../widgets/auth_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // كائن للتعامل مع جدول users في قاعدة البيانات
  final UserRepository _userRepo = UserRepository();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose(); // تنظيف الذاكرة عند إغلاق الشاشة
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 247, 218, 240),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: ListView(
          children: [
            const SizedBox(height: 40),

            // الأيقونة الدائرية الوردية
            Center(
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.primaryPink.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.lock_outline,
                  color: AppColors.primaryPink,
                  size: 30,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // العنوان والنص الصغير
            const Center(
              child: Text(
                'Log In',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: 6),
            const Center(
              child: Text(
                'Welcome back, sign in to continue',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.black54,
                ),
              ),
            ),

            const SizedBox(height: 24),

            // كرت وردي فيه الحقول والزر
            Container(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 22),
              decoration: BoxDecoration(
                color: AppColors.primaryPink.withOpacity(0.15),
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12.withOpacity(0.06),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  AuthTextField(
                    controller: emailController,
                    label: 'Email',
                    hint: 'example@mail.com',
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 16),
                  AuthTextField(
                    controller: passwordController,
                    label: 'Password',
                    hint: '••••••••',
                    obscure: true,
                  ),
                  const SizedBox(height: 8),
                  const SizedBox(height: 6),
                  PrimaryButton(
                    text: 'Log in',
                    onPressed: _login,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // رابط الذهاب لصفحة التسجيل
            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, 'signup');
              },
              child: const Text(
                "Don't have an account? Sign up",
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.black54,
                ),
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Future<void> _login() async {
    // أسلوب الدكتورة: قراءة مباشرة من الكنترولرات بدون Form
    final email = emailController.text.trim();
    final pass = passwordController.text.trim();

    if (email.isEmpty || pass.isEmpty) {
      _showErrorDialog(
        title: 'Error',
        message: 'Please enter email and password.',
      );
      return;
    }

    final status = await _userRepo.loginWithStatus(email, pass);

    if (status == 1) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        '/main',
        (route) => false,
      );
    } else if (status == 0) {
      _showErrorDialog(
        title: 'Error',
        message: 'No user found for that email.',
      );
    } else if (status == 2) {
      _showErrorDialog(
        title: 'Error',
        message: 'Wrong password provided for that user.',
      );
    } else {
      _showErrorDialog(
        title: 'Error',
        message: 'Login failed. Please try again.',
      );
    }
  }

  void _showErrorDialog({required String title, required String message}) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      animType: AnimType.rightSlide,
      title: title,
      desc: message,
      btnOkOnPress: () {},
    ).show();
  }
}

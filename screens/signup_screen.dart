// lib/screens/signup_screen.dart
import 'package:flutter/material.dart';
import '../data/user_repository.dart';
import '../colors/app_colors.dart';
import '../widgets/primary_button.dart';
import '../widgets/auth_text_field.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  // كنترولرات لقراءة القيم (زي أسلوب الدكتورة)
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController emailController    = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // كائن للتعامل مع جدول users في قاعدة البيانات
  final UserRepository _userRepo = UserRepository();

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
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
                  Icons.person_add_alt_1_outlined,
                  color: AppColors.primaryPink,
                  size: 30,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // العنوان والنص الصغير
            const Center(
              child: Text(
                'Sign Up',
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
                'Create an account to start using the app',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.black54,
                ),
              ),
            ),

            const SizedBox(height: 24),

            // الكرت الأبيض فيه الحقول والزر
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
                    controller: usernameController,
                    label: 'Username',
                    hint: 'Enter your username',
                  ),
                  const SizedBox(height: 16),
                  AuthTextField(
                    controller: emailController,
                    label: 'Email',
                    hint: 'mail@website.com',
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 16),
                  AuthTextField(
                    controller: passwordController,
                    label: 'Password',
                    hint: 'Min. 8 characters',
                    obscure: true,
                  ),
                  const SizedBox(height: 12),
                  PrimaryButton(
                    text: 'Sign Up',
                    onPressed: _signUp,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // رابط الرجوع للّوجين
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                'Already have an account? Log in',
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

  Future<void> _signUp() async {
    // قراءة مباشرة من الكنترولرات (أسلوب الدكتورة)
    final username = usernameController.text.trim();
    final email    = emailController.text.trim();
    final pass     = passwordController.text.trim();

    // تشيك بسيط اختياري
    if (username.isEmpty || email.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }
    if (pass.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password must be at least 8 characters')),
      );
      return;
    }

    final ok = await _userRepo.registerUser(username, email, pass);

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account created successfully')),
      );
      Navigator.pop(context); // يرجع لشاشة اللوجين
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email already used')),
      );
    }
  }
}

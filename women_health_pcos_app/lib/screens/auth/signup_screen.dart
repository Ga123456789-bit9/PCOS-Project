import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../widgets/custom_input.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/social_button.dart';
import '../../utils/app_colors.dart';
import '../onboarding/onboarding_screen.dart';
import 'login_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool isPasswordVisible = false;
  bool isConfirmPasswordVisible = false;
  bool isLoading = false;

  Future<void> signup() async {
    if (!_formKey.currentState!.validate()) return;

    if (passwordController.text != confirmPasswordController.text) {
      showError("Passwords do not match");
      return;
    }

    setState(() => isLoading = true);

    try {
      final userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      await userCredential.user!
          .updateDisplayName(nameController.text.trim());

      await FirebaseFirestore.instance
          .collection('users')
          .doc(userCredential.user!.uid)
          .set({
            "name": nameController.text.trim(),
            "email": emailController.text.trim(),
            "isProfileComplete": false,
          });

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              OnboardingScreen(name: nameController.text.trim()),
        ),
      );
    } on FirebaseAuthException catch (e) {
      String message = "Signup failed";

      if (e.code == 'email-already-in-use') {
        message = "Email already exists";
      } else if (e.code == 'weak-password') {
        message = "Password must be at least 6 characters";
      } else if (e.code == 'invalid-email') {
        message = "Invalid email format";
      }

      showError(message);
    } catch (e) {
      showError("Something went wrong");
    }

    setState(() => isLoading = false);
  }

  void showError(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            children: [
              const SizedBox(height: 10),

              // 🔥 Progress
              Row(
                children: [
                  buildProgress(true),
                  buildProgress(false),
                  buildProgress(false),
                ],
              ),

              const SizedBox(height: 25),

              // 🔥 Logo
              Container(
                height: 80,
                width: 80,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: AppColors.gradient,
                  ),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: const Icon(Icons.show_chart,
                    color: Colors.white, size: 40),
              ),

              const SizedBox(height: 15),

              const Text(
                "Hormonal Health",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const Text("Companion",
                  style: TextStyle(color: Colors.grey)),

              const SizedBox(height: 25),

              // 🔥 CARD
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const Text(
                        "Create Account",
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                      ),

                      const SizedBox(height: 5),

                      const Text(
                        "Start your wellness journey today",
                        style: TextStyle(color: Colors.grey),
                      ),

                      const SizedBox(height: 20),

                      // 🔥 INPUTS (REUSABLE)
                      CustomInput(
                        hint: "Full Name",
                        controller: nameController,
                        icon: Icons.person,
                      ),

                      CustomInput(
                        hint: "Email Address",
                        controller: emailController,
                        icon: Icons.email,

                        // 🔥 ADD VALIDATION HERE
                        validator: (v) {
                          if (v == null || v.isEmpty) return "Enter email";

                          // Stronger email validation (not just @)
                          final emailRegex =
                              RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w]{2,4}$');

                          if (!emailRegex.hasMatch(v)) {
                            return "Invalid email format";
                          }

                          return null;
                        },
                      ),

                      CustomInput(
                        hint: "Password",
                        controller: passwordController,
                        icon: Icons.lock,
                        isPassword: true,
                        isVisible: isPasswordVisible,
                        toggle: () => setState(() =>
                            isPasswordVisible = !isPasswordVisible),

                        // ✅ ADD HERE
                        validator: (v) {
                          if (v == null || v.isEmpty) return "Enter password";
                          if (v.length < 8) return "Min 8 characters";
                          if (!RegExp(r'[A-Z]').hasMatch(v)) return "Add uppercase letter";
                          if (!RegExp(r'[0-9]').hasMatch(v)) return "Add a number";
                          return null;
                        },
                      ),

                      CustomInput(
                        hint: "Confirm Password",
                        controller: confirmPasswordController,
                        icon: Icons.lock,
                        isPassword: true,
                        isVisible: isConfirmPasswordVisible,
                        toggle: () => setState(() =>
                            isConfirmPasswordVisible =
                                !isConfirmPasswordVisible),
                      ),

                      const SizedBox(height: 20),

                      // 🔥 BUTTON (REUSABLE)
                      GradientButton(
                        text: "Create Account",
                        onTap: signup,
                        isLoading: isLoading,
                      ),

                      const SizedBox(height: 20),

                      Row(
                        children: const [
                          Expanded(child: Divider()),
                          Padding(
                            padding:
                                EdgeInsets.symmetric(horizontal: 10),
                            child: Text("OR SIGNUP WITH"),
                          ),
                          Expanded(child: Divider()),
                        ],
                      ),

                      const SizedBox(height: 15),

                      const SocialButton(
                          text: "Continue with Google",
                          icon: Icons.g_mobiledata),

                      const SizedBox(height: 10),

                      const SocialButton(
                          text: "Continue with Apple",
                          icon: Icons.apple),

                      const SizedBox(height: 20),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Already have an account? "),
                          GestureDetector(
                            onTap: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const LoginScreen(),
                                ),
                              );
                            },
                            child: const Text(
                              "Log In",
                              style: TextStyle(
                                color: Colors.purple,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildProgress(bool active) {
    return Expanded(
      child: Container(
        height: 4,
        margin: const EdgeInsets.symmetric(horizontal: 3),
        decoration: BoxDecoration(
          color: active ? Colors.pink : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:enc/app/widgets/auth_header.dart';
import 'package:enc/app/widgets/auth_switch.dart';
import 'package:enc/app/widgets/auth_text_field.dart';
import 'package:enc/app/widgets/auth_button.dart';
import 'package:enc/app/widgets/auth_footer.dart';
import 'signup_controller.dart';

class SignupScreen extends StatefulWidget {
  SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  late final SignupController controller;
  final usernameController = TextEditingController();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final mobileController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    controller = Get.find<SignupController>();
  }

  @override
  void dispose() {
    usernameController.dispose();
    nameController.dispose();
    emailController.dispose();
    mobileController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 40),
              
              // Header
              const AuthHeader(
                title: 'Get Started Now',
                subtitle: 'Create an account to explore our application',
              ),
              
              const SizedBox(height: 32),
              
              // Auth Switch
              AuthSwitch(
                isLogin: false,
                onLoginTap: controller.goToLogin,
                onSignupTap: () {},
              ),
              
              const SizedBox(height: 40),
              
              // Username Field
              AuthTextField(
                controller: usernameController,
                hint: 'Username',
                icon: Icons.person_outline,
              ),
              
              const SizedBox(height: 16),
              
              // Full Name Field
              AuthTextField(
                controller: nameController,
                hint: 'Full Name',
                icon: Icons.badge_outlined,
              ),
              
              const SizedBox(height: 16),
              
              // Email Field
              AuthTextField(
                controller: emailController,
                hint: 'Email',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              
              const SizedBox(height: 16),
              
              // Mobile Number Field
              AuthTextField(
                controller: mobileController,
                hint: 'Mobile Number',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
              ),
              
              const SizedBox(height: 16),
              
              // Password Field
              Obx(
                () => AuthTextField(
                  controller: passwordController,
                  hint: 'Password',
                  icon: Icons.lock_outline,
                  obscureText: controller.obscurePassword.value,
                  suffix: IconButton(
                    onPressed: controller.togglePasswordVisibility,
                    icon: Icon(
                      controller.obscurePassword.value
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: Colors.grey,
                      size: 22,
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Sign Up Button
              Obx(
                () => AuthButton(
                  text: 'Sign Up',
                  onPressed: () {
                    controller.signup(
                      username: usernameController.text,
                      name: nameController.text,
                      email: emailController.text,
                      mobile: mobileController.text,
                      password: passwordController.text,
                    );
                  },
                  isLoading: controller.isLoading.value,
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Footer
              AuthFooter(
                text: 'Already have an account? ',
                actionText: 'Login',
                onActionTap: controller.goToLogin,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

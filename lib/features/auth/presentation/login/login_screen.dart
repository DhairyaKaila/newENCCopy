import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:enc/app/widgets/auth_header.dart';
import 'package:enc/app/widgets/auth_switch.dart';
import 'package:enc/app/widgets/auth_text_field.dart';
import 'package:enc/app/widgets/auth_button.dart';
import 'package:enc/app/widgets/auth_footer.dart';
import 'login_controller.dart';

class LoginScreen extends StatefulWidget {
  LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final LoginController controller;
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    controller = Get.find<LoginController>();
  }

  @override
  void dispose() {
    usernameController.dispose();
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
                title: 'Welcome Back',
                subtitle: 'Sign in to continue to your account',
              ),
              
              const SizedBox(height: 32),
              
              // Auth Switch
              AuthSwitch(
                isLogin: true,
                onLoginTap: () {},
                onSignupTap: controller.goToSignup,
              ),
              
              const SizedBox(height: 40),
              
              // Username Field
              AuthTextField(
                controller: usernameController,
                hint: 'Username',
                icon: Icons.person_outline,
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
              
              // Login Button
              Obx(
                () => AuthButton(
                  text: 'Login',
                  onPressed: () {
                    controller.login(
                      username: usernameController.text,
                      password: passwordController.text,
                    );
                  },
                  isLoading: controller.isLoading.value,
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Footer
              AuthFooter(
                text: "Don't have an account? ",
                actionText: 'Sign Up',
                onActionTap: controller.goToSignup,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

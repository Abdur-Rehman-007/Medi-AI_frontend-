import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../services/auth_service.dart';
import '../../../routes/app_routes.dart';

class LoginController extends GetxController {
  final _authService = Get.find<AuthService>();

  final formKey = GlobalKey<FormState>();
  
  // Controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // Observables
  final RxBool showPassword = false.obs;
  final RxBool isLoading = false.obs;
  final RxBool rememberMe = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadSavedCredentials();
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  Future<void> _loadSavedCredentials() async {
    // Load saved email if remember me was checked
    // You can implement this with SharedPreferences
  }

  void togglePasswordVisibility() {
    showPassword.value = !showPassword.value;
  }

  void toggleRememberMe() {
    rememberMe.value = !rememberMe.value;
  }

  Future<void> handleLogin() async {
    if (!formKey.currentState!.validate()) return;

    isLoading.value = true;

    try {
      final response = await _authService.login(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      if (response.success && response.data != null) {
        Get.snackbar(
          'Success',
          'Welcome back!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        // Check user role and navigate to respective dashboard
        final user = _authService.currentUser.value;
        if (user != null) {
          if (user.isStudent) {
            Get.offAllNamed(AppRoutes.studentDashboard);
          } else if (user.isFaculty) {
            Get.offAllNamed(AppRoutes.facultyDashboard);
          } else if (user.isDoctor) {
            Get.offAllNamed(AppRoutes.doctorDashboard);
          } else if (user.isAdmin) {
            Get.offAllNamed(AppRoutes.adminDashboard);
          } else {
            // Default to student dashboard
            Get.offAllNamed(AppRoutes.studentDashboard);
          }
        }
      } else {
        // Check if error is due to unverified email
        if (response.message.toLowerCase().contains('verify') || 
            response.message.toLowerCase().contains('verification') ||
            response.message.toLowerCase().contains('not verified')) {
          Get.dialog(
            AlertDialog(
              title: const Text('Email Not Verified'),
              content: const Text(
                'Your email is not verified yet. Would you like to verify it now? We will send a new OTP to your email.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Get.back(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Get.back();
                    // Navigate to OTP screen with email
                    Get.toNamed(
                      AppRoutes.otpVerification,
                      arguments: {'email': emailController.text.trim()},
                    );
                  },
                  child: const Text('Verify Now'),
                ),
              ],
            ),
          );
        } else {
          Get.snackbar(
            'Error',
            response.message,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void goToRegister() {
    Get.toNamed(AppRoutes.registerEmail);
  }

  void forgotPassword() {
    Get.toNamed(AppRoutes.forgotPassword);
  }
}

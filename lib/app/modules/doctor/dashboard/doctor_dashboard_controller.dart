import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/user.dart';
import '../../../data/models/appointment.dart';
import '../../../services/auth_service.dart';
import '../../../services/api_service.dart';
import '../../../routes/app_routes.dart';

class DoctorDashboardController extends GetxController {
  final _authService = Get.find<AuthService>();
  final _apiService = Get.find<ApiService>();

  final Rx<User?> currentUser = Rx<User?>(null);
  final RxList<Appointment> todayAppointments = <Appointment>[].obs;
  final RxList<Appointment> upcomingAppointments = <Appointment>[].obs;
  final RxBool isLoading = false.obs;

  // Statistics
  final RxInt totalPatientsToday = 0.obs;
  final RxInt completedToday = 0.obs;
  final RxInt pendingToday = 0.obs;
  final RxInt totalPatients = 0.obs;

  @override
  void onInit() {
    super.onInit();
    loadDashboardData();
  }

  Future<void> loadDashboardData() async {
    isLoading.value = true;
    try {
      currentUser.value = await _authService.getCurrentUser();
      await Future.wait([
        loadTodayAppointments(),
        loadUpcomingAppointments(),
        loadStatistics(),
      ]);
    } catch (e) {
      print('Error loading dashboard: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadTodayAppointments() async {
    try {
      final response = await _apiService.get('/Doctor/appointments/today');
      if (response.success && response.data != null) {
        todayAppointments.value = (response.data as List)
            .map((json) => Appointment.fromJson(json))
            .toList();
        
        // Calculate today's statistics
        totalPatientsToday.value = todayAppointments.length;
        completedToday.value = todayAppointments
            .where((apt) => apt.status.toLowerCase() == 'completed')
            .length;
        pendingToday.value = todayAppointments
            .where((apt) => apt.status.toLowerCase() == 'scheduled')
            .length;
      }
    } catch (e) {
      print('Error loading today appointments: $e');
    }
  }

  Future<void> loadUpcomingAppointments() async {
    try {
      final response = await _apiService.get('/Doctor/appointments/upcoming');
      if (response.success && response.data != null) {
        upcomingAppointments.value = (response.data as List)
            .map((json) => Appointment.fromJson(json))
            .toList();
      }
    } catch (e) {
      print('Error loading upcoming appointments: $e');
    }
  }

  Future<void> loadStatistics() async {
    try {
      final response = await _apiService.get('/Doctor/statistics');
      if (response.success && response.data != null) {
        totalPatients.value = response.data['totalPatients'] ?? 0;
      }
    } catch (e) {
      print('Error loading statistics: $e');
    }
  }

  Future<void> refresh() async {
    await loadDashboardData();
  }

  void viewAppointment(Appointment appointment) {
    Get.toNamed(
      AppRoutes.appointmentDetail,
      arguments: {'appointment': appointment},
    );
  }

  void viewAllAppointments() {
    Get.toNamed(AppRoutes.myAppointments);
  }

  void viewPatients() {
    Get.toNamed(AppRoutes.patients);
  }

  void viewSchedule() {
    Get.toNamed(AppRoutes.schedule);
  }

  void viewProfile() {
    Get.toNamed(AppRoutes.profile);
  }

  Future<void> logout() async {
    await _authService.logout();
    Get.offAllNamed(AppRoutes.login);
  }

  String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'scheduled':
        return const Color(0xFF2196F3); // Blue
      case 'completed':
        return const Color(0xFF4CAF50); // Green
      case 'cancelled':
        return const Color(0xFFF44336); // Red
      case 'in_progress':
        return const Color(0xFFFF9800); // Orange
      default:
        return const Color(0xFF9E9E9E); // Grey
    }
  }

  String getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'scheduled':
        return 'Scheduled';
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      case 'in_progress':
        return 'In Progress';
      default:
        return status;
    }
  }
}

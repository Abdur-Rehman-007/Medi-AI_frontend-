import 'package:get/get.dart';
import '../../../data/models/user.dart';
import '../../../data/models/appointment.dart';
import '../../../services/auth_service.dart';
import '../../../services/api_service.dart';
import '../../../routes/app_routes.dart';

class FacultyDashboardController extends GetxController {
  final _authService = Get.find<AuthService>();
  final _apiService = Get.find<ApiService>();

  final Rx<User?> currentUser = Rx<User?>(null);
  final RxList<Appointment> upcomingAppointments = <Appointment>[].obs;
  final RxBool isLoading = false.obs;

  // Statistics
  final RxInt totalAppointments = 0.obs;
  final RxInt completedAppointments = 0.obs;
  final RxInt upcomingCount = 0.obs;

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
        loadAppointments(),
        loadStatistics(),
      ]);
    } catch (e) {
      print('Error loading dashboard: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadAppointments() async {
    try {
      final response = await _apiService.get('/Faculty/appointments');
      if (response.success && response.data != null) {
        upcomingAppointments.value = (response.data as List)
            .map((json) => Appointment.fromJson(json))
            .toList();
        upcomingCount.value = upcomingAppointments.length;
      }
    } catch (e) {
      print('Error loading appointments: $e');
    }
  }

  Future<void> loadStatistics() async {
    try {
      final response = await _apiService.get('/Faculty/statistics');
      if (response.success && response.data != null) {
        totalAppointments.value = response.data['totalAppointments'] ?? 0;
        completedAppointments.value = response.data['completedAppointments'] ?? 0;
      }
    } catch (e) {
      print('Error loading statistics: $e');
    }
  }

  Future<void> refresh() async {
    await loadDashboardData();
  }

  void bookAppointment() {
    Get.toNamed(AppRoutes.bookAppointment);
  }

  void viewAppointments() {
    Get.toNamed(AppRoutes.myAppointments);
  }

  void viewHealthTips() {
    Get.toNamed(AppRoutes.healthTips);
  }

  void aiSymptomChecker() {
    Get.toNamed(AppRoutes.aiSymptomChecker);
  }

  void medicineReminders() {
    Get.toNamed(AppRoutes.medicineReminders);
  }

  void viewProfile() {
    Get.toNamed(AppRoutes.profile);
  }

  void viewAppointment(Appointment appointment) {
    // Navigate to appointment detail
    Get.snackbar('Appointment', 'Viewing appointment details');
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
}

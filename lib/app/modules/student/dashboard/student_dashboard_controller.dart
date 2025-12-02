import 'package:get/get.dart';
import '../../../services/auth_service.dart';
import '../../../services/api_service.dart';
import '../../../data/models/appointment.dart';
import '../../../data/models/user.dart';
import '../../../routes/app_routes.dart';

class StudentDashboardController extends GetxController {
  final _authService = Get.find<AuthService>();
  final _apiService = Get.find<ApiService>();

  final RxBool isLoading = false.obs;
  final RxList<Appointment> upcomingAppointments = <Appointment>[].obs;
  final Rx<User?> currentUser = Rx<User?>(null);

  @override
  void onInit() {
    super.onInit();
    currentUser.value = _authService.currentUser.value;
    loadDashboardData();
  }

  Future<void> loadDashboardData() async {
    isLoading.value = true;
    try {
      await Future.wait([
        _loadUpcomingAppointments(),
      ]);
    } catch (e) {
      Get.snackbar('Error', 'Failed to load dashboard data');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadUpcomingAppointments() async {
    try {
      final response = await _apiService.get(
        '/Appointments/student/${currentUser.value?.id}/upcoming',
      );
      if (response.success && response.data != null) {
        upcomingAppointments.value = (response.data as List)
            .map((json) => Appointment.fromJson(json))
            .toList();
      }
    } catch (e) {
      print('Error loading appointments: $e');
    }
  }

  void goToBookAppointment() {
    Get.toNamed(AppRoutes.bookAppointment);
  }

  void goToMyAppointments() {
    Get.toNamed(AppRoutes.myAppointments);
  }

  void goToAIChecker() {
    Get.toNamed(AppRoutes.aiSymptomChecker);
  }

  void goToMedicineReminders() {
    Get.toNamed(AppRoutes.medicineReminders);
  }

  void goToHealthTips() {
    Get.toNamed(AppRoutes.healthTips);
  }

  void goToProfile() {
    Get.toNamed(AppRoutes.profile);
  }

  Future<void> logout() async {
    await _authService.logout();
    Get.offAllNamed(AppRoutes.login);
  }

  Future<void> refresh() async {
    await loadDashboardData();
  }
}

import 'package:get/get.dart';
import '../data/models/user.dart';
import '../data/models/api_response.dart';
import '../../config/app_config.dart';
import 'api_service.dart';
import 'storage_service.dart';

class AuthService extends GetxService {
  final _apiService = Get.find<ApiService>();
  final _storageService = Get.find<StorageService>();

  final Rx<User?> currentUser = Rx<User?>(null);
  final RxBool isAuthenticated = false.obs;

  Future<AuthService> init() async {
    await _loadUser();
    return this;
  }

  Future<void> _loadUser() async {
    final user = await _storageService.getUser();
    if (user != null) {
      currentUser.value = user;
      isAuthenticated.value = true;
    }
  }

  // Register
  Future<ApiResponse<Map<String, dynamic>>> register({
    required String email,
    required String password,
    required String name,
    required String role,
    String? department,
    String? cmsId,
    String? phoneNumber,
    String? dateOfBirth,
    String? gender,
    String? address,
  }) async {
    final requestData = {
      'email': email,
      'password': password,
      'fullName': name,
      'role': role,
      'department': department,
      'registrationNumber': cmsId,
      'phoneNumber': phoneNumber,
      'dateOfBirth': dateOfBirth,
      'gender': gender,
      'address': address,
    };
    
    print('📤 Sending registration data to backend:');
    print('   Email: $email');
    print('   Role: $role');
    print('   Department: $department');
    print('   CMS ID (registrationNumber): $cmsId');
    print('   Phone: $phoneNumber');
    print('   DOB: $dateOfBirth');
    print('   Gender: $gender');
    
    final response = await _apiService.post<Map<String, dynamic>>(
      '/Auth/register',
      data: requestData,
      fromJson: (json) => json as Map<String, dynamic>,
    );

    return response;
  }

  // Send OTP
  Future<ApiResponse<dynamic>> sendOtp(String email) async {
    return await _apiService.post(
      '/Auth/send-otp',
      data: {'email': email},
    );
  }

  // Verify OTP
  Future<ApiResponse<Map<String, dynamic>>> verifyOtp({
    required String email,
    required String otp,
  }) async {
    final response = await _apiService.post<Map<String, dynamic>>(
      '/Auth/verify-otp',
      data: {
        'email': email,
        'otp': otp,
      },
      fromJson: (json) => json as Map<String, dynamic>,
    );

    if (response.success && response.data != null) {
      await _saveAuthData(response.data!);
    }

    return response;
  }

  // Login
  Future<ApiResponse<Map<String, dynamic>>> login({
    required String email,
    required String password,
  }) async {
    // Check if using real backend or mock data
    if (!AppConfig.useRealBackend) {
      // Mock authentication for testing
      final mockResponse = _getMockLoginResponse(email, password);
      if (mockResponse != null) {
        await _saveAuthData(mockResponse);
        return ApiResponse(
          success: true,
          message: 'Login successful',
          data: mockResponse,
        );
      }
    }

    // Real API call to backend
    final response = await _apiService.post<Map<String, dynamic>>(
      '/Auth/login',
      data: {
        'email': email,
        'password': password,
      },
      fromJson: (json) => json as Map<String, dynamic>,
    );

    if (response.success && response.data != null) {
      await _saveAuthData(response.data!);
    }

    return response;
  }

  // Mock login for testing (remove when backend is ready)
  Map<String, dynamic>? _getMockLoginResponse(String email, String password) {
    final testAccounts = {
      'student@buitms.edu.pk': {
        'password': '123456',
        'role': 'Student',
        'name': 'Ahmed Ali',
        'department': 'Computer Science',
        'cmsId': '12345',
      },
      'faculty@buitms.edu.pk': {
        'password': '123456',
        'role': 'Faculty',
        'name': 'Dr. Sarah Khan',
        'department': 'Software Engineering',
        'cmsId': '23456',
      },
      'doctor@buitms.edu.pk': {
        'password': '123456',
        'role': 'Doctor',
        'name': 'Dr. Hassan Mahmood',
        'department': 'General Medicine',
        'cmsId': '34567',
      },
      'admin@buitms.edu.pk': {
        'password': '123456',
        'role': 'Admin',
        'name': 'Admin User',
        'department': 'Administration',
        'cmsId': '45678',
      },
    };

    final account = testAccounts[email.toLowerCase()];
    if (account != null && account['password'] == password) {
      return {
        'accessToken': 'mock_token_${DateTime.now().millisecondsSinceEpoch}',
        'refreshToken': 'mock_refresh_token',
        'user': {
          'id': email.split('@')[0],
          'email': email,
          'name': account['name'],
          'role': account['role'],
          'department': account['department'],
          'emailVerified': true,
          'phone': '+92 300 1234567',
          'cmsId': account['cmsId'],
        },
      };
    }
    return null;
  }

  // Save auth data
  Future<void> _saveAuthData(Map<String, dynamic> data) async {
    // Handle backend response format: {token, userId, role}
    if (data.containsKey('token')) {
      await _storageService.saveAccessToken(data['token']);
    }
    // Also support old format for backward compatibility
    if (data.containsKey('accessToken')) {
      await _storageService.saveAccessToken(data['accessToken']);
    }
    if (data.containsKey('refreshToken')) {
      await _storageService.saveRefreshToken(data['refreshToken']);
    }
    
    // Handle backend user data
    if (data.containsKey('userId') && data.containsKey('role')) {
      // Create user from backend response
      final user = User(
        id: data['userId'],
        email: data['email'] ?? '',
        name: data['fullName'] ?? data['name'] ?? '',
        role: data['role'],
        department: data['department'],
        emailVerified: data['emailVerified'] ?? false,
        cmsId: data['registrationNumber'] ?? data['cmsId'],
        phone: data['phoneNumber'] ?? data['phone'],
      );
      await _storageService.saveUser(user);
      currentUser.value = user;
      isAuthenticated.value = true;
    }
    // Also support old format
    else if (data.containsKey('user')) {
      final user = User.fromJson(data['user']);
      await _storageService.saveUser(user);
      currentUser.value = user;
      isAuthenticated.value = true;
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await _apiService.post('/Auth/logout');
    } catch (e) {
      // Continue with logout even if API call fails
    }

    await _storageService.clearAuthData();
    currentUser.value = null;
    isAuthenticated.value = false;
    Get.offAllNamed('/login');
  }

  // Get current user from API
  Future<User?> getCurrentUser() async {
    // Return cached user if available
    if (currentUser.value != null) {
      return currentUser.value;
    }

    // Try to load from storage
    final storedUser = await _storageService.getUser();
    if (storedUser != null) {
      currentUser.value = storedUser;
      return storedUser;
    }

    // Try to fetch from API (when backend is available)
    try {
      final response = await _apiService.get<User>(
        '/Users/me',
        fromJson: (json) => User.fromJson(json),
      );

      if (response.success && response.data != null) {
        await _storageService.saveUser(response.data!);
        currentUser.value = response.data;
        return response.data;
      }
    } catch (e) {
      // API not available, return stored user
    }

    return currentUser.value;
  }

  // Update profile
  Future<ApiResponse<User>> updateProfile({
    String? name,
    String? phone,
    String? department,
  }) async {
    final response = await _apiService.put<User>(
      '/Users/${currentUser.value?.id}',
      data: {
        'name': name,
        'phone': phone,
        'department': department,
      },
      fromJson: (json) => User.fromJson(json),
    );

    if (response.success && response.data != null) {
      await _storageService.saveUser(response.data!);
      currentUser.value = response.data;
    }

    return response;
  }

  // Forgot Password
  Future<ApiResponse<void>> forgotPassword({
    required String email,
  }) async {
    return await _apiService.post<void>(
      '/Auth/forgot-password',
      data: {
        'email': email,
      },
      fromJson: (_) => null,
    );
  }

  // Reset Password
  Future<ApiResponse<void>> resetPassword({
    required String email,
    required String token,
    required String newPassword,
  }) async {
    return await _apiService.post<void>(
      '/Auth/reset-password',
      data: {
        'email': email,
        'token': token,
        'newPassword': newPassword,
      },
      fromJson: (_) => null,
    );
  }

  bool get isStudent => currentUser.value?.isStudent ?? false;
  bool get isDoctor => currentUser.value?.isDoctor ?? false;
  bool get isAdmin => currentUser.value?.isAdmin ?? false;
}

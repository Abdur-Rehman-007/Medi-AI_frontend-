# 🚀 FLUTTER-BACKEND INTEGRATION GUIDE

**Date:** December 2, 2025  
**Backend URL:** `https://localhost:7102`  
**Status:** ✅ Ready to Integrate

---

## 📋 **QUICK START CHECKLIST**

### **Before You Start:**
- [ ] Backend is running (`https://localhost:7102`)
- [ ] Swagger UI accessible (`https://localhost:7102/swagger`)
- [ ] MySQL database connected
- [ ] Test user created in database

### **Configuration:**
- [x] ✅ `AppConfig.baseUrl` updated to `https://localhost:7102/api`
- [ ] ⏳ Install required packages (if not already)
- [ ] ⏳ Test network connectivity
- [ ] ⏳ Handle SSL certificate (localhost)

---

## 🔧 **STEP 1: HANDLE LOCALHOST SSL CERTIFICATE**

### **For Android (Development):**

Add to `android/app/src/main/AndroidManifest.xml`:
```xml
<application
    android:usesCleartextTraffic="true">
```

### **For iOS (Development):**

Add to `ios/Runner/Info.plist`:
```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsLocalNetworking</key>
    <true/>
</dict>
```

### **For Web (Development):**

Chrome: Run with flag
```bash
flutter run -d chrome --web-browser-flag "--disable-web-security"
```

---

## 📦 **STEP 2: VERIFY PACKAGES**

Check `pubspec.yaml` has these packages:
```yaml
dependencies:
  dio: ^5.4.0              # ✅ Already installed
  get: ^4.6.6              # ✅ Already installed
  hive_flutter: ^1.1.0     # ✅ Already installed
  intl: ^0.19.0            # ✅ Already installed
  logger: ^2.0.2+1         # ✅ Already installed
```

If any missing, run:
```bash
flutter pub get
```

---

## 🎯 **STEP 3: TEST BACKEND CONNECTION**

### **Test 1: Health Check**

Open browser: `https://localhost:7102`

Expected: "Medi-AI API is running"

---

### **Test 2: Test Login (Postman/Browser)**

```http
POST https://localhost:7102/api/Auth/login
Content-Type: application/json

{
  "email": "student@buitms.edu.pk",
  "password": "123456"
}
```

Expected Response:
```json
{
  "success": true,
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "userId": 1,
    "role": "Student"
  }
}
```

✅ If you get a token, backend is working!

---

## 🔐 **STEP 4: UPDATE AUTH SERVICE**

Your `AuthService` already has the structure. Now update it to match backend format:

### **Update Register Method:**

File: `lib/app/services/auth_service.dart`

```dart
Future<ApiResponse<Map<String, dynamic>>> register({
  required String email,
  required String password,
  required String fullName,
  required String role,
  String? department,
  String? registrationNumber,
  String? phoneNumber,
}) async {
  final response = await _apiService.post<Map<String, dynamic>>(
    '/Auth/register',
    data: {
      'email': email,
      'password': password,
      'fullName': fullName,  // Backend expects 'fullName', not 'name'
      'role': role,
      'department': department,
      'registrationNumber': registrationNumber,  // Backend field
      'phoneNumber': phoneNumber,
    },
    fromJson: (json) => json as Map<String, dynamic>,
  );

  return response;
}
```

### **Update Login Method:**

```dart
Future<ApiResponse<Map<String, dynamic>>> login({
  required String email,
  required String password,
}) async {
  final response = await _apiService.post<Map<String, dynamic>>(
    '/Auth/login',
    data: {
      'email': email,
      'password': password,
    },
    fromJson: (json) => json as Map<String, dynamic>,
  );

  if (response.success && response.data != null) {
    // Save token
    await _storageService.saveToken(response.data!['token']);
    
    // Save user data
    final user = User(
      id: response.data!['userId'],
      email: response.data!['email'],
      name: response.data!['fullName'],
      role: response.data!['role'],
    );
    await _storageService.saveUser(user);
    
    currentUser.value = user;
    isAuthenticated.value = true;
  }

  return response;
}
```

---

## 🧪 **STEP 5: TEST AUTHENTICATION FLOW**

### **Test Scenario 1: Login with Existing User**

1. Run your Flutter app
2. Go to Login screen
3. Enter:
   ```
   Email: student@buitms.edu.pk
   Password: 123456
   ```
4. Click Login

**Expected:**
- ✅ API call to `POST /api/Auth/login`
- ✅ Token received
- ✅ Navigate to Student Dashboard

**Debug if fails:**
```dart
// Add to login controller
print('Request: $email');
print('Response: ${response.data}');
print('Error: ${response.errors}');
```

---

### **Test Scenario 2: Register New User**

1. Go to Register screen
2. Enter details
3. Click Register

**Expected:**
- ✅ API call to `POST /api/Auth/register`
- ✅ userId received
- ✅ Show OTP verification screen

**Check console for OTP:**
```
Backend console output:
[EmailService] OTP for user 5: 123456
```

---

## 📅 **STEP 6: INTEGRATE DOCTORS API**

### **Create Doctors Service:**

File: `lib/app/services/doctors_service.dart`

```dart
import 'package:get/get.dart';
import '../data/models/api_response.dart';
import 'api_service.dart';

class DoctorsService extends GetxService {
  final _apiService = Get.find<ApiService>();

  // Get all doctors with filters
  Future<ApiResponse<List<Map<String, dynamic>>>> getDoctors({
    String? specialization,
    bool? isAvailable,
    double? minRating,
  }) async {
    final queryParams = <String, dynamic>{};
    if (specialization != null) queryParams['specialization'] = specialization;
    if (isAvailable != null) queryParams['isAvailable'] = isAvailable;
    if (minRating != null) queryParams['minRating'] = minRating;

    return await _apiService.get<List<Map<String, dynamic>>>(
      '/Doctors',
      queryParameters: queryParams,
      fromJson: (json) => (json as List).cast<Map<String, dynamic>>(),
    );
  }

  // Get doctor details
  Future<ApiResponse<Map<String, dynamic>>> getDoctorDetails(int id) async {
    return await _apiService.get<Map<String, dynamic>>(
      '/Doctors/$id',
      fromJson: (json) => json as Map<String, dynamic>,
    );
  }

  // Get available doctors
  Future<ApiResponse<List<Map<String, dynamic>>>> getAvailableDoctors({
    String? specialization,
    String? date,
  }) async {
    final queryParams = <String, dynamic>{};
    if (specialization != null) queryParams['specialization'] = specialization;
    if (date != null) queryParams['date'] = date;

    return await _apiService.get<List<Map<String, dynamic>>>(
      '/Doctors/available',
      queryParameters: queryParams,
      fromJson: (json) => (json as List).cast<Map<String, dynamic>>(),
    );
  }

  // Get specializations
  Future<ApiResponse<List<String>>> getSpecializations() async {
    return await _apiService.get<List<String>>(
      '/Doctors/specializations',
      fromJson: (json) => (json as List).cast<String>(),
    );
  }
}
```

### **Register Service:**

File: `lib/main.dart`

```dart
Future<void> initServices() async {
  Get.put(await StorageService().init());
  Get.put(await ApiService().init());
  Get.put(await AuthService().init());
  Get.put(DoctorsService());  // Add this
}
```

---

## 📝 **STEP 7: UPDATE BOOK APPOINTMENT SCREEN**

File: `lib/app/modules/student/book_appointment/book_appointment_screen.dart`

Replace mock doctors with real API call:

```dart
class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  final _doctorsService = Get.find<DoctorsService>();
  List<Map<String, dynamic>> doctors = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDoctors();
  }

  Future<void> _loadDoctors() async {
    setState(() => isLoading = true);
    
    final response = await _doctorsService.getDoctors();
    
    if (response.success && response.data != null) {
      setState(() {
        doctors = response.data!;
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
      Get.snackbar(
        'Error',
        'Failed to load doctors',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // Rest of your code...
}
```

---

## 💊 **STEP 8: INTEGRATE MEDICINE REMINDERS**

### **Create Reminders Service:**

File: `lib/app/services/reminders_service.dart`

```dart
import 'package:get/get.dart';
import '../data/models/api_response.dart';
import 'api_service.dart';

class RemindersService extends GetxService {
  final _apiService = Get.find<ApiService>();

  // Create reminder
  Future<ApiResponse<Map<String, dynamic>>> createReminder({
    required String medicineName,
    required String dosage,
    required String frequency,
    required List<String> times,
    required String startDate,
    String? endDate,
    String? instructions,
  }) async {
    return await _apiService.post<Map<String, dynamic>>(
      '/MedicineReminders',
      data: {
        'medicineName': medicineName,
        'dosage': dosage,
        'frequency': frequency,
        'times': times,  // ✅ Array format!
        'startDate': startDate,
        'endDate': endDate,
        'instructions': instructions,
        'isActive': true,
      },
      fromJson: (json) => json as Map<String, dynamic>,
    );
  }

  // Get all reminders
  Future<ApiResponse<List<Map<String, dynamic>>>> getReminders({
    bool? isActive,
  }) async {
    final queryParams = <String, dynamic>{};
    if (isActive != null) queryParams['isActive'] = isActive;

    return await _apiService.get<List<Map<String, dynamic>>>(
      '/MedicineReminders',
      queryParameters: queryParams,
      fromJson: (json) => (json as List).cast<Map<String, dynamic>>(),
    );
  }

  // Log medicine intake
  Future<ApiResponse<Map<String, dynamic>>> logIntake({
    required int reminderId,
    required String logDate,
    required String logTime,
    required String status,
    String? notes,
  }) async {
    return await _apiService.post<Map<String, dynamic>>(
      '/MedicineReminders/$reminderId/log',
      data: {
        'logDate': logDate,
        'logTime': logTime,
        'status': status,  // "Taken" or "Missed"
        'notes': notes,
      },
      fromJson: (json) => json as Map<String, dynamic>,
    );
  }
}
```

---

## 🧪 **TESTING CHECKLIST**

### **Phase 1: Authentication** ✅
- [ ] Register new user
- [ ] Receive OTP in backend console
- [ ] Verify OTP
- [ ] Login with credentials
- [ ] Token saved to storage
- [ ] Navigate to dashboard

### **Phase 2: Doctors** ✅
- [ ] Load doctors list
- [ ] Filter by specialization
- [ ] View doctor details
- [ ] See doctor schedule
- [ ] Check availability

### **Phase 3: Appointments** ✅
- [ ] Book appointment
- [ ] View my appointments
- [ ] Filter by status
- [ ] Cancel appointment
- [ ] Reschedule appointment

### **Phase 4: Medicine Reminders** ✅
- [ ] Create reminder with multiple times
- [ ] View all reminders
- [ ] Update reminder
- [ ] Delete reminder
- [ ] Log medicine taken

### **Phase 5: Profile** ✅
- [ ] View profile
- [ ] Update profile
- [ ] Upload photo
- [ ] Change password

---

## 🐛 **COMMON ISSUES & SOLUTIONS**

### **Issue 1: Network Error**
```
Error: SocketException: Connection refused
```

**Solution:**
- Check backend is running
- Verify URL is correct (`https://localhost:7102`)
- Check firewall settings

---

### **Issue 2: SSL Certificate Error**
```
Error: HandshakeException: Handshake error
```

**Solution:**
- Use `http://` instead of `https://` for local testing
- OR configure SSL certificate trust
- OR use Android emulator's special IP: `10.0.2.2:7102`

---

### **Issue 3: CORS Error (Web)**
```
Error: CORS policy blocked
```

**Solution:**
Backend `Program.cs` should have:
```csharp
builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowFlutter", builder =>
    {
        builder
            .WithOrigins("http://localhost:*")
            .AllowAnyMethod()
            .AllowAnyHeader();
    });
});

app.UseCors("AllowFlutter");
```

---

### **Issue 4: 401 Unauthorized**
```
Error: 401 Unauthorized
```

**Solution:**
- Check token is being sent in headers
- Verify token is not expired (7 days)
- Re-login to get fresh token

---

### **Issue 5: 400 Bad Request**
```
Error: Validation failed
```

**Solution:**
- Check request body matches backend DTOs
- Verify field names (e.g., `fullName` not `name`)
- Check data types (string vs int)

---

## 📊 **API ENDPOINT REFERENCE**

### **Authentication:**
```
POST   /api/Auth/register
POST   /api/Auth/login
POST   /api/Auth/verify-otp
GET    /api/Auth/current-user
POST   /api/Auth/forgot-password
POST   /api/Auth/reset-password
```

### **Doctors:**
```
GET    /api/Doctors
GET    /api/Doctors/{id}
GET    /api/Doctors/available
GET    /api/Doctors/specializations
```

### **Appointments:**
```
POST   /api/Appointments/book
GET    /api/Appointments/my-appointments
PUT    /api/Appointments/{id}/cancel
PUT    /api/Appointments/{id}/reschedule
```

### **Medicine Reminders:**
```
POST   /api/MedicineReminders
GET    /api/MedicineReminders
PUT    /api/MedicineReminders/{id}
DELETE /api/MedicineReminders/{id}
POST   /api/MedicineReminders/{id}/log
```

### **Users:**
```
GET    /api/Users/profile
PUT    /api/Users/profile
POST   /api/Users/upload-photo
POST   /api/Users/change-password
```

---

## 🎯 **SUCCESS CRITERIA**

Your integration is successful when:

✅ **Login Flow:**
1. User enters credentials
2. API call succeeds
3. Token saved
4. User navigates to correct dashboard (Student/Doctor/Admin)

✅ **Doctors Flow:**
1. Doctors list loads from API
2. Can filter by specialization
3. Can view doctor details
4. Can see real schedules

✅ **Appointments Flow:**
1. Can book appointment with real doctor
2. Appointment shows in "My Appointments"
3. Can cancel/reschedule
4. Doctor can see appointment

✅ **Medicine Flow:**
1. Can create reminder with multiple times
2. Reminders list loads from API
3. Can log medicine taken
4. Compliance stats show correctly

---

## 📞 **NEED HELP?**

### **Check These First:**
1. Backend console for errors
2. Flutter console for API responses
3. Swagger UI for testing endpoints
4. Network tab in DevTools

### **Debug Mode:**

Add to `ApiService`:
```dart
_dio.interceptors.add(
  LogInterceptor(
    requestBody: true,
    responseBody: true,
    error: true,
  ),
);
```

---

## 🚀 **NEXT STEPS**

Once basic integration works:

1. **Add Error Handling:**
   - Show user-friendly messages
   - Handle network timeouts
   - Retry failed requests

2. **Add Loading States:**
   - Show spinners during API calls
   - Disable buttons while loading
   - Pull-to-refresh functionality

3. **Add Caching:**
   - Cache doctors list
   - Cache user profile
   - Offline mode

4. **Add Analytics:**
   - Track API call success/failure
   - Monitor response times
   - User behavior tracking

---

**✅ You're ready to start integration!**

**First Test:** Run `flutter run` and try logging in with `student@buitms.edu.pk` / `123456`

Good luck! 🚀

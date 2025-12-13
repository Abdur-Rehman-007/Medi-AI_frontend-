# Frontend Integration Todo List - Backend Alignment

## 📋 Overview
This todo list outlines all required changes to align the Flutter frontend with the .NET 8 backend implementation.

**Backend Base URL:** `https://localhost:7228/api`  
**Total Updates Required:** 45+ changes across 15+ files

---

## 🔴 CRITICAL UPDATES (Must Do First)

### 1. API Configuration Updates
**File:** `lib/config/app_config.dart`

- [ ] Update base URL to `https://localhost:7228/api`
- [ ] Verify HTTPS certificate handling for localhost
- [ ] Add timeout configuration (30 seconds recommended)
- [ ] Add retry policy configuration

**Current:**
```dart
static const String baseUrl = 'https://localhost:7228/api';
```

**Keep as is** ✅

---

### 2. Authentication Service Updates
**File:** `lib/app/services/auth_service.dart`

#### Registration Changes
- [ ] Add new fields to registration request:
  - `department` (String) - for Students/Faculty
  - `registrationNumber` (String) - CMS ID
  - `phoneNumber` (String)
  - `dateOfBirth` (DateTime)
  - `gender` (String) - Male/Female/Other
  
**Current Request:**
```dart
{
  "Email": "user@email.com",
  "Password": "password",
  "FullName": "John Doe",
  "Role": "Student"
}
```

**Updated Request:**
```dart
{
  "Email": "student@buitms.edu.pk",
  "Password": "SecurePass123",
  "FullName": "Ahmed Ali",
  "Role": "Student",
  "Department": "Computer Science",
  "RegistrationNumber": "59858",
  "PhoneNumber": "03001234567",
  "DateOfBirth": "2002-05-15",
  "Gender": "Male"
}
```

#### Add New Authentication Endpoints
- [ ] Implement `POST /api/Auth/resend-otp` - Resend OTP
- [ ] Implement `POST /api/Auth/forgot-password` - Request password reset
- [ ] Implement `POST /api/Auth/reset-password` - Reset password with token
- [ ] Implement `GET /api/Auth/current-user` - Get current user details
- [ ] Implement `GET /api/Auth/health` - API health check

---

### 3. Doctor API Endpoint Updates
**File:** `lib/app/services/doctor_service.dart` (Create new file)

**CRITICAL:** All doctor endpoints use plural `/Doctors` not `/Doctor`

#### Update Endpoint Paths
- [ ] Change `/api/Doctor/appointments/today` → Use Faculty endpoint
- [ ] Change `/api/Doctor/appointments/upcoming` → Use Faculty endpoint  
- [ ] Change `/api/Doctor/statistics` → Calculate from Faculty appointments
- [ ] Change `/api/Doctor/patients` → Extract from Faculty appointments
- [ ] Change `/api/Doctor/schedule` → `/api/Doctors/{id}/schedule`
- [ ] Change `/api/Doctor/availability` → Use schedule endpoint

#### Faculty Appointments Endpoint
**Backend provides:** `GET /api/Appointments/Faculty/appointments`

This endpoint returns doctor's appointments. Frontend needs to:
- [ ] Rename `doctor_service.dart` methods to use Faculty endpoint
- [ ] Filter today's appointments on frontend
- [ ] Filter upcoming appointments on frontend
- [ ] Calculate statistics on frontend from appointment list

---

### 4. Doctor Schedule vs Availability
**Backend uses DoctorSchedule table, not DoctorAvailability**

**File:** `lib/app/services/doctor_schedule_service.dart` (Rename/Update)

- [ ] Rename `DoctorAvailabilityService` → `DoctorScheduleService`
- [ ] Update endpoint: `GET /api/Doctors/{id}/schedule`
- [ ] Update endpoint: `GET /api/Doctors/{id}/available-slots`
- [ ] Add support for doctor leaves (DoctorLeaves table)
- [ ] Remove bulk availability update (POST /api/Doctor/availability)
- [ ] Backend handles schedule differently - verify with backend team

---

## 🟡 HIGH PRIORITY UPDATES

### 5. Appointment Status Enum Update
**Files:** 
- `lib/app/models/appointment.dart`
- `lib/app/modules/doctor/dashboard/doctor_dashboard_controller.dart`
- All appointment-related screens

**Backend has 6 statuses:**
- Pending
- Confirmed
- InProgress ⭐ NEW
- Completed
- Cancelled
- NoShow ⭐ NEW

- [ ] Add `InProgress` status to Appointment model
- [ ] Add `NoShow` status to Appointment model
- [ ] Update status color mapping in UI
- [ ] Add status change logic for InProgress
- [ ] Add status change logic for NoShow
- [ ] Update appointment cards to show InProgress status
- [ ] Update appointment cards to show NoShow status

---

### 6. Medicine Reminders - Major Updates
**File:** `lib/app/services/medicine_reminder_service.dart`

#### Frequency Enum Update
**Backend enum:**
```csharp
Once, Twice, Thrice, FourTimes, Custom
```

- [ ] Update frequency options to match backend
- [ ] Add "Four times" option
- [ ] Rename frequency handling in UI

#### JSON-Based Time Scheduling
**Backend stores times as JSON array:**
```json
{
  "reminderTimes": ["08:00", "14:00", "20:00"]
}
```

- [ ] Change from single `ReminderTime` to `ReminderTimes` array
- [ ] Update UI to allow multiple time selection
- [ ] Update reminder card to show all times
- [ ] Parse JSON time array from backend

#### Add Medicine Intake Logging
**Backend endpoint:** `POST /api/MedicineReminders/{id}/log`

- [ ] Create intake logging feature
- [ ] Add "Mark as Taken" button in reminder notification
- [ ] Show intake history per reminder
- [ ] Track missed doses
- [ ] Add logging timestamp

#### New Endpoints to Implement
- [ ] `GET /api/MedicineReminders` - Get all reminders
- [ ] `GET /api/MedicineReminders/active` - Get active only
- [ ] `POST /api/MedicineReminders` - Create
- [ ] `PUT /api/MedicineReminders/{id}` - Update
- [ ] `PATCH /api/MedicineReminders/{id}/toggle` - Toggle active status
- [ ] `DELETE /api/MedicineReminders/{id}` - Delete
- [ ] `POST /api/MedicineReminders/{id}/log` - Log intake ⭐ NEW

---

### 7. Prescription System (NEW FEATURE)
**Files:** Create new prescription module

Backend supports electronic prescriptions linked to appointments.

**Models to Create:**
- [ ] Create `lib/app/models/prescription.dart`
- [ ] Create `lib/app/models/prescription_medicine.dart`

**Services to Create:**
- [ ] Create `lib/app/services/prescription_service.dart`
  - `POST /api/Appointments/{id}/prescription` - Doctor adds prescription
  - `GET /api/Appointments/{id}/prescription` - Get prescription

**UI to Create:**
- [ ] Create prescription view screen (patient side)
- [ ] Create prescription creation form (doctor side)
- [ ] Add prescription icon to appointment cards
- [ ] Show "Prescription Available" badge
- [ ] Display medicines list with dosage

**Prescription Model:**
```dart
class Prescription {
  int id;
  int appointmentId;
  String diagnosis;
  String treatment;
  String notes;
  DateTime? followUpDate;
  List<PrescriptionMedicine> medicines;
  DateTime createdAt;
}

class PrescriptionMedicine {
  String medicineName;
  String dosage;
  String frequency;
  int durationDays;
  String instructions;
}
```

---

### 8. Doctor Reviews & Ratings (NEW FEATURE)
**Files:** Create new reviews module

Backend supports doctor reviews with ratings.

**Models to Create:**
- [ ] Create `lib/app/models/doctor_review.dart`

**Services to Create:**
- [ ] Create `lib/app/services/doctor_review_service.dart`
  - `GET /api/Doctors/{id}/reviews` - Get doctor reviews (assuming endpoint)
  - `POST /api/Doctors/{id}/review` - Submit review (assuming endpoint)

**UI to Create:**
- [ ] Add rating display in doctor profile
- [ ] Create review submission form
- [ ] Show reviews list under doctor profile
- [ ] Add average rating calculation
- [ ] Star rating widget (5 stars)

**Review Model:**
```dart
class DoctorReview {
  int id;
  int doctorId;
  int patientId;
  int rating; // 1-5
  String? comment;
  DateTime createdAt;
  String patientName;
}
```

---

### 9. User Profile Updates
**File:** `lib/app/services/user_service.dart` (Create new)

Backend has comprehensive profile management.

**New Endpoints to Implement:**
- [ ] `GET /api/Users/profile` - Get user profile
- [ ] `PUT /api/Users/profile` - Update profile
- [ ] `POST /api/Users/change-password` - Change password
- [ ] `POST /api/Users/upload-photo` - Upload profile photo

**Profile Update Model:**
```dart
class UpdateProfileRequest {
  String fullName;
  String? phoneNumber;
  DateTime? dateOfBirth;
  String? gender;
  String? department; // Student/Faculty
  String? address;
  String? emergencyContact;
}
```

---

## 🟢 MEDIUM PRIORITY UPDATES

### 10. Emergency Contacts (NEW FEATURE)
**Backend Table:** EmergencyContacts

- [ ] Create `lib/app/models/emergency_contact.dart`
- [ ] Create emergency contact management screen
- [ ] Add CRUD operations for emergency contacts
- [ ] Link to user profile

**Model:**
```dart
class EmergencyContact {
  int id;
  int userId;
  String contactName;
  String relationship;
  String phoneNumber;
  bool isPrimary;
}
```

---

### 11. Medical History (NEW FEATURE)
**Backend Table:** MedicalHistory

- [ ] Create `lib/app/models/medical_history.dart`
- [ ] Create medical history screen
- [ ] Add medical conditions tracking
- [ ] Add allergies tracking
- [ ] Add past surgeries tracking
- [ ] Link to user profile

---

### 12. Health Tips (NEW FEATURE)
**Backend Table:** HealthTips

- [ ] Create `lib/app/models/health_tip.dart`
- [ ] Create health tips screen
- [ ] Display tips in student/faculty dashboard
- [ ] Add category filtering
- [ ] Show tip details

---

### 13. Notifications System (NEW FEATURE)
**Backend Table:** Notifications

- [ ] Create `lib/app/models/notification.dart`
- [ ] Create notifications service
- [ ] Create notifications screen
- [ ] Add notification icon with badge count
- [ ] Mark as read functionality
- [ ] Push notification integration (future)

---

### 14. Doctor Leaves Management
**Backend Table:** DoctorLeaves

- [ ] Create `lib/app/models/doctor_leave.dart`
- [ ] Add leave management in doctor schedule
- [ ] Show "Doctor on Leave" in appointment booking
- [ ] Block booking during leave dates

---

### 15. Password Reset Flow
**Files:** Add forgot password screens

- [ ] Create `lib/app/modules/auth/forgot_password/`
- [ ] Create forgot password screen
- [ ] Create reset password screen
- [ ] Implement OTP verification for password reset
- [ ] Update AuthController with new methods

---

## 🔵 LOW PRIORITY / FUTURE ENHANCEMENTS

### 16. AI Symptom Checker
- [ ] Research AI integration options
- [ ] Create symptom checker UI
- [ ] Integrate with backend AI endpoint (when available)

### 17. Analytics Dashboard (Admin)
- [ ] Create admin analytics screen
- [ ] Display user statistics
- [ ] Display appointment statistics
- [ ] Display medicine reminder statistics

### 18. Report Generation
- [ ] Implement PDF export for prescriptions
- [ ] Implement appointment history export
- [ ] Implement medical records export

---

## 📦 New Packages to Add

### pubspec.yaml Updates

```yaml
dependencies:
  # Existing packages...
  
  # File upload
  image_picker: ^1.0.4
  file_picker: ^6.1.1
  
  # PDF generation/viewing
  pdf: ^3.10.7
  printing: ^5.11.1
  
  # Push notifications
  firebase_messaging: ^14.7.5
  flutter_local_notifications: ^16.3.0
  
  # Rating widget
  flutter_rating_bar: ^4.0.1
  
  # Date time picker
  flutter_datetime_picker_plus: ^2.1.0
```

---

## 🗂️ New Files to Create

### Models (10 new files)
```
lib/app/models/
├── prescription.dart
├── prescription_medicine.dart
├── doctor_review.dart
├── doctor_leave.dart
├── emergency_contact.dart
├── medical_history.dart
├── health_tip.dart
├── notification.dart
├── doctor_schedule.dart
└── medicine_intake_log.dart
```

### Services (5 new files)
```
lib/app/services/
├── prescription_service.dart
├── doctor_review_service.dart
├── user_service.dart
├── notification_service.dart
└── health_tips_service.dart
```

### Screens/Modules (8 new modules)
```
lib/app/modules/
├── auth/forgot_password/
├── prescriptions/
├── doctor_reviews/
├── medical_history/
├── emergency_contacts/
├── health_tips/
├── notifications/
└── user_profile/
```

---

## ✅ Testing Checklist

### Authentication Flow
- [ ] Test registration with all new fields
- [ ] Test OTP verification
- [ ] Test login with all roles
- [ ] Test forgot password flow
- [ ] Test password reset
- [ ] Test resend OTP

### Appointments
- [ ] Test appointment booking
- [ ] Test all 6 status updates
- [ ] Test cancellation
- [ ] Test prescription view
- [ ] Test doctor's appointment list

### Medicine Reminders
- [ ] Test creating reminder with multiple times
- [ ] Test toggling active/inactive
- [ ] Test intake logging
- [ ] Test editing reminder
- [ ] Test deleting reminder

### Doctor Features
- [ ] Test schedule viewing
- [ ] Test available slots
- [ ] Test leave management
- [ ] Test reviews display

### Profile
- [ ] Test profile viewing
- [ ] Test profile update
- [ ] Test photo upload
- [ ] Test password change

---

## 🚨 Breaking Changes Summary

1. **Doctor Endpoints:** All changed from `/Doctor/` to `/Doctors/{id}/` or Faculty endpoint
2. **Schedule:** Changed from availability concept to schedule concept
3. **Medicine Times:** Changed from single time to array of times
4. **Appointment Status:** Added InProgress and NoShow statuses
5. **Registration:** Requires 5 additional fields
6. **Prescriptions:** Entirely new feature requiring new module

---

## 📝 Configuration Changes Needed

### app_config.dart
```dart
class AppConfig {
  // API Configuration
  static const String baseUrl = 'https://localhost:7228/api';
  static const int apiTimeout = 30000; // 30 seconds
  static const int maxRetries = 3;
  
  // Feature Flags
  static const bool enablePrescriptions = true;
  static const bool enableReviews = true;
  static const bool enableHealthTips = true;
  static const bool enableNotifications = true;
  static const bool enableMedicalHistory = true;
  
  // Appointment Statuses
  static const List<String> appointmentStatuses = [
    'Pending',
    'Confirmed',
    'InProgress',
    'Completed',
    'Cancelled',
    'NoShow',
  ];
  
  // Medicine Frequencies
  static const List<String> medicineFrequencies = [
    'Once',
    'Twice',
    'Thrice',
    'FourTimes',
    'Custom',
  ];
}
```

---

## 📊 Estimated Work

| Category | Files to Modify | Files to Create | Estimated Hours |
|----------|----------------|-----------------|-----------------|
| Critical Updates | 8 | 3 | 16 hours |
| High Priority | 12 | 10 | 24 hours |
| Medium Priority | 5 | 8 | 16 hours |
| Low Priority | 3 | 5 | 8 hours |
| **Total** | **28** | **26** | **64 hours** |

---

## 🎯 Implementation Phases

### Phase 1: Critical (Week 1)
- API configuration
- Authentication updates
- Doctor endpoint migration
- Appointment status updates

### Phase 2: High Priority (Week 2-3)
- Medicine reminder updates
- Prescription system
- Doctor reviews
- User profile management

### Phase 3: Medium Priority (Week 4)
- Emergency contacts
- Medical history
- Health tips
- Notifications

### Phase 4: Polish & Testing (Week 5)
- UI/UX improvements
- Comprehensive testing
- Bug fixes
- Documentation

---

## 📞 Backend Team Questions

Before starting, clarify with backend team:

1. **Doctor Schedule:** How to update doctor's weekly schedule?
2. **Reviews API:** What are the exact endpoints for doctor reviews?
3. **Available Slots:** How does the slot calculation work?
4. **Notifications:** Are push notifications implemented?
5. **Health Tips:** How to fetch and display health tips?
6. **Medical History:** CRUD endpoints for medical history?
7. **Emergency Contacts:** CRUD endpoints for emergency contacts?

---

## ✅ Completion Criteria

This integration is complete when:

- ✅ All authentication flows work with backend
- ✅ All appointment operations work (book, view, cancel, status update)
- ✅ Medicine reminders work with multiple times and intake logging
- ✅ Prescriptions can be created and viewed
- ✅ Doctor schedule displays correctly
- ✅ Profile management works (view, update, photo upload)
- ✅ All new features are integrated and tested
- ✅ No 404 errors in production
- ✅ All backend endpoints are consumed correctly

---

**Document Version:** 1.0.0  
**Created:** December 13, 2025  
**Backend Version:** 1.0.0  
**Frontend Current Version:** 1.0.0  
**Target Frontend Version:** 2.0.0

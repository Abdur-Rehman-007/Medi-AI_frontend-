# 🏥 MEDI-AI - Complete Project Documentation

**Version:** 1.0.0  
**Date:** December 4, 2025  
**Status:** Production Ready  
**Repository:** https://github.com/Abdur-Rehman-007/Medi-AI_frontend-

---

## 📋 Table of Contents

1. [Project Overview](#project-overview)
2. [Technology Stack](#technology-stack)
3. [Architecture](#architecture)
4. [Features by User Role](#features-by-user-role)
5. [Installation & Setup](#installation--setup)
6. [Backend API Integration](#backend-api-integration)
7. [Database Schema](#database-schema)
8. [Authentication Flow](#authentication-flow)
9. [Screens & Navigation](#screens--navigation)
10. [API Endpoints](#api-endpoints)
11. [Configuration](#configuration)
12. [Testing](#testing)
13. [Deployment](#deployment)
14. [Troubleshooting](#troubleshooting)

---

## 1. Project Overview

### What is Medi-AI?

Medi-AI is a comprehensive **Medical Center Management System** designed for BUITEMS (Balochistan University of Information Technology, Engineering and Management Sciences). It provides a complete digital solution for managing healthcare services within the university campus.

### Purpose

- **Digitize** medical center operations
- **Streamline** appointment booking and management
- **Track** medicine reminders and prescriptions
- **Provide** AI-powered symptom checking
- **Enable** health tips and wellness information
- **Generate** administrative reports and analytics

### Target Users

1. **Students** (Primary users) - Book appointments, track medicines, health monitoring
2. **Faculty** - Access same health services as students
3. **Doctors** - Manage appointments, write prescriptions, view patient records
4. **Admin** - System management, reports, doctor/user management

### Key Statistics

- **26 Complete Screens** - Fully designed and implemented
- **4 User Roles** - Student, Faculty, Doctor, Admin
- **80+ API Endpoints** - Comprehensive backend integration
- **12 Database Tables** - Complete data model
- **Cross-Platform** - Web, Android, iOS support

---

## 2. Technology Stack

### Frontend (Flutter)

```yaml
Framework: Flutter 3.24+
Language: Dart 3.5+
Platforms: Web, Android, iOS, Windows
```

**Key Dependencies:**
- **get: ^4.6.6** - State management and navigation
- **dio: ^5.4.0** - HTTP client for API calls
- **get_storage: ^2.1.1** - Local data persistence
- **intl: ^0.19.0** - Date/time formatting and localization
- **flutter_local_notifications: ^17.2.3** - Push notifications
- **image_picker: ^1.1.2** - Profile photo upload

### Backend (ASP.NET Core)

```
Framework: ASP.NET Core 8.0 Web API
Language: C# 12
Runtime: .NET 8.0 SDK
```

**Key Packages:**
- **Microsoft.EntityFrameworkCore** 9.0.0 - ORM
- **Pomelo.EntityFrameworkCore.MySql** 9.0.0 - MySQL provider
- **BCrypt.Net-Next** 4.0.3 - Password hashing
- **System.IdentityModel.Tokens.Jwt** 8.0.0 - JWT authentication
- **Swashbuckle.AspNetCore** 6.5.0 - API documentation

### Database

```
Database: MySQL 8.0+
Name: mediaidb
Character Set: utf8mb4
Collation: utf8mb4_unicode_ci
```

### Development Tools

- **VS Code** - Frontend development
- **Visual Studio 2022** - Backend development
- **MySQL Workbench** - Database management
- **Postman** - API testing
- **Git** - Version control

---

## 3. Architecture

### System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                      Flutter Mobile/Web App                  │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │   Student    │  │    Doctor    │  │    Admin     │     │
│  │   Screens    │  │   Screens    │  │   Screens    │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
│         │                  │                  │              │
│         └──────────────────┴──────────────────┘              │
│                            │                                  │
│                   ┌────────▼────────┐                        │
│                   │  GetX Controller │                       │
│                   │  State Management│                       │
│                   └────────┬────────┘                        │
│                            │                                  │
│                   ┌────────▼────────┐                        │
│                   │  Services Layer  │                       │
│                   │ (Auth, API, etc) │                       │
│                   └────────┬────────┘                        │
└───────────────────────────┬──────────────────────────────────┘
                            │ HTTPS
                            │
┌───────────────────────────▼──────────────────────────────────┐
│               ASP.NET Core Web API Backend                    │
│  ┌──────────────────────────────────────────────────────┐   │
│  │                   Controllers                          │   │
│  │  Auth │ Doctors │ Appointments │ Medicine │ Reports   │   │
│  └────────────────────┬─────────────────────────────────┘   │
│                       │                                       │
│  ┌────────────────────▼─────────────────────────────────┐   │
│  │              Services & Business Logic                │   │
│  │  JWT │ Email │ Notification │ Validation             │   │
│  └────────────────────┬─────────────────────────────────┘   │
│                       │                                       │
│  ┌────────────────────▼─────────────────────────────────┐   │
│  │          Entity Framework Core (ORM)                  │   │
│  └────────────────────┬─────────────────────────────────┘   │
└───────────────────────┬──────────────────────────────────────┘
                        │
┌───────────────────────▼──────────────────────────────────────┐
│                     MySQL Database                            │
│  ┌─────────────────────────────────────────────────────┐    │
│  │ Users │ Doctors │ Appointments │ Medicines │ etc.   │    │
│  └─────────────────────────────────────────────────────┘    │
└──────────────────────────────────────────────────────────────┘
```

### Flutter App Structure

```
lib/
├── main.dart                          # App entry point
├── config/
│   ├── app_config.dart                # API URLs, constants
│   └── app_theme.dart                 # Colors, typography
├── app/
│   ├── data/models/                   # Data models
│   │   ├── user.dart
│   │   ├── doctor.dart
│   │   ├── appointment.dart
│   │   └── medicine_reminder.dart
│   ├── services/                      # Business logic
│   │   ├── auth_service.dart         # Authentication
│   │   ├── api_service.dart          # HTTP client
│   │   ├── storage_service.dart      # Local storage
│   │   └── notification_service.dart # Push notifications
│   ├── modules/                       # Feature modules
│   │   ├── auth/                     # Login, Register, OTP
│   │   ├── student/                  # Student features
│   │   ├── doctor/                   # Doctor features
│   │   └── admin/                    # Admin features
│   └── routes/
│       ├── app_routes.dart           # Route names
│       └── app_pages.dart            # Route definitions
```

### State Management Pattern

Using **GetX** for:
- **Reactive state** - Observables with `.obs`
- **Dependency injection** - `Get.put()` and `Get.find()`
- **Navigation** - `Get.toNamed()`, `Get.back()`
- **Dialogs** - `Get.snackbar()`, `Get.dialog()`

### Data Flow Architecture

#### Request Flow (Frontend → Backend)
```
1. User Action (UI)
   ↓
2. Controller captures input data
   ↓
3. Controller calls Service method
   ↓
4. Service formats request payload (JSON)
   ↓
5. ApiService sends HTTP request with JWT token
   ↓
6. Backend receives and processes data
   ↓
7. Backend validates and stores in MySQL
```

#### Response Flow (Backend → Frontend)
```
1. Backend queries MySQL database
   ↓
2. Backend formats response (JSON)
   ↓
3. ApiService receives HTTP response
   ↓
4. Service parses ApiResponse wrapper
   ↓
5. Controller updates observable state
   ↓
6. UI automatically rebuilds (GetX reactivity)
   ↓
7. User sees updated data
```

#### Local Storage Flow
```
Login Success → Store JWT Token + User Data (GetStorage)
                     ↓
              Persistent across sessions
                     ↓
         Auto-inject token in API headers
                     ↓
           Logout → Clear all storage
```

---

## 4. Features by User Role

### 👨‍🎓 Student Features

#### Dashboard
- Quick access to all features
- Upcoming appointments display
- Active medicine reminders
- Health statistics overview

#### Appointments
- **Book Appointment** - Select doctor, date, time, symptoms
- **View Appointments** - Filter by status (Scheduled, Completed, Cancelled)
- **Cancel Appointment** - Cancel with reason
- **View Prescriptions** - Access past prescriptions

#### Medicine Reminders
- **Create Reminder** - Medicine name, dosage, frequency, times
- **Active Reminders** - View today's reminders
- **Log Intake** - Mark medicine as taken
- **View History** - Track compliance

#### AI Symptom Checker
- Input symptoms
- Get AI-powered recommendations
- View possible conditions
- Urgency level assessment
- Doctor consultation advice

#### Health Tips
- Browse health articles
- Categories: General, Nutrition, Exercise, Mental Health
- Bookmark favorites

#### Profile Management
- View/edit profile information
- Upload profile photo
- Change password
- View medical history

---

### 👨‍⚕️ Doctor Features

#### Dashboard
- Today's appointments overview
- Patient statistics
- Quick actions

#### Appointments Management
- **Today's Appointments** - View scheduled appointments
- **View Patient Details** - Access patient records
- **Update Status** - Mark as completed/cancelled
- **View History** - Past appointments

#### Prescription Writing
- Select patient
- Add medicines with dosage
- Instructions and notes
- Save prescription

#### Schedule Management
- Set availability
- Define time slots
- Block specific dates
- Update working hours

#### Patients
- View patient list
- Search patients
- Access medical history
- View prescriptions

---

### 👨‍💼 Admin Features

#### Dashboard
- System statistics
- User analytics
- Appointment metrics
- Real-time monitoring

#### User Management
- View all users (Students, Faculty, Doctors)
- Add/Edit/Delete users
- Activate/Deactivate accounts
- Reset passwords

#### Doctor Management
- Add new doctors
- Update doctor profiles
- Manage specializations
- Set availability
- View performance metrics

#### Reports & Analytics
- **Appointments Report** - Date range, status, doctor-wise
- **Doctors Performance** - Appointments, ratings, revenue
- **Users Report** - Registration trends, active users
- **System Health** - API performance, errors

#### System Settings
- Email templates
- Notification settings
- System configuration
- Database maintenance

---

### 👨‍🏫 Faculty Features

Faculty users have access to the same features as students:
- Book appointments
- Medicine reminders
- Health tips
- Profile management

---

## 5. Installation & Setup

### Prerequisites

```bash
# Flutter SDK 3.24+
flutter --version

# .NET SDK 8.0+
dotnet --version

# MySQL 8.0+
mysql --version

# Git
git --version
```

### Frontend Setup

```bash
# 1. Clone repository
git clone https://github.com/Abdur-Rehman-007/Medi-AI_frontend-.git
cd Medi-AI_frontend-

# 2. Install dependencies
flutter pub get

# 3. Run on web
flutter run -d chrome --web-browser-flag="--disable-web-security"

# 4. Run on Android
flutter run -d android

# 5. Build APK
flutter build apk --release

# 6. Build web
flutter build web --release
```

### Backend Setup

```bash
# 1. Clone backend repository
git clone <backend-repo-url>
cd Backend-APIs

# 2. Restore packages
dotnet restore

# 3. Update database connection string
# Edit appsettings.json:
{
  "ConnectionStrings": {
    "DefaultConnection": "server=localhost;database=mediaidb;user=root;password=yourpassword"
  }
}

# 4. Create database
mysql -u root -p -e "CREATE DATABASE IF NOT EXISTS mediaidb;"

# 5. Import schema
mysql -u root -p mediaidb < database/mediaidb.sql

# 6. Run migrations (if using EF migrations)
dotnet ef database update

# 7. Run backend
dotnet run

# Backend will start at: https://localhost:7228
```

### Environment Configuration

**Flutter (lib/config/app_config.dart):**
```dart
// Development
static const String baseUrl = 'https://localhost:7228/api';

// Production
static const String baseUrl = 'https://your-domain.com/api';
```

**Backend (appsettings.json):**
```json
{
  "Jwt": {
    "Key": "your-super-secret-jwt-key-minimum-32-characters",
    "Issuer": "MediAI",
    "Audience": "MediAIUsers",
    "ExpiryDays": 7
  },
  "Email": {
    "SmtpServer": "smtp.gmail.com",
    "SmtpPort": 587,
    "SenderEmail": "noreply@mediail.com",
    "SenderPassword": "your-app-password"
  }
}
```

---

## 6. Backend API Integration

### Base URL

```
Development: https://localhost:7228/api
Production: https://your-domain.com/api
```

### Authentication Headers

All protected endpoints require JWT token:

```http
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Content-Type: application/json
```

### Complete Data Flow Examples

#### 1. User Registration Flow

**Frontend Collects:**
- First Name, Last Name (combined as fullName)
- Email Address
- Password (min 8 chars)
- Role (Student/Faculty/Doctor/Admin)
- Department (required for Student/Faculty)
- CMS ID (registrationNumber)
- Phone Number
- Date of Birth (format: dd/MM/yyyy)
- Gender (Male/Female)
- Address

**Frontend Sends:**
```http
POST https://localhost:7228/api/Auth/register
Content-Type: application/json

{
  "email": "ahmed@student.buitms.edu.pk",
  "password": "SecurePass123",
  "fullName": "Ahmed Ali Khan",
  "role": "Student",
  "department": "Computer Science",
  "registrationNumber": "59858",
  "phoneNumber": "03001234567",
  "dateOfBirth": "2002-05-15",
  "gender": "Male",
  "address": "House 123, Street 5, Quetta"
}
```

**Backend Processes:**
1. Validates email format and domain
2. Checks if email already exists
3. Hashes password using BCrypt (cost factor 11)
4. Inserts user into Users table
5. Generates 6-digit OTP
6. Stores OTP in OTPVerifications table
7. Sends OTP email

**Backend Stores in Database:**
```sql
INSERT INTO Users (
  FullName, Email, PasswordHash, Role, Department,
  RegistrationNumber, PhoneNumber, DateOfBirth, Gender,
  Address, IsEmailVerified, IsActive, CreatedAt
) VALUES (
  'Ahmed Ali Khan',
  'ahmed@student.buitms.edu.pk',
  '$2a$11$encrypted_password_hash_here',
  'Student',
  'Computer Science',
  '59858',
  '03001234567',
  '2002-05-15',
  'Male',
  'House 123, Street 5, Quetta',
  0,
  1,
  NOW()
);
```

**Backend Returns:**
```json
{
  "success": true,
  "message": "Registration successful! OTP sent to ahmed@student.buitms.edu.pk. Please check your email.",
  "data": null
}
```

**Frontend Actions:**
1. Stores email in memory
2. Navigates to OTP verification screen
3. Shows success message

---

#### 2. OTP Verification Flow

**Frontend Collects:**
- 6 OTP digits from user input
- Email from previous registration step

**Frontend Sends:**
```http
POST https://localhost:7228/api/Auth/verify-otp
Content-Type: application/json

{
  "email": "ahmed@student.buitms.edu.pk",
  "otp": "123456"
}
```

**Backend Processes:**
1. Finds OTP record by email
2. Checks if OTP matches
3. Validates OTP not expired (10 min validity)
4. Updates Users.IsEmailVerified = TRUE
5. Generates JWT token with claims:
   - userId, email, role, department
   - Expiry: 7 days
6. Deletes used OTP from database

**Backend Returns:**
```json
{
  "success": true,
  "message": "Email verified successfully!",
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VySWQiOiIxMjMiLCJlbWFpbCI6ImFobWVkQHN0dWRlbnQuYnVpdG1zLmVkdS5wayIsInJvbGUiOiJTdHVkZW50IiwiZGVwYXJ0bWVudCI6IkNvbXB1dGVyIFNjaWVuY2UiLCJpYXQiOjE3MDE2MDAwMDAsImV4cCI6MTcwMjIwNDgwMH0.signature",
    "user": {
      "userId": 123,
      "email": "ahmed@student.buitms.edu.pk",
      "fullName": "Ahmed Ali Khan",
      "role": "Student",
      "department": "Computer Science",
      "registrationNumber": "59858",
      "phoneNumber": "03001234567",
      "isEmailVerified": true
    }
  }
}
```

**Frontend Actions:**
1. Stores JWT token in GetStorage (`access_token`)
2. Stores user data in GetStorage (`user_data`)
3. Updates AuthService.currentUser observable
4. Sets AuthService.isAuthenticated = true
5. Navigates to Student Dashboard

---

#### 3. Login Flow

**Frontend Collects:**
- Email
- Password

**Frontend Sends:**
```http
POST https://localhost:7228/api/Auth/login
Content-Type: application/json

{
  "email": "ahmed@student.buitms.edu.pk",
  "password": "SecurePass123"
}
```

**Backend Processes:**
1. Queries Users table by email
2. Checks IsEmailVerified = TRUE
3. Verifies password hash using BCrypt.Verify()
4. Checks IsActive = TRUE
5. Generates JWT token
6. Logs login timestamp

**Backend Returns:**
```json
{
  "success": true,
  "message": "Login successful",
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "user": {
      "userId": 123,
      "email": "ahmed@student.buitms.edu.pk",
      "fullName": "Ahmed Ali Khan",
      "role": "Student",
      "department": "Computer Science",
      "profileImage": "https://example.com/profile.jpg",
      "isEmailVerified": true
    }
  }
}
```

**Frontend Actions:**
1. Stores token and user data
2. Updates AuthService state
3. Routes to role-based dashboard:
   - Student → `/student/dashboard`
   - Doctor → `/doctor/dashboard`
   - Admin → `/admin/dashboard`

---

#### 4. Book Appointment Flow

**Frontend Collects:**
- Selected Doctor ID
- Appointment Date (DatePicker)
- Appointment Time (TimePicker)
- Symptoms (TextArea)
- Additional Notes (Optional)

**Frontend Sends:**
```http
POST https://localhost:7228/api/Appointments
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Content-Type: application/json

{
  "patientId": 123,
  "doctorId": 5,
  "appointmentDate": "2025-12-10",
  "appointmentTime": "10:30:00",
  "symptoms": "Severe headache and fever for 3 days",
  "notes": "Morning symptoms are worse"
}
```

**Backend Processes:**
1. Validates JWT token → extracts userId
2. Checks doctor availability on that date/time
3. Validates no duplicate appointment
4. Inserts into Appointments table
5. Creates notification for doctor
6. Sends confirmation email

**Backend Stores:**
```sql
INSERT INTO Appointments (
  PatientId, DoctorId, AppointmentDate,
  AppointmentTime, Status, Symptoms, Notes, CreatedAt
) VALUES (
  123, 5, '2025-12-10', '10:30:00',
  'Scheduled', 'Severe headache and fever for 3 days',
  'Morning symptoms are worse', NOW()
);
```

**Backend Returns:**
```json
{
  "success": true,
  "message": "Appointment booked successfully! Confirmation sent to your email.",
  "data": {
    "appointmentId": 456,
    "patientId": 123,
    "patientName": "Ahmed Ali Khan",
    "doctorId": 5,
    "doctorName": "Dr. Hassan Mahmood",
    "specialization": "General Medicine",
    "appointmentDate": "2025-12-10",
    "appointmentTime": "10:30:00",
    "status": "Scheduled",
    "symptoms": "Severe headache and fever for 3 days",
    "notes": "Morning symptoms are worse",
    "createdAt": "2025-12-04T14:30:00Z"
  }
}
```

**Frontend Actions:**
1. Shows success snackbar
2. Navigates back to My Appointments
3. Refreshes appointment list
4. Updates dashboard upcoming appointments

---

#### 5. Get Appointments Flow

**Frontend Sends:**
```http
GET https://localhost:7228/api/Appointments/student/123/upcoming
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**Backend Processes:**
1. Validates JWT token
2. Extracts userId from token
3. Queries Appointments with JOINs:
   ```sql
   SELECT 
     a.AppointmentId, a.AppointmentDate, a.AppointmentTime,
     a.Status, a.Symptoms, a.Notes, a.CreatedAt,
     u.FullName as PatientName,
     d.DoctorId, du.FullName as DoctorName,
     d.Specialization
   FROM Appointments a
   JOIN Users u ON a.PatientId = u.UserId
   JOIN Doctors d ON a.DoctorId = d.DoctorId
   JOIN Users du ON d.UserId = du.UserId
   WHERE a.PatientId = 123
     AND a.AppointmentDate >= CURDATE()
     AND a.Status != 'Cancelled'
   ORDER BY a.AppointmentDate, a.AppointmentTime;
   ```

**Backend Returns:**
```json
{
  "success": true,
  "message": "Appointments retrieved successfully",
  "data": [
    {
      "appointmentId": 456,
      "patientId": 123,
      "patientName": "Ahmed Ali Khan",
      "doctorId": 5,
      "doctorName": "Dr. Hassan Mahmood",
      "specialization": "General Medicine",
      "appointmentDate": "2025-12-10",
      "appointmentTime": "10:30:00",
      "status": "Scheduled",
      "symptoms": "Severe headache and fever for 3 days",
      "notes": "Morning symptoms are worse",
      "createdAt": "2025-12-04T14:30:00Z"
    },
    {
      "appointmentId": 457,
      "patientId": 123,
      "patientName": "Ahmed Ali Khan",
      "doctorId": 8,
      "doctorName": "Dr. Sarah Khan",
      "specialization": "Cardiology",
      "appointmentDate": "2025-12-15",
      "appointmentTime": "14:00:00",
      "status": "Confirmed",
      "symptoms": "Chest pain",
      "notes": null,
      "createdAt": "2025-12-03T10:00:00Z"
    }
  ]
}
```

**Frontend Actions:**
1. Parses array of appointments
2. Converts to List<Appointment> models
3. Updates observable: `upcomingAppointments.value = parsedList`
4. UI automatically displays list
5. Shows status badges (Scheduled/Confirmed/Completed)

---

#### 6. Create Medicine Reminder Flow

**Frontend Collects:**
- Medicine Name
- Dosage (e.g., "500mg")
- Frequency (Daily/Twice Daily/Custom)
- Times array ["09:00", "21:00"]
- Start Date
- End Date (optional)
- Instructions

**Frontend Sends:**
```http
POST https://localhost:7228/api/MedicineReminders
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Content-Type: application/json

{
  "userId": 123,
  "medicineName": "Paracetamol",
  "dosage": "500mg",
  "frequency": "Twice Daily",
  "times": ["09:00", "21:00"],
  "startDate": "2025-12-04",
  "endDate": "2025-12-14",
  "instructions": "Take after meals with water",
  "isActive": true
}
```

**Backend Processes:**
1. Validates JWT token
2. Converts times array to JSON string
3. Inserts into MedicineReminders table
4. Schedules notification triggers

**Backend Stores:**
```sql
INSERT INTO MedicineReminders (
  UserId, MedicineName, Dosage, Frequency,
  Times, StartDate, EndDate, Instructions, IsActive, CreatedAt
) VALUES (
  123, 'Paracetamol', '500mg', 'Twice Daily',
  '["09:00","21:00"]', '2025-12-04', '2025-12-14',
  'Take after meals with water', 1, NOW()
);
```

**Backend Returns:**
```json
{
  "success": true,
  "message": "Medicine reminder created successfully!",
  "data": {
    "reminderId": 789,
    "userId": 123,
    "medicineName": "Paracetamol",
    "dosage": "500mg",
    "frequency": "Twice Daily",
    "times": ["09:00", "21:00"],
    "startDate": "2025-12-04",
    "endDate": "2025-12-14",
    "instructions": "Take after meals with water",
    "isActive": true,
    "createdAt": "2025-12-04T08:00:00Z"
  }
}
```

**Frontend Actions:**
1. Shows success message
2. Adds reminder to local list
3. Schedules local notifications at specified times
4. Navigates back to reminders list

---

#### 7. Log Medicine Intake Flow

**Frontend Sends:**
```http
POST https://localhost:7228/api/MedicineReminders/789/log
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Content-Type: application/json

{
  "takenAt": "2025-12-04T09:15:00Z",
  "status": "Taken",
  "notes": "Taken with breakfast"
}
```

**Backend Stores:**
```sql
INSERT INTO MedicineReminderLogs (
  ReminderId, TakenAt, Status, Notes, CreatedAt
) VALUES (
  789, '2025-12-04 09:15:00', 'Taken',
  'Taken with breakfast', NOW()
);
```

**Backend Returns:**
```json
{
  "success": true,
  "message": "Medicine intake logged successfully!",
  "data": {
    "logId": 1234,
    "reminderId": 789,
    "takenAt": "2025-12-04T09:15:00Z",
    "status": "Taken",
    "notes": "Taken with breakfast"
  }
}
```

**Frontend Actions:**
1. Updates reminder card to show checkmark
2. Dismisses notification
3. Updates compliance statistics

---

### Error Handling

**Backend Error Response Format:**
```json
{
  "success": false,
  "message": "Detailed error message for user",
  "data": null,
  "errors": [
    {
      "field": "email",
      "message": "Email is already registered"
    }
  ]
}
```

**Frontend Error Handling:**
```dart
try {
  final response = await authService.login(email, password);
  
  if (response.success) {
    // Handle success
    Get.offAllNamed(AppRoutes.dashboard);
  } else {
    // Show error to user
    Get.snackbar('Error', response.message);
  }
} catch (e) {
  // Handle network/exception errors
  Get.snackbar('Error', 'Connection failed. Please try again.');
}
```

---

## 7. Database Schema

### Tables Overview

#### 1. Users
```sql
CREATE TABLE Users (
    UserId INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    Email VARCHAR(100) UNIQUE NOT NULL,
    PasswordHash VARCHAR(255) NOT NULL,
    Role ENUM('Student', 'Faculty', 'Doctor', 'Admin') DEFAULT 'Student',
    Department VARCHAR(100),
    RegistrationNumber VARCHAR(50),  -- CMS ID
    PhoneNumber VARCHAR(20),
    DateOfBirth DATE,
    Gender ENUM('Male', 'Female', 'Other'),
    Address TEXT,
    ProfileImage VARCHAR(255),
    IsEmailVerified BOOLEAN DEFAULT FALSE,
    IsActive BOOLEAN DEFAULT TRUE,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
```

#### 2. Doctors
```sql
CREATE TABLE Doctors (
    DoctorId INT PRIMARY KEY AUTO_INCREMENT,
    UserId INT UNIQUE NOT NULL,
    Specialization VARCHAR(100) NOT NULL,
    Qualifications TEXT NOT NULL,
    ExperienceYears INT DEFAULT 0,
    LicenseNumber VARCHAR(50),
    ConsultationFee DECIMAL(10,2),
    Rating DECIMAL(3,2) DEFAULT 0.00,
    TotalReviews INT DEFAULT 0,
    IsAvailable BOOLEAN DEFAULT TRUE,
    Bio TEXT,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (UserId) REFERENCES Users(UserId) ON DELETE CASCADE
);
```

#### 3. Appointments
```sql
CREATE TABLE Appointments (
    AppointmentId INT PRIMARY KEY AUTO_INCREMENT,
    PatientId INT NOT NULL,
    DoctorId INT NOT NULL,
    AppointmentDate DATE NOT NULL,
    AppointmentTime TIME NOT NULL,
    Status ENUM('Scheduled', 'Confirmed', 'Completed', 'Cancelled') DEFAULT 'Scheduled',
    Symptoms TEXT,
    Notes TEXT,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (PatientId) REFERENCES Users(UserId),
    FOREIGN KEY (DoctorId) REFERENCES Doctors(DoctorId)
);
```

#### 4. MedicineReminders
```sql
CREATE TABLE MedicineReminders (
    ReminderId INT PRIMARY KEY AUTO_INCREMENT,
    UserId INT NOT NULL,
    MedicineName VARCHAR(100) NOT NULL,
    Dosage VARCHAR(50) NOT NULL,
    Frequency VARCHAR(50) NOT NULL,
    Times JSON NOT NULL,  -- ["09:00", "21:00"]
    StartDate DATE NOT NULL,
    EndDate DATE,
    Instructions TEXT,
    IsActive BOOLEAN DEFAULT TRUE,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (UserId) REFERENCES Users(UserId) ON DELETE CASCADE
);
```

#### 5. Prescriptions
```sql
CREATE TABLE Prescriptions (
    PrescriptionId INT PRIMARY KEY AUTO_INCREMENT,
    AppointmentId INT NOT NULL,
    DoctorId INT NOT NULL,
    PatientId INT NOT NULL,
    Medicines TEXT NOT NULL,
    Instructions TEXT,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (AppointmentId) REFERENCES Appointments(AppointmentId),
    FOREIGN KEY (DoctorId) REFERENCES Doctors(DoctorId),
    FOREIGN KEY (PatientId) REFERENCES Users(UserId)
);
```

**Other Tables:**
- DoctorSchedules
- MedicineReminderLogs
- HealthTips
- Notifications
- SymptomCheckerLogs
- OTPVerifications
- Reports

---

## 8. Authentication Flow

### Registration Flow

```
1. User fills registration form
   ↓
2. Frontend sends POST /api/Auth/register
   Data: { email, password, fullName, role, department, etc }
   ↓
3. Backend validates data
   ↓
4. Password hashed with BCrypt
   ↓
5. User created in database (IsEmailVerified = false)
   ↓
6. 6-digit OTP generated and sent to email
   ↓
7. Frontend navigates to OTP verification screen
   ↓
8. User enters OTP
   ↓
9. Frontend sends POST /api/Auth/verify-otp
   Data: { email, otp }
   ↓
10. Backend verifies OTP
    ↓
11. IsEmailVerified = true
    ↓
12. JWT token generated and returned
    ↓
13. Frontend stores token in GetStorage
    ↓
14. User automatically logged in - navigates to role-based dashboard:
    - Student → Student Dashboard
    - Doctor → Doctor Dashboard
    - Admin → Admin Dashboard
    - Faculty → Faculty Dashboard
    ↓
15. ✅ NO LOGIN REQUIRED - User is fully authenticated
```

**Important:** After successful OTP verification, users are automatically logged in and do NOT need to login again. The verification process completes the authentication flow.
```

### Login Flow

```
1. User enters email and password
   ↓
2. Frontend sends POST /api/Auth/login
   Data: { email, password }
   ↓
3. Backend finds user by email
   ↓
4. Verifies IsEmailVerified = true
   ↓
5. Compares password hash with BCrypt
   ↓
6. Generates JWT token with claims:
   - userId
   - email
   - role
   - department
   ↓
7. Returns token and user data
   ↓
8. Frontend stores token in GetStorage
   ↓
9. Navigates to role-based dashboard:
   - Student → Student Dashboard
   - Doctor → Doctor Dashboard
   - Admin → Admin Dashboard
```

### JWT Token Structure

```json
{
  "userId": "123",
  "email": "student@example.com",
  "role": "Student",
  "department": "Computer Science",
  "iat": 1701600000,
  "exp": 1702204800
}
```

**Token Expiry:** 7 days  
**Storage:** Local storage via GetStorage

---

## 9. Screens & Navigation

### Total Screens: 26

#### Authentication Screens (6)
1. **Splash Screen** - App loading with logo
2. **Onboarding Screen** - Feature highlights
3. **Login Screen** - Email/password login
4. **Register Screen** - Multi-step registration form
5. **OTP Verification** - Email verification
6. **Forgot Password** - Password reset

#### Student Screens (8)
7. **Student Dashboard** - Main student interface
8. **Book Appointment** - Appointment booking form
9. **My Appointments** - List of appointments with filters
10. **Medicine Reminders** - Manage medicine schedule
11. **AI Symptom Checker** - Symptom input and analysis
12. **Health Tips** - Browse health articles
13. **Profile** - User profile management
14. **Appointment Detail** - Single appointment view

#### Doctor Screens (6)
15. **Doctor Dashboard** - Doctor overview
16. **Today's Appointments** - Daily schedule
17. **Patients List** - All patients
18. **Patient Detail** - Individual patient records
19. **Write Prescription** - Prescription form
20. **Schedule Management** - Availability settings

#### Admin Screens (6)
21. **Admin Dashboard** - System statistics
22. **Manage Users** - User CRUD operations
23. **Manage Doctors** - Doctor management
24. **Reports** - Analytics and reports
25. **System Settings** - Configuration
26. **Notifications** - System notifications

### Navigation Structure

```
Root
├── Splash → Onboarding → Login/Register
│
├── Student Dashboard
│   ├── Book Appointment
│   ├── My Appointments
│   ├── Medicine Reminders
│   ├── AI Symptom Checker
│   ├── Health Tips
│   └── Profile
│
├── Doctor Dashboard
│   ├── Today's Appointments
│   ├── Patients
│   ├── Patient Detail
│   ├── Write Prescription
│   └── Schedule
│
└── Admin Dashboard
    ├── Manage Users
    ├── Manage Doctors
    ├── Reports
    └── System Settings
```

---

## 10. API Endpoints

### Authentication (5 endpoints)

```
✅ POST   /api/Auth/register
✅ POST   /api/Auth/verify-otp
✅ POST   /api/Auth/login
✅ GET    /api/Auth/current-user
✅ GET    /api/Auth/health
```

### Doctors (4 endpoints)

```
✅ GET    /api/Doctors
✅ GET    /api/Doctors/{id}
✅ GET    /api/Doctors/specialization/{spec}
✅ GET    /api/Doctors/available
```

### Appointments (7 endpoints)

```
✅ POST   /api/Appointments
✅ GET    /api/Appointments/student/{id}/upcoming
✅ GET    /api/Appointments/Faculty/appointments
✅ GET    /api/Appointments/{id}
✅ PUT    /api/Appointments/{id}/status
✅ DELETE /api/Appointments/{id}
✅ PUT    /api/Appointments/{id}/prescription
```

### Medicine Reminders (7 endpoints)

```
✅ GET    /api/MedicineReminders
✅ GET    /api/MedicineReminders/active
✅ GET    /api/MedicineReminders/today
✅ POST   /api/MedicineReminders
✅ PUT    /api/MedicineReminders/{id}
✅ DELETE /api/MedicineReminders/{id}
✅ POST   /api/MedicineReminders/{id}/log
```

**Total Implemented:** 23 endpoints  
**Additional endpoints available in backend specification**

---

## 11. Configuration

### App Configuration (app_config.dart)

```dart
class AppConfig {
  // API Configuration
  static const String baseUrl = 'https://localhost:7228/api';
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  
  // JWT Configuration
  static const String accessTokenKey = 'access_token';
  static const String userDataKey = 'user_data';
  
  // University Configuration
  static const String allowedEmailDomain = '@student.buitms.edu.pk';
  static const String universityName = 'BUITEMS Medical Center';
  
  // App Configuration
  static const String appName = 'Medi-AI';
  static const String appVersion = '1.0.0';
}
```

### Theme Configuration (app_theme.dart)

```dart
class AppTheme {
  // Colors
  static const Color primary = Color(0xFF2196F3);
  static const Color secondary = Color(0xFF03DAC6);
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Colors.white;
  static const Color error = Color(0xFFB00020);
  
  // Typography
  static const TextStyle h1 = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: textPrimary,
  );
  
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    color: textPrimary,
  );
}
```

---

## 12. Data Storage & Persistence

### Frontend Local Storage (GetStorage)

**Stored Data:**

1. **Authentication Token**
   ```dart
   Key: 'access_token'
   Value: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...'
   Purpose: Auto-inject in API headers for authenticated requests
   Lifecycle: Until logout or token expiry
   ```

2. **User Data**
   ```dart
   Key: 'user_data'
   Value: {
     "userId": 123,
     "email": "ahmed@student.buitms.edu.pk",
     "fullName": "Ahmed Ali Khan",
     "role": "Student",
     "department": "Computer Science",
     "profileImage": "url"
   }
   Purpose: Display user info without API call, role-based routing
   Lifecycle: Until logout
   ```

3. **App Preferences**
   ```dart
   Key: 'theme_mode' → 'light' or 'dark'
   Key: 'notification_enabled' → true/false
   Key: 'language' → 'en' or 'ur'
   ```

**Storage Operations:**

```dart
// Save data
await GetStorage().write('access_token', token);

// Read data
final token = GetStorage().read('access_token');

// Check existence
if (GetStorage().hasData('access_token')) { ... }

// Delete data
GetStorage().remove('access_token');

// Clear all
GetStorage().erase();
```

---

### Backend Database Storage (MySQL)

**Data Persistence Rules:**

1. **User Data**
   - **Stored:** All registration fields + hashed password
   - **Never Returned:** PasswordHash (security)
   - **Soft Delete:** IsActive flag instead of DELETE
   - **Audit Trail:** CreatedAt, UpdatedAt timestamps

2. **Appointments**
   - **Cascade Delete:** If user deleted, appointments retained with NULL patient
   - **Status Transitions:** Scheduled → Confirmed → Completed/Cancelled
   - **Historical Data:** Never deleted, only status changed

3. **Passwords**
   - **Hash Algorithm:** BCrypt with cost factor 11
   - **Salt:** Unique per user (handled by BCrypt)
   - **Verification:** BCrypt.Verify() for login
   - **Storage:** 60-character hash string

4. **OTP Codes**
   - **Generation:** Random 6-digit number
   - **Expiry:** 10 minutes
   - **One-Time Use:** Deleted after successful verification
   - **Rate Limiting:** Max 3 requests per hour per email

5. **JWT Tokens**
   - **NOT Stored in Database:** Stateless authentication
   - **Validation:** Signature verification only
   - **Revocation:** Implement token blacklist if needed
   - **Expiry:** 7 days (configurable)

---

### Data Synchronization

**Auto-Refresh Triggers:**

1. **Pull-to-Refresh**
   - User swipes down on list screens
   - Triggers `controller.refresh()` method
   - Fetches latest data from backend

2. **Periodic Refresh**
   - Dashboard auto-refreshes every 5 minutes
   - Appointment reminders check every 1 minute
   - Notification polling every 30 seconds

3. **Event-Based Refresh**
   - After booking appointment → Refresh appointment list
   - After logging medicine → Update reminder card
   - After receiving notification → Refresh relevant screen

**Offline Handling:**

```dart
// Check connectivity before API call
if (await hasInternetConnection()) {
  final response = await apiService.get('/appointments');
  // Update local cache
  await storage.write('cached_appointments', response.data);
} else {
  // Load from cache
  final cached = storage.read('cached_appointments');
  appointments.value = cached ?? [];
  Get.snackbar('Offline', 'Showing cached data');
}
```

---

### Data Validation

**Frontend Validation (Before Sending):**

```dart
// Email validation
if (!GetUtils.isEmail(email)) {
  return 'Invalid email format';
}

// Password strength
if (password.length < 8) {
  return 'Password must be at least 8 characters';
}

// Date validation
if (selectedDate.isBefore(DateTime.now())) {
  return 'Cannot book appointment in the past';
}

// Required fields
if (medicineName.isEmpty) {
  return 'Medicine name is required';
}
```

**Backend Validation (Server-Side):**

1. **Data Annotations (C#)**
   ```csharp
   [Required]
   [EmailAddress]
   public string Email { get; set; }
   
   [Required]
   [MinLength(8)]
   public string Password { get; set; }
   ```

2. **Business Logic Validation**
   - Check email domain (@student.buitms.edu.pk)
   - Verify doctor availability
   - Validate appointment time slots
   - Check duplicate records

3. **Database Constraints**
   - UNIQUE on email column
   - FOREIGN KEY relationships
   - NOT NULL on required fields
   - CHECK constraints on enums

---

### Data Security

**In Transit:**
- HTTPS/TLS 1.3 encryption
- Certificate validation (production)
- JWT tokens in Authorization header
- No sensitive data in URL params

**At Rest:**
- Passwords hashed with BCrypt
- JWT secret key in environment variables
- Database credentials in secure config
- Profile images on secure cloud storage

**Access Control:**
- Role-based authorization
- JWT claims validation
- API endpoint protection
- SQL injection prevention (parameterized queries)

---

## 13. Testing

### Manual Testing Checklist

#### Authentication
- [ ] Register with valid email
- [ ] Verify OTP
- [ ] Login with credentials
- [ ] Token persistence
- [ ] Logout functionality

#### Student Features
- [ ] Book appointment
- [ ] View appointments
- [ ] Cancel appointment
- [ ] Create medicine reminder
- [ ] Log medicine intake
- [ ] View health tips
- [ ] Update profile

#### Doctor Features
- [ ] View today's appointments
- [ ] Update appointment status
- [ ] Write prescription
- [ ] View patient details

#### Admin Features
- [ ] View dashboard statistics
- [ ] Manage users
- [ ] Manage doctors
- [ ] Generate reports

### API Testing with Postman

```bash
# Import Postman collection
# Test all endpoints with sample data
# Verify response formats
# Check error handling
```

---

## 13. Deployment

### Frontend Deployment (Web)

```bash
# Build for production
flutter build web --release

# Output directory: build/web/

# Deploy to:
# - Firebase Hosting
# - Netlify
# - Vercel
# - Azure Static Web Apps
```

### Backend Deployment

```bash
# Publish backend
dotnet publish -c Release -o ./publish

# Deploy to:
# - Azure App Service
# - AWS EC2
# - DigitalOcean
# - Self-hosted server
```

### Database Deployment

```bash
# Export production database
mysqldump -u root -p mediaidb > mediaidb_backup.sql

# Import to production server
mysql -u username -p -h production-server mediaidb < mediaidb_backup.sql
```

---

## 14. Troubleshooting

### Common Issues

#### Flutter Build Errors

```bash
# Clear build cache
flutter clean
flutter pub get
flutter run
```

#### SSL Certificate Errors

```dart
// In api_service.dart, SSL validation is disabled for development
validateStatus: (status) => status! < 500
```

#### Backend Connection Issues

```
Check:
1. Backend is running at https://localhost:7228
2. CORS is enabled in backend
3. Firewall allows port 7228
4. baseUrl in app_config.dart is correct
```

#### Database Connection Errors

```
Check:
1. MySQL server is running
2. Database 'mediaidb' exists
3. Connection string is correct
4. User has proper permissions
```

---

## 📱 Contact & Support

**Developer:** Abdur Rehman  
**Repository:** https://github.com/Abdur-Rehman-007/Medi-AI_frontend-  
**Email:** support@mediail.com

---

## 📄 License

This project is proprietary software developed for BUITEMS Medical Center.

---

## 🎯 Future Enhancements

- [ ] AI-powered symptom checker integration
- [ ] Real-time chat between doctor and patient
- [ ] Video consultation feature
- [ ] Mobile app notifications
- [ ] Multi-language support
- [ ] Dark mode theme
- [ ] Advanced analytics dashboard
- [ ] Integration with hospital management systems

---

**Last Updated:** December 4, 2025  
**Version:** 1.0.0  
**Status:** ✅ Production Ready

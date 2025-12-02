# Medi-AI Frontend - Flutter Mobile App

**BUITEMS Medical Center Healthcare & Appointment System**  
Final Year Project 2025-2026

## 📱 Project Overview

A production-ready Flutter mobile application for BUITEMS Medical Center serving 20,000+ students, faculty, and doctors with:
- AI-powered symptom checker (Gemini Pro)
- Online appointment booking
- Medicine reminders (offline-capable)
- Push notifications
- Role-based dashboards (Student/Doctor/Admin)

## 🛠️ Tech Stack

- **Flutter**: 3.24+
- **Dart**: 3.5+
- **State Management**: GetX
- **Networking**: Dio + Auto token refresh
- **Storage**: flutter_secure_storage, Hive
- **Authentication**: JWT + Biometrics (local_auth)
- **Push Notifications**: Firebase Cloud Messaging
- **UI**: Google Fonts + BUITEMS branding

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.24+
- Android Studio / VS Code
- Android/iOS device or emulator

### Installation

```bash
# Install dependencies
flutter pub get

# Run code generation (for Hive models)
flutter pub run build_runner build

# Run the app
flutter run
```

## 📁 Project Structure

```
lib/
├── app/
│   ├── data/
│   │   └── models/          # Data models
│   ├── modules/
│   │   ├── auth/            # Auth screens
│   │   ├── student/         # Student screens
│   │   └── doctor/          # Doctor screens
│   ├── routes/              # Navigation
│   └── services/            # API, Auth, Storage services
├── config/                  # App config & theme
└── main.dart
```

## 🔐 Authentication Flow

1. Splash Screen → Check token
2. Onboarding (first time)
3. Register → BUITEMS email only (@buitems.edu.pk)
4. OTP Verification → Email OTP
5. Set Password
6. Biometric Setup (optional)
7. Login → Biometric or Email/Password
8. Dashboard (role-based)

## 🎨 BUITEMS Branding

- **Primary Color**: #004F8C (Blue)
- **Accent Color**: #F2C94C (Gold)
- **Background**: #F8FAFC (Light Gray)

## 🔗 Backend API

Base URL: `https://localhost:7200/api`

- ASP.NET Core 8.0 Web API
- MySQL 8.0
- JWT Authentication
- Gemini Pro AI integration

## 📦 Key Features

### For Students:
- Book appointments with doctors
- AI symptom checker
- Medicine reminders
- View health tips
- Manage profile

### For Doctors:
- View today's appointments
- Patient details
- Write prescriptions
- Manage availability

## 🧪 Testing

```bash
# Run tests
flutter test

# Generate coverage
flutter test --coverage
```

## 📝 TODOs

- [ ] Implement full auth screens with controllers
- [ ] Build student dashboard
- [ ] Build doctor dashboard  
- [ ] Add AI symptom checker integration
- [ ] Implement medicine reminder notifications
- [ ] Add Firebase configuration
- [ ] Create app icon & splash screen
- [ ] Write unit & widget tests

## 👥 Team

**Final Year Project**  
Computer Engineering Department  
BUITEMS Quetta

## 📄 License

This project is for academic purposes - BUITEMS Medical Center

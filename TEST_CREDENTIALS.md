# Medi-AI Test Login Credentials

## Test Accounts for Dashboard Testing

Use these credentials to test different user roles and their respective dashboards:

### 1. Student Account
- **Email:** `student@buitms.edu.pk`
- **Password:** `123456`
- **Dashboard:** Student Dashboard
- **Features:** Book appointments, AI symptom checker, medicine reminders, health tips

### 2. Faculty Account
- **Email:** `faculty@buitms.edu.pk`
- **Password:** `123456`
- **Dashboard:** Faculty Dashboard
- **Features:** Book appointments, AI symptom checker, health tips, view appointments

### 3. Doctor Account
- **Email:** `doctor@buitms.edu.pk`
- **Password:** `123456`
- **Dashboard:** Doctor Dashboard
- **Features:** View patients, today's appointments, manage schedule, patient details

### 4. Admin Account
- **Email:** `admin@buitms.edu.pk`
- **Password:** `123456`
- **Dashboard:** Admin Dashboard
- **Features:** Manage users, doctors, system settings, view reports, system statistics

---

## Quick Test Guide

1. **Start the app:**
   ```bash
   flutter run -d chrome
   ```

2. **Login with any test account** from above

3. **Verify dashboard routing:**
   - Each role should navigate to their specific dashboard
   - Check that all UI elements load correctly
   - Test navigation drawer and quick actions

4. **Test features:**
   - Pull to refresh
   - Navigation between screens
   - Logout functionality

---

## Backend Integration Notes

These are **mock credentials** for frontend testing only. When connecting to the real ASP.NET Core backend:

- The backend should return a JWT token with user role
- The AuthService will validate credentials against the API
- Current mock authentication is at: `lib/app/services/auth_service.dart`

### Backend Endpoints Required:
- `POST /api/Auth/login` - Returns user data with role
- `POST /api/Auth/register` - Creates new user
- `POST /api/Auth/verify-otp` - Verifies email OTP
- `GET /api/Auth/current-user` - Gets current user profile

---

## Role-Based Features

| Feature | Student | Faculty | Doctor | Admin |
|---------|---------|---------|--------|-------|
| Book Appointments | ✅ | ✅ | ❌ | ❌ |
| AI Symptom Checker | ✅ | ✅ | ❌ | ❌ |
| View Appointments | ✅ | ✅ | ✅ | ✅ |
| Manage Patients | ❌ | ❌ | ✅ | ✅ |
| System Settings | ❌ | ❌ | ❌ | ✅ |
| Manage Users | ❌ | ❌ | ❌ | ✅ |
| Health Tips | ✅ | ✅ | ❌ | ❌ |
| Medicine Reminders | ✅ | ❌ | ❌ | ❌ |

---

## Troubleshooting

**Login fails?**
- Check that you're using `@buitms.edu.pk` domain
- Verify password is correct (case-sensitive)
- Check browser console for errors

**Wrong dashboard appears?**
- Check the user role in the login response
- Verify routing logic in `login_controller.dart`

**App won't start?**
- Run `flutter clean` then `flutter pub get`
- Check that all dependencies are installed
- Verify Chrome is available for web testing

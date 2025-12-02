# 🎯 FLUTTER-BACKEND INTEGRATION PATH

**Status:** Ready to Start  
**Date:** December 2, 2025

---

## ✅ **ERRORS FIXED**

1. ✅ Missing `emailVerified` parameter in User model - FIXED
2. ✅ Backend URL changed from HTTPS to HTTP for web testing
3. ✅ GlobalKey duplicate warning (harmless, will resolve on full restart)

---

## 📍 **YOUR CURRENT POSITION**

✅ **Flutter App:** Compiled and running in Chrome  
❌ **Backend API:** Not running (connection refused)  
⏳ **Next Step:** Start your ASP.NET Core backend

---

## 🚀 **PATH TO FOLLOW**

### **STEP 1: START YOUR BACKEND** ⬅️ YOU ARE HERE

Open your backend project and run it:

```bash
cd "path\to\your\backend\project"
dotnet run
```

**Expected Output:**
```
Now listening on: http://localhost:7102
Application started. Press Ctrl+C to shut down.
```

**Verify Backend is Running:**
- Open browser: `http://localhost:7102`
- Should see: "Medi-AI API is running"
- Swagger UI: `http://localhost:7102/swagger`

---

### **STEP 2: RESTART FLUTTER APP**

Once backend is running, restart Flutter:

1. In terminal, press `q` to quit current app
2. Run: `flutter run -d chrome --web-browser-flag "--disable-web-security"`
3. Wait for app to launch in Chrome

---

### **STEP 3: TEST LOGIN**

In the Flutter app:

1. Click **"Login"** button
2. Enter credentials:
   ```
   Email: student@buitms.edu.pk
   Password: 123456
   ```
3. Click **"Sign In"**

**Expected Result:**
- ✅ API call to `POST http://localhost:7102/api/Auth/login`
- ✅ JWT token received
- ✅ Navigate to Student Dashboard

**If Login Fails:**
- Check backend console for errors
- Check Flutter DevTools console for API response
- Verify user exists in database

---

### **STEP 4: TEST REGISTRATION (Optional)**

1. Click **"Register"**
2. Fill in details:
   ```
   Full Name: Test Student
   Email: test@buitms.edu.pk
   Password: Test@123
   Role: Student
   Department: Computer Science
   Registration Number: 20F-1234
   ```
3. Click **"Register"**

**Expected Result:**
- ✅ API call to `POST http://localhost:7102/api/Auth/register`
- ✅ OTP sent (check backend console)
- ✅ Navigate to OTP verification screen

**Backend Console Shows:**
```
[EmailService] OTP for user 5: 123456
```

---

### **STEP 5: VERIFY BACKEND ENDPOINTS**

Use Swagger UI to test endpoints:

1. Open: `http://localhost:7102/swagger`
2. Expand **Auth** section
3. Test these endpoints:
   - POST /api/Auth/login
   - POST /api/Auth/register
   - GET /api/Auth/current-user

---

### **STEP 6: INTEGRATE DOCTORS API**

Once auth works, replace mock doctors with real API:

**File:** `lib/app/modules/student/book_appointment/book_appointment_screen.dart`

1. Create `DoctorsService` (see `FLUTTER_BACKEND_INTEGRATION.md` Step 6)
2. Replace `_loadDoctors()` method with API call
3. Hot reload (`r` in terminal)
4. Verify doctors list loads from backend

---

### **STEP 7: INTEGRATE APPOINTMENTS**

**File:** `lib/app/modules/student/my_appointments/my_appointments_screen.dart`

1. Create `AppointmentsService`
2. Replace mock appointments with API call
3. Test booking appointment
4. Verify appointment shows in list

---

### **STEP 8: INTEGRATE MEDICINE REMINDERS**

**File:** `lib/app/modules/student/medicine_reminders/medicine_reminders_screen.dart`

1. Create `RemindersService` (see integration guide)
2. Replace mock reminders
3. Test create reminder with multiple times: `['9:00 AM', '9:00 PM']`
4. Verify reminder saved correctly

---

## 🐛 **TROUBLESHOOTING**

### **Issue: Backend Not Running**
```
⛔ API Error: No internet connection
🐛 REQUEST[POST] => http://localhost:7102/api/Auth/login
```

**Solution:**
- Start your backend: `dotnet run`
- Verify it's listening on port 7102
- Check firewall settings

---

### **Issue: Port Already in Use**
```
Error: Failed to bind to address http://127.0.0.1:7102
```

**Solution:**
Find process using port 7102:
```powershell
netstat -ano | findstr :7102
taskkill /PID <process_id> /F
```

---

### **Issue: Database Connection Error**
```
Error: Unable to connect to MySQL
```

**Solution:**
1. Start MySQL service
2. Verify connection string in `appsettings.json`
3. Check database exists: `mediaidb`
4. Run migrations if needed

---

### **Issue: CORS Error**
```
Access to XMLHttpRequest blocked by CORS policy
```

**Solution:**
Backend `Program.cs` should have:
```csharp
builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowAll", builder =>
    {
        builder.AllowAnyOrigin()
               .AllowAnyMethod()
               .AllowAnyHeader();
    });
});

app.UseCors("AllowAll");
```

---

### **Issue: 401 Unauthorized**
```
Error: 401 Unauthorized
```

**Solution:**
- Token expired (re-login)
- Token not being sent (check headers)
- User not verified (check emailVerified)

---

### **Issue: GlobalKey Duplicate Warning**
```
Duplicate GlobalKey detected in widget tree
```

**Solution:**
- This is a hot reload issue, harmless
- Stop app (`q` in terminal)
- Full restart: `flutter run -d chrome --web-browser-flag "--disable-web-security"`

---

## 📊 **INTEGRATION CHECKLIST**

### **Phase 1: Setup** ⬅️ CURRENT PHASE
- [x] Fix compilation errors
- [x] Update AppConfig to HTTP
- [x] Add emailVerified parameter
- [ ] **Start backend server** ⬅️ NEXT TASK
- [ ] Verify backend running
- [ ] Test Swagger endpoints

### **Phase 2: Authentication**
- [ ] Test login with existing user
- [ ] Verify token saved
- [ ] Test navigation to dashboard
- [ ] Test register new user
- [ ] Test OTP verification
- [ ] Test logout

### **Phase 3: Doctors Integration**
- [ ] Create DoctorsService
- [ ] Replace mock doctors
- [ ] Test doctors list
- [ ] Test doctor details
- [ ] Test doctor search/filter

### **Phase 4: Appointments Integration**
- [ ] Create AppointmentsService
- [ ] Replace mock appointments
- [ ] Test book appointment
- [ ] Test view appointments
- [ ] Test cancel appointment

### **Phase 5: Medicine Reminders**
- [ ] Create RemindersService
- [ ] Replace mock reminders
- [ ] Test create reminder
- [ ] Test log medicine
- [ ] Test reminder notifications

### **Phase 6: Profile & Settings**
- [ ] Test view profile
- [ ] Test update profile
- [ ] Test upload photo
- [ ] Test change password

---

## 🎯 **SUCCESS CRITERIA**

You'll know integration is successful when:

✅ **Login Flow:**
- User logs in → API call succeeds → Token saved → Dashboard shows

✅ **Real Data:**
- Doctors list loads from database
- Appointments show real data
- Medicine reminders sync with backend

✅ **Persistence:**
- Close app → Reopen → Still logged in
- Token stored securely
- User data persists

---

## 📞 **NEED HELP?**

**Check These:**
1. Backend console for API errors
2. Flutter DevTools console (F12 in Chrome)
3. Network tab in DevTools for API calls
4. Swagger UI for testing endpoints

**Common Logs to Look For:**

Backend:
```
[2025-12-02 10:30:15] POST /api/Auth/login - 200 OK
[2025-12-02 10:30:15] Token generated for user: student@buitms.edu.pk
```

Flutter:
```
🐛 REQUEST[POST] => http://localhost:7102/api/Auth/login
✅ RESPONSE[200] => {"success":true,"data":{"token":"..."}}
```

---

## 🚀 **QUICK START COMMANDS**

**Terminal 1 (Backend):**
```bash
cd "path\to\backend"
dotnet run
```

**Terminal 2 (Flutter):**
```bash
cd "f:\Last day project\Medi-AI Frontend"
flutter run -d chrome --web-browser-flag "--disable-web-security"
```

**Browser:**
- App: Auto-opens in Chrome
- Swagger: http://localhost:7102/swagger
- API: http://localhost:7102

---

**⏭️ NEXT ACTION:** Start your ASP.NET Core backend with `dotnet run`

Good luck! 🚀

# 🏥 MEDI-AI BACKEND - COMPLETE SPECIFICATION FOR DEVELOPERS

**Project:** Medi-AI Medical Center Management System  
**Frontend:** Flutter (Complete - 26 screens)  
**Backend:** ASP.NET Core Web API (.NET 8.0)  
**Database:** MySQL 8.0+  
**Date:** December 2, 2025

---

## 📋 TABLE OF CONTENTS

1. [Project Overview](#project-overview)
2. [Technology Stack](#technology-stack)
3. [Database Schema](#database-schema)
4. [Project Structure](#project-structure)
5. [API Endpoints Required](#api-endpoints-required)
6. [Models & DTOs](#models--dtos)
7. [Controllers Implementation](#controllers-implementation)
8. [Authentication & Security](#authentication--security)
9. [Email Service](#email-service)
10. [Error Handling](#error-handling)
11. [Testing Instructions](#testing-instructions)

---

## 1. PROJECT OVERVIEW

### **Purpose**
Medical center management system for BUITEMS university with:
- Student health services
- Doctor appointment management
- Medicine reminder tracking
- Admin dashboard and reports

### **Users**
- **Students:** Book appointments, track medicines, view health tips
- **Doctors:** Manage schedules, write prescriptions, view appointments
- **Admin:** Manage doctors, view reports, system configuration
- **Faculty:** Access health services (similar to students)

### **Key Features**
- JWT Authentication with OTP verification
- Role-based access control
- Appointment booking system
- Medicine reminder with notifications
- Health tips management
- Prescription management
- Reports and analytics

---

## 2. TECHNOLOGY STACK

### **Required NuGet Packages**

```xml
<ItemGroup>
  <!-- Database -->
  <PackageReference Include="Microsoft.EntityFrameworkCore" Version="9.0.0" />
  <PackageReference Include="Microsoft.EntityFrameworkCore.Design" Version="9.0.0" />
  <PackageReference Include="Pomelo.EntityFrameworkCore.MySql" Version="9.0.0" />
  
  <!-- Authentication -->
  <PackageReference Include="Microsoft.AspNetCore.Authentication.JwtBearer" Version="8.0.0" />
  <PackageReference Include="System.IdentityModel.Tokens.Jwt" Version="8.0.0" />
  <PackageReference Include="BCrypt.Net-Next" Version="4.0.3" />
  
  <!-- Documentation -->
  <PackageReference Include="Swashbuckle.AspNetCore" Version="6.5.0" />
  
  <!-- Utilities -->
  <PackageReference Include="FluentValidation.AspNetCore" Version="11.3.0" />
</ItemGroup>
```

### **.NET SDK**
- .NET 8.0 SDK or higher

### **Database**
- MySQL 8.0 or higher
- Database Name: `mediaidb`

---

## 3. DATABASE SCHEMA

### **Database File Location**
The complete MySQL schema is provided in: `database/mediaidb.sql`

### **Key Tables**

1. **Users** - All user accounts (Students, Doctors, Admin, Faculty)
2. **Doctors** - Doctor profiles and specializations
3. **DoctorSchedules** - Doctor availability
4. **Appointments** - Appointment bookings
5. **Prescriptions** - Medical prescriptions
6. **MedicineReminders** - Medicine tracking
7. **MedicineReminderLogs** - Medicine intake logs
8. **HealthTips** - Health information articles
9. **Notifications** - System notifications
10. **Reports** - System reports
11. **SymptomCheckerLogs** - AI symptom checker history
12. **OTPVerifications** - OTP codes for email verification

### **Database Import Instructions**

```bash
# Create database
mysql -u root -p -e "CREATE DATABASE IF NOT EXISTS mediaidb;"

# Import schema
mysql -u root -p mediaidb < database/mediaidb.sql
```

---

## 4. PROJECT STRUCTURE

```
MediAIBackend/
├── Controllers/
│   ├── AuthController.cs           # Authentication endpoints
│   ├── DoctorsController.cs        # Doctor management
│   ├── AppointmentsController.cs   # Appointment management
│   ├── UsersController.cs          # User profile management
│   ├── MedicineRemindersController.cs
│   ├── HealthTipsController.cs
│   ├── NotificationsController.cs
│   ├── SymptomCheckerController.cs
│   └── ReportsController.cs
├── Models/
│   ├── User.cs
│   ├── Doctor.cs
│   ├── DoctorSchedule.cs
│   ├── Appointment.cs
│   ├── Prescription.cs
│   ├── MedicineReminder.cs
│   ├── MedicineReminderLog.cs
│   ├── HealthTip.cs
│   ├── Notification.cs
│   ├── Report.cs
│   ├── SymptomCheckerLog.cs
│   └── OTPVerification.cs
├── DTOs/
│   ├── Request/
│   │   ├── LoginRequest.cs
│   │   ├── RegisterRequest.cs
│   │   ├── VerifyOTPRequest.cs
│   │   ├── BookAppointmentRequest.cs
│   │   ├── MedicineReminderRequest.cs
│   │   └── ...
│   └── Response/
│       ├── ApiResponse.cs
│       ├── LoginResponse.cs
│       ├── UserResponse.cs
│       └── ...
├── Data/
│   └── AppDbContext.cs
├── Services/
│   ├── IAuthService.cs
│   ├── AuthService.cs
│   ├── IEmailService.cs
│   ├── EmailService.cs
│   ├── IJwtService.cs
│   └── JwtService.cs
├── Middleware/
│   └── ErrorHandlingMiddleware.cs
├── appsettings.json
├── appsettings.Development.json
└── Program.cs
```

---

## 5. API ENDPOINTS REQUIRED

### **5.1 Authentication Controller** (`/api/Auth`)

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| POST | `/register` | Register new user | No |
| POST | `/login` | User login | No |
| POST | `/verify-otp` | Verify email OTP | No |
| GET | `/current-user` | Get current user info | Yes |
| POST | `/forgot-password` | Request password reset | No |
| POST | `/reset-password` | Reset password with OTP | No |
| POST | `/resend-otp` | Resend OTP code | No |

### **5.2 Doctors Controller** (`/api/Doctors`)

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| GET | `/` | Get all doctors | Yes |
| GET | `/{id}` | Get doctor by ID | Yes |
| GET | `/available` | Get available doctors | Yes |
| GET | `/specializations` | Get list of specializations | Yes |
| POST | `/` | Create doctor (Admin only) | Yes (Admin) |
| PUT | `/{id}` | Update doctor | Yes (Admin) |
| DELETE | `/{id}` | Delete doctor | Yes (Admin) |
| GET | `/{id}/schedule` | Get doctor schedule | Yes |
| POST | `/{id}/schedule` | Set doctor schedule | Yes (Doctor/Admin) |
| PUT | `/{id}/schedule/{scheduleId}` | Update schedule | Yes (Doctor/Admin) |
| DELETE | `/{id}/schedule/{scheduleId}` | Delete schedule | Yes (Doctor/Admin) |
| GET | `/{id}/appointments` | Get doctor appointments | Yes (Doctor/Admin) |
| GET | `/{id}/statistics` | Get doctor statistics | Yes (Doctor/Admin) |
| PUT | `/{id}/status` | Update doctor status | Yes (Admin) |
| GET | `/search` | Search doctors | Yes |
| GET | `/{id}/available-slots` | Get available time slots | Yes |

### **5.3 Appointments Controller** (`/api/Appointments`)

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| POST | `/book` | Book new appointment | Yes (Student/Faculty) |
| GET | `/my-appointments` | Get user's appointments | Yes |
| GET | `/{id}` | Get appointment details | Yes |
| PUT | `/{id}/cancel` | Cancel appointment | Yes |
| PUT | `/{id}/reschedule` | Reschedule appointment | Yes |
| PUT | `/{id}/status` | Update appointment status | Yes (Doctor/Admin) |
| POST | `/{id}/prescription` | Add prescription | Yes (Doctor) |

### **5.4 Users Controller** (`/api/Users`)

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| GET | `/profile` | Get user profile | Yes |
| PUT | `/profile` | Update profile | Yes |
| POST | `/upload-photo` | Upload profile photo | Yes |
| POST | `/change-password` | Change password | Yes |
| GET | `/medical-history` | Get medical history | Yes |
| GET | `/prescriptions` | Get user prescriptions | Yes |

### **5.5 Medicine Reminders Controller** (`/api/MedicineReminders`)

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| POST | `/` | Create reminder | Yes |
| GET | `/` | Get all reminders | Yes |
| GET | `/{id}` | Get reminder by ID | Yes |
| PUT | `/{id}` | Update reminder | Yes |
| DELETE | `/{id}` | Delete reminder | Yes |
| POST | `/{id}/log` | Log medicine intake | Yes |
| GET | `/{id}/logs` | Get intake logs | Yes |
| GET | `/statistics` | Get compliance stats | Yes |

### **5.6 Health Tips Controller** (`/api/HealthTips`)

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| GET | `/` | Get all health tips | Yes |
| GET | `/{id}` | Get tip by ID | Yes |
| POST | `/` | Create health tip | Yes (Admin) |
| PUT | `/{id}` | Update health tip | Yes (Admin) |
| DELETE | `/{id}` | Delete health tip | Yes (Admin) |
| GET | `/categories` | Get tip categories | Yes |

### **5.7 Notifications Controller** (`/api/Notifications`)

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| GET | `/` | Get user notifications | Yes |
| GET | `/unread-count` | Get unread count | Yes |
| PUT | `/{id}/read` | Mark as read | Yes |
| PUT | `/mark-all-read` | Mark all as read | Yes |
| DELETE | `/{id}` | Delete notification | Yes |

### **5.8 Symptom Checker Controller** (`/api/SymptomChecker`)

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| POST | `/check` | Check symptoms (AI) | Yes |
| GET | `/history` | Get check history | Yes |

### **5.9 Reports Controller** (`/api/Reports`)

| Method | Endpoint | Description | Auth Required |
|--------|----------|-------------|---------------|
| GET | `/dashboard` | Get dashboard stats | Yes (Admin) |
| GET | `/appointments` | Appointments report | Yes (Admin) |
| GET | `/doctors` | Doctors performance | Yes (Admin) |

---

## 6. MODELS & DTOS

### **6.1 User Model** (`Models/User.cs`)

```csharp
public class User
{
    public int UserId { get; set; }
    public string FullName { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string PasswordHash { get; set; } = string.Empty;
    public string Role { get; set; } = "Student"; // Student, Doctor, Admin, Faculty
    public string? Department { get; set; }
    public string? RegistrationNumber { get; set; } // CMS ID
    public string? PhoneNumber { get; set; }
    public string? ProfileImage { get; set; }
    public bool EmailVerified { get; set; } = false;
    public bool IsActive { get; set; } = true;
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }

    // Navigation Properties
    public virtual ICollection<Appointment> Appointments { get; set; } = new List<Appointment>();
    public virtual ICollection<MedicineReminder> MedicineReminders { get; set; } = new List<MedicineReminder>();
    public virtual ICollection<Notification> Notifications { get; set; } = new List<Notification>();
}
```

### **6.2 Doctor Model** (`Models/Doctor.cs`)

```csharp
public class Doctor
{
    public int DoctorId { get; set; }
    public int UserId { get; set; }
    public string Specialization { get; set; } = string.Empty;
    public string Qualifications { get; set; } = string.Empty;
    public int ExperienceYears { get; set; }
    public string? LicenseNumber { get; set; }
    public decimal? ConsultationFee { get; set; }
    public decimal Rating { get; set; } = 0.0m;
    public int TotalReviews { get; set; } = 0;
    public bool IsAvailable { get; set; } = true;
    public string? Bio { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    // Navigation Properties
    public virtual User User { get; set; } = null!;
    public virtual ICollection<DoctorSchedule> Schedules { get; set; } = new List<DoctorSchedule>();
    public virtual ICollection<Appointment> Appointments { get; set; } = new List<Appointment>();
}
```

### **6.3 Appointment Model** (`Models/Appointment.cs`)

```csharp
public class Appointment
{
    public int AppointmentId { get; set; }
    public int PatientId { get; set; }
    public int DoctorId { get; set; }
    public DateTime AppointmentDate { get; set; }
    public TimeSpan AppointmentTime { get; set; }
    public string Status { get; set; } = "Scheduled"; // Scheduled, Completed, Cancelled, Rescheduled
    public string? Symptoms { get; set; }
    public string? Notes { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }

    // Navigation Properties
    public virtual User Patient { get; set; } = null!;
    public virtual Doctor Doctor { get; set; } = null!;
    public virtual Prescription? Prescription { get; set; }
}
```

### **6.4 MedicineReminder Model** (`Models/MedicineReminder.cs`)

```csharp
public class MedicineReminder
{
    public int ReminderId { get; set; }
    public int UserId { get; set; }
    public string MedicineName { get; set; } = string.Empty;
    public string Dosage { get; set; } = string.Empty;
    public string Frequency { get; set; } = string.Empty;
    public string Times { get; set; } = string.Empty; // JSON array: ["09:00", "21:00"]
    public DateTime StartDate { get; set; }
    public DateTime? EndDate { get; set; }
    public string? Instructions { get; set; }
    public bool IsActive { get; set; } = true;
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    // Navigation Properties
    public virtual User User { get; set; } = null!;
    public virtual ICollection<MedicineReminderLog> Logs { get; set; } = new List<MedicineReminderLog>();
}
```

### **6.5 HealthTip Model** (`Models/HealthTip.cs`)

```csharp
public class HealthTip
{
    public int TipId { get; set; }
    public string Title { get; set; } = string.Empty;
    public string Category { get; set; } = string.Empty; // General, Nutrition, Exercise, Mental Health, etc.
    public string Description { get; set; } = string.Empty;
    public string? Icon { get; set; }
    public string? Color { get; set; }
    public string? ImageUrl { get; set; }
    public bool IsActive { get; set; } = true;
    public int Priority { get; set; } = 0;
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }
}
```

### **6.6 Request DTOs**

#### **RegisterRequest.cs**
```csharp
public class RegisterRequest
{
    public string FullName { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string Password { get; set; } = string.Empty;
    public string Role { get; set; } = "Student";
    public string? Department { get; set; }
    public string? RegistrationNumber { get; set; }
    public string? PhoneNumber { get; set; }
}
```

#### **LoginRequest.cs**
```csharp
public class LoginRequest
{
    public string Email { get; set; } = string.Empty;
    public string Password { get; set; } = string.Empty;
}
```

#### **BookAppointmentRequest.cs**
```csharp
public class BookAppointmentRequest
{
    public int DoctorId { get; set; }
    public DateTime AppointmentDate { get; set; }
    public string AppointmentTime { get; set; } = string.Empty;
    public string? Symptoms { get; set; }
    public string? Notes { get; set; }
}
```

#### **MedicineReminderRequest.cs**
```csharp
public class MedicineReminderRequest
{
    public string MedicineName { get; set; } = string.Empty;
    public string Dosage { get; set; } = string.Empty;
    public string Frequency { get; set; } = string.Empty;
    public List<string> Times { get; set; } = new(); // ["09:00 AM", "09:00 PM"]
    public DateTime StartDate { get; set; }
    public DateTime? EndDate { get; set; }
    public string? Instructions { get; set; }
}
```

### **6.7 Response DTOs**

#### **ApiResponse.cs**
```csharp
public class ApiResponse<T>
{
    public bool Success { get; set; }
    public string Message { get; set; } = string.Empty;
    public T? Data { get; set; }
    public List<string>? Errors { get; set; }

    public static ApiResponse<T> SuccessResponse(T data, string message = "Success")
    {
        return new ApiResponse<T>
        {
            Success = true,
            Message = message,
            Data = data
        };
    }

    public static ApiResponse<T> ErrorResponse(string message, List<string>? errors = null)
    {
        return new ApiResponse<T>
        {
            Success = false,
            Message = message,
            Errors = errors
        };
    }
}
```

#### **LoginResponse.cs**
```csharp
public class LoginResponse
{
    public string Token { get; set; } = string.Empty;
    public int UserId { get; set; }
    public string Email { get; set; } = string.Empty;
    public string FullName { get; set; } = string.Empty;
    public string Role { get; set; } = string.Empty;
    public bool EmailVerified { get; set; }
}
```

---

## 7. CONTROLLERS IMPLEMENTATION

### **7.1 AuthController.cs**

```csharp
[ApiController]
[Route("api/[controller]")]
public class AuthController : ControllerBase
{
    private readonly IAuthService _authService;
    private readonly IJwtService _jwtService;
    private readonly AppDbContext _context;

    public AuthController(IAuthService authService, IJwtService jwtService, AppDbContext context)
    {
        _authService = authService;
        _jwtService = jwtService;
        _context = context;
    }

    [HttpPost("register")]
    public async Task<ActionResult<ApiResponse<object>>> Register([FromBody] RegisterRequest request)
    {
        // Validate email domain
        if (!request.Email.EndsWith("@buitms.edu.pk"))
        {
            return BadRequest(ApiResponse<object>.ErrorResponse("Only BUITMS email addresses are allowed"));
        }

        // Check if email already exists
        if (await _context.Users.AnyAsync(u => u.Email == request.Email))
        {
            return BadRequest(ApiResponse<object>.ErrorResponse("Email already registered"));
        }

        // Hash password
        string passwordHash = BCrypt.Net.BCrypt.HashPassword(request.Password, workFactor: 11);

        // Create user
        var user = new User
        {
            FullName = request.FullName,
            Email = request.Email,
            PasswordHash = passwordHash,
            Role = request.Role,
            Department = request.Department,
            RegistrationNumber = request.RegistrationNumber,
            PhoneNumber = request.PhoneNumber,
            EmailVerified = false,
            IsActive = true,
            CreatedAt = DateTime.UtcNow
        };

        _context.Users.Add(user);
        await _context.SaveChangesAsync();

        // Generate OTP
        var otp = new Random().Next(100000, 999999).ToString();
        var otpVerification = new OTPVerification
        {
            UserId = user.UserId,
            Email = user.Email,
            OtpCode = otp,
            ExpiresAt = DateTime.UtcNow.AddMinutes(10),
            IsUsed = false,
            CreatedAt = DateTime.UtcNow
        };

        _context.OTPVerifications.Add(otpVerification);
        await _context.SaveChangesAsync();

        // TODO: Send email with OTP (implement email service)
        Console.WriteLine($"[EmailService] OTP for user {user.UserId}: {otp}");

        return Ok(ApiResponse<object>.SuccessResponse(new
        {
            userId = user.UserId,
            message = "Registration successful. Please verify your email with OTP sent to your email."
        }));
    }

    [HttpPost("login")]
    public async Task<ActionResult<ApiResponse<LoginResponse>>> Login([FromBody] LoginRequest request)
    {
        // Find user
        var user = await _context.Users.FirstOrDefaultAsync(u => u.Email == request.Email);
        if (user == null)
        {
            return BadRequest(ApiResponse<LoginResponse>.ErrorResponse("Invalid email or password"));
        }

        // Verify password
        if (!BCrypt.Net.BCrypt.Verify(request.Password, user.PasswordHash))
        {
            return BadRequest(ApiResponse<LoginResponse>.ErrorResponse("Invalid email or password"));
        }

        // Check if email verified
        if (!user.EmailVerified)
        {
            return BadRequest(ApiResponse<LoginResponse>.ErrorResponse("Email not verified. Please verify your email first."));
        }

        // Check if active
        if (!user.IsActive)
        {
            return BadRequest(ApiResponse<LoginResponse>.ErrorResponse("Account is deactivated. Please contact admin."));
        }

        // Generate JWT token
        var token = _jwtService.GenerateToken(user);

        var response = new LoginResponse
        {
            Token = token,
            UserId = user.UserId,
            Email = user.Email,
            FullName = user.FullName,
            Role = user.Role,
            EmailVerified = user.EmailVerified
        };

        return Ok(ApiResponse<LoginResponse>.SuccessResponse(response, "Login successful"));
    }

    [HttpPost("verify-otp")]
    public async Task<ActionResult<ApiResponse<object>>> VerifyOTP([FromBody] VerifyOTPRequest request)
    {
        var otpRecord = await _context.OTPVerifications
            .Where(o => o.UserId == request.UserId && o.OtpCode == request.OtpCode && !o.IsUsed)
            .OrderByDescending(o => o.CreatedAt)
            .FirstOrDefaultAsync();

        if (otpRecord == null)
        {
            return BadRequest(ApiResponse<object>.ErrorResponse("Invalid OTP"));
        }

        if (otpRecord.ExpiresAt < DateTime.UtcNow)
        {
            return BadRequest(ApiResponse<object>.ErrorResponse("OTP has expired"));
        }

        // Mark OTP as used
        otpRecord.IsUsed = true;
        otpRecord.VerifiedAt = DateTime.UtcNow;

        // Mark user email as verified
        var user = await _context.Users.FindAsync(request.UserId);
        if (user != null)
        {
            user.EmailVerified = true;
            user.UpdatedAt = DateTime.UtcNow;
        }

        await _context.SaveChangesAsync();

        return Ok(ApiResponse<object>.SuccessResponse(new
        {
            message = "Email verified successfully"
        }));
    }

    [HttpGet("current-user")]
    [Authorize]
    public async Task<ActionResult<ApiResponse<object>>> GetCurrentUser()
    {
        var userId = int.Parse(User.FindFirst("userId")?.Value ?? "0");
        var user = await _context.Users.FindAsync(userId);

        if (user == null)
        {
            return NotFound(ApiResponse<object>.ErrorResponse("User not found"));
        }

        return Ok(ApiResponse<object>.SuccessResponse(new
        {
            userId = user.UserId,
            fullName = user.FullName,
            email = user.Email,
            role = user.Role,
            department = user.Department,
            registrationNumber = user.RegistrationNumber,
            phoneNumber = user.PhoneNumber,
            profileImage = user.ProfileImage,
            emailVerified = user.EmailVerified
        }));
    }
}
```

### **7.2 DoctorsController.cs**

```csharp
[ApiController]
[Route("api/[controller]")]
[Authorize]
public class DoctorsController : ControllerBase
{
    private readonly AppDbContext _context;

    public DoctorsController(AppDbContext context)
    {
        _context = context;
    }

    [HttpGet]
    public async Task<ActionResult<ApiResponse<List<object>>>> GetDoctors(
        [FromQuery] string? specialization = null,
        [FromQuery] bool? isAvailable = null,
        [FromQuery] double? minRating = null)
    {
        var query = _context.Doctors
            .Include(d => d.User)
            .Where(d => d.User.IsActive);

        if (!string.IsNullOrEmpty(specialization))
        {
            query = query.Where(d => d.Specialization == specialization);
        }

        if (isAvailable.HasValue)
        {
            query = query.Where(d => d.IsAvailable == isAvailable.Value);
        }

        if (minRating.HasValue)
        {
            query = query.Where(d => (double)d.Rating >= minRating.Value);
        }

        var doctors = await query.Select(d => new
        {
            doctorId = d.DoctorId,
            name = d.User.FullName,
            email = d.User.Email,
            specialization = d.Specialization,
            qualifications = d.Qualifications,
            experienceYears = d.ExperienceYears,
            consultationFee = d.ConsultationFee,
            rating = d.Rating,
            totalReviews = d.TotalReviews,
            isAvailable = d.IsAvailable,
            bio = d.Bio,
            profileImage = d.User.ProfileImage
        }).ToListAsync();

        return Ok(ApiResponse<List<object>>.SuccessResponse(doctors));
    }

    [HttpGet("{id}")]
    public async Task<ActionResult<ApiResponse<object>>> GetDoctor(int id)
    {
        var doctor = await _context.Doctors
            .Include(d => d.User)
            .Include(d => d.Schedules)
            .FirstOrDefaultAsync(d => d.DoctorId == id);

        if (doctor == null)
        {
            return NotFound(ApiResponse<object>.ErrorResponse("Doctor not found"));
        }

        var result = new
        {
            doctorId = doctor.DoctorId,
            name = doctor.User.FullName,
            email = doctor.User.Email,
            specialization = doctor.Specialization,
            qualifications = doctor.Qualifications,
            experienceYears = doctor.ExperienceYears,
            licenseNumber = doctor.LicenseNumber,
            consultationFee = doctor.ConsultationFee,
            rating = doctor.Rating,
            totalReviews = doctor.TotalReviews,
            isAvailable = doctor.IsAvailable,
            bio = doctor.Bio,
            profileImage = doctor.User.ProfileImage,
            schedules = doctor.Schedules.Select(s => new
            {
                scheduleId = s.ScheduleId,
                dayOfWeek = s.DayOfWeek,
                startTime = s.StartTime.ToString(@"hh\:mm"),
                endTime = s.EndTime.ToString(@"hh\:mm"),
                isAvailable = s.IsAvailable
            })
        };

        return Ok(ApiResponse<object>.SuccessResponse(result));
    }

    [HttpGet("available")]
    public async Task<ActionResult<ApiResponse<List<object>>>> GetAvailableDoctors(
        [FromQuery] string? specialization = null,
        [FromQuery] string? date = null)
    {
        var query = _context.Doctors
            .Include(d => d.User)
            .Where(d => d.IsAvailable && d.User.IsActive);

        if (!string.IsNullOrEmpty(specialization))
        {
            query = query.Where(d => d.Specialization == specialization);
        }

        var doctors = await query.Select(d => new
        {
            doctorId = d.DoctorId,
            name = d.User.FullName,
            specialization = d.Specialization,
            qualifications = d.Qualifications,
            experienceYears = d.ExperienceYears,
            consultationFee = d.ConsultationFee,
            rating = d.Rating,
            profileImage = d.User.ProfileImage
        }).ToListAsync();

        return Ok(ApiResponse<List<object>>.SuccessResponse(doctors));
    }

    [HttpGet("specializations")]
    public async Task<ActionResult<ApiResponse<List<string>>>> GetSpecializations()
    {
        var specializations = await _context.Doctors
            .Select(d => d.Specialization)
            .Distinct()
            .OrderBy(s => s)
            .ToListAsync();

        return Ok(ApiResponse<List<string>>.SuccessResponse(specializations));
    }
}
```

### **7.3 AppointmentsController.cs**

```csharp
[ApiController]
[Route("api/[controller]")]
[Authorize]
public class AppointmentsController : ControllerBase
{
    private readonly AppDbContext _context;

    public AppointmentsController(AppDbContext context)
    {
        _context = context;
    }

    [HttpPost("book")]
    public async Task<ActionResult<ApiResponse<object>>> BookAppointment([FromBody] BookAppointmentRequest request)
    {
        var userId = int.Parse(User.FindFirst("userId")?.Value ?? "0");

        // Validate doctor exists and is available
        var doctor = await _context.Doctors.FindAsync(request.DoctorId);
        if (doctor == null || !doctor.IsAvailable)
        {
            return BadRequest(ApiResponse<object>.ErrorResponse("Doctor not available"));
        }

        // Parse time
        if (!TimeSpan.TryParse(request.AppointmentTime, out TimeSpan appointmentTime))
        {
            return BadRequest(ApiResponse<object>.ErrorResponse("Invalid time format"));
        }

        // Check for conflicting appointments
        var existingAppointment = await _context.Appointments
            .AnyAsync(a => a.DoctorId == request.DoctorId &&
                          a.AppointmentDate.Date == request.AppointmentDate.Date &&
                          a.AppointmentTime == appointmentTime &&
                          a.Status != "Cancelled");

        if (existingAppointment)
        {
            return BadRequest(ApiResponse<object>.ErrorResponse("This time slot is already booked"));
        }

        var appointment = new Appointment
        {
            PatientId = userId,
            DoctorId = request.DoctorId,
            AppointmentDate = request.AppointmentDate,
            AppointmentTime = appointmentTime,
            Symptoms = request.Symptoms,
            Notes = request.Notes,
            Status = "Scheduled",
            CreatedAt = DateTime.UtcNow
        };

        _context.Appointments.Add(appointment);
        await _context.SaveChangesAsync();

        return Ok(ApiResponse<object>.SuccessResponse(new
        {
            appointmentId = appointment.AppointmentId,
            message = "Appointment booked successfully"
        }));
    }

    [HttpGet("my-appointments")]
    public async Task<ActionResult<ApiResponse<List<object>>>> GetMyAppointments(
        [FromQuery] string? status = null)
    {
        var userId = int.Parse(User.FindFirst("userId")?.Value ?? "0");
        var userRole = User.FindFirst("role")?.Value;

        IQueryable<Appointment> query;

        if (userRole == "Doctor")
        {
            // Get doctor's appointments
            var doctor = await _context.Doctors.FirstOrDefaultAsync(d => d.UserId == userId);
            if (doctor == null)
            {
                return BadRequest(ApiResponse<List<object>>.ErrorResponse("Doctor profile not found"));
            }

            query = _context.Appointments
                .Include(a => a.Patient)
                .Where(a => a.DoctorId == doctor.DoctorId);
        }
        else
        {
            // Get patient's appointments
            query = _context.Appointments
                .Include(a => a.Doctor)
                .ThenInclude(d => d.User)
                .Where(a => a.PatientId == userId);
        }

        if (!string.IsNullOrEmpty(status))
        {
            query = query.Where(a => a.Status == status);
        }

        var appointments = await query
            .OrderByDescending(a => a.AppointmentDate)
            .ThenByDescending(a => a.AppointmentTime)
            .Select(a => new
            {
                appointmentId = a.AppointmentId,
                doctorName = a.Doctor.User.FullName,
                patientName = a.Patient.FullName,
                specialization = a.Doctor.Specialization,
                date = a.AppointmentDate.ToString("yyyy-MM-dd"),
                time = a.AppointmentTime.ToString(@"hh\:mm"),
                status = a.Status,
                symptoms = a.Symptoms,
                notes = a.Notes
            })
            .ToListAsync();

        return Ok(ApiResponse<List<object>>.SuccessResponse(appointments));
    }

    [HttpPut("{id}/cancel")]
    public async Task<ActionResult<ApiResponse<object>>> CancelAppointment(int id)
    {
        var userId = int.Parse(User.FindFirst("userId")?.Value ?? "0");

        var appointment = await _context.Appointments.FindAsync(id);
        if (appointment == null)
        {
            return NotFound(ApiResponse<object>.ErrorResponse("Appointment not found"));
        }

        if (appointment.PatientId != userId)
        {
            return Forbid();
        }

        appointment.Status = "Cancelled";
        appointment.UpdatedAt = DateTime.UtcNow;
        await _context.SaveChangesAsync();

        return Ok(ApiResponse<object>.SuccessResponse(new
        {
            message = "Appointment cancelled successfully"
        }));
    }
}
```

### **7.4 MedicineRemindersController.cs**

```csharp
[ApiController]
[Route("api/[controller]")]
[Authorize]
public class MedicineRemindersController : ControllerBase
{
    private readonly AppDbContext _context;

    public MedicineRemindersController(AppDbContext context)
    {
        _context = context;
    }

    [HttpPost]
    public async Task<ActionResult<ApiResponse<object>>> CreateReminder([FromBody] MedicineReminderRequest request)
    {
        var userId = int.Parse(User.FindFirst("userId")?.Value ?? "0");

        // Convert times list to JSON string
        var timesJson = System.Text.Json.JsonSerializer.Serialize(request.Times);

        var reminder = new MedicineReminder
        {
            UserId = userId,
            MedicineName = request.MedicineName,
            Dosage = request.Dosage,
            Frequency = request.Frequency,
            Times = timesJson,
            StartDate = request.StartDate,
            EndDate = request.EndDate,
            Instructions = request.Instructions,
            IsActive = true,
            CreatedAt = DateTime.UtcNow
        };

        _context.MedicineReminders.Add(reminder);
        await _context.SaveChangesAsync();

        return Ok(ApiResponse<object>.SuccessResponse(new
        {
            reminderId = reminder.ReminderId,
            message = "Medicine reminder created successfully"
        }));
    }

    [HttpGet]
    public async Task<ActionResult<ApiResponse<List<object>>>> GetReminders([FromQuery] bool? isActive = null)
    {
        var userId = int.Parse(User.FindFirst("userId")?.Value ?? "0");

        var query = _context.MedicineReminders.Where(r => r.UserId == userId);

        if (isActive.HasValue)
        {
            query = query.Where(r => r.IsActive == isActive.Value);
        }

        var reminders = await query
            .OrderByDescending(r => r.CreatedAt)
            .Select(r => new
            {
                reminderId = r.ReminderId,
                medicineName = r.MedicineName,
                dosage = r.Dosage,
                frequency = r.Frequency,
                times = r.Times, // JSON string
                startDate = r.StartDate.ToString("yyyy-MM-dd"),
                endDate = r.EndDate.HasValue ? r.EndDate.Value.ToString("yyyy-MM-dd") : null,
                instructions = r.Instructions,
                isActive = r.IsActive
            })
            .ToListAsync();

        return Ok(ApiResponse<List<object>>.SuccessResponse(reminders));
    }

    [HttpPost("{id}/log")]
    public async Task<ActionResult<ApiResponse<object>>> LogIntake(int id, [FromBody] LogIntakeRequest request)
    {
        var userId = int.Parse(User.FindFirst("userId")?.Value ?? "0");

        var reminder = await _context.MedicineReminders.FindAsync(id);
        if (reminder == null || reminder.UserId != userId)
        {
            return NotFound(ApiResponse<object>.ErrorResponse("Reminder not found"));
        }

        var log = new MedicineReminderLog
        {
            ReminderId = id,
            LogDate = DateTime.Parse(request.LogDate),
            LogTime = TimeSpan.Parse(request.LogTime),
            Status = request.Status, // "Taken" or "Missed"
            Notes = request.Notes,
            CreatedAt = DateTime.UtcNow
        };

        _context.MedicineReminderLogs.Add(log);
        await _context.SaveChangesAsync();

        return Ok(ApiResponse<object>.SuccessResponse(new
        {
            message = "Medicine intake logged successfully"
        }));
    }
}
```

---

## 8. AUTHENTICATION & SECURITY

### **8.1 JWT Configuration** (`appsettings.json`)

```json
{
  "Jwt": {
    "SecretKey": "YourSuperSecretKeyThatIsAtLeast32CharactersLong!",
    "Issuer": "MediAI",
    "Audience": "MediAIUsers",
    "ExpirationDays": 7
  },
  "ConnectionStrings": {
    "DefaultConnection": "Server=localhost;Database=mediaidb;User=root;Password=yourpassword;"
  }
}
```

### **8.2 JWT Service** (`Services/JwtService.cs`)

```csharp
public interface IJwtService
{
    string GenerateToken(User user);
}

public class JwtService : IJwtService
{
    private readonly IConfiguration _configuration;

    public JwtService(IConfiguration configuration)
    {
        _configuration = configuration;
    }

    public string GenerateToken(User user)
    {
        var securityKey = new SymmetricSecurityKey(
            Encoding.UTF8.GetBytes(_configuration["Jwt:SecretKey"]!));
        var credentials = new SigningCredentials(securityKey, SecurityAlgorithms.HmacSha256);

        var claims = new[]
        {
            new Claim("userId", user.UserId.ToString()),
            new Claim("email", user.Email),
            new Claim("role", user.Role),
            new Claim(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString())
        };

        var token = new JwtSecurityToken(
            issuer: _configuration["Jwt:Issuer"],
            audience: _configuration["Jwt:Audience"],
            claims: claims,
            expires: DateTime.UtcNow.AddDays(7),
            signingCredentials: credentials
        );

        return new JwtSecurityTokenHandler().WriteToken(token);
    }
}
```

### **8.3 Program.cs Configuration**

```csharp
var builder = WebApplication.CreateBuilder(args);

// Database
builder.Services.AddDbContext<AppDbContext>(options =>
    options.UseMySql(
        builder.Configuration.GetConnectionString("DefaultConnection"),
        ServerVersion.AutoDetect(builder.Configuration.GetConnectionString("DefaultConnection"))
    ));

// JWT Authentication
builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidateAudience = true,
            ValidateLifetime = true,
            ValidateIssuerSigningKey = true,
            ValidIssuer = builder.Configuration["Jwt:Issuer"],
            ValidAudience = builder.Configuration["Jwt:Audience"],
            IssuerSigningKey = new SymmetricSecurityKey(
                Encoding.UTF8.GetBytes(builder.Configuration["Jwt:SecretKey"]!))
        };
    });

// CORS
builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowAll", builder =>
    {
        builder.AllowAnyOrigin()
               .AllowAnyMethod()
               .AllowAnyHeader();
    });
});

// Services
builder.Services.AddScoped<IJwtService, JwtService>();
builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(c =>
{
    c.AddSecurityDefinition("Bearer", new OpenApiSecurityScheme
    {
        Description = "JWT Authorization header using the Bearer scheme. Example: \"Bearer {token}\"",
        Name = "Authorization",
        In = ParameterLocation.Header,
        Type = SecuritySchemeType.ApiKey,
        Scheme = "Bearer"
    });

    c.AddSecurityRequirement(new OpenApiSecurityRequirement
    {
        {
            new OpenApiSecurityScheme
            {
                Reference = new OpenApiReference
                {
                    Type = ReferenceType.SecurityScheme,
                    Id = "Bearer"
                }
            },
            Array.Empty<string>()
        }
    });
});

var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseCors("AllowAll");
app.UseAuthentication();
app.UseAuthorization();
app.MapControllers();

app.Run();
```

---

## 9. EMAIL SERVICE

### **9.1 Email Service Interface** (`Services/IEmailService.cs`)

```csharp
public interface IEmailService
{
    Task SendOTPEmailAsync(string toEmail, string otpCode);
    Task SendPasswordResetEmailAsync(string toEmail, string resetLink);
    Task SendAppointmentConfirmationAsync(string toEmail, string appointmentDetails);
}
```

### **9.2 Email Service Implementation** (Console Logger for Development)

```csharp
public class EmailService : IEmailService
{
    public Task SendOTPEmailAsync(string toEmail, string otpCode)
    {
        // TODO: Implement actual email sending (SendGrid, SMTP, etc.)
        Console.WriteLine($"[EmailService] Sending OTP to {toEmail}: {otpCode}");
        return Task.CompletedTask;
    }

    public Task SendPasswordResetEmailAsync(string toEmail, string resetLink)
    {
        Console.WriteLine($"[EmailService] Sending password reset to {toEmail}: {resetLink}");
        return Task.CompletedTask;
    }

    public Task SendAppointmentConfirmationAsync(string toEmail, string appointmentDetails)
    {
        Console.WriteLine($"[EmailService] Sending appointment confirmation to {toEmail}");
        return Task.CompletedTask;
    }
}
```

---

## 10. ERROR HANDLING

### **10.1 Global Error Middleware** (`Middleware/ErrorHandlingMiddleware.cs`)

```csharp
public class ErrorHandlingMiddleware
{
    private readonly RequestDelegate _next;
    private readonly ILogger<ErrorHandlingMiddleware> _logger;

    public ErrorHandlingMiddleware(RequestDelegate next, ILogger<ErrorHandlingMiddleware> logger)
    {
        _next = next;
        _logger = logger;
    }

    public async Task InvokeAsync(HttpContext context)
    {
        try
        {
            await _next(context);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "An unhandled exception occurred");
            await HandleExceptionAsync(context, ex);
        }
    }

    private static Task HandleExceptionAsync(HttpContext context, Exception exception)
    {
        context.Response.ContentType = "application/json";
        context.Response.StatusCode = StatusCodes.Status500InternalServerError;

        var response = new
        {
            success = false,
            message = "An error occurred while processing your request",
            error = exception.Message
        };

        return context.Response.WriteAsJsonAsync(response);
    }
}
```

---

## 11. TESTING INSTRUCTIONS

### **11.1 Setup Steps**

1. **Create New ASP.NET Core Web API Project**
```bash
dotnet new webapi -n MediAIBackend
cd MediAIBackend
```

2. **Install NuGet Packages**
```bash
dotnet add package Pomelo.EntityFrameworkCore.MySql --version 9.0.0
dotnet add package Microsoft.EntityFrameworkCore.Design --version 9.0.0
dotnet add package Microsoft.AspNetCore.Authentication.JwtBearer --version 8.0.0
dotnet add package BCrypt.Net-Next --version 4.0.3
dotnet add package Swashbuckle.AspNetCore --version 6.5.0
```

3. **Import Database**
```bash
mysql -u root -p -e "CREATE DATABASE IF NOT EXISTS mediaidb;"
mysql -u root -p mediaidb < database/mediaidb.sql
```

4. **Update appsettings.json**
```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=localhost;Database=mediaidb;User=root;Password=YOUR_PASSWORD;"
  },
  "Jwt": {
    "SecretKey": "YourSuperSecretKeyThatIsAtLeast32CharactersLong!",
    "Issuer": "MediAI",
    "Audience": "MediAIUsers",
    "ExpirationDays": 7
  }
}
```

5. **Run Migrations** (if using EF migrations)
```bash
dotnet ef migrations add InitialCreate
dotnet ef database update
```

6. **Run the Application**
```bash
dotnet run
```

Expected output:
```
Now listening on: http://localhost:7102
Application started. Press Ctrl+C to shut down.
```

### **11.2 Testing with Swagger**

1. Open browser: `http://localhost:7102/swagger`
2. Test endpoints in this order:

**Step 1: Register User**
```json
POST /api/Auth/register
{
  "fullName": "Test Student",
  "email": "test@buitms.edu.pk",
  "password": "Test@123",
  "role": "Student",
  "department": "Computer Science",
  "registrationNumber": "20F-1234"
}
```

**Step 2: Get OTP from Console**
Check terminal output for OTP code

**Step 3: Verify OTP**
```json
POST /api/Auth/verify-otp
{
  "userId": 1,
  "otpCode": "123456"
}
```

**Step 4: Login**
```json
POST /api/Auth/login
{
  "email": "test@buitms.edu.pk",
  "password": "Test@123"
}
```

Copy the token from response

**Step 5: Authorize in Swagger**
Click "Authorize" button, enter: `Bearer YOUR_TOKEN_HERE`

**Step 6: Test Protected Endpoints**
- GET /api/Auth/current-user
- GET /api/Doctors
- GET /api/Appointments/my-appointments

### **11.3 Test with Postman**

Import this collection:

```json
{
  "info": {
    "name": "Medi-AI Backend",
    "schema": "https://schema.getpostman.com/json/collection/v2.1.0/collection.json"
  },
  "item": [
    {
      "name": "Auth",
      "item": [
        {
          "name": "Register",
          "request": {
            "method": "POST",
            "header": [{"key": "Content-Type", "value": "application/json"}],
            "body": {
              "mode": "raw",
              "raw": "{\n  \"fullName\": \"Test Student\",\n  \"email\": \"test@buitms.edu.pk\",\n  \"password\": \"Test@123\",\n  \"role\": \"Student\"\n}"
            },
            "url": "http://localhost:7102/api/Auth/register"
          }
        },
        {
          "name": "Login",
          "request": {
            "method": "POST",
            "header": [{"key": "Content-Type", "value": "application/json"}],
            "body": {
              "mode": "raw",
              "raw": "{\n  \"email\": \"test@buitms.edu.pk\",\n  \"password\": \"Test@123\"\n}"
            },
            "url": "http://localhost:7102/api/Auth/login"
          }
        }
      ]
    }
  ]
}
```

### **11.4 Create Test Data**

Run this SQL to create test doctors:

```sql
-- Create test doctor user
INSERT INTO Users (FullName, Email, PasswordHash, Role, PhoneNumber, EmailVerified, IsActive, CreatedAt)
VALUES ('Dr. Hassan Ali', 'hassan@buitms.edu.pk', '$2a$11$...', 'Doctor', '+92-300-1234567', true, true, NOW());

-- Get the userId
SET @userId = LAST_INSERT_ID();

-- Create doctor profile
INSERT INTO Doctors (UserId, Specialization, Qualifications, ExperienceYears, ConsultationFee, Rating, IsAvailable, Bio, CreatedAt)
VALUES (@userId, 'General Physician', 'MBBS, FCPS', 10, 1000.00, 4.8, true, 'Experienced general physician', NOW());
```

---

## 12. FRONTEND INTEGRATION CHECKLIST

After backend is ready, frontend needs:

✅ **Step 1:** Verify backend running at `http://localhost:7102`
✅ **Step 2:** Test all endpoints in Swagger
✅ **Step 3:** Update Flutter AppConfig with backend URL
✅ **Step 4:** Test auth flow (register → verify → login)
✅ **Step 5:** Test doctors list API
✅ **Step 6:** Test appointment booking
✅ **Step 7:** Test medicine reminders
✅ **Step 8:** Replace all mock data with real API calls

---

## 📞 SUPPORT & TROUBLESHOOTING

### **Common Issues:**

**Issue: Database connection error**
```
Unable to connect to MySQL server
```
Solution: Check MySQL service is running, verify credentials in appsettings.json

**Issue: JWT validation error**
```
IDX10214: Audience validation failed
```
Solution: Check JWT configuration matches in both token generation and validation

**Issue: CORS error from frontend**
```
Access-Control-Allow-Origin header missing
```
Solution: Ensure CORS policy is configured and app.UseCors() is called

**Issue: OTP not working**
```
Invalid OTP
```
Solution: Check console output for OTP code, verify it hasn't expired (10 min)

---

## 🎯 PRIORITY ORDER FOR DEVELOPMENT

### **Phase 1: Core Authentication** (HIGHEST PRIORITY)
1. AuthController with register, login, verify-otp
2. JWT service implementation
3. Database connection
4. Test auth flow end-to-end

### **Phase 2: Doctor Management**
1. DoctorsController basic CRUD
2. Get doctors list with filters
3. Doctor schedules
4. Test with frontend

### **Phase 3: Appointments**
1. AppointmentsController
2. Book appointment
3. View appointments
4. Cancel/reschedule

### **Phase 4: Medicine Reminders**
1. MedicineRemindersController
2. Create/update reminders
3. Log intake
4. Statistics

### **Phase 5: Additional Features** (LOWER PRIORITY)
1. HealthTipsController
2. NotificationsController
3. SymptomCheckerController
4. ReportsController

---

## ✅ COMPLETION CHECKLIST

- [ ] Project created and packages installed
- [ ] Database imported successfully
- [ ] DbContext configured
- [ ] All models created
- [ ] All DTOs created
- [ ] AuthController implemented
- [ ] JWT authentication working
- [ ] DoctorsController implemented
- [ ] AppointmentsController implemented
- [ ] MedicineRemindersController implemented
- [ ] UsersController implemented
- [ ] Email service configured
- [ ] Error handling middleware added
- [ ] Swagger documentation working
- [ ] CORS configured
- [ ] Tested with Postman/Swagger
- [ ] Frontend integration tested

---

**END OF SPECIFICATION**

For questions or issues, refer to:
- Database Schema: `database/mediaidb.sql`
- Frontend Integration Guide: `FLUTTER_BACKEND_INTEGRATION.md`
- Integration Path: `INTEGRATION_PATH.md`

Good luck with development! 🚀

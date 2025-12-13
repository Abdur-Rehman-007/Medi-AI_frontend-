# Backend Implementation Guide - Authentication with Database Storage

## 🎯 Goal
Build ASP.NET Core backend that stores user data in MySQL database and handles login/registration.

---

## 📁 Step 1: Project Structure

```
MediAI.API/
├── Controllers/
│   └── AuthController.cs          ← Create this
├── Models/
│   ├── User.cs                     ← Already exists
│   ├── OTPVerification.cs          ← Create this
│   └── LoginRequest.cs             ← Create this
├── Data/
│   └── ApplicationDbContext.cs     ← Create this
├── Services/
│   ├── JwtService.cs               ← Create this
│   └── EmailService.cs             ← Create this (optional)
├── appsettings.json
└── Program.cs
```

---

## 📝 Step 2: Create Models

### Models/OTPVerification.cs
```csharp
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace MediAI.API.Models
{
    [Table("OTPVerifications")]
    public class OTPVerification
    {
        [Key]
        public int Id { get; set; }

        [Required]
        public string Email { get; set; } = string.Empty;

        [Required]
        public string Otp { get; set; } = string.Empty;

        public DateTime CreatedAt { get; set; } = DateTime.Now;

        public DateTime ExpiresAt { get; set; } = DateTime.Now.AddMinutes(10);

        public bool IsUsed { get; set; } = false;
    }
}
```

### Models/LoginRequest.cs
```csharp
using System.ComponentModel.DataAnnotations;

namespace MediAI.API.Models
{
    public class LoginRequest
    {
        [Required]
        public string Email { get; set; } = string.Empty;

        [Required]
        public string Password { get; set; } = string.Empty;
    }

    public class RegisterRequest
    {
        [Required]
        public string Email { get; set; } = string.Empty;

        [Required]
        public string Password { get; set; } = string.Empty;

        [Required]
        public string FullName { get; set; } = string.Empty;

        [Required]
        public string Role { get; set; } = string.Empty;

        public string? Department { get; set; }
        public string? RegistrationNumber { get; set; }
        public string? PhoneNumber { get; set; }
        public string? DateOfBirth { get; set; }
        public string? Gender { get; set; }
        public string? Address { get; set; }
    }

    public class VerifyOtpRequest
    {
        [Required]
        public string Email { get; set; } = string.Empty;

        [Required]
        public string Otp { get; set; } = string.Empty;
    }
}
```

---

## 🗄️ Step 3: Create DbContext

### Data/ApplicationDbContext.cs
```csharp
using Microsoft.EntityFrameworkCore;
using MediAI.API.Models;

namespace MediAI.API.Data
{
    public class ApplicationDbContext : DbContext
    {
        public ApplicationDbContext(DbContextOptions<ApplicationDbContext> options)
            : base(options)
        {
        }

        public DbSet<User> Users { get; set; }
        public DbSet<OTPVerification> OTPVerifications { get; set; }

        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            base.OnModelCreating(modelBuilder);

            // Configure User entity
            modelBuilder.Entity<User>(entity =>
            {
                entity.ToTable("Users");
                entity.HasKey(e => e.Id);
                entity.Property(e => e.Email).IsRequired();
                entity.HasIndex(e => e.Email).IsUnique();
            });

            // Configure OTPVerification entity
            modelBuilder.Entity<OTPVerification>(entity =>
            {
                entity.ToTable("OTPVerifications");
                entity.HasKey(e => e.Id);
            });
        }
    }
}
```

---

## 🔐 Step 4: Create JWT Service

### Services/JwtService.cs
```csharp
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using Microsoft.IdentityModel.Tokens;

namespace MediAI.API.Services
{
    public class JwtService
    {
        private readonly IConfiguration _configuration;

        public JwtService(IConfiguration configuration)
        {
            _configuration = configuration;
        }

        public string GenerateToken(int userId, string email, string role, string fullName)
        {
            var securityKey = new SymmetricSecurityKey(
                Encoding.UTF8.GetBytes(_configuration["Jwt:Secret"]!)
            );
            var credentials = new SigningCredentials(securityKey, SecurityAlgorithms.HmacSha256);

            var claims = new[]
            {
                new Claim(JwtRegisteredClaimNames.Sub, userId.ToString()),
                new Claim(JwtRegisteredClaimNames.Email, email),
                new Claim("role", role),
                new Claim("fullName", fullName),
                new Claim(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString())
            };

            var token = new JwtSecurityToken(
                issuer: _configuration["Jwt:Issuer"],
                audience: _configuration["Jwt:Audience"],
                claims: claims,
                expires: DateTime.Now.AddDays(7),
                signingCredentials: credentials
            );

            return new JwtSecurityTokenHandler().WriteToken(token);
        }
    }
}
```

---

## 📧 Step 5: Create Email Service (Dev Mode)

### Services/EmailService.cs
```csharp
namespace MediAI.API.Services
{
    public class EmailService
    {
        public async Task<string> SendOtpEmailAsync(string email, string otp)
        {
            // DEV MODE: Just return OTP instead of sending email
            // TODO: Implement real email sending with MailKit
            await Task.CompletedTask;
            return otp;
        }
    }
}
```

---

## 🎮 Step 6: Create AuthController (CRITICAL!)

### Controllers/AuthController.cs
```csharp
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using MediAI.API.Data;
using MediAI.API.Models;
using MediAI.API.Services;
using BCrypt.Net;

namespace MediAI.API.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class AuthController : ControllerBase
    {
        private readonly ApplicationDbContext _context;
        private readonly JwtService _jwtService;
        private readonly EmailService _emailService;

        public AuthController(
            ApplicationDbContext context,
            JwtService jwtService,
            EmailService emailService)
        {
            _context = context;
            _jwtService = jwtService;
            _emailService = emailService;
        }

        // POST: api/Auth/register
        [HttpPost("register")]
        public async Task<IActionResult> Register([FromBody] RegisterRequest request)
        {
            try
            {
                // Check if email already exists
                var existingUser = await _context.Users
                    .FirstOrDefaultAsync(u => u.Email == request.Email);

                if (existingUser != null)
                {
                    return BadRequest(new { 
                        success = false, 
                        message = "Email already registered" 
                    });
                }

                // Hash password
                var passwordHash = BCrypt.Net.BCrypt.HashPassword(request.Password);

                // Parse DateOfBirth if provided
                DateOnly? dateOfBirth = null;
                if (!string.IsNullOrEmpty(request.DateOfBirth))
                {
                    if (DateTime.TryParse(request.DateOfBirth, out DateTime parsedDate))
                    {
                        dateOfBirth = DateOnly.FromDateTime(parsedDate);
                    }
                }

                // Create user
                var user = new User
                {
                    Email = request.Email,
                    PasswordHash = passwordHash,
                    FullName = request.FullName,
                    Role = request.Role,
                    Department = request.Department,
                    RegistrationNumber = request.RegistrationNumber,
                    PhoneNumber = request.PhoneNumber,
                    DateOfBirth = dateOfBirth,
                    Gender = request.Gender,
                    Address = request.Address,
                    IsEmailVerified = false,
                    IsActive = true,
                    CreatedAt = DateTime.Now
                };

                _context.Users.Add(user);
                await _context.SaveChangesAsync();  // ⭐ CRITICAL: Save user to database!

                // Generate 6-digit OTP
                var otp = new Random().Next(100000, 999999).ToString();

                // Create OTP verification record
                var otpVerification = new OTPVerification
                {
                    Email = request.Email,
                    Otp = otp,
                    CreatedAt = DateTime.Now,
                    ExpiresAt = DateTime.Now.AddMinutes(10),
                    IsUsed = false
                };

                _context.OTPVerifications.Add(otpVerification);
                await _context.SaveChangesAsync();  // ⭐ CRITICAL: Save OTP to database!

                // Send OTP via email (or return in dev mode)
                await _emailService.SendOtpEmailAsync(request.Email, otp);

                return Ok(new
                {
                    success = true,
                    message = "Registration successful! OTP sent to email",
                    data = new { otp = otp }  // DEV MODE: Return OTP for frontend auto-fill
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { 
                    success = false, 
                    message = $"Registration failed: {ex.Message}" 
                });
            }
        }

        // POST: api/Auth/verify-otp
        [HttpPost("verify-otp")]
        public async Task<IActionResult> VerifyOtp([FromBody] VerifyOtpRequest request)
        {
            try
            {
                // Find valid OTP
                var otpRecord = await _context.OTPVerifications
                    .Where(o => o.Email == request.Email && 
                                o.Otp == request.Otp && 
                                !o.IsUsed && 
                                o.ExpiresAt > DateTime.Now)
                    .OrderByDescending(o => o.CreatedAt)
                    .FirstOrDefaultAsync();

                if (otpRecord == null)
                {
                    return BadRequest(new { 
                        success = false, 
                        message = "Invalid or expired OTP" 
                    });
                }

                // Mark OTP as used
                otpRecord.IsUsed = true;
                await _context.SaveChangesAsync();  // ⭐ Save OTP status

                // Find user and mark as verified
                var user = await _context.Users
                    .FirstOrDefaultAsync(u => u.Email == request.Email);

                if (user == null)
                {
                    return NotFound(new { 
                        success = false, 
                        message = "User not found" 
                    });
                }

                user.IsEmailVerified = true;
                user.UpdatedAt = DateTime.Now;
                await _context.SaveChangesAsync();  // ⭐ Save verification status

                // Generate JWT token
                var token = _jwtService.GenerateToken(
                    user.Id, 
                    user.Email, 
                    user.Role, 
                    user.FullName
                );

                return Ok(new
                {
                    success = true,
                    message = "Email verified successfully",
                    data = new
                    {
                        token = token,
                        user = new
                        {
                            id = user.Id,
                            email = user.Email,
                            fullName = user.FullName,
                            role = user.Role,
                            department = user.Department,
                            isEmailVerified = user.IsEmailVerified
                        }
                    }
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { 
                    success = false, 
                    message = $"Verification failed: {ex.Message}" 
                });
            }
        }

        // POST: api/Auth/login
        [HttpPost("login")]
        public async Task<IActionResult> Login([FromBody] LoginRequest request)
        {
            try
            {
                // Find user by email
                var user = await _context.Users
                    .FirstOrDefaultAsync(u => u.Email == request.Email);

                if (user == null)
                {
                    return BadRequest(new { 
                        success = false, 
                        message = "Invalid email or password" 
                    });
                }

                // Verify password
                bool isPasswordValid = BCrypt.Net.BCrypt.Verify(request.Password, user.PasswordHash);
                if (!isPasswordValid)
                {
                    return BadRequest(new { 
                        success = false, 
                        message = "Invalid email or password" 
                    });
                }

                // Check if email is verified
                if (user.IsEmailVerified != true)
                {
                    return BadRequest(new { 
                        success = false, 
                        message = "Email not verified. Please verify your email first." 
                    });
                }

                // Update last login
                user.LastLoginAt = DateTime.Now;
                await _context.SaveChangesAsync();  // ⭐ Save login timestamp

                // Generate JWT token
                var token = _jwtService.GenerateToken(
                    user.Id, 
                    user.Email, 
                    user.Role, 
                    user.FullName
                );

                return Ok(new
                {
                    success = true,
                    message = "Login successful",
                    data = new
                    {
                        token = token,
                        user = new
                        {
                            id = user.Id,
                            email = user.Email,
                            fullName = user.FullName,
                            role = user.Role,
                            department = user.Department
                        }
                    }
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { 
                    success = false, 
                    message = $"Login failed: {ex.Message}" 
                });
            }
        }

        // POST: api/Auth/send-otp
        [HttpPost("send-otp")]
        public async Task<IActionResult> SendOtp([FromBody] Dictionary<string, string> data)
        {
            try
            {
                if (!data.ContainsKey("Email"))
                {
                    return BadRequest(new { success = false, message = "Email is required" });
                }

                var email = data["Email"];

                // Check if user exists
                var user = await _context.Users.FirstOrDefaultAsync(u => u.Email == email);
                if (user == null)
                {
                    return NotFound(new { success = false, message = "User not found" });
                }

                // Generate new OTP
                var otp = new Random().Next(100000, 999999).ToString();

                var otpVerification = new OTPVerification
                {
                    Email = email,
                    Otp = otp,
                    CreatedAt = DateTime.Now,
                    ExpiresAt = DateTime.Now.AddMinutes(10),
                    IsUsed = false
                };

                _context.OTPVerifications.Add(otpVerification);
                await _context.SaveChangesAsync();  // ⭐ Save new OTP

                await _emailService.SendOtpEmailAsync(email, otp);

                return Ok(new
                {
                    success = true,
                    message = "OTP sent successfully",
                    data = new { otp = otp }  // DEV MODE
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { 
                    success = false, 
                    message = $"Failed to send OTP: {ex.Message}" 
                });
            }
        }
    }
}
```

---

## ⚙️ Step 7: Configure Program.cs

### Program.cs
```csharp
using Microsoft.EntityFrameworkCore;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.IdentityModel.Tokens;
using System.Text;
using MediAI.API.Data;
using MediAI.API.Services;

var builder = WebApplication.CreateBuilder(args);

// Add services to the container
builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

// Configure MySQL Database
var connectionString = builder.Configuration.GetConnectionString("DefaultConnection");
builder.Services.AddDbContext<ApplicationDbContext>(options =>
    options.UseMySql(connectionString, ServerVersion.AutoDetect(connectionString)));

// Register services
builder.Services.AddScoped<JwtService>();
builder.Services.AddScoped<EmailService>();

// Configure JWT Authentication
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
                Encoding.UTF8.GetBytes(builder.Configuration["Jwt:Secret"]!))
        };
    });

// Configure CORS for Flutter
builder.Services.AddCors(options =>
{
    options.AddPolicy("FlutterApp", policy =>
    {
        policy.WithOrigins("http://localhost:*", "https://localhost:*")
              .AllowAnyHeader()
              .AllowAnyMethod()
              .AllowCredentials()
              .SetIsOriginAllowedToAllowWildcardSubdomains();
    });
});

var app = builder.Build();

// Configure HTTP request pipeline
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseHttpsRedirection();
app.UseCors("FlutterApp");
app.UseAuthentication();
app.UseAuthorization();
app.MapControllers();

app.Run();
```

---

## 🔧 Step 8: Configure appsettings.json

### appsettings.json
```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=localhost;Database=mediaidb;User=root;Password=YOUR_PASSWORD;"
  },
  "Jwt": {
    "Secret": "YourSuperSecretKeyThatIsAtLeast32CharactersLong!",
    "Issuer": "MediAI.API",
    "Audience": "MediAI.Frontend"
  },
  "Logging": {
    "LogLevel": {
      "Default": "Information",
      "Microsoft.AspNetCore": "Warning"
    }
  },
  "AllowedHosts": "*"
}
```

---

## 🚀 Step 9: Create OTPVerifications Table in MySQL

```sql
CREATE TABLE IF NOT EXISTS OTPVerifications (
    Id INT AUTO_INCREMENT PRIMARY KEY,
    Email VARCHAR(255) NOT NULL,
    Otp VARCHAR(10) NOT NULL,
    CreatedAt DATETIME NOT NULL,
    ExpiresAt DATETIME NOT NULL,
    IsUsed BOOLEAN DEFAULT FALSE,
    INDEX idx_email (Email),
    INDEX idx_created (CreatedAt)
);
```

---

## ✅ Step 10: Test the Backend

### 1. Run the backend
```powershell
cd path\to\MediAI.API
dotnet run
```

### 2. Test Registration with Flutter app
- Open your Flutter app
- Register with a new email
- OTP will be auto-filled (dev mode)
- Verify OTP → Auto-login to dashboard

### 3. Verify in Database
```sql
-- Check if user was saved
SELECT * FROM Users ORDER BY CreatedAt DESC LIMIT 1;

-- Check if OTP was saved
SELECT * FROM OTPVerifications ORDER BY CreatedAt DESC LIMIT 1;

-- Check email verification status
SELECT Id, Email, FullName, Role, IsEmailVerified, LastLoginAt 
FROM Users 
WHERE Email = 'your_test_email@example.com';
```

---

## 🎯 What This Does:

✅ **Registration** → Saves user to MySQL database with hashed password  
✅ **OTP Generation** → Saves OTP to database with 10-minute expiry  
✅ **OTP Verification** → Marks user as verified in database  
✅ **Login** → Verifies password, checks verification status, updates last login  
✅ **JWT Tokens** → Generates secure tokens with 7-day expiry  
✅ **Dev Mode** → Returns OTP in response for Flutter auto-fill  

---

## 🐛 Troubleshooting:

**Error: "Unknown column 'u.Full Name'"**
- Check `OnModelCreating` in DbContext - remove any `.HasColumnName("Full Name")`
- Ensure User.cs properties match database column names exactly

**Error: "Connection refused"**
- Verify MySQL is running: `mysql -u root -p`
- Check connection string in appsettings.json

**Error: "Email already registered"**
- User already exists in database - use different email or delete old record

**No data in database after registration**
- Check if `await _context.SaveChangesAsync()` is called in all 3 places:
  1. After `_context.Users.Add(user)`
  2. After `_context.OTPVerifications.Add(otpVerification)`
  3. After `otpRecord.IsUsed = true`

---

## 📝 Next Steps:

After authentication works:
1. Add Admin endpoints (GET /api/Admin/statistics, etc.)
2. Add Doctor endpoints (GET /api/Doctor/patients, etc.)
3. Add Appointment endpoints
4. Add Medicine Reminder endpoints

Your frontend is ready - it just needs these backend endpoints! 🚀

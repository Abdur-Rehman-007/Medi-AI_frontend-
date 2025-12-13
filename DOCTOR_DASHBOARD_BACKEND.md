# Doctor Dashboard Backend Implementation

## 🎯 Required Endpoints

Based on your frontend code, implement these endpoints:

1. `GET /api/Doctor/appointments/today` - Today's appointments
2. `GET /api/Doctor/appointments/upcoming` - Upcoming appointments
3. `GET /api/Doctor/statistics` - Doctor statistics
4. `GET /api/Doctor/patients` - All patients
5. `GET /api/Doctor/schedule` - Doctor's schedule
6. `GET /api/Doctor/profile` - Doctor profile
7. `PUT /api/Doctor/appointments/{id}/status` - Update appointment status
8. `POST /api/Doctor/appointments/{id}/complete` - Complete appointment

---

## 📝 Step 1: Create DoctorController.cs

### Controllers/DoctorController.cs

```csharp
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using MediAI.API.Data;
using MediAI.API.Models;
using System.Security.Claims;

namespace MediAI.API.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    [Authorize(Roles = "Doctor")]  // Only doctors can access these endpoints
    public class DoctorController : ControllerBase
    {
        private readonly ApplicationDbContext _context;

        public DoctorController(ApplicationDbContext context)
        {
            _context = context;
        }

        // Helper method to get current doctor ID from JWT token
        private int GetCurrentDoctorId()
        {
            var userIdClaim = User.FindFirst(ClaimTypes.NameIdentifier);
            if (userIdClaim == null)
            {
                throw new UnauthorizedAccessException("User not authenticated");
            }
            return int.Parse(userIdClaim.Value);
        }

        // GET: api/Doctor/appointments/today
        [HttpGet("appointments/today")]
        public async Task<IActionResult> GetTodayAppointments()
        {
            try
            {
                var doctorId = GetCurrentDoctorId();
                var today = DateTime.Today;

                var appointments = await _context.Appointments
                    .Include(a => a.Patient)  // Include patient details
                    .Where(a => a.DoctorId == doctorId && 
                               a.AppointmentDate.Date == today &&
                               a.Status != "Cancelled")
                    .OrderBy(a => a.AppointmentTime)
                    .Select(a => new
                    {
                        id = a.Id,
                        patientId = a.PatientId,
                        patientName = a.Patient.FullName,
                        patientEmail = a.Patient.Email,
                        appointmentDate = a.AppointmentDate,
                        appointmentTime = a.AppointmentTime,
                        status = a.Status,
                        reason = a.Reason,
                        createdAt = a.CreatedAt
                    })
                    .ToListAsync();

                return Ok(new
                {
                    success = true,
                    data = appointments
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new
                {
                    success = false,
                    message = $"Error fetching today's appointments: {ex.Message}"
                });
            }
        }

        // GET: api/Doctor/appointments/upcoming
        [HttpGet("appointments/upcoming")]
        public async Task<IActionResult> GetUpcomingAppointments()
        {
            try
            {
                var doctorId = GetCurrentDoctorId();
                var today = DateTime.Today;

                var appointments = await _context.Appointments
                    .Include(a => a.Patient)
                    .Where(a => a.DoctorId == doctorId && 
                               a.AppointmentDate > today &&
                               a.Status == "Scheduled")
                    .OrderBy(a => a.AppointmentDate)
                    .ThenBy(a => a.AppointmentTime)
                    .Take(10)  // Limit to next 10 appointments
                    .Select(a => new
                    {
                        id = a.Id,
                        patientId = a.PatientId,
                        patientName = a.Patient.FullName,
                        patientEmail = a.Patient.Email,
                        patientPhone = a.Patient.PhoneNumber,
                        appointmentDate = a.AppointmentDate,
                        appointmentTime = a.AppointmentTime,
                        status = a.Status,
                        reason = a.Reason,
                        createdAt = a.CreatedAt
                    })
                    .ToListAsync();

                return Ok(new
                {
                    success = true,
                    data = appointments
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new
                {
                    success = false,
                    message = $"Error fetching upcoming appointments: {ex.Message}"
                });
            }
        }

        // GET: api/Doctor/statistics
        [HttpGet("statistics")]
        public async Task<IActionResult> GetStatistics()
        {
            try
            {
                var doctorId = GetCurrentDoctorId();
                var today = DateTime.Today;
                var thisMonth = new DateTime(today.Year, today.Month, 1);

                // Total unique patients
                var totalPatients = await _context.Appointments
                    .Where(a => a.DoctorId == doctorId)
                    .Select(a => a.PatientId)
                    .Distinct()
                    .CountAsync();

                // Today's appointments
                var todayAppointments = await _context.Appointments
                    .Where(a => a.DoctorId == doctorId && 
                               a.AppointmentDate.Date == today)
                    .CountAsync();

                // Completed today
                var completedToday = await _context.Appointments
                    .Where(a => a.DoctorId == doctorId && 
                               a.AppointmentDate.Date == today &&
                               a.Status == "Completed")
                    .CountAsync();

                // This month's appointments
                var monthAppointments = await _context.Appointments
                    .Where(a => a.DoctorId == doctorId && 
                               a.AppointmentDate >= thisMonth)
                    .CountAsync();

                // Average rating (if you have reviews table)
                decimal averageRating = 0;
                // TODO: Calculate from Doctorreviews table if exists

                return Ok(new
                {
                    success = true,
                    data = new
                    {
                        totalPatients = totalPatients,
                        todayAppointments = todayAppointments,
                        completedToday = completedToday,
                        monthAppointments = monthAppointments,
                        averageRating = averageRating
                    }
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new
                {
                    success = false,
                    message = $"Error fetching statistics: {ex.Message}"
                });
            }
        }

        // GET: api/Doctor/patients
        [HttpGet("patients")]
        public async Task<IActionResult> GetPatients()
        {
            try
            {
                var doctorId = GetCurrentDoctorId();

                // Get all unique patients who have appointments with this doctor
                var patients = await _context.Appointments
                    .Include(a => a.Patient)
                    .Where(a => a.DoctorId == doctorId)
                    .GroupBy(a => a.PatientId)
                    .Select(g => new
                    {
                        id = g.Key,
                        name = g.First().Patient.FullName,
                        email = g.First().Patient.Email,
                        phone = g.First().Patient.PhoneNumber,
                        gender = g.First().Patient.Gender,
                        dateOfBirth = g.First().Patient.DateOfBirth,
                        registrationNumber = g.First().Patient.RegistrationNumber,
                        lastVisit = g.Max(a => a.AppointmentDate),
                        totalVisits = g.Count(),
                        nextAppointment = g
                            .Where(a => a.AppointmentDate > DateTime.Today && a.Status == "Scheduled")
                            .OrderBy(a => a.AppointmentDate)
                            .Select(a => new
                            {
                                date = a.AppointmentDate,
                                time = a.AppointmentTime
                            })
                            .FirstOrDefault()
                    })
                    .OrderByDescending(p => p.lastVisit)
                    .ToListAsync();

                return Ok(new
                {
                    success = true,
                    data = patients
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new
                {
                    success = false,
                    message = $"Error fetching patients: {ex.Message}"
                });
            }
        }

        // GET: api/Doctor/schedule
        [HttpGet("schedule")]
        public async Task<IActionResult> GetSchedule()
        {
            try
            {
                var doctorId = GetCurrentDoctorId();

                // TODO: Implement schedule table if you have one
                // For now, return appointments grouped by date
                var nextWeek = DateTime.Today.AddDays(7);
                
                var schedule = await _context.Appointments
                    .Where(a => a.DoctorId == doctorId && 
                               a.AppointmentDate >= DateTime.Today &&
                               a.AppointmentDate <= nextWeek)
                    .GroupBy(a => a.AppointmentDate)
                    .Select(g => new
                    {
                        date = g.Key,
                        dayOfWeek = g.Key.DayOfWeek.ToString(),
                        totalSlots = g.Count(),
                        bookedSlots = g.Count(a => a.Status == "Scheduled"),
                        completedSlots = g.Count(a => a.Status == "Completed"),
                        appointments = g.Select(a => new
                        {
                            id = a.Id,
                            time = a.AppointmentTime,
                            patientName = a.Patient.FullName,
                            status = a.Status
                        }).ToList()
                    })
                    .OrderBy(s => s.date)
                    .ToListAsync();

                return Ok(new
                {
                    success = true,
                    data = schedule
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new
                {
                    success = false,
                    message = $"Error fetching schedule: {ex.Message}"
                });
            }
        }

        // GET: api/Doctor/profile
        [HttpGet("profile")]
        public async Task<IActionResult> GetProfile()
        {
            try
            {
                var doctorId = GetCurrentDoctorId();

                var doctor = await _context.Users
                    .Where(u => u.Id == doctorId)
                    .Select(u => new
                    {
                        id = u.Id,
                        fullName = u.FullName,
                        email = u.Email,
                        phone = u.PhoneNumber,
                        department = u.Department,
                        registrationNumber = u.RegistrationNumber,
                        profileImage = u.ProfileImageUrl,
                        createdAt = u.CreatedAt
                    })
                    .FirstOrDefaultAsync();

                if (doctor == null)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "Doctor not found"
                    });
                }

                return Ok(new
                {
                    success = true,
                    data = doctor
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new
                {
                    success = false,
                    message = $"Error fetching profile: {ex.Message}"
                });
            }
        }

        // PUT: api/Doctor/appointments/{id}/status
        [HttpPut("appointments/{id}/status")]
        public async Task<IActionResult> UpdateAppointmentStatus(int id, [FromBody] Dictionary<string, string> data)
        {
            try
            {
                var doctorId = GetCurrentDoctorId();

                if (!data.ContainsKey("Status"))
                {
                    return BadRequest(new { success = false, message = "Status is required" });
                }

                var appointment = await _context.Appointments
                    .FirstOrDefaultAsync(a => a.Id == id && a.DoctorId == doctorId);

                if (appointment == null)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "Appointment not found"
                    });
                }

                appointment.Status = data["Status"];
                appointment.UpdatedAt = DateTime.Now;

                await _context.SaveChangesAsync();

                return Ok(new
                {
                    success = true,
                    message = "Appointment status updated successfully"
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new
                {
                    success = false,
                    message = $"Error updating appointment: {ex.Message}"
                });
            }
        }

        // POST: api/Doctor/appointments/{id}/complete
        [HttpPost("appointments/{id}/complete")]
        public async Task<IActionResult> CompleteAppointment(int id, [FromBody] Dictionary<string, string>? data)
        {
            try
            {
                var doctorId = GetCurrentDoctorId();

                var appointment = await _context.Appointments
                    .FirstOrDefaultAsync(a => a.Id == id && a.DoctorId == doctorId);

                if (appointment == null)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "Appointment not found"
                    });
                }

                appointment.Status = "Completed";
                appointment.UpdatedAt = DateTime.Now;

                // If notes provided, save them
                if (data != null && data.ContainsKey("Notes"))
                {
                    appointment.Notes = data["Notes"];
                }

                await _context.SaveChangesAsync();

                return Ok(new
                {
                    success = true,
                    message = "Appointment completed successfully"
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new
                {
                    success = false,
                    message = $"Error completing appointment: {ex.Message}"
                });
            }
        }
    }
}
```

---

## 📋 Step 2: Update Appointment Model (if needed)

### Models/Appointment.cs

Make sure your Appointment model has these properties:

```csharp
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace MediAI.API.Models
{
    [Table("Appointments")]
    public class Appointment
    {
        [Key]
        public int Id { get; set; }

        [Required]
        public int PatientId { get; set; }

        [Required]
        public int DoctorId { get; set; }

        [Required]
        public DateTime AppointmentDate { get; set; }

        [Required]
        public string AppointmentTime { get; set; } = string.Empty;

        [Required]
        public string Status { get; set; } = "Scheduled";  // Scheduled, Completed, Cancelled

        public string? Reason { get; set; }
        
        public string? Notes { get; set; }

        public DateTime CreatedAt { get; set; } = DateTime.Now;

        public DateTime? UpdatedAt { get; set; }

        // Navigation properties
        [ForeignKey("PatientId")]
        public virtual User Patient { get; set; } = null!;

        [ForeignKey("DoctorId")]
        public virtual User Doctor { get; set; } = null!;
    }
}
```

---

## 📋 Step 3: Update ApplicationDbContext

Add Appointments DbSet if not already present:

```csharp
public class ApplicationDbContext : DbContext
{
    // ... existing code ...

    public DbSet<User> Users { get; set; }
    public DbSet<OTPVerification> OTPVerifications { get; set; }
    public DbSet<Appointment> Appointments { get; set; }  // ← Add this

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        // ... existing User and OTP configuration ...

        // Configure Appointment entity
        modelBuilder.Entity<Appointment>(entity =>
        {
            entity.ToTable("Appointments");
            entity.HasKey(e => e.Id);

            // Configure relationships
            entity.HasOne(e => e.Patient)
                .WithMany()
                .HasForeignKey(e => e.PatientId)
                .OnDelete(DeleteBehavior.Restrict);

            entity.HasOne(e => e.Doctor)
                .WithMany()
                .HasForeignKey(e => e.DoctorId)
                .OnDelete(DeleteBehavior.Restrict);
        });
    }
}
```

---

## 🚀 Step 4: Test the Endpoints

### 1. Login as a Doctor
```bash
POST https://localhost:7228/api/Auth/login
Content-Type: application/json

{
    "Email": "doctor@example.com",
    "Password": "password123"
}

# Copy the token from response
```

### 2. Test Today's Appointments
```bash
GET https://localhost:7228/api/Doctor/appointments/today
Authorization: Bearer YOUR_JWT_TOKEN
```

### 3. Test Statistics
```bash
GET https://localhost:7228/api/Doctor/statistics
Authorization: Bearer YOUR_JWT_TOKEN
```

### 4. Test Patients List
```bash
GET https://localhost:7228/api/Doctor/patients
Authorization: Bearer YOUR_JWT_TOKEN
```

---

## ✅ Verify in Frontend

After implementing the backend:

1. **Login as Doctor** in Flutter app
2. **Doctor Dashboard** should show:
   - ✅ Today's appointment count
   - ✅ Completed appointments
   - ✅ Pending appointments
   - ✅ Total patients
3. **Navigate to Patients** tab → See all patients
4. **Navigate to Schedule** tab → See weekly schedule

---

## 🐛 Troubleshooting

**Error: "Unauthorized" or 401**
- Check JWT token is being sent in Authorization header
- Verify token hasn't expired (7 days)
- Ensure user role is "Doctor" in database

**Error: "No appointments found"**
- Check DoctorId in Appointments table matches logged-in doctor's Id
- Verify appointments have correct Status values
- Check date filtering (AppointmentDate.Date == today)

**Error: "Patient navigation property null"**
- Add `.Include(a => a.Patient)` to queries
- Ensure foreign key relationships configured in OnModelCreating

---

## 📊 Database Queries to Verify

```sql
-- Check doctor's appointments
SELECT a.*, u.FullName as DoctorName 
FROM Appointments a
JOIN Users u ON a.DoctorId = u.Id
WHERE u.Role = 'Doctor'
ORDER BY a.AppointmentDate DESC;

-- Check today's appointments for specific doctor
SELECT a.*, p.FullName as PatientName
FROM Appointments a
JOIN Users p ON a.PatientId = p.Id
WHERE a.DoctorId = 1 
  AND DATE(a.AppointmentDate) = CURDATE()
ORDER BY a.AppointmentTime;

-- Count patients per doctor
SELECT u.FullName as DoctorName, COUNT(DISTINCT a.PatientId) as TotalPatients
FROM Appointments a
JOIN Users u ON a.DoctorId = u.Id
GROUP BY a.DoctorId, u.FullName;
```

---

## 🎯 Next Steps After Doctor Dashboard Works:

1. ✅ Test all doctor endpoints with Flutter app
2. ✅ Implement medical records endpoints
3. ✅ Add doctor reviews/ratings
4. ✅ Implement notifications for appointments
5. ✅ Add appointment history

Your frontend is ready - just needs these backend endpoints running! 🚀

using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using MediAI.Data;
using MediAI.Models;
using System.Security.Claims;

namespace MediAI.Controllers
{
    [Authorize(Roles = "Doctor")]
    [ApiController]
    [Route("api/[controller]")]
    public class DoctorController : ControllerBase
    {
        private readonly ApplicationDbContext _context;

        public DoctorController(ApplicationDbContext context)
        {
            _context = context;
        }

        private int GetCurrentDoctorId()
        {
            var userIdClaim = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
            return int.Parse(userIdClaim!);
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
                    .Include(a => a.Patient)
                    .Where(a => a.DoctorId == doctorId && a.AppointmentDate == today)
                    .OrderBy(a => a.AppointmentTime)
                    .Select(a => new
                    {
                        a.Id,
                        a.AppointmentDate,
                        a.AppointmentTime,
                        a.Status,
                        a.Reason,
                        Patient = new
                        {
                            a.Patient.Id,
                            a.Patient.FullName,
                            a.Patient.Email,
                            a.Patient.PhoneNumber,
                            a.Patient.CmsId
                        },
                        a.CreatedAt
                    })
                    .ToListAsync();

                return Ok(new
                {
                    Success = true,
                    Count = appointments.Count,
                    Data = appointments
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new
                {
                    Success = false,
                    Message = "Error retrieving today's appointments",
                    Error = ex.Message
                });
            }
        }

        // GET: api/Doctor/appointments/upcoming
        [HttpGet("appointments/upcoming")]
        public async Task<IActionResult> GetUpcomingAppointments([FromQuery] int days = 7)
        {
            try
            {
                var doctorId = GetCurrentDoctorId();
                var today = DateTime.Today;
                var endDate = today.AddDays(days);

                var appointments = await _context.Appointments
                    .Include(a => a.Patient)
                    .Where(a => a.DoctorId == doctorId 
                        && a.AppointmentDate > today 
                        && a.AppointmentDate <= endDate
                        && a.Status != "Cancelled"
                        && a.Status != "Completed")
                    .OrderBy(a => a.AppointmentDate)
                    .ThenBy(a => a.AppointmentTime)
                    .Select(a => new
                    {
                        a.Id,
                        a.AppointmentDate,
                        a.AppointmentTime,
                        a.Status,
                        a.Reason,
                        Patient = new
                        {
                            a.Patient.Id,
                            a.Patient.FullName,
                            a.Patient.Email,
                            a.Patient.PhoneNumber,
                            a.Patient.CmsId
                        },
                        a.CreatedAt
                    })
                    .ToListAsync();

                return Ok(new
                {
                    Success = true,
                    Count = appointments.Count,
                    Data = appointments
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new
                {
                    Success = false,
                    Message = "Error retrieving upcoming appointments",
                    Error = ex.Message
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

                var todayAppointments = await _context.Appointments
                    .Where(a => a.DoctorId == doctorId && a.AppointmentDate == today)
                    .ToListAsync();

                var monthAppointments = await _context.Appointments
                    .Where(a => a.DoctorId == doctorId && a.AppointmentDate >= thisMonth)
                    .ToListAsync();

                var totalPatients = await _context.Appointments
                    .Where(a => a.DoctorId == doctorId)
                    .Select(a => a.PatientId)
                    .Distinct()
                    .CountAsync();

                return Ok(new
                {
                    Success = true,
                    Data = new
                    {
                        TotalPatientsToday = todayAppointments.Count,
                        CompletedToday = todayAppointments.Count(a => a.Status == "Completed"),
                        PendingToday = todayAppointments.Count(a => a.Status == "Pending" || a.Status == "Confirmed"),
                        TotalPatients = totalPatients,
                        ThisMonthAppointments = monthAppointments.Count,
                        ThisMonthCompleted = monthAppointments.Count(a => a.Status == "Completed"),
                        ThisMonthCancelled = monthAppointments.Count(a => a.Status == "Cancelled")
                    }
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new
                {
                    Success = false,
                    Message = "Error retrieving statistics",
                    Error = ex.Message
                });
            }
        }

        // GET: api/Doctor/patients
        [HttpGet("patients")]
        public async Task<IActionResult> GetPatients([FromQuery] string? search = null)
        {
            try
            {
                var doctorId = GetCurrentDoctorId();

                // Get distinct patient IDs who have appointments with this doctor
                var patientIds = await _context.Appointments
                    .Where(a => a.DoctorId == doctorId)
                    .Select(a => a.PatientId)
                    .Distinct()
                    .ToListAsync();

                var patientsQuery = _context.Users
                    .Where(u => patientIds.Contains(u.Id));

                if (!string.IsNullOrEmpty(search))
                {
                    patientsQuery = patientsQuery.Where(u =>
                        u.FullName.Contains(search) ||
                        u.Email.Contains(search) ||
                        (u.CmsId != null && u.CmsId.Contains(search)));
                }

                var patients = await patientsQuery
                    .Select(u => new
                    {
                        u.Id,
                        u.FullName,
                        u.Email,
                        u.PhoneNumber,
                        u.CmsId,
                        u.Role,
                        LastVisit = _context.Appointments
                            .Where(a => a.PatientId == u.Id && a.DoctorId == doctorId && a.Status == "Completed")
                            .OrderByDescending(a => a.AppointmentDate)
                            .Select(a => a.AppointmentDate)
                            .FirstOrDefault(),
                        TotalVisits = _context.Appointments
                            .Count(a => a.PatientId == u.Id && a.DoctorId == doctorId && a.Status == "Completed"),
                        NextAppointment = _context.Appointments
                            .Where(a => a.PatientId == u.Id && a.DoctorId == doctorId 
                                && a.AppointmentDate >= DateTime.Today
                                && (a.Status == "Pending" || a.Status == "Confirmed"))
                            .OrderBy(a => a.AppointmentDate)
                            .Select(a => new { a.AppointmentDate, a.AppointmentTime })
                            .FirstOrDefault()
                    })
                    .ToListAsync();

                return Ok(new
                {
                    Success = true,
                    Count = patients.Count,
                    Data = patients
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new
                {
                    Success = false,
                    Message = "Error retrieving patients",
                    Error = ex.Message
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
                var today = DateTime.Today;
                var nextWeek = today.AddDays(7);

                // Get availability settings
                var availability = await _context.DoctorAvailability
                    .Where(a => a.DoctorId == doctorId)
                    .ToDictionaryAsync(a => a.DayOfWeek);

                // Get appointments for the next 7 days
                var appointments = await _context.Appointments
                    .Where(a => a.DoctorId == doctorId 
                        && a.AppointmentDate >= today 
                        && a.AppointmentDate < nextWeek)
                    .GroupBy(a => a.AppointmentDate.DayOfWeek.ToString())
                    .Select(g => new
                    {
                        Day = g.Key,
                        TotalAppointments = g.Count(),
                        CompletedAppointments = g.Count(a => a.Status == "Completed"),
                        PendingAppointments = g.Count(a => a.Status == "Pending" || a.Status == "Confirmed")
                    })
                    .ToListAsync();

                var schedule = new Dictionary<string, object>();
                var daysOfWeek = new[] { "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday" };

                foreach (var day in daysOfWeek)
                {
                    var hasAvailability = availability.TryGetValue(day, out var avail);
                    var appointmentStats = appointments.FirstOrDefault(a => a.Day == day);

                    schedule[day] = new
                    {
                        Available = hasAvailability && avail.IsAvailable,
                        StartTime = hasAvailability && avail.StartTime.HasValue 
                            ? avail.StartTime.Value.ToString(@"hh\:mm") 
                            : null,
                        EndTime = hasAvailability && avail.EndTime.HasValue 
                            ? avail.EndTime.Value.ToString(@"hh\:mm") 
                            : null,
                        BreakStart = hasAvailability && avail.BreakStartTime.HasValue 
                            ? avail.BreakStartTime.Value.ToString(@"hh\:mm") 
                            : null,
                        BreakEnd = hasAvailability && avail.BreakEndTime.HasValue 
                            ? avail.BreakEndTime.Value.ToString(@"hh\:mm") 
                            : null,
                        SlotDuration = hasAvailability ? avail.SlotDuration : 30,
                        MaxPatients = hasAvailability ? avail.MaxPatientsPerDay : 0,
                        BookedSlots = appointmentStats?.TotalAppointments ?? 0,
                        CompletedSlots = appointmentStats?.CompletedAppointments ?? 0,
                        PendingSlots = appointmentStats?.PendingAppointments ?? 0
                    };
                }

                return Ok(new
                {
                    Success = true,
                    Data = schedule
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new
                {
                    Success = false,
                    Message = "Error retrieving schedule",
                    Error = ex.Message
                });
            }
        }

        // PUT: api/Doctor/appointments/{id}/status
        [HttpPut("appointments/{id}/status")]
        public async Task<IActionResult> UpdateAppointmentStatus(int id, [FromBody] UpdateStatusRequest request)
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
                        Success = false,
                        Message = "Appointment not found"
                    });
                }

                appointment.Status = request.Status;

                if (!string.IsNullOrEmpty(request.Notes))
                {
                    appointment.Reason = appointment.Reason + "\n\nDoctor's Notes: " + request.Notes;
                }

                await _context.SaveChangesAsync();

                return Ok(new
                {
                    Success = true,
                    Message = "Appointment status updated successfully",
                    Data = new
                    {
                        appointment.Id,
                        appointment.Status,
                        UpdatedAt = DateTime.Now
                    }
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new
                {
                    Success = false,
                    Message = "Error updating appointment status",
                    Error = ex.Message
                });
            }
        }

        // GET: api/Doctor/availability
        [HttpGet("availability")]
        public async Task<IActionResult> GetAvailability()
        {
            try
            {
                var doctorId = GetCurrentDoctorId();

                var availability = await _context.DoctorAvailability
                    .Where(a => a.DoctorId == doctorId)
                    .OrderBy(a => a.DayOfWeek)
                    .Select(a => new
                    {
                        a.Id,
                        a.DayOfWeek,
                        a.IsAvailable,
                        StartTime = a.StartTime.HasValue ? a.StartTime.Value.ToString(@"hh\:mm") : null,
                        EndTime = a.EndTime.HasValue ? a.EndTime.Value.ToString(@"hh\:mm") : null,
                        BreakStartTime = a.BreakStartTime.HasValue ? a.BreakStartTime.Value.ToString(@"hh\:mm") : null,
                        BreakEndTime = a.BreakEndTime.HasValue ? a.BreakEndTime.Value.ToString(@"hh\:mm") : null,
                        a.SlotDuration,
                        a.MaxPatientsPerDay
                    })
                    .ToListAsync();

                // If no availability set, return default schedule
                if (!availability.Any())
                {
                    var daysOfWeek = new[] { "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday" };
                    availability = daysOfWeek.Select(day => new
                    {
                        Id = 0,
                        DayOfWeek = day,
                        IsAvailable = day != "Saturday" && day != "Sunday",
                        StartTime = "09:00",
                        EndTime = "17:00",
                        BreakStartTime = "13:00",
                        BreakEndTime = "14:00",
                        SlotDuration = 30,
                        MaxPatientsPerDay = 16
                    }).ToList();
                }

                return Ok(new
                {
                    Success = true,
                    Data = availability
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new
                {
                    Success = false,
                    Message = "Error retrieving availability",
                    Error = ex.Message
                });
            }
        }

        // POST: api/Doctor/availability
        [HttpPost("availability")]
        public async Task<IActionResult> UpdateAvailability([FromBody] List<DoctorAvailabilityRequest> requests)
        {
            try
            {
                var doctorId = GetCurrentDoctorId();

                // Remove existing availability
                var existingAvailability = await _context.DoctorAvailability
                    .Where(a => a.DoctorId == doctorId)
                    .ToListAsync();

                _context.DoctorAvailability.RemoveRange(existingAvailability);

                // Add new availability
                foreach (var request in requests)
                {
                    var availability = new DoctorAvailability
                    {
                        DoctorId = doctorId,
                        DayOfWeek = request.DayOfWeek,
                        IsAvailable = request.IsAvailable,
                        StartTime = request.IsAvailable && !string.IsNullOrEmpty(request.StartTime) 
                            ? TimeSpan.Parse(request.StartTime) 
                            : null,
                        EndTime = request.IsAvailable && !string.IsNullOrEmpty(request.EndTime) 
                            ? TimeSpan.Parse(request.EndTime) 
                            : null,
                        BreakStartTime = request.IsAvailable && !string.IsNullOrEmpty(request.BreakStartTime) 
                            ? TimeSpan.Parse(request.BreakStartTime) 
                            : null,
                        BreakEndTime = request.IsAvailable && !string.IsNullOrEmpty(request.BreakEndTime) 
                            ? TimeSpan.Parse(request.BreakEndTime) 
                            : null,
                        SlotDuration = request.SlotDuration ?? 30,
                        MaxPatientsPerDay = request.MaxPatientsPerDay ?? 16
                    };

                    _context.DoctorAvailability.Add(availability);
                }

                await _context.SaveChangesAsync();

                return Ok(new
                {
                    Success = true,
                    Message = "Availability updated successfully"
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new
                {
                    Success = false,
                    Message = "Error updating availability",
                    Error = ex.Message
                });
            }
        }
    }

    // Request Models
    public class UpdateStatusRequest
    {
        public string Status { get; set; } = string.Empty;
        public string? Notes { get; set; }
    }

    public class DoctorAvailabilityRequest
    {
        public string DayOfWeek { get; set; } = string.Empty;
        public bool IsAvailable { get; set; }
        public string? StartTime { get; set; }
        public string? EndTime { get; set; }
        public string? BreakStartTime { get; set; }
        public string? BreakEndTime { get; set; }
        public int? SlotDuration { get; set; }
        public int? MaxPatientsPerDay { get; set; }
    }
}

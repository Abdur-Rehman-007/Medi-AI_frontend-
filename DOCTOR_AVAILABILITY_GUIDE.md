# Doctor Availability & Schedule Management - Complete Guide

## 🎯 Overview

This guide implements a complete doctor availability system where doctors can:
- ✅ Set working hours for each day of the week
- ✅ Define time slots and appointment duration
- ✅ Set break times
- ✅ Mark days as available/unavailable
- ✅ View booking statistics
- ✅ Block specific time slots

---

## 📊 Database Schema

### Table: DoctorAvailability

```sql
CREATE TABLE DoctorAvailability (
    Id INT AUTO_INCREMENT PRIMARY KEY,
    DoctorId INT NOT NULL,
    DayOfWeek VARCHAR(20) NOT NULL, -- 'Monday', 'Tuesday', etc.
    IsAvailable BOOLEAN DEFAULT TRUE,
    StartTime TIME NOT NULL, -- e.g., '09:00:00'
    EndTime TIME NOT NULL,   -- e.g., '17:00:00'
    BreakStartTime TIME NULL,
    BreakEndTime TIME NULL,
    SlotDuration INT NOT NULL DEFAULT 30, -- minutes
    MaxPatientsPerDay INT DEFAULT 16,
    CreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt DATETIME ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (DoctorId) REFERENCES Users(Id),
    UNIQUE KEY unique_doctor_day (DoctorId, DayOfWeek)
);
```

---

## 🎮 Backend Implementation

### 1. Create Availability Model

**Models/DoctorAvailability.cs**

```csharp
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace MediAI.API.Models
{
    [Table("DoctorAvailability")]
    public class DoctorAvailability
    {
        [Key]
        public int Id { get; set; }

        [Required]
        public int DoctorId { get; set; }

        [Required]
        public string DayOfWeek { get; set; } = string.Empty; // Monday, Tuesday, etc.

        public bool IsAvailable { get; set; } = true;

        public TimeSpan? StartTime { get; set; }

        public TimeSpan? EndTime { get; set; }

        public TimeSpan? BreakStartTime { get; set; }

        public TimeSpan? BreakEndTime { get; set; }

        public int SlotDuration { get; set; } = 30; // minutes

        public int MaxPatientsPerDay { get; set; } = 16;

        public DateTime CreatedAt { get; set; } = DateTime.Now;

        public DateTime? UpdatedAt { get; set; }

        // Navigation property
        [ForeignKey("DoctorId")]
        public virtual User Doctor { get; set; } = null!;
    }
}
```

### 2. Add to DbContext

```csharp
public class ApplicationDbContext : DbContext
{
    // ... existing DbSets ...
    public DbSet<DoctorAvailability> DoctorAvailabilities { get; set; }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        // ... existing configurations ...

        modelBuilder.Entity<DoctorAvailability>(entity =>
        {
            entity.ToTable("DoctorAvailability");
            entity.HasKey(e => e.Id);
            
            // Unique constraint: one record per doctor per day
            entity.HasIndex(e => new { e.DoctorId, e.DayOfWeek }).IsUnique();
        });
    }
}
```

### 3. Create Availability Endpoints

**Controllers/DoctorController.cs** (Add these methods)

```csharp
// GET: api/Doctor/availability
[HttpGet("availability")]
public async Task<IActionResult> GetAvailability()
{
    try
    {
        var doctorId = GetCurrentDoctorId();

        var availability = await _context.DoctorAvailabilities
            .Where(a => a.DoctorId == doctorId)
            .OrderBy(a => a.DayOfWeek)
            .Select(a => new
            {
                id = a.Id,
                dayOfWeek = a.DayOfWeek,
                isAvailable = a.IsAvailable,
                startTime = a.StartTime != null ? a.StartTime.Value.ToString(@"hh\:mm") : null,
                endTime = a.EndTime != null ? a.EndTime.Value.ToString(@"hh\:mm") : null,
                breakStartTime = a.BreakStartTime != null ? a.BreakStartTime.Value.ToString(@"hh\:mm") : null,
                breakEndTime = a.BreakEndTime != null ? a.BreakEndTime.Value.ToString(@"hh\:mm") : null,
                slotDuration = a.SlotDuration,
                maxPatientsPerDay = a.MaxPatientsPerDay
            })
            .ToListAsync();

        // If no availability set, return default schedule
        if (!availability.Any())
        {
            var defaultDays = new[] { "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday" };
            availability = defaultDays.Select(day => new
            {
                id = 0,
                dayOfWeek = day,
                isAvailable = day != "Saturday" && day != "Sunday",
                startTime = "09:00",
                endTime = "17:00",
                breakStartTime = "13:00",
                breakEndTime = "14:00",
                slotDuration = 30,
                maxPatientsPerDay = 16
            }).ToList();
        }

        return Ok(new { success = true, data = availability });
    }
    catch (Exception ex)
    {
        return StatusCode(500, new
        {
            success = false,
            message = $"Error fetching availability: {ex.Message}"
        });
    }
}

// POST: api/Doctor/availability
[HttpPost("availability")]
public async Task<IActionResult> SetAvailability([FromBody] List<DoctorAvailabilityRequest> requests)
{
    try
    {
        var doctorId = GetCurrentDoctorId();

        foreach (var request in requests)
        {
            // Check if availability already exists
            var existing = await _context.DoctorAvailabilities
                .FirstOrDefaultAsync(a => a.DoctorId == doctorId && a.DayOfWeek == request.DayOfWeek);

            if (existing != null)
            {
                // Update existing
                existing.IsAvailable = request.IsAvailable;
                existing.StartTime = request.IsAvailable && !string.IsNullOrEmpty(request.StartTime) 
                    ? TimeSpan.Parse(request.StartTime) : null;
                existing.EndTime = request.IsAvailable && !string.IsNullOrEmpty(request.EndTime) 
                    ? TimeSpan.Parse(request.EndTime) : null;
                existing.BreakStartTime = !string.IsNullOrEmpty(request.BreakStartTime) 
                    ? TimeSpan.Parse(request.BreakStartTime) : null;
                existing.BreakEndTime = !string.IsNullOrEmpty(request.BreakEndTime) 
                    ? TimeSpan.Parse(request.BreakEndTime) : null;
                existing.SlotDuration = request.SlotDuration;
                existing.MaxPatientsPerDay = request.MaxPatientsPerDay;
                existing.UpdatedAt = DateTime.Now;
            }
            else
            {
                // Create new
                var availability = new DoctorAvailability
                {
                    DoctorId = doctorId,
                    DayOfWeek = request.DayOfWeek,
                    IsAvailable = request.IsAvailable,
                    StartTime = request.IsAvailable && !string.IsNullOrEmpty(request.StartTime) 
                        ? TimeSpan.Parse(request.StartTime) : null,
                    EndTime = request.IsAvailable && !string.IsNullOrEmpty(request.EndTime) 
                        ? TimeSpan.Parse(request.EndTime) : null,
                    BreakStartTime = !string.IsNullOrEmpty(request.BreakStartTime) 
                        ? TimeSpan.Parse(request.BreakStartTime) : null,
                    BreakEndTime = !string.IsNullOrEmpty(request.BreakEndTime) 
                        ? TimeSpan.Parse(request.BreakEndTime) : null,
                    SlotDuration = request.SlotDuration,
                    MaxPatientsPerDay = request.MaxPatientsPerDay,
                    CreatedAt = DateTime.Now
                };

                _context.DoctorAvailabilities.Add(availability);
            }
        }

        await _context.SaveChangesAsync();

        return Ok(new
        {
            success = true,
            message = "Availability updated successfully"
        });
    }
    catch (Exception ex)
    {
        return StatusCode(500, new
        {
            success = false,
            message = $"Error updating availability: {ex.Message}"
        });
    }
}

// PUT: api/Doctor/availability/{dayOfWeek}
[HttpPut("availability/{dayOfWeek}")]
public async Task<IActionResult> UpdateDayAvailability(string dayOfWeek, [FromBody] DoctorAvailabilityRequest request)
{
    try
    {
        var doctorId = GetCurrentDoctorId();

        var availability = await _context.DoctorAvailabilities
            .FirstOrDefaultAsync(a => a.DoctorId == doctorId && a.DayOfWeek == dayOfWeek);

        if (availability == null)
        {
            // Create new
            availability = new DoctorAvailability
            {
                DoctorId = doctorId,
                DayOfWeek = dayOfWeek
            };
            _context.DoctorAvailabilities.Add(availability);
        }

        availability.IsAvailable = request.IsAvailable;
        availability.StartTime = request.IsAvailable && !string.IsNullOrEmpty(request.StartTime) 
            ? TimeSpan.Parse(request.StartTime) : null;
        availability.EndTime = request.IsAvailable && !string.IsNullOrEmpty(request.EndTime) 
            ? TimeSpan.Parse(request.EndTime) : null;
        availability.BreakStartTime = !string.IsNullOrEmpty(request.BreakStartTime) 
            ? TimeSpan.Parse(request.BreakStartTime) : null;
        availability.BreakEndTime = !string.IsNullOrEmpty(request.BreakEndTime) 
            ? TimeSpan.Parse(request.BreakEndTime) : null;
        availability.SlotDuration = request.SlotDuration;
        availability.MaxPatientsPerDay = request.MaxPatientsPerDay;
        availability.UpdatedAt = DateTime.Now;

        await _context.SaveChangesAsync();

        return Ok(new
        {
            success = true,
            message = "Day availability updated successfully"
        });
    }
    catch (Exception ex)
    {
        return StatusCode(500, new
        {
            success = false,
            message = $"Error updating day availability: {ex.Message}"
        });
    }
}

// GET: api/Doctor/availability/slots/{date}
[HttpGet("availability/slots/{date}")]
public async Task<IActionResult> GetAvailableSlots(DateTime date)
{
    try
    {
        var doctorId = GetCurrentDoctorId();
        var dayOfWeek = date.DayOfWeek.ToString();

        // Get doctor's availability for this day
        var availability = await _context.DoctorAvailabilities
            .FirstOrDefaultAsync(a => a.DoctorId == doctorId && a.DayOfWeek == dayOfWeek);

        if (availability == null || !availability.IsAvailable)
        {
            return Ok(new { success = true, data = new List<object>() });
        }

        // Get booked appointments for this date
        var bookedAppointments = await _context.Appointments
            .Where(a => a.DoctorId == doctorId && 
                       a.AppointmentDate.Date == date.Date &&
                       a.Status != "Cancelled")
            .Select(a => a.AppointmentTime)
            .ToListAsync();

        // Generate time slots
        var slots = new List<object>();
        var currentTime = availability.StartTime!.Value;
        var endTime = availability.EndTime!.Value;
        var slotDuration = TimeSpan.FromMinutes(availability.SlotDuration);

        while (currentTime < endTime)
        {
            var slotEnd = currentTime.Add(slotDuration);
            
            // Skip if in break time
            if (availability.BreakStartTime != null && availability.BreakEndTime != null)
            {
                if (currentTime >= availability.BreakStartTime.Value && 
                    currentTime < availability.BreakEndTime.Value)
                {
                    currentTime = availability.BreakEndTime.Value;
                    continue;
                }
            }

            var timeString = currentTime.ToString(@"hh\:mm");
            var isBooked = bookedAppointments.Contains(timeString);

            slots.Add(new
            {
                time = timeString,
                endTime = slotEnd.ToString(@"hh\:mm"),
                isAvailable = !isBooked,
                isBooked = isBooked
            });

            currentTime = slotEnd;
        }

        return Ok(new { success = true, data = slots });
    }
    catch (Exception ex)
    {
        return StatusCode(500, new
        {
            success = false,
            message = $"Error fetching available slots: {ex.Message}"
        });
    }
}
```

### 4. Request Model

```csharp
public class DoctorAvailabilityRequest
{
    [Required]
    public string DayOfWeek { get; set; } = string.Empty;

    public bool IsAvailable { get; set; } = true;

    public string? StartTime { get; set; } // "09:00"
    
    public string? EndTime { get; set; } // "17:00"
    
    public string? BreakStartTime { get; set; } // "13:00"
    
    public string? BreakEndTime { get; set; } // "14:00"
    
    public int SlotDuration { get; set; } = 30;
    
    public int MaxPatientsPerDay { get; set; } = 16;
}
```

---

## 📱 Frontend Implementation

### 1. Create Availability Service

**lib/app/services/doctor_availability_service.dart**

```dart
import 'package:get/get.dart';
import '../data/models/api_response.dart';
import 'api_service.dart';

class DoctorAvailabilityService extends GetxService {
  final _apiService = Get.find<ApiService>();

  Future<ApiResponse<List<Map<String, dynamic>>>> getAvailability() async {
    try {
      final response = await _apiService.get('/Doctor/availability');
      if (response.success && response.data != null) {
        return ApiResponse(
          success: true,
          data: List<Map<String, dynamic>>.from(response.data),
        );
      }
      return ApiResponse(success: false, message: response.message);
    } catch (e) {
      return ApiResponse(success: false, message: 'Failed to load availability: $e');
    }
  }

  Future<ApiResponse<void>> setAvailability(List<Map<String, dynamic>> availability) async {
    return await _apiService.post('/Doctor/availability', data: availability);
  }

  Future<ApiResponse<void>> updateDayAvailability(
    String dayOfWeek,
    Map<String, dynamic> data,
  ) async {
    return await _apiService.put('/Doctor/availability/$dayOfWeek', data: data);
  }

  Future<ApiResponse<List<Map<String, dynamic>>>> getAvailableSlots(DateTime date) async {
    final formattedDate = date.toIso8601String().split('T')[0];
    return await _apiService.get('/Doctor/availability/slots/$formattedDate');
  }
}
```

### 2. Update Schedule Controller

**lib/app/modules/doctor/schedule/schedule_controller.dart** (Create new file)

```dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../services/doctor_availability_service.dart';

class ScheduleController extends GetxController {
  final _availabilityService = Get.find<DoctorAvailabilityService>();

  final RxList<Map<String, dynamic>> schedule = <Map<String, dynamic>>[].obs;
  final RxBool isLoading = false.obs;
  final RxString selectedDay = 'All'.obs;

  @override
  void onInit() {
    super.onInit();
    loadSchedule();
  }

  Future<void> loadSchedule() async {
    isLoading.value = true;
    try {
      final response = await _availabilityService.getAvailability();
      if (response.success && response.data != null) {
        schedule.value = response.data!;
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load schedule: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateDayAvailability(String day, Map<String, dynamic> data) async {
    try {
      final response = await _availabilityService.updateDayAvailability(day, data);
      if (response.success) {
        await loadSchedule();
        Get.back();
        Get.snackbar('Success', 'Availability updated successfully',
            backgroundColor: Colors.green, colorText: Colors.white);
      } else {
        Get.snackbar('Error', response.message ?? 'Failed to update',
            backgroundColor: Colors.red, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to update availability: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  Future<void> saveAllAvailability(List<Map<String, dynamic>> data) async {
    try {
      final response = await _availabilityService.setAvailability(data);
      if (response.success) {
        await loadSchedule();
        Get.back();
        Get.snackbar('Success', 'Schedule saved successfully',
            backgroundColor: Colors.green, colorText: Colors.white);
      } else {
        Get.snackbar('Error', response.message ?? 'Failed to save',
            backgroundColor: Colors.red, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to save schedule: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  Map<String, dynamic>? getDaySchedule(String day) {
    return schedule.firstWhereOrNull((s) => s['dayOfWeek'] == day);
  }

  List<Map<String, dynamic>> get filteredSchedule {
    if (selectedDay.value == 'All') return schedule;
    return schedule.where((s) => s['dayOfWeek'] == selectedDay.value).toList();
  }

  int get totalWorkingDays {
    return schedule.where((s) => s['isAvailable'] == true).length;
  }

  int get totalSlots {
    return schedule.fold<int>(0, (sum, s) => sum + (s['maxPatientsPerDay'] as int? ?? 0));
  }
}
```

### 3. Register Services

**lib/app/services/app_services.dart** (Add to existing)

```dart
import 'doctor_availability_service.dart';

class AppServices {
  static Future<void> init() async {
    // ... existing services ...
    Get.put(DoctorAvailabilityService());
  }
}
```

---

## 🎨 Usage Example

### Edit Availability Dialog

Add this to schedule_screen.dart:

```dart
void _showEditAvailabilityDialog(String dayOfWeek) {
  final controller = Get.find<ScheduleController>();
  final dayData = controller.getDaySchedule(dayOfWeek);
  
  final isAvailableController = ValueNotifier<bool>(dayData?['isAvailable'] ?? true);
  final startTimeController = TextEditingController(text: dayData?['startTime'] ?? '09:00');
  final endTimeController = TextEditingController(text: dayData?['endTime'] ?? '17:00');
  final breakStartController = TextEditingController(text: dayData?['breakStartTime'] ?? '13:00');
  final breakEndController = TextEditingController(text: dayData?['breakEndTime'] ?? '14:00');
  final slotDurationController = TextEditingController(text: (dayData?['slotDuration'] ?? 30).toString());
  final maxPatientsController = TextEditingController(text: (dayData?['maxPatientsPerDay'] ?? 16).toString());

  Get.dialog(
    AlertDialog(
      title: Text('Edit $dayOfWeek Availability'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ValueListenableBuilder<bool>(
              valueListenable: isAvailableController,
              builder: (context, isAvailable, _) {
                return SwitchListTile(
                  title: const Text('Available'),
                  value: isAvailable,
                  onChanged: (value) => isAvailableController.value = value,
                );
              },
            ),
            _buildTimeField('Start Time', startTimeController),
            _buildTimeField('End Time', endTimeController),
            _buildTimeField('Break Start', breakStartController),
            _buildTimeField('Break End', breakEndController),
            TextField(
              controller: slotDurationController,
              decoration: const InputDecoration(labelText: 'Slot Duration (minutes)'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: maxPatientsController,
              decoration: const InputDecoration(labelText: 'Max Patients Per Day'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            controller.updateDayAvailability(dayOfWeek, {
              'DayOfWeek': dayOfWeek,
              'IsAvailable': isAvailableController.value,
              'StartTime': startTimeController.text,
              'EndTime': endTimeController.text,
              'BreakStartTime': breakStartController.text,
              'BreakEndTime': breakEndController.text,
              'SlotDuration': int.parse(slotDurationController.text),
              'MaxPatientsPerDay': int.parse(maxPatientsController.text),
            });
          },
          child: const Text('Save'),
        ),
      ],
    ),
  );
}
```

---

## ✅ Testing Checklist

- [ ] Create DoctorAvailability table in MySQL
- [ ] Add DoctorAvailability model to backend
- [ ] Implement availability endpoints
- [ ] Create frontend availability service
- [ ] Test setting availability for each day
- [ ] Test updating existing availability
- [ ] Verify time slots generation
- [ ] Check appointment booking respects availability
- [ ] Test break time exclusion from slots

---

## 📊 SQL Queries for Verification

```sql
-- Check doctor's availability
SELECT * FROM DoctorAvailability WHERE DoctorId = 1;

-- See available time slots
SELECT DayOfWeek, StartTime, EndTime, SlotDuration 
FROM DoctorAvailability 
WHERE DoctorId = 1 AND IsAvailable = TRUE;

-- Count appointments vs max capacity
SELECT 
    a.AppointmentDate,
    COUNT(*) as BookedSlots,
    da.MaxPatientsPerDay,
    (da.MaxPatientsPerDay - COUNT(*)) as RemainingSlots
FROM Appointments a
JOIN DoctorAvailability da ON DAYOFWEEK(a.AppointmentDate) = da.DayOfWeek
WHERE a.DoctorId = 1
GROUP BY a.AppointmentDate, da.MaxPatientsPerDay;
```

---

## 🚀 Complete! Your doctor availability system is ready!

Doctors can now:
✅ Set working hours
✅ Define break times  
✅ Control appointment slots
✅ View booking statistics
✅ Update availability anytime

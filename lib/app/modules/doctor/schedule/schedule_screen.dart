import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../config/app_theme.dart';

export 'schedule_binding.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  String _selectedDay = 'All';
  final List<String> _daysOfWeek = ['All', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  // Schedule data - fetch from backend
  final Map<String, Map<String, dynamic>> _schedule = {};

  @override
  void initState() {
    super.initState();
    // TODO: Fetch schedule from backend API
    // _fetchScheduleFromBackend();
  }

  // Future<void> _fetchScheduleFromBackend() async {
  //   // Call GET /api/Doctor/schedule
  //   // Update _schedule with response data
  // }

  Map<String, Map<String, dynamic>> get _mockSchedulePlaceholder => {
    'Monday': {
      'available': true,
      'startTime': '09:00 AM',
      'endTime': '01:00 PM',
      'breakStart': null,
      'breakEnd': null,
      'slotDuration': 30,
      'maxPatients': 8,
      'bookedSlots': 6,
    },
    'Saturday': {
      'available': false,
      'startTime': null,
      'endTime': null,
      'breakStart': null,
      'breakEnd': null,
      'slotDuration': null,
      'maxPatients': 0,
      'bookedSlots': 0,
    },
    'Sunday': {
      'available': false,
      'startTime': null,
      'endTime': null,
      'breakStart': null,
      'breakEnd': null,
      'slotDuration': null,
      'maxPatients': 0,
      'bookedSlots': 0,
    },
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        leading: IconButton(
          icon: Image.asset(
            'buitems-logo-png_seeklogo-273407.png',
            width: 32,
            height: 32,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(Icons.arrow_back);
            },
          ),
          onPressed: () => Get.back(),
        ),
        title: const Text('My Schedule'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _showScheduleSettings,
            tooltip: 'Schedule Settings',
          ),
        ],
      ),
      body: Column(
        children: [
          _buildWeekFilter(),
          _buildStatisticsOverview(),
          Expanded(child: _buildScheduleList()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAvailabilityDialog,
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.edit_calendar),
        label: const Text('Update Availability'),
      ),
    );
  }

  Widget _buildWeekFilter() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: _daysOfWeek.map((day) {
            final isSelected = _selectedDay == day;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(day),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() => _selectedDay = day);
                },
                selectedColor: AppTheme.primary,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : Colors.black87,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildStatisticsOverview() {
    final totalDays = _schedule.values.where((s) => s['available'] == true).length;
    final totalSlots = _schedule.values.fold<int>(0, (sum, s) => sum + (s['maxPatients'] as int? ?? 0));
    final bookedSlots = _schedule.values.fold<int>(0, (sum, s) => sum + (s['bookedSlots'] as int? ?? 0));
    final availableSlots = totalSlots - bookedSlots;

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Row(
        children: [
          _buildStatCard('Working Days', totalDays.toString(), Icons.calendar_today, Colors.blue),
          const SizedBox(width: 12),
          _buildStatCard('Total Slots', totalSlots.toString(), Icons.access_time, Colors.green),
          const SizedBox(width: 12),
          _buildStatCard('Available', availableSlots.toString(), Icons.check_circle, Colors.orange),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleList() {
    // If no schedule data, show empty state
    if (_schedule.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_today, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No Schedule Set',
              style: TextStyle(fontSize: 18, color: Colors.grey[600], fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              'Click the button below to set your availability',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    final days = _selectedDay == 'All'
        ? _schedule.keys.toList()
        : [_selectedDay];

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: days.length,
      itemBuilder: (context, index) {
        final day = days[index];
        final schedule = _schedule[day];
        if (schedule == null) return const SizedBox.shrink();
        return _buildScheduleCard(day, schedule);
      },
    );
  }

  Widget _buildScheduleCard(String day, Map<String, dynamic> schedule) {
    final isAvailable = schedule['available'] as bool;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isAvailable ? AppTheme.primary.withOpacity(0.1) : Colors.grey[100],
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  color: isAvailable ? AppTheme.primary : Colors.grey[400],
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        day,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isAvailable ? Colors.black87 : Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isAvailable ? 'Available' : 'Not Available',
                        style: TextStyle(
                          fontSize: 13,
                          color: isAvailable ? Colors.green[700] : Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: isAvailable,
                  onChanged: (value) {
                    setState(() {
                      schedule['available'] = value;
                    });
                    Get.snackbar(
                      'Schedule Updated',
                      'Availability for $day has been ${value ? 'enabled' : 'disabled'}',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: AppTheme.primary,
                      colorText: Colors.white,
                      duration: const Duration(seconds: 2),
                    );
                  },
                  activeColor: AppTheme.primary,
                ),
              ],
            ),
          ),
          if (isAvailable) ...[
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildScheduleRow(
                    Icons.access_time,
                    'Working Hours',
                    '${schedule['startTime']} - ${schedule['endTime']}',
                    Colors.blue,
                  ),
                  if (schedule['breakStart'] != null) ...[
                    const SizedBox(height: 12),
                    _buildScheduleRow(
                      Icons.free_breakfast,
                      'Break Time',
                      '${schedule['breakStart']} - ${schedule['breakEnd']}',
                      Colors.orange,
                    ),
                  ],
                  const SizedBox(height: 12),
                  _buildScheduleRow(
                    Icons.timer,
                    'Slot Duration',
                    '${schedule['slotDuration']} minutes',
                    Colors.purple,
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildProgressCard(
                          'Max Patients',
                          schedule['maxPatients'],
                          Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildProgressCard(
                          'Booked Slots',
                          schedule['bookedSlots'],
                          Colors.green,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildProgressCard(
                          'Available',
                          schedule['maxPatients'] - schedule['bookedSlots'],
                          Colors.orange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  LinearProgressIndicator(
                    value: schedule['bookedSlots'] / schedule['maxPatients'],
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      schedule['bookedSlots'] / schedule['maxPatients'] > 0.8
                          ? Colors.red
                          : schedule['bookedSlots'] / schedule['maxPatients'] > 0.5
                              ? Colors.orange
                              : Colors.green,
                    ),
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${((schedule['bookedSlots'] / schedule['maxPatients']) * 100).toStringAsFixed(0)}% booked',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _editDaySchedule(day, schedule),
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit Schedule'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildScheduleRow(IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 20, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProgressCard(String label, int value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            value.toString(),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[700],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showScheduleSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Schedule Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Global Settings:'),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.timer),
              title: const Text('Default Slot Duration'),
              subtitle: const Text('30 minutes'),
              contentPadding: EdgeInsets.zero,
            ),
            ListTile(
              leading: const Icon(Icons.notifications_active),
              title: const Text('Appointment Reminders'),
              subtitle: const Text('Enabled'),
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Get.snackbar(
                'Success',
                'Settings saved successfully',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.green,
                colorText: Colors.white,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showAvailabilityDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Availability'),
        content: const Text(
          'Would you like to update your weekly availability settings?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Get.snackbar(
                'Success',
                'Availability settings updated successfully',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.green,
                colorText: Colors.white,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _editDaySchedule(String day, Map<String, dynamic> schedule) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit $day Schedule'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Update working hours and slot settings for this day.'),
              const SizedBox(height: 16),
              Text(
                'Current Schedule:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 8),
              Text('Start: ${schedule['startTime']}'),
              Text('End: ${schedule['endTime']}'),
              if (schedule['breakStart'] != null)
                Text('Break: ${schedule['breakStart']} - ${schedule['breakEnd']}'),
              Text('Slot Duration: ${schedule['slotDuration']} min'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Get.snackbar(
                'Success',
                'Schedule for $day updated successfully',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.green,
                colorText: Colors.white,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Save Changes'),
          ),
        ],
      ),
    );
  }
}

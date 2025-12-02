import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../config/app_theme.dart';

export 'medicine_reminders_binding.dart';

class MedicineRemindersScreen extends StatefulWidget {
  const MedicineRemindersScreen({super.key});

  @override
  State<MedicineRemindersScreen> createState() => _MedicineRemindersScreenState();
}

class _MedicineRemindersScreenState extends State<MedicineRemindersScreen> {
  final List<Map<String, dynamic>> reminders = [
    {
      'id': '1',
      'name': 'Paracetamol',
      'dosage': '500mg',
      'frequency': 'Twice a day',
      'time': ['9:00 AM', '9:00 PM'],
      'isActive': true,
    },
    {
      'id': '2',
      'name': 'Vitamin D',
      'dosage': '1000 IU',
      'frequency': 'Once a day',
      'time': ['8:00 AM'],
      'isActive': true,
    },
    {
      'id': '3',
      'name': 'Antibiotic',
      'dosage': '250mg',
      'frequency': 'Three times a day',
      'time': ['8:00 AM', '2:00 PM', '8:00 PM'],
      'isActive': false,
    },
  ];

  void _showAddReminderDialog([Map<String, dynamic>? existingReminder, int? index]) {
    final nameController = TextEditingController(
      text: existingReminder?['name'] ?? '',
    );
    final dosageController = TextEditingController(
      text: existingReminder?['dosage'] ?? '',
    );
    String selectedFrequency = existingReminder?['frequency'] ?? 'Once a day';
    final isEditing = existingReminder != null;

    Get.dialog(
      AlertDialog(
        title: Text(isEditing ? 'Edit Medicine Reminder' : 'Add Medicine Reminder'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Medicine Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: dosageController,
                decoration: const InputDecoration(
                  labelText: 'Dosage',
                  border: OutlineInputBorder(),
                  hintText: 'e.g., 500mg',
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedFrequency,
                decoration: const InputDecoration(
                  labelText: 'Frequency',
                  border: OutlineInputBorder(),
                ),
                items: ['Once a day', 'Twice a day', 'Three times a day']
                    .map((freq) => DropdownMenuItem(value: freq, child: Text(freq)))
                    .toList(),
                onChanged: (value) => selectedFrequency = value!,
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
              if (nameController.text.isNotEmpty && dosageController.text.isNotEmpty) {
                if (isEditing && index != null) {
                  // Update existing reminder
                  setState(() {
                    reminders[index] = {
                      'id': existingReminder['id'],
                      'name': nameController.text,
                      'dosage': dosageController.text,
                      'frequency': selectedFrequency,
                      'time': _getTimesForFrequency(selectedFrequency),
                      'isActive': existingReminder['isActive'],
                    };
                  });
                } else {
                  // Add new reminder
                  setState(() {
                    reminders.add({
                      'id': DateTime.now().millisecondsSinceEpoch.toString(),
                      'name': nameController.text,
                      'dosage': dosageController.text,
                      'frequency': selectedFrequency,
                      'time': _getTimesForFrequency(selectedFrequency),
                      'isActive': true,
                    });
                  });
                }
                Get.back();
                Get.snackbar(
                  'Success',
                  isEditing 
                    ? 'Medicine reminder updated successfully'
                    : 'Medicine reminder added successfully',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
            ),
            child: Text(isEditing ? 'Save' : 'Add'),
          ),
        ],
      ),
    );
  }

  List<String> _getTimesForFrequency(String frequency) {
    switch (frequency) {
      case 'Once a day':
        return ['8:00 AM'];
      case 'Twice a day':
        return ['9:00 AM', '9:00 PM'];
      case 'Three times a day':
        return ['8:00 AM', '2:00 PM', '8:00 PM'];
      default:
        return ['8:00 AM'];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Medicine Reminders'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
      ),
      body: reminders.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.medication, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No medicine reminders yet',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Tap + to add your first reminder',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: reminders.length,
              itemBuilder: (context, index) {
                final reminder = reminders[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppTheme.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.medication,
                                color: AppTheme.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    reminder['name'],
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    '${reminder['dosage']} • ${reminder['frequency']}',
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: reminder['isActive'],
                              onChanged: (value) {
                                setState(() {
                                  reminder['isActive'] = value;
                                });
                              },
                              activeColor: AppTheme.primary,
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        const Text(
                          'Reminder Times:',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: (reminder['time'] as List).map((time) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.blue[50],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.access_time, size: 16),
                                  const SizedBox(width: 4),
                                  Text(time),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton.icon(
                              onPressed: () {
                                _showAddReminderDialog(reminder, index);
                              },
                              icon: const Icon(Icons.edit, size: 16),
                              label: const Text('Edit'),
                            ),
                            TextButton.icon(
                              onPressed: () {
                                Get.dialog(
                                  AlertDialog(
                                    title: const Text('Delete Reminder'),
                                    content: Text(
                                      'Are you sure you want to delete "${reminder['name']}" reminder?',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Get.back(),
                                        child: const Text('Cancel'),
                                      ),
                                      ElevatedButton(
                                        onPressed: () {
                                          Get.back();
                                          setState(() {
                                            reminders.removeAt(index);
                                          });
                                          Get.snackbar(
                                            'Deleted',
                                            'Reminder deleted successfully',
                                            snackPosition: SnackPosition.BOTTOM,
                                            backgroundColor: Colors.orange,
                                            colorText: Colors.white,
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.red,
                                        ),
                                        child: const Text('Delete'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              icon: const Icon(Icons.delete, size: 16, color: Colors.red),
                              label: const Text(
                                'Delete',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddReminderDialog,
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Reminder'),
      ),
    );
  }
}

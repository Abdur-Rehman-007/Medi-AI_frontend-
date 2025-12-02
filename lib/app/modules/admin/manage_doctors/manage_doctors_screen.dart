import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../config/app_theme.dart';

class ManageDoctorsScreen extends StatefulWidget {
  const ManageDoctorsScreen({super.key});

  @override
  State<ManageDoctorsScreen> createState() => _ManageDoctorsScreenState();
}

class _ManageDoctorsScreenState extends State<ManageDoctorsScreen> {
  final searchController = TextEditingController();
  String selectedSpecialization = 'All';

  final List<Map<String, dynamic>> doctors = [
    {
      'id': '1',
      'name': 'Dr. Hassan Mahmood',
      'email': 'hassan.mahmood@buitms.edu.pk',
      'specialization': 'General Medicine',
      'cmsId': '34567',
      'phone': '+92 300 1234567',
      'availability': 'Available',
      'patientsToday': 5,
      'totalPatients': 234,
      'rating': 4.8,
    },
    {
      'id': '2',
      'name': 'Dr. Sarah Khan',
      'email': 'sarah.khan@buitms.edu.pk',
      'specialization': 'Cardiology',
      'cmsId': '34568',
      'phone': '+92 300 2345678',
      'availability': 'Available',
      'patientsToday': 3,
      'totalPatients': 189,
      'rating': 4.9,
    },
    {
      'id': '3',
      'name': 'Dr. Ahmed Ali',
      'email': 'ahmed.ali@buitms.edu.pk',
      'specialization': 'Dermatology',
      'cmsId': '34569',
      'phone': '+92 300 3456789',
      'availability': 'On Leave',
      'patientsToday': 0,
      'totalPatients': 145,
      'rating': 4.7,
    },
    {
      'id': '4',
      'name': 'Dr. Fatima Noor',
      'email': 'fatima.noor@buitms.edu.pk',
      'specialization': 'Pediatrics',
      'cmsId': '34570',
      'phone': '+92 300 4567890',
      'availability': 'Available',
      'patientsToday': 7,
      'totalPatients': 298,
      'rating': 4.9,
    },
  ];

  List<Map<String, dynamic>> get filteredDoctors {
    var filtered = doctors;
    if (selectedSpecialization != 'All') {
      filtered = filtered
          .where((doc) => doc['specialization'] == selectedSpecialization)
          .toList();
    }
    if (searchController.text.isNotEmpty) {
      final query = searchController.text.toLowerCase();
      filtered = filtered.where((doc) {
        return doc['name'].toLowerCase().contains(query) ||
               doc['specialization'].toLowerCase().contains(query) ||
               doc['email'].toLowerCase().contains(query);
      }).toList();
    }
    return filtered;
  }

  List<String> get specializations {
    return ['All', ...doctors.map((d) => d['specialization'] as String).toSet()];
  }

  Color _getAvailabilityColor(String availability) {
    switch (availability) {
      case 'Available':
        return Colors.green;
      case 'Busy':
        return Colors.orange;
      case 'On Leave':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _showDoctorDetails(Map<String, dynamic> doctor) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: AppTheme.primary,
              child: Text(
                doctor['name'].substring(4, 5),
                style: const TextStyle(color: Colors.white),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doctor['name'],
                    style: const TextStyle(fontSize: 18),
                  ),
                  Text(
                    doctor['specialization'],
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow(Icons.email, 'Email', doctor['email']),
              _buildDetailRow(Icons.phone, 'Phone', doctor['phone']),
              _buildDetailRow(Icons.badge, 'CMS ID', doctor['cmsId']),
              _buildDetailRow(
                Icons.star,
                'Rating',
                '${doctor['rating']} / 5.0',
              ),
              _buildDetailRow(
                Icons.people,
                'Total Patients',
                doctor['totalPatients'].toString(),
              ),
              _buildDetailRow(
                Icons.event_available,
                'Today\'s Patients',
                doctor['patientsToday'].toString(),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _getAvailabilityColor(doctor['availability'])
                      .withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.circle,
                      size: 12,
                      color: _getAvailabilityColor(doctor['availability']),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Status: ${doctor['availability']}',
                      style: TextStyle(
                        color: _getAvailabilityColor(doctor['availability']),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _editDoctor(doctor);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
            child: const Text('Edit'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 12),
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _editDoctor(Map<String, dynamic> doctor) {
    Get.snackbar(
      'Edit',
      'Edit doctor feature - Coming in backend integration',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void _addDoctor() {
    Get.snackbar(
      'Add Doctor',
      'Add new doctor feature - Coming in backend integration',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Manage Doctors'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Search and Filter
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              children: [
                TextField(
                  controller: searchController,
                  decoration: InputDecoration(
                    hintText: 'Search doctors...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey[100],
                  ),
                  onChanged: (value) => setState(() {}),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: specializations.map((spec) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(spec),
                          selected: selectedSpecialization == spec,
                          onSelected: (selected) {
                            setState(() => selectedSpecialization = spec);
                          },
                          selectedColor: AppTheme.primary.withOpacity(0.2),
                          checkmarkColor: AppTheme.primary,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // Doctors List
          Expanded(
            child: filteredDoctors.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.medical_services, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'No doctors found',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredDoctors.length,
                    itemBuilder: (context, index) {
                      final doctor = filteredDoctors[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          onTap: () => _showDoctorDetails(doctor),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 30,
                                  backgroundColor: AppTheme.primary,
                                  child: Text(
                                    doctor['name'].substring(4, 5),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        doctor['name'],
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        doctor['specialization'],
                                        style: TextStyle(
                                          color: Colors.grey[600],
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.star,
                                            size: 16,
                                            color: Colors.amber,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            doctor['rating'].toString(),
                                            style: const TextStyle(fontSize: 12),
                                          ),
                                          const SizedBox(width: 16),
                                          Icon(
                                            Icons.people,
                                            size: 16,
                                            color: Colors.grey[600],
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${doctor['patientsToday']} today',
                                            style: const TextStyle(fontSize: 12),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getAvailabilityColor(
                                      doctor['availability'],
                                    ).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.circle,
                                        size: 8,
                                        color: _getAvailabilityColor(
                                          doctor['availability'],
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        doctor['availability'],
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: _getAvailabilityColor(
                                            doctor['availability'],
                                          ),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addDoctor,
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Doctor'),
      ),
    );
  }
}

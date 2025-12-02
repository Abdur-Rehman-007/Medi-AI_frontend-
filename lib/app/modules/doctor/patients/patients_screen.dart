import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../config/app_theme.dart';
import 'package:intl/intl.dart';

export 'patients_binding.dart';

class PatientsScreen extends StatefulWidget {
  const PatientsScreen({super.key});

  @override
  State<PatientsScreen> createState() => _PatientsScreenState();
}

class _PatientsScreenState extends State<PatientsScreen> {
  String _searchQuery = '';
  String _filterStatus = 'All';
  
  // Mock patients data
  final List<Map<String, dynamic>> _allPatients = [
    {
      'id': 'P001',
      'name': 'Ali Ahmed',
      'cmsId': 'ST-2021-001',
      'age': 22,
      'gender': 'Male',
      'phone': '+92 300 1234567',
      'email': 'ali@buitms.edu.pk',
      'lastVisit': DateTime.now().subtract(const Duration(days: 5)),
      'totalVisits': 8,
      'status': 'Active',
      'bloodGroup': 'O+',
      'medicalHistory': ['Hypertension', 'Allergic to Penicillin'],
      'nextAppointment': DateTime.now().add(const Duration(days: 3)),
    },
    {
      'id': 'P002',
      'name': 'Fatima Noor',
      'cmsId': 'ST-2021-045',
      'age': 21,
      'gender': 'Female',
      'phone': '+92 301 9876543',
      'email': 'fatima@buitms.edu.pk',
      'lastVisit': DateTime.now().subtract(const Duration(days: 12)),
      'totalVisits': 5,
      'status': 'Active',
      'bloodGroup': 'A+',
      'medicalHistory': ['Asthma'],
      'nextAppointment': null,
    },
    {
      'id': 'P003',
      'name': 'Hassan Mahmood',
      'cmsId': 'FC-2019-034',
      'age': 35,
      'gender': 'Male',
      'phone': '+92 333 5555555',
      'email': 'hassan@buitms.edu.pk',
      'lastVisit': DateTime.now().subtract(const Duration(days: 30)),
      'totalVisits': 12,
      'status': 'Active',
      'bloodGroup': 'B+',
      'medicalHistory': ['Diabetes Type 2', 'High Cholesterol'],
      'nextAppointment': DateTime.now().add(const Duration(days: 7)),
    },
    {
      'id': 'P004',
      'name': 'Sarah Khan',
      'cmsId': 'ST-2022-078',
      'age': 20,
      'gender': 'Female',
      'phone': '+92 321 7777777',
      'email': 'sarah@buitms.edu.pk',
      'lastVisit': DateTime.now().subtract(const Duration(days: 90)),
      'totalVisits': 3,
      'status': 'Inactive',
      'bloodGroup': 'AB+',
      'medicalHistory': ['No known conditions'],
      'nextAppointment': null,
    },
  ];

  List<Map<String, dynamic>> get _filteredPatients {
    return _allPatients.where((patient) {
      final matchesSearch = patient['name']
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          patient['cmsId'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
          patient['email'].toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesFilter =
          _filterStatus == 'All' || patient['status'] == _filterStatus;

      return matchesSearch && matchesFilter;
    }).toList();
  }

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
        title: const Text('My Patients'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          _buildSearchAndFilter(),
          _buildStatistics(),
          Expanded(child: _buildPatientsList()),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            decoration: InputDecoration(
              hintText: 'Search by name, CMS ID, or email...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            onChanged: (value) => setState(() => _searchQuery = value),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('All'),
                _buildFilterChip('Active'),
                _buildFilterChip('Inactive'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _filterStatus == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() => _filterStatus = label);
        },
        selectedColor: AppTheme.primary,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildStatistics() {
    final activePatients = _allPatients.where((p) => p['status'] == 'Active').length;
    final inactivePatients = _allPatients.where((p) => p['status'] == 'Inactive').length;
    
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Row(
        children: [
          _buildStatCard('Total Patients', _allPatients.length.toString(), Icons.people, Colors.blue),
          const SizedBox(width: 12),
          _buildStatCard('Active', activePatients.toString(), Icons.check_circle, Colors.green),
          const SizedBox(width: 12),
          _buildStatCard('Inactive', inactivePatients.toString(), Icons.cancel, Colors.orange),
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

  Widget _buildPatientsList() {
    final patients = _filteredPatients;

    if (patients.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 80, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              'No patients found',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: patients.length,
      itemBuilder: (context, index) {
        final patient = patients[index];
        return _buildPatientCard(patient);
      },
    );
  }

  Widget _buildPatientCard(Map<String, dynamic> patient) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showPatientDetails(patient),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppTheme.primary,
                    child: Text(
                      patient['name'].substring(0, 1).toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          patient['name'],
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${patient['cmsId']} • ${patient['age']}y • ${patient['gender']}',
                          style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: patient['status'] == 'Active'
                          ? Colors.green.withOpacity(0.1)
                          : Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      patient['status'],
                      style: TextStyle(
                        color: patient['status'] == 'Active'
                            ? Colors.green[700]
                            : Colors.orange[700],
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildInfoChip(
                    Icons.bloodtype,
                    patient['bloodGroup'],
                    Colors.red,
                  ),
                  const SizedBox(width: 8),
                  _buildInfoChip(
                    Icons.medical_services,
                    '${patient['totalVisits']} visits',
                    Colors.blue,
                  ),
                  const SizedBox(width: 8),
                  _buildInfoChip(
                    Icons.access_time,
                    'Last: ${_formatDate(patient['lastVisit'])}',
                    Colors.orange,
                  ),
                ],
              ),
              if (patient['nextAppointment'] != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 16, color: Colors.blue),
                      const SizedBox(width: 8),
                      Text(
                        'Next appointment: ${_formatDate(patient['nextAppointment'])}',
                        style: const TextStyle(fontSize: 12, color: Colors.blue),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: () => _showPatientDetails(patient),
                    icon: const Icon(Icons.visibility, size: 18),
                    label: const Text('View Details'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () => _bookAppointment(patient),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Book Appointment'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label, Color color) {
    return Flexible(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: TextStyle(fontSize: 11, color: color),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return DateFormat('MMM dd, yyyy').format(date);
    }
  }

  void _showPatientDetails(Map<String, dynamic> patient) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: Colors.white,
                      child: Text(
                        patient['name'].substring(0, 1).toUpperCase(),
                        style: const TextStyle(
                          color: AppTheme.primary,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            patient['name'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            patient['cmsId'],
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildDetailSection('Personal Information', [
                      _buildDetailRow('Age', '${patient['age']} years'),
                      _buildDetailRow('Gender', patient['gender']),
                      _buildDetailRow('Blood Group', patient['bloodGroup']),
                      _buildDetailRow('Phone', patient['phone']),
                      _buildDetailRow('Email', patient['email']),
                    ]),
                    const SizedBox(height: 16),
                    _buildDetailSection('Medical Information', [
                      _buildDetailRow('Total Visits', '${patient['totalVisits']}'),
                      _buildDetailRow('Last Visit', _formatDate(patient['lastVisit'])),
                      _buildDetailRow('Status', patient['status']),
                      if (patient['nextAppointment'] != null)
                        _buildDetailRow('Next Appointment', _formatDate(patient['nextAppointment'])),
                    ]),
                    const SizedBox(height: 16),
                    _buildDetailSection('Medical History', [
                      ...(patient['medicalHistory'] as List).map(
                        (condition) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              const Icon(Icons.fiber_manual_record, size: 8, color: Colors.red),
                              const SizedBox(width: 8),
                              Text(condition),
                            ],
                          ),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              _viewMedicalRecords(patient);
                            },
                            icon: const Icon(Icons.description),
                            label: const Text('Medical Records'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              _bookAppointment(patient);
                            },
                            icon: const Icon(Icons.calendar_today),
                            label: const Text('Book Appointment'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primary,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppTheme.primary,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey[700],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  void _bookAppointment(Map<String, dynamic> patient) {
    Get.snackbar(
      'Book Appointment',
      'Booking appointment for ${patient['name']}',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppTheme.primary,
      colorText: Colors.white,
    );
  }

  void _viewMedicalRecords(Map<String, dynamic> patient) {
    Get.snackbar(
      'Medical Records',
      'Viewing records for ${patient['name']}',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppTheme.primary,
      colorText: Colors.white,
    );
  }
}

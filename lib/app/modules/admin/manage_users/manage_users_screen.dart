import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../config/app_theme.dart';

class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key});

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  String selectedFilter = 'All';
  final searchController = TextEditingController();

  final List<Map<String, dynamic>> users = [
    {
      'id': '1',
      'name': 'Ali Ahmed',
      'email': 'ali.ahmed@buitms.edu.pk',
      'role': 'Student',
      'cmsId': '12345',
      'department': 'Computer Science',
      'status': 'Active',
      'joinedDate': DateTime(2024, 9, 1),
    },
    {
      'id': '2',
      'name': 'Dr. Sarah Khan',
      'email': 'sarah.khan@buitms.edu.pk',
      'role': 'Doctor',
      'cmsId': '34567',
      'department': 'Medical Services',
      'status': 'Active',
      'joinedDate': DateTime(2023, 1, 15),
    },
    {
      'id': '3',
      'name': 'Prof. Hassan Mahmood',
      'email': 'hassan.mahmood@buitms.edu.pk',
      'role': 'Faculty',
      'cmsId': '23456',
      'department': 'Engineering',
      'status': 'Active',
      'joinedDate': DateTime(2020, 8, 1),
    },
    {
      'id': '4',
      'name': 'Fatima Noor',
      'email': 'fatima.noor@buitms.edu.pk',
      'role': 'Student',
      'cmsId': '12346',
      'department': 'Business Administration',
      'status': 'Pending',
      'joinedDate': DateTime(2024, 11, 20),
    },
  ];

  List<Map<String, dynamic>> get filteredUsers {
    var filtered = users;
    if (selectedFilter != 'All') {
      filtered = filtered.where((user) => user['role'] == selectedFilter).toList();
    }
    if (searchController.text.isNotEmpty) {
      filtered = filtered.where((user) {
        final query = searchController.text.toLowerCase();
        return user['name'].toLowerCase().contains(query) ||
               user['email'].toLowerCase().contains(query) ||
               user['cmsId'].toLowerCase().contains(query);
      }).toList();
    }
    return filtered;
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Active':
        return Colors.green;
      case 'Pending':
        return Colors.orange;
      case 'Suspended':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _showUserDetails(Map<String, dynamic> user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(user['name']),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Email', user['email']),
              _buildDetailRow('Role', user['role']),
              _buildDetailRow('CMS ID', user['cmsId']),
              _buildDetailRow('Department', user['department']),
              _buildDetailRow('Status', user['status']),
              _buildDetailRow('Joined', '${user['joinedDate'].day}/${user['joinedDate'].month}/${user['joinedDate'].year}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          if (user['status'] == 'Pending')
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _approveUser(user['id']);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text('Approve'),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _approveUser(String userId) {
    Get.snackbar(
      'Success',
      'User approved successfully',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  void _toggleUserStatus(String userId, String currentStatus) {
    final newStatus = currentStatus == 'Active' ? 'Suspended' : 'Active';
    Get.snackbar(
      'Success',
      'User status updated to $newStatus',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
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
        title: const Text('Manage Users'),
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
                    hintText: 'Search by name, email, or CMS ID',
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
                    children: ['All', 'Student', 'Faculty', 'Doctor'].map((filter) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(filter),
                          selected: selectedFilter == filter,
                          onSelected: (selected) {
                            setState(() => selectedFilter = filter);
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

          // Users List
          Expanded(
            child: filteredUsers.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.people_outline, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'No users found',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredUsers.length,
                    itemBuilder: (context, index) {
                      final user = filteredUsers[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          leading: CircleAvatar(
                            backgroundColor: AppTheme.primary,
                            child: Text(
                              user['name'].substring(0, 1).toUpperCase(),
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Text(
                            user['name'],
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(user['email']),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.blue[50],
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      user['role'],
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Colors.blue,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _getStatusColor(user['status'])
                                          .withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      user['status'],
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: _getStatusColor(user['status']),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'view') {
                                _showUserDetails(user);
                              } else if (value == 'toggle') {
                                _toggleUserStatus(user['id'], user['status']);
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'view',
                                child: Row(
                                  children: [
                                    Icon(Icons.visibility, size: 20),
                                    SizedBox(width: 8),
                                    Text('View Details'),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: 'toggle',
                                child: Row(
                                  children: [
                                    Icon(
                                      user['status'] == 'Active'
                                          ? Icons.block
                                          : Icons.check_circle,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      user['status'] == 'Active'
                                          ? 'Suspend'
                                          : 'Activate',
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

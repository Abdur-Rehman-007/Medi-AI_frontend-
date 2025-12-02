import 'package:flutter/material.dart';
import '../../../../config/app_theme.dart';

export 'health_tips_binding.dart';

class HealthTipsScreen extends StatefulWidget {
  const HealthTipsScreen({super.key});

  @override
  State<HealthTipsScreen> createState() => _HealthTipsScreenState();
}

class _HealthTipsScreenState extends State<HealthTipsScreen> {
  String selectedCategory = 'All';

  final List<Map<String, dynamic>> tips = [
    {
      'id': '1',
      'title': 'Stay Hydrated',
      'category': 'Nutrition',
      'description': 'Drink at least 8 glasses of water daily to maintain proper hydration and support bodily functions.',
      'icon': Icons.water_drop,
      'color': Colors.blue,
    },
    {
      'id': '2',
      'title': 'Regular Exercise',
      'category': 'Fitness',
      'description': 'Aim for at least 30 minutes of moderate exercise 5 days a week to improve cardiovascular health.',
      'icon': Icons.fitness_center,
      'color': Colors.orange,
    },
    {
      'id': '3',
      'title': 'Quality Sleep',
      'category': 'Wellness',
      'description': 'Get 7-9 hours of sleep each night to support your body\'s recovery and mental health.',
      'icon': Icons.bedtime,
      'color': Colors.purple,
    },
    {
      'id': '4',
      'title': 'Balanced Diet',
      'category': 'Nutrition',
      'description': 'Include fruits, vegetables, whole grains, and lean proteins in your daily meals.',
      'icon': Icons.restaurant,
      'color': Colors.green,
    },
    {
      'id': '5',
      'title': 'Mental Health',
      'category': 'Wellness',
      'description': 'Practice mindfulness and stress-reduction techniques like meditation or deep breathing.',
      'icon': Icons.psychology,
      'color': Colors.teal,
    },
    {
      'id': '6',
      'title': 'Regular Checkups',
      'category': 'Prevention',
      'description': 'Schedule annual health checkups to catch potential issues early and maintain optimal health.',
      'icon': Icons.medical_services,
      'color': Colors.red,
    },
    {
      'id': '7',
      'title': 'Hand Hygiene',
      'category': 'Prevention',
      'description': 'Wash your hands frequently with soap and water for at least 20 seconds to prevent infections.',
      'icon': Icons.wash,
      'color': Colors.cyan,
    },
    {
      'id': '8',
      'title': 'Limit Screen Time',
      'category': 'Wellness',
      'description': 'Take breaks from screens every 20 minutes to reduce eye strain and improve posture.',
      'icon': Icons.remove_red_eye,
      'color': Colors.indigo,
    },
  ];

  List<Map<String, dynamic>> get filteredTips {
    if (selectedCategory == 'All') return tips;
    return tips.where((tip) => tip['category'] == selectedCategory).toList();
  }

  List<String> get categories {
    return ['All', ...tips.map((tip) => tip['category'] as String).toSet().toList()];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Health Tips'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Category Filter
          Container(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: categories.map((category) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(category),
                      selected: selectedCategory == category,
                      onSelected: (selected) {
                        setState(() => selectedCategory = category);
                      },
                      selectedColor: AppTheme.primary.withOpacity(0.2),
                      checkmarkColor: AppTheme.primary,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          
          // Tips Grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.85,
              ),
              itemCount: filteredTips.length,
              itemBuilder: (context, index) {
                final tip = filteredTips[index];
                return Card(
                  child: InkWell(
                    onTap: () {
                      _showTipDetails(tip);
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: (tip['color'] as Color).withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              tip['icon'] as IconData,
                              size: 40,
                              color: tip['color'] as Color,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            tip['title'],
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: (tip['color'] as Color).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              tip['category'],
                              style: TextStyle(
                                fontSize: 10,
                                color: tip['color'] as Color,
                                fontWeight: FontWeight.w500,
                              ),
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
    );
  }

  void _showTipDetails(Map<String, dynamic> tip) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(tip['icon'] as IconData, color: tip['color'] as Color),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                tip['title'],
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: (tip['color'] as Color).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  tip['category'],
                  style: TextStyle(
                    color: tip['color'] as Color,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                tip['description'],
                style: const TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

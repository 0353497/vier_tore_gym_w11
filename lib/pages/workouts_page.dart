import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class WorkoutsPage extends StatefulWidget {
  const WorkoutsPage({super.key, required this.username});

  final String username;

  @override
  State<WorkoutsPage> createState() => _WorkoutsPageState();
}

class _WorkoutsPageState extends State<WorkoutsPage> {
  static const Color _brandGreen = Color(0xff3ea01d);
  static const Color _brandLight = Color(0xffdcebd7);

  static const List<String> _dayOrder = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  bool _isLoading = true;
  UserWorkoutData? _selectedUser;

  @override
  void initState() {
    super.initState();
    _loadWorkoutData();
  }

  Future<void> _loadWorkoutData() async {
    try {
      final String rawJson = await rootBundle.loadString(
        'assets/data/Data.json',
      );
      final Map<String, dynamic> data =
          jsonDecode(rawJson) as Map<String, dynamic>;
      final Map<String, dynamic> usersJson =
          data['users'] as Map<String, dynamic>? ?? <String, dynamic>{};

      final String usernameKey = widget.username.toLowerCase();
      final dynamic rawUser = usersJson[usernameKey];
      final UserWorkoutData? parsedUser = rawUser is Map<String, dynamic>
          ? UserWorkoutData.fromJson(rawUser)
          : null;

      if (!mounted) {
        return;
      }

      setState(() {
        _selectedUser = parsedUser;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not load workouts.')));
    }
  }

  int _dayIndex(String day) {
    final int index = _dayOrder.indexOf(day);
    return index == -1 ? 999 : index;
  }

  void _toggleWorkout(WorkoutItem item) {
    setState(() {
      item.completed = !item.completed;
    });
  }

  List<WorkoutItem> _sortedWorkouts(UserWorkoutData user) {
    final List<WorkoutItem> workouts = user.workouts.toList()
      ..sort(
        (WorkoutItem a, WorkoutItem b) =>
            _dayIndex(a.day).compareTo(_dayIndex(b.day)),
      );
    return workouts;
  }

  @override
  Widget build(BuildContext context) {
    final UserWorkoutData? selectedUser = _selectedUser;

    return Scaffold(
      appBar: AppBar(
        leading: Image.asset('assets/images/Icon.png', width: 50, height: 50),
        title: const Text(
          'Workouts',
          style: TextStyle(
            color: _brandGreen,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: _brandGreen),
                )
              : selectedUser == null
              ? _buildEmptyState()
              : _buildPageContent(selectedUser),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Card(
      elevation: 8,
      color: _brandLight,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'No workouts found for this user.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }

  Widget _buildPageContent(UserWorkoutData selectedUser) {
    final List<WorkoutItem> workouts = _sortedWorkouts(selectedUser);
    final int completedCount = selectedUser.workouts
        .where((WorkoutItem item) => item.completed)
        .length;
    final double progress = workouts.isEmpty
        ? 0
        : completedCount / selectedUser.workouts.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          elevation: 8,
          color: _brandLight,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Text(
                  '${selectedUser.firstName} ${selectedUser.lastName}'.trim(),
                  style: const TextStyle(
                    color: _brandGreen,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '$completedCount/${selectedUser.workouts.length} workouts completed',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    minHeight: 10,
                    value: progress,
                    color: _brandGreen,
                    backgroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.separated(
            itemCount: workouts.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (BuildContext context, int index) {
              final WorkoutItem item = workouts[index];
              return Card(
                elevation: 4,
                color: _brandLight,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: CheckboxListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  activeColor: _brandGreen,
                  value: item.completed,
                  onChanged: (_) => _toggleWorkout(item),
                  title: Text(
                    item.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${item.day} • ${item.durationMin} min • ${item.focus} • ${item.intensity}',
                  ),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class UserWorkoutData {
  UserWorkoutData({
    required this.firstName,
    required this.lastName,
    required this.workouts,
  });

  final String firstName;
  final String lastName;
  final List<WorkoutItem> workouts;

  factory UserWorkoutData.fromJson(Map<String, dynamic> json) {
    final List<dynamic> workoutsJson =
        json['workouts'] as List<dynamic>? ?? <dynamic>[];
    return UserWorkoutData(
      firstName: json['first_name'] as String? ?? 'Unknown',
      lastName: json['last_name'] as String? ?? '',
      workouts: workoutsJson
          .whereType<Map<String, dynamic>>()
          .map(WorkoutItem.fromJson)
          .toList(),
    );
  }
}

class WorkoutItem {
  WorkoutItem({
    required this.day,
    required this.title,
    required this.durationMin,
    required this.focus,
    required this.intensity,
    required this.completed,
  });

  final String day;
  final String title;
  final int durationMin;
  final String focus;
  final String intensity;
  bool completed;

  factory WorkoutItem.fromJson(Map<String, dynamic> json) {
    return WorkoutItem(
      day: json['day'] as String? ?? 'Monday',
      title: json['title'] as String? ?? 'Workout',
      durationMin: (json['duration_min'] as num?)?.toInt() ?? 30,
      focus: json['focus'] as String? ?? 'General',
      intensity: json['intensity'] as String? ?? 'Medium',
      completed: json['completed'] as bool? ?? false,
    );
  }
}

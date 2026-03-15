import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class StudiosPage extends StatefulWidget {
  const StudiosPage({super.key});

  @override
  State<StudiosPage> createState() => _StudiosPageState();
}

class _StudiosPageState extends State<StudiosPage> {
  static const List<Alignment> _markerAlignments = <Alignment>[
    Alignment(.8, -.9),
    Alignment(-.6, .35),
  ];

  List<StudioLocation> _studios = <StudioLocation>[];
  StudioLocation? _selectedStudio;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStudios();
  }

  Future<void> _loadStudios() async {
    try {
      final String rawJson = await rootBundle.loadString(
        'assets/data/Data.json',
      );
      final Map<String, dynamic> data =
          jsonDecode(rawJson) as Map<String, dynamic>;
      final List<dynamic> studiosJson =
          data['studios'] as List<dynamic>? ?? <dynamic>[];

      final List<StudioLocation> parsedStudios = studiosJson
          .whereType<Map<String, dynamic>>()
          .map(StudioLocation.fromJson)
          .toList();

      if (!mounted) {
        return;
      }

      setState(() {
        _studios = parsedStudios;
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not load studios.')),
        );
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _onMapTap() {
    if (_selectedStudio == null) {
      return;
    }

    setState(() {
      _selectedStudio = null;
    });
  }

  void _onStudioTap(StudioLocation studio) {
    setState(() {
      _selectedStudio = studio;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            flex: 1,
            child: Container(
              color: Color(0xffc3e1c3),
              width: double.maxFinite,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Studios",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            flex: 8,
            child: Stack(
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    onTap: _onMapTap,
                    behavior: HitTestBehavior.opaque,
                    child: Image.asset(
                      "assets/images/Map.png",
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                if (_isLoading)
                  const Center(child: CircularProgressIndicator()),
                ...List<Widget>.generate(
                  _studios.length > _markerAlignments.length
                      ? _markerAlignments.length
                      : _studios.length,
                  (int index) {
                    final StudioLocation studio = _studios[index];
                    return Align(
                      alignment: _markerAlignments[index],
                      child: InkWell(
                        onTap: () => _onStudioTap(studio),
                        child: Image.asset(
                          "assets/images/Icon.png",
                          width: 50,
                          height: 50,
                        ),
                      ),
                    );
                  },
                ),
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  left: 0,
                  right: 0,
                  bottom: _selectedStudio == null ? -240 : 0,
                  child: IgnorePointer(
                    ignoring: _selectedStudio == null,
                    child: _StudioDetailsSheet(studio: _selectedStudio),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class StudioLocation {
  const StudioLocation({
    required this.name,
    required this.openingHours,
    required this.news,
  });

  final String name;
  final Map<String, dynamic> openingHours;
  final String? news;

  factory StudioLocation.fromJson(Map<String, dynamic> json) {
    return StudioLocation(
      name: (json['name'] as String? ?? 'Unknown studio').trim(),
      openingHours:
          (json['opening_hours'] as Map<String, dynamic>? ??
          <String, dynamic>{}),
      news: json['news'] as String?,
    );
  }

  dynamic todayOpeningHours() {
    const weekdays = [
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
      'saturday',
      'sunday',
    ];
    return openingHours[weekdays[DateTime.now().weekday - 1]];
  }

  String weekdayLabel(int weekday) {
    const List<String> days = <String>[
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return days[weekday];
  }

  String _shortHour(String value) {
    final List<String> parts = value.split(':');
    if (parts.isEmpty || parts.first.isEmpty) {
      return value;
    }
    return parts.first;
  }

  String openingHoursString(int weekday) {
    const List<String> days = <String>[
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
      'saturday',
      'sunday',
    ];
    final String dayKey = days[weekday];
    final dynamic dayData = openingHours[dayKey];

    if (dayData is! Map<String, dynamic>) {
      return 'Closed';
    }

    final String openFrom = dayData['from'] as String? ?? '--:--';
    final String openUntil = dayData['until'] as String? ?? '--:--';
    return '${_shortHour(openFrom)}:00 - ${_shortHour(openUntil)}:00';
  }
}

class _StudioDetailsSheet extends StatelessWidget {
  const _StudioDetailsSheet({required this.studio});

  final StudioLocation? studio;

  int _parseHour(String value) {
    final List<String> parts = value.split(':');
    if (parts.isEmpty) {
      return 0;
    }
    return int.tryParse(parts.first) ?? 0;
  }

  List<String> _hourLabels({
    required String from,
    required String until,
    required int barCount,
  }) {
    if (barCount <= 0) {
      return <String>[];
    }

    final int startHour = _parseHour(from);
    final int endHour = _parseHour(until);
    final int range = endHour - startHour;
    final int labelEndHour = range == barCount ? endHour : startHour + barCount;

    return List<String>.generate(
      barCount + 1,
      (int index) => (startHour + index).toString().padLeft(2, '0'),
    ).toList()..[barCount] = labelEndHour.toString().padLeft(2, '0');
  }

  @override
  Widget build(BuildContext context) {
    final StudioLocation? selectedStudio = studio;
    if (selectedStudio == null) {
      return const SizedBox.shrink();
    }

    final Map<String, dynamic> todayData =
        selectedStudio.todayOpeningHours() as Map<String, dynamic>? ??
        <String, dynamic>{};
    final List<int> occupancies =
        (todayData['occupancies'] as List<dynamic>? ?? <dynamic>[])
            .map((dynamic value) => (value as num?)?.toInt() ?? 0)
            .toList();
    final String fromHour = todayData['from'] as String? ?? '06:00';
    final String untilHour = todayData['until'] as String? ?? '18:00';
    final List<String> hourLabels = _hourLabels(
      from: fromHour,
      until: untilHour,
      barCount: occupancies.length,
    );
    final int maxOccupancy = occupancies.isEmpty
        ? 100
        : occupancies.reduce((int a, int b) => a > b ? a : b);

    final String newsText =
        (selectedStudio.news == null || selectedStudio.news!.trim().isEmpty)
        ? 'No news at the moment.'
        : selectedStudio.news!.trim();

    return Material(
      color: Colors.transparent,
      child: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 18,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                selectedStudio.name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(newsText, style: const TextStyle(fontSize: 14)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: [
                      for (int i = 0; i < 7; i++)
                        SizedBox(
                          width: 110,
                          child: Text(
                            '${selectedStudio.weekdayLabel(i)}:',
                            style: TextStyle(
                              fontWeight: DateTime.now().weekday == (i + 1)
                                  ? FontWeight.bold
                                  : null,
                            ),
                          ),
                        ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (int i = 0; i < 7; i++)
                        Text(
                          selectedStudio.openingHoursString(i),
                          style: TextStyle(
                            fontWeight: DateTime.now().weekday == (i + 1)
                                ? FontWeight.bold
                                : null,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 14),
                ],
              ),
              const SizedBox(height: 12),
              if (occupancies.isNotEmpty)
                SizedBox(
                  height: 120,
                  child: Column(
                    children: [
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (int i = 0; i < occupancies.length; i++)
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 3,
                                  ),
                                  child: Align(
                                    alignment: Alignment.bottomCenter,
                                    child: Container(
                                      height:
                                          12 +
                                          ((occupancies[i].clamp(0, 100) /
                                                  (maxOccupancy == 0
                                                      ? 1
                                                      : maxOccupancy)) *
                                              84),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF08A92E),
                                        borderRadius: BorderRadius.circular(
                                          100,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          for (final String label in hourLabels)
                            Text(
                              label,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF696969),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                )
              else
                const Text('No occupancy data for today.'),
            ],
          ),
        ),
      ),
    );
  }
}

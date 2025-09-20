import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const BreakTheBubbleApp());
}

class BreakTheBubbleApp extends StatelessWidget {
  const BreakTheBubbleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Break the Bubble',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const MainNavigationScreen(),
    );
  }
}

// Enhanced Break Activity Model
class BreakActivity {
  final String emoji;
  final String title;
  final String description;
  final int duration; // in minutes
  final BreakType type;
  final int points;

  BreakActivity({
    required this.emoji,
    required this.title,
    required this.description,
    required this.duration,
    required this.type,
    required this.points,
  });
}

enum BreakType { physical, mental, social, creative, mindfulness }

// App Timer Model
class AppTimer {
  final String appName;
  final String iconEmoji;
  final Color color;
  int dailyLimitMinutes;
  int usedMinutes;
  bool isBlocked;
  DateTime? lastResetDate;

  AppTimer({
    required this.appName,
    required this.iconEmoji,
    required this.color,
    required this.dailyLimitMinutes,
    this.usedMinutes = 0,
    this.isBlocked = false,
    this.lastResetDate,
  });

  bool get isOverLimit => usedMinutes >= dailyLimitMinutes;
  int get remainingMinutes => math.max(0, dailyLimitMinutes - usedMinutes);
  double get usagePercentage => usedMinutes / dailyLimitMinutes;

  Map<String, dynamic> toJson() {
    return {
      'appName': appName,
      'iconEmoji': iconEmoji,
      'dailyLimitMinutes': dailyLimitMinutes,
      'usedMinutes': usedMinutes,
      'isBlocked': isBlocked,
      'lastResetDate': lastResetDate?.toIso8601String(),
    };
  }

  static AppTimer fromJson(Map<String, dynamic> json, Color color) {
    return AppTimer(
      appName: json['appName'],
      iconEmoji: json['iconEmoji'],
      color: color,
      dailyLimitMinutes: int.parse(json['dailyLimitMinutes']),
      usedMinutes: int.parse(json['usedMinutes'] ?? '0'),
      isBlocked: json['isBlocked'] == 'true',
      lastResetDate: json['lastResetDate'] != null
          ? DateTime.parse(json['lastResetDate'])
          : null,
    );
  }
}

// Achievement Model
class Achievement {
  final String name;
  final String emoji;
  final String description;
  final int requirement;
  final bool isUnlocked;

  Achievement({
    required this.name,
    required this.emoji,
    required this.description,
    required this.requirement,
    required this.isUnlocked,
  });
}

// Main Navigation with Bottom Navigation
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const HomeScreen(),
      const ProgressScreen(),        // NEW: Progress Screen added
      const AppTimersScreen(),
      const StatisticsScreen(),
      const FocusTimerScreen(),
      const AchievementsScreen(),
      const SettingsScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: Colors.teal,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.trending_up), label: 'Progress'), // NEW
          BottomNavigationBarItem(icon: Icon(Icons.timer), label: 'App Limits'),
          BottomNavigationBarItem(icon: Icon(Icons.analytics), label: 'Stats'),
          BottomNavigationBarItem(icon: Icon(Icons.schedule), label: 'Focus'),
          BottomNavigationBarItem(icon: Icon(Icons.emoji_events), label: 'Goals'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}

// NEW: Progress Screen - matches the design from the image
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  int currentStreak = 7;
  int totalBreakBucks = 150;
  List<int> weeklyBreaks = [3, 4, 6, 2, 7, 5, 2]; // Mon-Sun data

  @override
  void initState() {
    super.initState();
    _loadProgressData();
  }

  Future<void> _loadProgressData() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        currentStreak = prefs.getInt("streak") ?? 7;
        totalBreakBucks = prefs.getInt("totalPoints") ?? 150;

        // Load weekly breaks (last 7 days)
        final now = DateTime.now();
        for (int i = 0; i < 7; i++) {
          final date = now.subtract(Duration(days: 6-i));
          weeklyBreaks[i] = prefs.getInt("dailyBreaks_\${date.day}") ??
              weeklyBreaks[i]; // Keep sample data if no saved data
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // Light gray background
      appBar: AppBar(
        title: const Text(
          "My Progress",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 24,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Chart Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Your breaks over the last week.",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black54,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Custom Line Chart
                  SizedBox(
                    height: 200,
                    child: CustomPaint(
                      size: const Size(double.infinity, 200),
                      painter: LineChartPainter(weeklyBreaks),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Stats Row
            Row(
              children: [
                // Current Streak
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Current Streak",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.black54,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "$currentStreak",
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2563EB), // Blue color
                          ),
                        ),
                        const Text(
                          "Days",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.black54,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 16),

                // Total BreakBucks
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Total BreakBucks",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.black54,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "$totalBreakBucks",
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF16A34A), // Green color
                          ),
                        ),
                        const Text(
                          "Points",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.black54,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const Spacer(),

            // Need a break section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    "Need a break?",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      // Navigate to home screen
                      Navigator.of(context).popUntil((route) => route.isFirst);
                      // Reset to home tab
                      if (context.mounted) {
                        final parentState = context.findAncestorStateOfType<_MainNavigationScreenState>();
                        parentState?.setState(() {
                          parentState._currentIndex = 0;
                        });
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      "Take a Break",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// NEW: Custom painter for the line chart
class LineChartPainter extends CustomPainter {
  final List<int> data;

  LineChartPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF2563EB)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final pointPaint = Paint()
      ..color = const Color(0xFF2563EB)
      ..style = PaintingStyle.fill;

    if (data.isEmpty) return;

    final maxValue = data.reduce((a, b) => a > b ? a : b);
    if (maxValue == 0) return;

    final path = Path();
    final points = <Offset>[];

    // Calculate points
    for (int i = 0; i < data.length; i++) {
      final x = (size.width / (data.length - 1)) * i;
      final y = size.height - (data[i] / maxValue * size.height * 0.8) - size.height * 0.1;
      points.add(Offset(x, y));
    }

    // Draw line
    if (points.isNotEmpty) {
      path.moveTo(points[0].dx, points[0].dy);
      for (int i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      canvas.drawPath(path, paint);
    }

    // Draw points
    for (final point in points) {
      canvas.drawCircle(point, 4, pointPaint);
    }

    // Draw day labels
    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    final days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    for (int i = 0; i < days.length && i < points.length; i++) {
      textPainter.text = TextSpan(
        text: days[i],
        style: const TextStyle(
          color: Colors.black54,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      );
      textPainter.layout();

      final x = points[i].dx - textPainter.width / 2;
      final y = size.height - textPainter.height + 8;

      textPainter.paint(canvas, Offset(x, y));
    }

    // Draw grid lines (optional)
    final gridPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.2)
      ..strokeWidth = 1;

    // Horizontal grid lines
    for (int i = 0; i <= 4; i++) {
      final y = size.height * 0.1 + (size.height * 0.8 / 4) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// App Timers Screen
class AppTimersScreen extends StatefulWidget {
  const AppTimersScreen({super.key});

  @override
  State<AppTimersScreen> createState() => _AppTimersScreenState();
}

class _AppTimersScreenState extends State<AppTimersScreen> {
  List<AppTimer> appTimers = [];
  Timer? _usageSimulationTimer;
  bool focusModeEnabled = false;

  final List<Map<String, dynamic>> defaultApps = [
    {'name': 'YouTube Shorts', 'emoji': '📺', 'color': Colors.red, 'limit': 30},
    {'name': 'Instagram Reels', 'emoji': '📷', 'color': Colors.pink, 'limit': 30},
    {'name': 'TikTok', 'emoji': '🎵', 'color': Colors.black, 'limit': 45},
    {'name': 'Facebook', 'emoji': '👥', 'color': Colors.blue, 'limit': 60},
    {'name': 'Twitter/X', 'emoji': '🐦', 'color': Colors.lightBlue, 'limit': 45},
    {'name': 'Snapchat', 'emoji': '👻', 'color': Colors.yellow, 'limit': 30},
  ];

  @override
  void initState() {
    super.initState();
    _loadAppTimers();
    _startUsageSimulation();
  }

  Future<void> _loadAppTimers() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        focusModeEnabled = prefs.getBool('focusModeEnabled') ?? false;

        // Load existing timers or create defaults
        final savedTimers = prefs.getStringList('appTimers') ?? [];
        if (savedTimers.isEmpty) {
          // Create default timers
          appTimers = defaultApps.map((app) => AppTimer(
            appName: app['name'],
            iconEmoji: app['emoji'],
            color: app['color'],
            dailyLimitMinutes: app['limit'],
          )).toList();
        } else {
          // Load saved timers
          appTimers = savedTimers.asMap().entries.map((entry) {
            final index = entry.key;
            final jsonString = entry.value;
            final color = index < defaultApps.length
                ? defaultApps[index]['color']
                : Colors.grey;
            return AppTimer.fromJson(
                Map<String, dynamic>.from(
                    Uri.splitQueryString(jsonString).map((k, v) => MapEntry(k, v))
                ),
                color
            );
          }).toList();
        }

        // Check if we need to reset daily usage
        _checkDailyReset();
      });
    }
  }

  void _checkDailyReset() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    for (var timer in appTimers) {
      if (timer.lastResetDate == null ||
          timer.lastResetDate!.isBefore(today)) {
        timer.usedMinutes = 0;
        timer.isBlocked = false;
        timer.lastResetDate = today;
      }
    }
    _saveAppTimers();
  }

  Future<void> _saveAppTimers() async {
    final prefs = await SharedPreferences.getInstance();
    final timerStrings = appTimers.map((timer) {
      final json = timer.toJson();
      return Uri(queryParameters: json.map((k, v) => MapEntry(k, v.toString()))).query;
    }).toList();

    await prefs.setStringList('appTimers', timerStrings);
    await prefs.setBool('focusModeEnabled', focusModeEnabled);
  }

  void _startUsageSimulation() {
    // Simulate app usage for demo purposes
    _usageSimulationTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (!focusModeEnabled) {
        setState(() {
          // Randomly add usage to apps
          for (var appTimer in appTimers) {
            if (math.Random().nextInt(10) > 7) { // 30% chance
              appTimer.usedMinutes += math.Random().nextInt(3) + 1;

              // Check if limit exceeded
              if (appTimer.usedMinutes >= appTimer.dailyLimitMinutes && !appTimer.isBlocked) {
                appTimer.isBlocked = true;
                _showLimitExceededDialog(appTimer);
              }
            }
          }
        });
        _saveAppTimers();
      }
    });
  }

  void _showLimitExceededDialog(AppTimer appTimer) {
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Text(appTimer.iconEmoji, style: const TextStyle(fontSize: 32)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                "⏰ Time's Up!",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: appTimer.color,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "You've reached your daily limit for ${appTimer.appName}",
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEBEE), // red.shade50 equivalent
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFFCDD2)), // red.shade200 equivalent
              ),
              child: Column(
                children: [
                  Text(
                    "Daily limit: ${appTimer.dailyLimitMinutes} minutes",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text("Time used: ${appTimer.usedMinutes} minutes"),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              "Time to take a break! Consider:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text("• Going for a walk"),
            const Text("• Reading a book"),
            const Text("• Talking to friends/family"),
            const Text("• Doing a creative activity"),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showBreakingSocialMediaDialog();
            },
            child: const Text("Take Break", style: TextStyle(color: Colors.green)),
          ),
          ElevatedButton(
            onPressed: () {
              // Simulate "breaking out" - extend timer slightly
              setState(() {
                appTimer.dailyLimitMinutes += 15; // Add 15 more minutes
                appTimer.isBlocked = false;
              });
              _saveAppTimers();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("${appTimer.appName} extended by 15 minutes"),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text("15 More Minutes", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showBreakingSocialMediaDialog() {
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("🎉 Breaking the Bubble!"),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Great choice! You're taking control of your digital wellness.",
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 16),
            Text(
              "🌟 +50 Bonus Points!",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text("Continue", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _editAppLimit(AppTimer appTimer) {
    final controller = TextEditingController(text: appTimer.dailyLimitMinutes.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Text(appTimer.iconEmoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 8),
            Expanded(child: Text("Set ${appTimer.appName} Limit")),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Daily limit (minutes)",
                hintText: "Enter minutes",
                suffixText: "min",
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              "Recommended limits:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const Text("• YouTube Shorts: 30 min"),
            const Text("• Instagram Reels: 30 min"),
            const Text("• TikTok: 45 min"),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              final newLimit = int.tryParse(controller.text) ?? appTimer.dailyLimitMinutes;
              if (newLimit > 0 && newLimit <= 480) { // Max 8 hours
                setState(() {
                  appTimer.dailyLimitMinutes = newLimit;
                  appTimer.isBlocked = appTimer.usedMinutes >= newLimit;
                });
                _saveAppTimers();
              }
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  void _resetAppUsage(AppTimer appTimer) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Reset ${appTimer.appName}?"),
        content: const Text("This will reset today's usage to 0 minutes."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                appTimer.usedMinutes = 0;
                appTimer.isBlocked = false;
              });
              _saveAppTimers();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text("Reset"),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _usageSimulationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("App Limits & Blocking"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          Switch(
            value: focusModeEnabled,
            onChanged: (value) {
              setState(() {
                focusModeEnabled = value;
              });
              _saveAppTimers();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(focusModeEnabled
                      ? "Focus Mode ON - Usage simulation paused"
                      : "Focus Mode OFF - Usage simulation resumed"),
                  backgroundColor: focusModeEnabled ? Colors.green : Colors.orange,
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("📱 How App Blocking Works"),
                  content: const Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "This is an educational simulation that demonstrates:",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 8),
                      Text("• Setting daily limits for social media apps"),
                      Text("• Tracking usage time"),
                      Text("• Getting notified when limits are reached"),
                      Text("• Encouraging healthy digital habits"),
                      SizedBox(height: 12),
                      Text(
                        "Note: This demo simulates app usage for educational purposes. In a real implementation, this would integrate with device usage APIs.",
                        style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Got it!"),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Focus Mode Status
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: focusModeEnabled
                    ? const Color(0xFFE8F5E8) // green.shade50 equivalent
                    : const Color(0xFFFFF3E0), // orange.shade50 equivalent
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: focusModeEnabled
                      ? const Color(0xFFC8E6C9) // green.shade200 equivalent
                      : const Color(0xFFFFCC80), // orange.shade200 equivalent
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    focusModeEnabled ? Icons.shield : Icons.warning,
                    color: focusModeEnabled ? Colors.green : Colors.orange,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          focusModeEnabled ? "Focus Mode Active" : "Focus Mode Inactive",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: focusModeEnabled
                                ? const Color(0xFF2E7D32) // green.shade800 equivalent
                                : const Color(0xFFE65100), // orange.shade800 equivalent
                          ),
                        ),
                        Text(
                          focusModeEnabled
                              ? "All social media usage is paused"
                              : "Apps are being monitored for usage",
                          style: TextStyle(
                            fontSize: 12,
                            color: focusModeEnabled
                                ? const Color(0xFF4CAF50) // green.shade600 equivalent
                                : const Color(0xFFFF9800), // orange.shade600 equivalent
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // App Timers List
            Expanded(
              child: ListView.builder(
                itemCount: appTimers.length,
                itemBuilder: (context, index) {
                  final appTimer = appTimers[index];
                  final progress = appTimer.usagePercentage.clamp(0.0, 1.0);
                  final isNearLimit = progress > 0.8;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: appTimer.isBlocked
                          ? const Color(0xFFFFEBEE) // red.shade50 equivalent
                          : isNearLimit
                          ? const Color(0xFFFFF3E0) // orange.shade50 equivalent
                          : Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: appTimer.isBlocked
                            ? const Color(0xFFFFCDD2) // red.shade200 equivalent
                            : isNearLimit
                            ? const Color(0xFFFFCC80) // orange.shade200 equivalent
                            : Colors.grey.shade200,
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          // App header
                          Row(
                            children: [
                              Text(
                                appTimer.iconEmoji,
                                style: const TextStyle(fontSize: 32),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      appTimer.appName,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      "${appTimer.usedMinutes}/${appTimer.dailyLimitMinutes} min used",
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (appTimer.isBlocked)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Text(
                                    "BLOCKED",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              PopupMenuButton(
                                itemBuilder: (context) => [
                                  const PopupMenuItem(
                                    value: 'edit',
                                    child: Row(
                                      children: [
                                        Icon(Icons.edit, size: 18),
                                        SizedBox(width: 8),
                                        Text('Edit Limit'),
                                      ],
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'reset',
                                    child: Row(
                                      children: [
                                        Icon(Icons.refresh, size: 18),
                                        SizedBox(width: 8),
                                        Text('Reset Usage'),
                                      ],
                                    ),
                                  ),
                                ],
                                onSelected: (value) {
                                  if (value == 'edit') {
                                    _editAppLimit(appTimer);
                                  } else if (value == 'reset') {
                                    _resetAppUsage(appTimer);
                                  }
                                },
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // Progress bar
                          Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Time remaining: ${appTimer.remainingMinutes} min",
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: appTimer.isBlocked
                                          ? Colors.red
                                          : isNearLimit
                                          ? Colors.orange
                                          : Colors.green,
                                    ),
                                  ),
                                  Text(
                                    "${(progress * 100).toInt()}%",
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: appTimer.isBlocked
                                          ? Colors.red
                                          : isNearLimit
                                          ? Colors.orange
                                          : Colors.teal,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              LinearProgressIndicator(
                                value: progress,
                                backgroundColor: Colors.grey.shade300,
                                valueColor: AlwaysStoppedAnimation(
                                  appTimer.isBlocked
                                      ? Colors.red
                                      : isNearLimit
                                      ? Colors.orange
                                      : Colors.green,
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
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text("Add New App"),
              content: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("Feature coming soon!"),
                  SizedBox(height: 8),
                  Text("You'll be able to add custom apps to monitor."),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("OK"),
                ),
              ],
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text("Add App"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
    );
  }
}

// Enhanced Home Screen
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  int streak = 0;
  int totalBreaks = 0;
  int threshold = 25; // minutes
  int usage = 0;
  int totalPoints = 0;
  int dailyBreaks = 0;
  bool isBlocking = false;
  Timer? timer;
  bool showCelebration = false;
  String lastBreakType = "";

  final List<BreakActivity> breakActivities = [
    BreakActivity(
      emoji: "👀",
      title: "Eye Rest",
      description: "Look away for 20 seconds",
      duration: 1,
      type: BreakType.physical,
      points: 10,
    ),
    BreakActivity(
      emoji: "🧘",
      title: "Mindful Breathing",
      description: "Take 5 deep breaths",
      duration: 2,
      type: BreakType.mindfulness,
      points: 15,
    ),
    BreakActivity(
      emoji: "🚶",
      title: "Quick Walk",
      description: "Walk around for 3 minutes",
      duration: 3,
      type: BreakType.physical,
      points: 20,
    ),
    BreakActivity(
      emoji: "💧",
      title: "Hydrate",
      description: "Drink a glass of water",
      duration: 1,
      type: BreakType.physical,
      points: 10,
    ),
    BreakActivity(
      emoji: "✍️",
      title: "Gratitude Note",
      description: "Write what you're grateful for",
      duration: 2,
      type: BreakType.mental,
      points: 15,
    ),
    BreakActivity(
      emoji: "🤸",
      title: "Stretch",
      description: "Stretch your arms and neck",
      duration: 2,
      type: BreakType.physical,
      points: 15,
    ),
    BreakActivity(
      emoji: "📞",
      title: "Social Check-in",
      description: "Text a friend or family member",
      duration: 3,
      type: BreakType.social,
      points: 20,
    ),
    BreakActivity(
      emoji: "🎨",
      title: "Creative Moment",
      description: "Doodle or imagine something creative",
      duration: 2,
      type: BreakType.creative,
      points: 15,
    ),
  ];

  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
    _startUsageTimer();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _scaleAnim = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
  }

  void _startUsageTimer() {
    timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      setState(() {
        usage++;
        if (usage >= threshold && !isBlocking) {
          _showBreakPrompt();
        }
      });
    });
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        streak = prefs.getInt("streak") ?? 0;
        totalBreaks = prefs.getInt("totalBreaks") ?? 0;
        threshold = prefs.getInt("threshold") ?? 25;
        totalPoints = prefs.getInt("totalPoints") ?? 0;
        dailyBreaks = prefs.getInt("dailyBreaks_${DateTime.now().day}") ?? 0;
        lastBreakType = prefs.getString("lastBreakType") ?? "";
      });
    }
  }

  Future<void> _savePrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt("streak", streak);
    await prefs.setInt("totalBreaks", totalBreaks);
    await prefs.setInt("threshold", threshold);
    await prefs.setInt("totalPoints", totalPoints);
    await prefs.setInt("dailyBreaks_${DateTime.now().day}", dailyBreaks);
    await prefs.setString("lastBreakType", lastBreakType);
  }

  void _showBreakPrompt() {
    usage = 0;
    final randomActivity = breakActivities[math.Random().nextInt(breakActivities.length)];

    setState(() {
      isBlocking = true;
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        _controller.forward(from: 0.0);
        return ScaleTransition(
          scale: _scaleAnim,
          child: AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Row(
              children: [
                Text(randomActivity.emoji, style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    "⏸ Break Time!",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  randomActivity.title,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  randomActivity.description,
                  style: const TextStyle(fontSize: 16, height: 1.4),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.timer, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      "${randomActivity.duration} min",
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    const SizedBox(width: 12),
                    const Icon(Icons.stars, size: 16, color: Colors.amber),
                    const SizedBox(width: 4),
                    Text(
                      "+${randomActivity.points} pts",
                      style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  setState(() {
                    isBlocking = false;
                  });
                  Navigator.pop(context);
                  // Show app blocking simulation
                  _showAppBlockingSimulation();
                },
                child: const Text("Skip Break", style: TextStyle(color: Colors.red)),
              ),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    streak++;
                    totalBreaks++;
                    dailyBreaks++;
                    totalPoints += randomActivity.points;
                    lastBreakType = randomActivity.type.name;
                    showCelebration = true;
                    isBlocking = false;
                  });
                  _savePrefs();
                  Navigator.pop(context);
                  _showBreakQualityRating(randomActivity);
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                child: const Text("Done ✅", style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAppBlockingSimulation() {
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("📵 Apps Temporarily Blocked"),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("YouTube Shorts, Instagram Reels, and TikTok are temporarily blocked."),
            SizedBox(height: 16),
            Text("Take this time to:"),
            SizedBox(height: 8),
            Text("• Look around your environment\n• Take deep breaths\n• Stretch your body\n• Connect with people nearby"),
            SizedBox(height: 16),
            Text(
              "Blocking will automatically lift in 5 minutes.",
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("I understand"),
          ),
        ],
      ),
    );
  }

  void _showBreakQualityRating(BreakActivity activity) {
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("How refreshing was your break?"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(5, (index) {
                return GestureDetector(
                  onTap: () {
                    final rating = index + 1;
                    final bonusPoints = rating * 2;
                    setState(() {
                      totalPoints += bonusPoints;
                      showCelebration = true;
                    });
                    _savePrefs();
                    Navigator.pop(context);
                    _triggerCelebration(bonusPoints);
                  },
                  child: const Icon(
                    Icons.star,
                    size: 40,
                    color: Colors.amber,
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),
            const Text("Tap stars to rate (bonus points!)"),
          ],
        ),
      ),
    );
  }

  void _triggerCelebration([int? bonusPoints]) {
    Future.delayed(Duration(milliseconds: bonusPoints != null ? 0 : 500), () {
      if (bonusPoints != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("🎉 +$bonusPoints bonus points!"),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          showCelebration = false;
        });
      }
    });
  }

  void _manualBreak() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Choose Your Break"),
        content: SizedBox(
          width: double.maxFinite,
          height: 300,
          child: ListView.builder(
            itemCount: breakActivities.length,
            itemBuilder: (context, index) {
              final activity = breakActivities[index];
              return ListTile(
                leading: Text(activity.emoji, style: const TextStyle(fontSize: 24)),
                title: Text(activity.title),
                subtitle: Text("${activity.duration} min • +${activity.points} pts"),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    totalBreaks++;
                    dailyBreaks++;
                    totalPoints += activity.points;
                    lastBreakType = activity.type.name;
                    showCelebration = true;
                  });
                  _savePrefs();
                  _showBreakQualityRating(activity);
                },
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: const Text("Break the Bubble"),
            backgroundColor: Colors.teal,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                icon: const Icon(Icons.self_improvement),
                onPressed: _manualBreak,
                tooltip: "Take a break now",
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                // Progress indicator
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0F2F1), // teal.shade50 equivalent
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [
                      Text(
                        "Next break in ${threshold - usage} minutes",
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: usage / threshold,
                        backgroundColor: Colors.grey[300],
                        valueColor: const AlwaysStoppedAnimation(Colors.teal),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Enhanced stats grid
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                    children: [
                      _buildInfoCard("🔥 Streak", "$streak days", const Color(0xFFFF9800)), // orange
                      _buildInfoCard("📊 Total Breaks", "$totalBreaks", const Color(0xFF2196F3)), // blue
                      _buildInfoCard("⭐ Points", "$totalPoints", const Color(0xFFFFC107)), // amber
                      _buildInfoCard("📅 Today", "$dailyBreaks breaks", const Color(0xFF4CAF50)), // green
                      _buildInfoCard("⌛ Threshold", "$threshold min", const Color(0xFF9C27B0)), // purple
                      _buildInfoCard("📱 Usage", "$usage min", const Color(0xFFF44336)), // red
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Last break info
                if (lastBreakType.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "Last break: ${lastBreakType.toUpperCase()} 💪",
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (showCelebration)
          Container(
            color: Colors.black.withValues(alpha: 0.6),
            child: Center(
              child: ScaleTransition(
                scale: _scaleAnim,
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.emoji_events, color: Colors.yellow, size: 100),
                    SizedBox(height: 10),
                    Text(
                      "🎉 Great Job!",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildInfoCard(String title, String value, Color color) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            Color.lerp(color, Colors.white, 0.3)!,
            Color.lerp(color, Colors.black, 0.1)!,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.26),
            blurRadius: 8,
            offset: const Offset(2, 4),
          ),
        ],
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// Statistics Screen
class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  Map<String, int> breakTypeStats = {};
  List<int> weeklyBreaks = List.filled(7, 0);
  int totalPoints = 0;
  int totalBreaks = 0;
  int streak = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        totalPoints = prefs.getInt("totalPoints") ?? 0;
        totalBreaks = prefs.getInt("totalBreaks") ?? 0;
        streak = prefs.getInt("streak") ?? 0;

        // Load weekly breaks (last 7 days)
        final now = DateTime.now();
        for (int i = 0; i < 7; i++) {
          final date = now.subtract(Duration(days: i));
          weeklyBreaks[6-i] = prefs.getInt("dailyBreaks_${date.day}") ?? 0;
        }

        // Simulate break type statistics
        breakTypeStats = {
          'Physical': math.Random().nextInt(totalBreaks) + 1,
          'Mental': math.Random().nextInt(totalBreaks) + 1,
          'Mindfulness': math.Random().nextInt(totalBreaks) + 1,
          'Social': math.Random().nextInt(totalBreaks) + 1,
          'Creative': math.Random().nextInt(totalBreaks) + 1,
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Statistics"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Summary cards
            Row(
              children: [
                Expanded(
                  child: _buildStatCard("Total Points", totalPoints.toString(), Icons.stars, Colors.amber),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard("Avg/Day", totalBreaks > 0 ? (totalBreaks / 7).toStringAsFixed(1) : "0", Icons.trending_up, Colors.green),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Weekly chart
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.shade200,
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Weekly Break Activity",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 150,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(7, (index) {
                        final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                        final maxHeight = weeklyBreaks.isNotEmpty ? weeklyBreaks.reduce((a, b) => a > b ? a : b) : 1;
                        final height = maxHeight > 0 ? (weeklyBreaks[index] / maxHeight) * 120 : 0.0;

                        return Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(weeklyBreaks[index].toString(), style: const TextStyle(fontSize: 12)),
                            const SizedBox(height: 4),
                            Container(
                              width: 30,
                              height: height + 10,
                              decoration: BoxDecoration(
                                color: Colors.teal,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(days[index], style: const TextStyle(fontSize: 12)),
                          ],
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Break type distribution
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.shade200,
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Break Type Distribution",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  ...breakTypeStats.entries.map((entry) {
                    final percentage = totalBreaks > 0 ? (entry.value / totalBreaks * 100) : 0;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 80,
                            child: Text(entry.key, style: const TextStyle(fontSize: 14)),
                          ),
                          Expanded(
                            child: LinearProgressIndicator(
                              value: percentage / 100,
                              backgroundColor: Colors.grey.shade300,
                              valueColor: const AlwaysStoppedAnimation(Colors.teal),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text("${percentage.toStringAsFixed(0)}%"),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color.lerp(color, Colors.white, 0.9)!,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Color.lerp(color, Colors.white, 0.8)!),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color.lerp(color, Colors.black, 0.3)!,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Color.lerp(color, Colors.black, 0.4)!,
            ),
          ),
        ],
      ),
    );
  }
}

// Focus Timer Screen (Pomodoro-style)
class FocusTimerScreen extends StatefulWidget {
  const FocusTimerScreen({super.key});

  @override
  State<FocusTimerScreen> createState() => _FocusTimerScreenState();
}

class _FocusTimerScreenState extends State<FocusTimerScreen> {
  Timer? _timer;
  int _currentSeconds = 25 * 60; // 25 minutes
  int _totalSeconds = 25 * 60;
  bool _isRunning = false;
  bool _isBreakTime = false;
  int _completedSessions = 0;

  @override
  void initState() {
    super.initState();
    _loadSessionCount();
  }

  Future<void> _loadSessionCount() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _completedSessions = prefs.getInt("completedSessions") ?? 0;
      });
    }
  }

  void _startTimer() {
    setState(() {
      _isRunning = true;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_currentSeconds > 0) {
          _currentSeconds--;
        } else {
          _timer?.cancel();
          _isRunning = false;
          _onTimerComplete();
        }
      });
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
    });
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _currentSeconds = _totalSeconds;
    });
  }

  void _onTimerComplete() async {
    if (!_isBreakTime) {
      // Focus session completed
      setState(() {
        _completedSessions++;
      });
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt("completedSessions", _completedSessions);

      // Start break time
      if (mounted) {
        setState(() {
          _isBreakTime = true;
          _totalSeconds = 5 * 60; // 5 minute break
          _currentSeconds = _totalSeconds;
        });
        _showCompletionDialog("Focus session complete! Time for a break.");
      }
    } else {
      // Break completed
      if (mounted) {
        setState(() {
          _isBreakTime = false;
          _totalSeconds = 25 * 60; // Back to 25 minute focus
          _currentSeconds = _totalSeconds;
        });
        _showCompletionDialog("Break complete! Ready to focus again?");
      }
    }
  }

  void _showCompletionDialog(String message) {
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_isBreakTime ? "🎯 Focus Complete!" : "☕ Break Time!"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = 1 - (_currentSeconds / _totalSeconds);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Focus Timer"),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Session counter
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3E5F5), // purple.shade50 equivalent
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Text(
                  "Sessions completed: $_completedSessions",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF7B1FA2), // purple.shade700 equivalent
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // Timer mode indicator
              Text(
                _isBreakTime ? "☕ Break Time" : "🎯 Focus Time",
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 40),

              // Circular progress indicator
              SizedBox(
                width: 250,
                height: 250,
                child: Stack(
                  children: [
                    SizedBox(
                      width: 250,
                      height: 250,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 8,
                        backgroundColor: Colors.grey.shade300,
                        valueColor: AlwaysStoppedAnimation(
                          _isBreakTime ? Colors.green : Colors.purple,
                        ),
                      ),
                    ),
                    Center(
                      child: Text(
                        _formatTime(_currentSeconds),
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 60),

              // Control buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: _resetTimer,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey,
                      shape: const CircleBorder(),
                      padding: const EdgeInsets.all(20),
                    ),
                    child: const Icon(Icons.refresh, color: Colors.white),
                  ),
                  ElevatedButton(
                    onPressed: _isRunning ? _pauseTimer : _startTimer,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isRunning ? Colors.red : Colors.green,
                      shape: const CircleBorder(),
                      padding: const EdgeInsets.all(24),
                    ),
                    child: Icon(
                      _isRunning ? Icons.pause : Icons.play_arrow,
                      size: 32,
                      color: Colors.white,
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _isBreakTime = !_isBreakTime;
                        _totalSeconds = _isBreakTime ? 5 * 60 : 25 * 60;
                        _currentSeconds = _totalSeconds;
                      });
                      _resetTimer();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      shape: const CircleBorder(),
                      padding: const EdgeInsets.all(20),
                    ),
                    child: const Icon(Icons.swap_horiz, color: Colors.white),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Achievements Screen
class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  List<Achievement> achievements = [];
  int totalBreaks = 0;
  int streak = 0;
  int totalPoints = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    totalBreaks = prefs.getInt("totalBreaks") ?? 0;
    streak = prefs.getInt("streak") ?? 0;
    totalPoints = prefs.getInt("totalPoints") ?? 0;

    if (mounted) {
      setState(() {
        achievements = [
          Achievement(
            name: "First Break",
            emoji: "🎯",
            description: "Take your first break",
            requirement: 1,
            isUnlocked: totalBreaks >= 1,
          ),
          Achievement(
            name: "Breaking Habit",
            emoji: "💪",
            description: "Take 10 breaks",
            requirement: 10,
            isUnlocked: totalBreaks >= 10,
          ),
          Achievement(
            name: "Week Warrior",
            emoji: "🔥",
            description: "Maintain a 7-day streak",
            requirement: 7,
            isUnlocked: streak >= 7,
          ),
          Achievement(
            name: "Century Club",
            emoji: "💯",
            description: "Take 100 breaks",
            requirement: 100,
            isUnlocked: totalBreaks >= 100,
          ),
          Achievement(
            name: "Point Collector",
            emoji: "⭐",
            description: "Earn 1000 points",
            requirement: 1000,
            isUnlocked: totalPoints >= 1000,
          ),
          Achievement(
            name: "Streak Master",
            emoji: "🏆",
            description: "Maintain a 30-day streak",
            requirement: 30,
            isUnlocked: streak >= 30,
          ),
          Achievement(
            name: "Break Champion",
            emoji: "👑",
            description: "Take 500 breaks",
            requirement: 500,
            isUnlocked: totalBreaks >= 500,
          ),
        ];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final unlockedCount = achievements.where((a) => a.isUnlocked).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Achievements"),
        backgroundColor: Colors.amber,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Progress summary
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFFFFCA28), // amber.shade400 equivalent
                    Color(0xFFFF9800), // orange.shade500 equivalent
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.all(Radius.circular(15)),
              ),
              child: Column(
                children: [
                  Text(
                    "$unlockedCount / ${achievements.length}",
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Text(
                    "Achievements Unlocked",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Achievement list
            Expanded(
              child: ListView.builder(
                itemCount: achievements.length,
                itemBuilder: (context, index) {
                  final achievement = achievements[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: achievement.isUnlocked
                          ? const Color(0xFFE8F5E8) // green.shade50 equivalent
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: achievement.isUnlocked
                            ? const Color(0xFFC8E6C9) // green.shade200 equivalent
                            : Colors.grey.shade300,
                      ),
                    ),
                    child: ListTile(
                      leading: Text(
                        achievement.emoji,
                        style: TextStyle(
                          fontSize: 32,
                          color: achievement.isUnlocked
                              ? null
                              : Colors.grey,
                        ),
                      ),
                      title: Text(
                        achievement.name,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: achievement.isUnlocked
                              ? const Color(0xFF2E7D32) // green.shade800 equivalent
                              : Colors.grey.shade600,
                        ),
                      ),
                      subtitle: Text(
                        achievement.description,
                        style: TextStyle(
                          color: achievement.isUnlocked
                              ? const Color(0xFF4CAF50) // green.shade600 equivalent
                              : Colors.grey.shade500,
                        ),
                      ),
                      trailing: achievement.isUnlocked
                          ? const Icon(Icons.check_circle, color: Colors.green)
                          : const Icon(Icons.lock, color: Colors.grey),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Settings Screen
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int threshold = 25;
  bool notificationsEnabled = true;
  bool soundEnabled = true;
  bool vibrationEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        threshold = prefs.getInt("threshold") ?? 25;
        notificationsEnabled = prefs.getBool("notificationsEnabled") ?? true;
        soundEnabled = prefs.getBool("soundEnabled") ?? true;
        vibrationEnabled = prefs.getBool("vibrationEnabled") ?? true;
      });
    }
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt("threshold", threshold);
    await prefs.setBool("notificationsEnabled", notificationsEnabled);
    await prefs.setBool("soundEnabled", soundEnabled);
    await prefs.setBool("vibrationEnabled", vibrationEnabled);
  }

  void _changeThreshold() async {
    final controller = TextEditingController(text: threshold.toString());
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("⚙️ Set Usage Threshold"),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            hintText: "Enter minutes",
            suffixText: "min",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              final val = int.tryParse(controller.text) ?? threshold;
              if (val > 0 && val <= 120) {
                setState(() {
                  threshold = val;
                });
                _saveSettings();
              }
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  void _resetData() async {
    final confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Reset All Data"),
        content: const Text("This will delete all your progress. Are you sure?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Reset", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("All data has been reset")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Break Settings
          _buildSectionHeader("Break Settings"),
          ListTile(
            leading: const Icon(Icons.timer),
            title: const Text("Break Threshold"),
            subtitle: Text("$threshold minutes"),
            trailing: const Icon(Icons.chevron_right),
            onTap: _changeThreshold,
          ),
          const Divider(),

          // Notifications
          _buildSectionHeader("Notifications"),
          SwitchListTile(
            secondary: const Icon(Icons.notifications),
            title: const Text("Break Reminders"),
            subtitle: const Text("Get notified when it's time for a break"),
            value: notificationsEnabled,
            onChanged: (value) {
              setState(() {
                notificationsEnabled = value;
              });
              _saveSettings();
            },
          ),
          SwitchListTile(
            secondary: const Icon(Icons.volume_up),
            title: const Text("Sound Effects"),
            subtitle: const Text("Play sounds for break reminders"),
            value: soundEnabled,
            onChanged: (value) {
              setState(() {
                soundEnabled = value;
              });
              _saveSettings();
            },
          ),
          SwitchListTile(
            secondary: const Icon(Icons.vibration),
            title: const Text("Vibration"),
            subtitle: const Text("Vibrate for break reminders"),
            value: vibrationEnabled,
            onChanged: (value) {
              setState(() {
                vibrationEnabled = value;
              });
              _saveSettings();
            },
          ),
          const Divider(),

          // Data Management
          _buildSectionHeader("Data Management"),
          ListTile(
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            title: const Text("Reset All Data"),
            subtitle: const Text("Clear all progress and start fresh"),
            onTap: _resetData,
          ),
          const Divider(),

          // App Info
          _buildSectionHeader("About"),
          const ListTile(
            leading: Icon(Icons.info),
            title: Text("Version"),
            subtitle: Text("1.4.0 - Progress Edition"),
          ),
          ListTile(
            leading: const Icon(Icons.star),
            title: const Text("Rate App"),
            subtitle: const Text("Help us improve Break the Bubble"),
            onTap: () {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Thank you for your feedback!")),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade700,
        ),
      ),
    );
  }
}

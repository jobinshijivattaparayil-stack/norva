import 'dart:async';
import 'dart:convert';
import 'dart:io';                                                                                                                                                                                                                                                                                                                     
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import 'photos.dart';
import 'planner.dart';
import 'progress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'greeting_header.dart';
import 'profile_screen.dart';
import 'widgets/nutrition_progress_card.dart';
import 'widgets/liquid_range_ring.dart';

void main() {
  runApp(const NovraApp());
}

const Color obsidian = Color(0xFF000000);
const Color gold = Color(0xFFD8BD8A); // Champagne gold
const Color paleGold = Color(0xFFEAD9B7);
const Color ivory = Color(0xFFF5F0E5);
const Color charcoal = Color(0xFF292722);

class NovraApp extends StatelessWidget {
  const NovraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NOVRA',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: obsidian,
        colorScheme: const ColorScheme.dark(
          primary: gold,
          secondary: paleGold,
          surface: charcoal,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: obsidian,
          foregroundColor: ivory,
          elevation: 0,
        ),
      ),
      home: const WelcomeScreen(),
    );
  }
}

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _thunderController;
  int stage = 0;

  @override
  void initState() {
    super.initState();
    _thunderController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1250),
    )..forward();
  }

  @override
  void dispose() {
    _thunderController.dispose();
    super.dispose();
  }

  Widget _animatedThunder() {
    return AnimatedBuilder(
      animation: _thunderController,
      builder: (context, child) {
        final t = _thunderController.value;
        final strike = Curves.easeOutBack.transform(
          (t / 0.72).clamp(0.0, 1.0).toDouble(),
        );
        final fade = Curves.easeIn.transform(
          (t / 0.18).clamp(0.0, 1.0).toDouble(),
        );
        final impact = (1.0 - ((t - 0.72).abs() / 0.20)).clamp(0.0, 1.0).toDouble();
        return SizedBox(
          width: 132,
          height: 132,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 92 + impact * 30,
                height: 92 + impact * 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: gold.withOpacity(0.42 * impact),
                      blurRadius: 24 + impact * 30,
                      spreadRadius: 2 + impact * 7,
                    ),
                  ],
                ),
              ),
              Opacity(
                opacity: fade,
                child: Transform.translate(
                  offset: Offset(0, -88 * (1 - strike)),
                  child: Transform.scale(
                    scale: 0.72 + strike * 0.28,
                    child: Icon(
                      Icons.bolt,
                      color: paleGold,
                      size: 94,
                      shadows: [
                        Shadow(
                          color: gold.withOpacity(0.75),
                          blurRadius: 18 + impact * 28,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  final List<String> quotes = [
    'Your only limit is the one you set.',
    'Small steps create extraordinary results.',
    'Discipline today. Strength tomorrow.',
    'Become better than yesterday.',
    'Progress begins when excuses end.',
    'Your future is built by what you do today.',
  ];

  @override
  Widget build(BuildContext context) {
    final int day = DateTime.now().difference(
      DateTime(DateTime.now().year, 1, 1),
    ).inDays;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (stage == 0) ...[
                  _animatedThunder(),
                  const SizedBox(height: 20),
                  const Text(
                    'NOVRA',
                    style: TextStyle(
                      color: gold,
                      fontSize: 42,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 9,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'EVOLVE EVERY DAY.',
                    style: TextStyle(
                      color: ivory,
                      letterSpacing: 4,
                      fontSize: 12,
                    ),
                  ),
                ] else if (stage == 1) ...[
                  const Icon(
                    Icons.bolt,
                    color: paleGold,
                    size: 110,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'IGNITE YOUR POTENTIAL',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: ivory,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ] else ...[
                  const Text(
                    'YOUR DAILY MINDSET',
                    style: TextStyle(
                      color: gold,
                      letterSpacing: 3,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 30),
                  Text(
                    '"${quotes[day % quotes.length]}"',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: ivory,
                      fontSize: 26,
                      fontWeight: FontWeight.w600,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'NO EXCUSES. JUST EVOLUTION.',
                    style: TextStyle(
                      color: paleGold,
                      letterSpacing: 2,
                      fontSize: 10,
                    ),
                  ),
                ],
                const SizedBox(height: 65),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: gold,
                      foregroundColor: obsidian,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      if (stage < 2) {
                        setState(() => stage++);
                      } else {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const DashboardScreen(),
                          ),
                        );
                      }
                    },
                    child: Text(
                      stage == 2 ? "LET'S EVOLVE" : 'CONTINUE',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int selectedTab = 0;

  String goal = 'Cutting';
  String userName = 'Athlete';
int age = 25;
String sex = 'Male';
double heightCm = 170;
double currentWeight = 70;
double targetWeight = 65;

String activityLevel = 'Moderately active';

double carbTarget = 250;
double fatTarget = 60;
double fiberTarget = 28;

final ageController = TextEditingController(text: '25');
final heightController = TextEditingController(text: '170');
final currentWeightController = TextEditingController(text: '70');
final targetWeightController = TextEditingController(text: '65');
  double calories = 0;
  double protein = 0;
  double carbs = 0;
  double fat = 0;
  double fiber = 0;
  double water = 0;

  // Daily steps from the phone's hardware step-counter sensor.
  static const int dailyStepGoal = 10000;
  int todaySteps = 0;
  String stepStatus = 'Waiting for phone sensor';
  StreamSubscription<StepCount>? _stepSubscription;
  int? _lastRawStepCount;
  String _stepDay = '';

  double calorieTarget = 2000;
  double proteinTarget = 140;

  final Map<String, bool> workoutAttendance = {};
  final Map<String, Map<String, double>> movementLogs = {};
  final List<String> movementNames = ['Push-ups', 'Pull-ups', 'Bulgarian split squat', 'Plank'];

  final List<Map<String, dynamic>> meals = [];

  final List<double> weightHistory = [72, 71.8, 72.2, 71.5, 71.2, 71.0];

  final List<String> tabNames = [
    'Home', 'Nutrition', 'Workout', 'Progress', 'Plan', 'Profile',
  ];
  final List<Map<String, dynamic>> savedFoods = [];

  final Map<String, String> mealSearch = {};

  bool showAllNutrients = false;
  bool _showProfileDetails = false;
  DateTime _nutritionHistoryDate = DateTime.now();
  final Set<String> trackedFoodDates = {};

// ---------- Saving and loading ----------
SharedPreferences? _prefs;
String _day = '';
late final AppLifecycleListener _lifecycle;

@override
void initState() {
  super.initState();
  _lifecycle = AppLifecycleListener(onResume: () {
    _refreshDay();
    _startStepTracking();
  });
  _loadEverything();
}

@override
void dispose() {
  _lifecycle.dispose();
  _stepSubscription?.cancel();
  super.dispose();
}

Future<void> _loadEverything() async {
  final prefs = await SharedPreferences.getInstance();
  if (!mounted) return;

  setState(() {
    _prefs = prefs;
    trackedFoodDates
        .addAll(prefs.getStringList('novra_food_log_dates') ?? []);

    final foods = prefs.getString('novra_saved_foods');
    if (foods != null) {
      for (final item in jsonDecode(foods) as List) {
        savedFoods.add(Map<String, dynamic>.from(item as Map));
      }
    }

    _loadProfile();
    _loadDay();
    final attendanceRaw = prefs.getString('novra_workout_attendance_v1');
    if (attendanceRaw != null) {
      final decoded = jsonDecode(attendanceRaw) as Map<String, dynamic>;
      workoutAttendance.addAll(decoded.map((k, v) => MapEntry(k, v == true)));
    }
    final movementRaw = prefs.getString('novra_movement_logs_v1');
    if (movementRaw != null) {
      final decoded = jsonDecode(movementRaw) as Map<String, dynamic>;
      for (final entry in decoded.entries) {
        movementLogs[entry.key] = Map<String, double>.from(
          (entry.value as Map).map((k, v) => MapEntry(k.toString(), (v as num).toDouble())),
        );
      }
    }
    _stepDay = _dateKey(DateTime.now());
    todaySteps = prefs.getInt('novra_steps_$_stepDay') ?? 0;
    _lastRawStepCount = prefs.getInt('novra_steps_last_raw');
  });
  _startStepTracking();
}

Future<void> _startStepTracking() async {
  if (!Platform.isAndroid || !mounted) return;

  final permission = await Permission.activityRecognition.request();
  if (!mounted) return;
  if (!permission.isGranted) {
    setState(() => stepStatus = 'Allow physical activity permission');
    return;
  }

  await _stepSubscription?.cancel();
  setState(() => stepStatus = 'Connecting to phone sensor');
  _stepSubscription = Pedometer.stepCountStream.listen(
    _onStepCount,
    onError: (error) {
      if (mounted) setState(() => stepStatus = 'Step sensor unavailable');
    },
    cancelOnError: false,
  );
}

void _onStepCount(StepCount event) {
  if (!mounted) return;
  final raw = event.steps;
  final today = _dateKey(DateTime.now());

  setState(() {
    if (_stepDay != today) {
      _stepDay = today;
      todaySteps = 0;
      _lastRawStepCount = raw;
    } else if (_lastRawStepCount == null) {
      // First reading: establish a baseline. Earlier steps today cannot be
      // reconstructed unless NOVRA was already receiving sensor updates.
      _lastRawStepCount = raw;
    } else if (raw >= _lastRawStepCount!) {
      todaySteps += raw - _lastRawStepCount!;
      _lastRawStepCount = raw;
    } else {
      // The phone rebooted and Android reset its cumulative sensor value.
      todaySteps += raw;
      _lastRawStepCount = raw;
    }
    stepStatus = 'Phone sensor active';
  });

  _prefs?.setInt('novra_steps_$_stepDay', todaySteps);
  _prefs?.setInt('novra_steps_last_raw', _lastRawStepCount ?? raw);
}

void _loadProfile() {
  final text = _prefs?.getString('novra_profile');
  if (text == null) return;

  final data = jsonDecode(text) as Map<String, dynamic>;
  String clean(dynamic value) => '$value'.replaceAll(RegExp(r'\.0$'), '');

  userName = data['name'] as String;
  sex = data['sex'] as String;
  activityLevel = data['activity'] as String;
  goal = data['goal'] as String;
  if (goal == 'Lean bulk') goal = 'Lean Bulking';
  ageController.text = clean(data['age']);
  heightController.text = clean(data['height']);
  currentWeightController.text = clean(data['weight']);
  targetWeightController.text = clean(data['target']);
  calculateNutritionTargets();
}

void _saveProfile() {
  _prefs?.setString(
    'novra_profile',
    jsonEncode({
      'name': userName,
      'sex': sex,
      'activity': activityLevel,
      'goal': goal,
      'age': age,
      'height': heightCm,
      'weight': currentWeight,
      'target': targetWeight,
    }),
  );
}

// Loads today's meals and water
void _loadDay() {
  _day = _dateKey(DateTime.now());
  meals.clear();
  final text = _prefs?.getString('novra_meals_$_day');
  if (text != null) {
    for (final item in jsonDecode(text) as List) {
      meals.add(Map<String, dynamic>.from(item as Map));
    }
  }
  water = _prefs?.getDouble('novra_water_$_day') ?? 0;
  _recalculateNutritionTotals();
}

// Starts a fresh day if the date changed while the app was open
void _refreshDay() {
  if (_prefs == null || _day == _dateKey(DateTime.now())) return;
  setState(() {
    _loadDay();
  });
}

// Saves meals and keeps today's green tick in step with them
void _saveMeals() {
  setState(() {
    if (meals.isEmpty) {
      trackedFoodDates.remove(_day);
    } else {
      trackedFoodDates.add(_day);
    }
  });
  _prefs?.setString('novra_meals_$_day', jsonEncode(meals));
  _prefs?.setStringList('novra_food_log_dates', trackedFoodDates.toList());
}

void _saveWater() {
  _prefs?.setDouble('novra_water_$_day', water);
}

void _saveFoods() {
  _prefs?.setString('novra_saved_foods', jsonEncode(savedFoods));
}

void _resetToday() {
  _refreshDay();
  setState(() {
    meals.clear();
    water = 0;
    _recalculateNutritionTotals();
  });
  _saveMeals();
  _saveWater();
}

void _confirmReset() {
  showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: charcoal,
      title: const Text('Reset today?'),
      content: const Text(
        "This deletes today's meals and water entries.",
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('CANCEL'),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(dialogContext);
            _resetToday();
          },
          child: const Text('RESET'),
        ),
      ],
    ),
  );
}

// Plan targets apply only while the profile is unchanged
String get _planKey =>
    '$age|$heightCm|$currentWeight|$sex|$activityLevel|$goal';

void _applyPlan() {
  final text = _prefs?.getString('novra_plan');
  if (text == null) return;
  final plan = jsonDecode(text) as Map<String, dynamic>;
  if (plan['key'] != _planKey) return;
  double value(String name) => (plan[name] as num).toDouble();
  calorieTarget = value('calories');
  carbTarget = value('carbs');
  fatTarget = value('fat');
  fiberTarget = value('fiber');
}

Future<void> _openPlan() async {
  final currentGoal = goal == 'Cutting' ? 'Cut' : goal == 'Bulking' ? 'Bulk' : goal == 'Maintenance' ? 'Maintain' : 'Lean bulk';
  final plan = await Navigator.push<Map<String, double>>(
    context,
    MaterialPageRoute(
      builder: (_) => PlanScreen(
        age: age,
        height: heightCm,
        weight: currentWeight,
        male: sex == 'Male',
        activity: activityLevel,
        eatenCalories: calories,
        eatenProtein: protein,
        initialGoal: currentGoal,
      ),
    ),
  );
  if (plan == null || !mounted) return;
  final code = (plan['goalCode'] ?? 0).toInt().clamp(0, 3);
  final goals = ['Cutting', 'Lean Bulking', 'Bulking', 'Maintenance'];
  setState(() {
    goal = goals[code];
    calorieTarget = plan['calories'] ?? calorieTarget;
    proteinTarget = plan['protein'] ?? proteinTarget;
    carbTarget = plan['carbs'] ?? carbTarget;
    fatTarget = plan['fat'] ?? fatTarget;
    fiberTarget = plan['fiber'] ?? fiberTarget;
  });
  await _prefs?.setString('novra_plan', jsonEncode({...plan, 'key': _planKey}));
  _saveProfile();
}

void _onProgressWeight(double value) {
  if (!mounted || value <= 0) return;
  setState(() {
    currentWeight = value;
    currentWeightController.text = value.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
  });
  _saveProfile();
}

Widget planPage() => ListView(padding: const EdgeInsets.all(20), children: [
  const Text('YOUR TRAINING PLAN', style: TextStyle(color: ivory, fontSize: 24, fontWeight: FontWeight.bold)),
  const SizedBox(height: 12),
  panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text('Current goal: $goal', style: const TextStyle(color: paleGold, fontSize: 17, fontWeight: FontWeight.bold)),
    const SizedBox(height: 8),
    Text('Daily target: ${calorieTarget.toStringAsFixed(0)} kcal • ${proteinTarget.toStringAsFixed(0)} g protein'),
    const SizedBox(height: 8),
    const Text('Set a goal, calorie and protein ranges, body-fat target and estimated timeline. Targets can be updated as your progress changes.', style: TextStyle(color: Colors.white60)),
    const SizedBox(height: 14),
    SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _openPlan, child: const Text('BUILD / UPDATE MY PLAN'))),
  ])),
]);

// 150.0 becomes "150", 12.34 becomes "12.3"
String _short(dynamic value) {
  final number = (value as num?) ?? 0;
  return number.toStringAsFixed(number % 1 == 0 ? 0 : 1);
}

String _dateKey(DateTime date) {
  return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}

int get _currentStreak {
  final today = DateTime.now();

  DateTime checkDate = trackedFoodDates.contains(_dateKey(today))
      ? today
      : today.subtract(const Duration(days: 1));

  int streak = 0;

  while (trackedFoodDates.contains(_dateKey(checkDate))) {
    streak++;
    checkDate = checkDate.subtract(const Duration(days: 1));
  }

  return streak;
}

Widget weeklyFoodTracker() {
  final today = DateTime.now();

  final monday = today.subtract(
    Duration(days: today.weekday - 1),
  );

  const weekdays = [
    'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN',
  ];

  return panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'WEEKLY FOOD TRACKER',
                style: TextStyle(
                  color: gold,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  fontSize: 12,
                ),
              ),
            ),
            const Icon(Icons.local_fire_department,
                color: Colors.orangeAccent),
            const SizedBox(width: 4),
            Text(
              '$_currentStreak day streak',
              style: const TextStyle(
                color: paleGold,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextButton.icon(
            onPressed: _pickDay,
            icon: const Icon(Icons.history),
            label: const Text('VIEW OLDER LOGS'),
          ),
          const Text(
          'Log your food every day. Stay consistent.',
          style: TextStyle(color: Colors.white54, fontSize: 11),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(7, (index) {
            final date = monday.add(Duration(days: index));
            final isToday =
                _dateKey(date) == _dateKey(today);
            final isLogged =
                trackedFoodDates.contains(_dateKey(date));

            final Color circleColor = isLogged
                ? const Color(0xFF36C98F)
                : isToday
                    ? gold
                    : Colors.white12;

            return GestureDetector(
              onTap: date.isAfter(today) ? null : () => _showDay(date),
              child: Column(
              children: [
                Text(
                  weekdays[index],
                  style: TextStyle(
                    color: isToday ? gold : Colors.white54,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 9),
                Container(
                  width: 35,
                  height: 35,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: circleColor,
                    border: isToday && !isLogged
                        ? Border.all(color: paleGold, width: 2)
                        : null,
                  ),
                  child: Icon(
                    isLogged ? Icons.check : Icons.circle_outlined,
                    color: isLogged ? obsidian : Colors.white54,
                    size: isLogged ? 19 : 15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${date.day}',
                  style: TextStyle(
                    color: isToday ? paleGold : Colors.white54,
                    fontSize: 10,
                  ),
                ),
              ],
              ),
            );
          }),
        ),
      ],
    ),
  );
}
  void updateGoal(String value) {
  setState(() {
    goal = value;
    calculateNutritionTargets();
  });
  _saveProfile();
}

// [minimum, target, maximum]
List<double> get _calorieRange {
  final tdee = (10 * currentWeight +
          6.25 * heightCm -
          5 * age +
          (sex == 'Male' ? 5 : -161)) *
      ({'Sedentary': 1.2, 'Lightly active': 1.375, 'Very active': 1.725}[
              activityLevel] ??
          1.55);
  final low = {'Cutting': 0.75, 'Lean Bulking': 1.05, 'Bulking': 1.10}[goal] ??
      0.95;
  final high = {'Cutting': 0.90, 'Lean Bulking': 1.10, 'Bulking': 1.20}[goal] ??
      1.05;
  final floor = sex == 'Male' ? 1500.0 : 1200.0;
  final lowest = ((tdee * low < floor ? floor : tdee * low) / 10).round() * 10.0;
  final highest = (tdee * high / 10).round() * 10.0;
  final target = calorieTarget.roundToDouble();
  return [
    lowest < target ? lowest : target,
    target,
    highest > target ? highest : target,
  ];
}

List<double> get _proteinRange {
  final perKg = goal == 'Cutting'
      ? [1.8, 2.4]
      : goal == 'Maintenance'
          ? [1.4, 2.0]
          : [1.6, 2.2];
  final lowest = (currentWeight * perKg[0]).roundToDouble();
  final highest = (currentWeight * perKg[1]).roundToDouble();
  final target = proteinTarget.roundToDouble();
  return [
    lowest < target ? lowest : target,
    target,
    highest > target ? highest : target,
  ];
}

double _totalLeucine(Iterable<Map<String, dynamic>> entries) {
  return entries.fold<double>(0, (sum, meal) =>
      sum + ((meal['leucine'] as num?)?.toDouble() ?? 0));
}

Widget _liquidNutritionRings() {
  final c = _calorieRange;
  final p = _proteinRange;
  final l = leucineRange(currentWeight, goal);
  final leucine = _totalLeucine(meals);
  final known = meals.where((meal) =>
      ((meal['leucine'] as num?)?.toDouble() ?? 0) > 0).length;
  return Column(children: [
    Wrap(alignment: WrapAlignment.spaceEvenly, spacing: 10, runSpacing: 18,
      children: [
        LiquidRangeRing(consumed: calories, minimum: c[0], maximum: c[2],
          unit: 'kcal', color: const Color(0xFFFF5B68), size: 145),
        LiquidRangeRing(consumed: protein, minimum: p[0], maximum: p[2],
          unit: 'g', color: const Color(0xFF55D68B), size: 145),
        LiquidRangeRing(consumed: leucine, minimum: l[0], maximum: l[2],
          unit: 'g', color: const Color(0xFFFFC642), size: 145),
      ]),
    const SizedBox(height: 12),
    Text('White marker = minimum target  •  Ring fill = progress to maximum',
      textAlign: TextAlign.center,
      style: const TextStyle(color: Colors.white54, fontSize: 10)),
    const SizedBox(height: 5),
    Text('Leucine entered for $known of ${meals.length} foods today',
      style: const TextStyle(color: Colors.white54, fontSize: 10)),
  ]);
}

Widget _homeNutritionProgress(double shownCalories, double shownProtein,
    double shownLeucine) {
  final c = _calorieRange;
  final p = _proteinRange;
  final l = leucineRange(currentWeight, goal);
  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    NutritionProgressCard(title: 'Calories', consumed: shownCalories,
      minimum: c[0], maximum: c[2], unit: 'kcal',
      color: const Color(0xFFFF5B68), icon: Icons.local_fire_department),
    const SizedBox(height: 10),
    NutritionProgressCard(title: 'Protein', consumed: shownProtein,
      minimum: p[0], maximum: p[2], unit: 'g',
      color: const Color(0xFF55D68B), icon: Icons.fitness_center),
    const SizedBox(height: 10),
    NutritionProgressCard(title: 'Leucine', consumed: shownLeucine,
      minimum: l[0], maximum: l[2], unit: 'g',
      color: const Color(0xFFFFC642), icon: Icons.water_drop),
  ]);
}

Widget _rangeWheels() {
  final c = _calorieRange, p = _proteinRange;
  final l = leucineRange(currentWeight, goal);
  var leucine = 0.0;
  var known = 0;
  for (final meal in meals) {
    final value = (meal['leucine'] as num?)?.toDouble() ?? 0;
    leucine += value;
    if (value > 0) known++;
  }
  return SizedBox(
    width: double.infinity,
    child: Column(children: [
      Wrap(
        alignment: WrapAlignment.spaceEvenly,
        spacing: 16,
        runSpacing: 12,
        children: [
          rangeWheel('Calories (kcal)', calories, c[0], c[1], c[2],
              Colors.redAccent),
          rangeWheel(
              'Protein (g)', protein, p[0], p[1], p[2], Colors.lightGreen),
          rangeWheel('Leucine (g)', leucine, l[0], l[1], l[2], Colors.amber),
        ],
      ),
      Text('Leucine entered for $known of ${meals.length} foods today',
          style: const TextStyle(color: Colors.white54, fontSize: 11)),
    ]),
  );
}

Future<void> _pickDay() async {
  final now = DateTime.now();
  final day = await showDatePicker(
    context: context,
    initialDate: now,
    firstDate: DateTime(2026),
    lastDate: now,
  );
  if (day != null && mounted) _showDay(day);
}

// Foods saved on a day picked in the weekly tracker
void _showDay(DateTime date) {
  final text = _prefs?.getString('novra_meals_${_dateKey(date)}');
  final foods = text == null ? <dynamic>[] : jsonDecode(text) as List<dynamic>;
  double total(String name) => foods.fold(
      0.0, (sum, item) => sum + ((item[name] as num?)?.toDouble() ?? 0));
  const nutrients = {
    'calories': 'Calories (kcal)',
    'protein': 'Protein (g)',
    'leucine': 'Leucine (g)',
    'carbs': 'Carbs (g)',
    'fat': 'Fat (g)',
    'fiber': 'Fiber (g)',
    'sugar': 'Sugar (g)',
    'saturatedFat': 'Saturated fat (g)',
    'sodium': 'Sodium (mg)',
  };

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => SizedBox(
      height: MediaQuery.of(context).size.height * 0.75,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('${date.day}/${date.month}/${date.year}',
              style: const TextStyle(color: gold, fontSize: 20)),
          if (foods.isEmpty) const Text('No food saved for this day.'),
          for (final n in nutrients.entries)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [Text(n.value), Text(_short(total(n.key)))],
            ),
          const Divider(),
          for (final item in foods)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${item['name']}  (${item['category'] ?? ''})'),
              subtitle: Text(
                  '${item['amount'] == null ? '' : '${_short(item['amount'])} ${item['unit']}, '}'
                  '${_short(item['calories'])} kcal, '
                  '${_short(item['protein'])} g protein, '
                  '${_short(item['leucine'])} g leucine'),
            ),
        ],
      ),
    ),
  );
}

void calculateNutritionTargets() {
  final a = ageController.text;
  final h = heightController.text;
  final w = currentWeightController.text;
  final t = targetWeightController.text;

  final parsedAge = int.tryParse(a);
  final parsedHeight = double.tryParse(h);
  final parsedWeight = double.tryParse(w);
  final parsedTarget = double.tryParse(t);

  if (parsedAge == null ||
      parsedHeight == null ||
      parsedWeight == null ||
      parsedTarget == null ||
      parsedAge < 18 ||
      parsedHeight <= 0 ||
      parsedWeight <= 0 ||
      parsedTarget <= 0) {
    return;
  }

  age = parsedAge;
  heightCm = parsedHeight;
  currentWeight = parsedWeight;
  targetWeight = parsedTarget;

  final bmr = sex == 'Male'
      ? (10 * currentWeight) + (6.25 * heightCm) - (5 * age) + 5
      : (10 * currentWeight) + (6.25 * heightCm) - (5 * age) - 161;

  double activityMultiplier = 1.55;

  switch (activityLevel) {
    case 'Sedentary':
      activityMultiplier = 1.2;
      break;
    case 'Lightly active':
      activityMultiplier = 1.375;
      break;
    case 'Very active':
      activityMultiplier = 1.725;
      break;
    case 'Moderately active':
      activityMultiplier = 1.55;
      break;
  }

  final maintenanceCalories = bmr * activityMultiplier;

  if (goal == 'Maintenance') {
    calorieTarget = maintenanceCalories;
  } else if (goal == 'Cutting') {
    calorieTarget = maintenanceCalories - 300;
  } else if (goal == 'Bulking') {
    calorieTarget = maintenanceCalories + 250;
  } else {
    calorieTarget = maintenanceCalories + 150;
  }

  final proteinFactor = goal == 'Cutting'
      ? 2.0
      : goal == 'Maintenance'
          ? 1.6
          : 1.8;

  proteinTarget = currentWeight * proteinFactor;
  fatTarget = currentWeight * 0.8;

  carbTarget = ((calorieTarget -
          (proteinTarget * 4) -
          (fatTarget * 9)) /
      4).clamp(0.0, 1000.0).toDouble();

  fiberTarget = (calorieTarget / 1000) * 14;
  _applyPlan();
}

void addMeal(String category, {Map<String, dynamic>? food}) {
  TextEditingController controllerFor(String key) {
    return TextEditingController(text: food?[key]?.toString() ?? '');
  }

  final nameController = controllerFor('name');
  final amountController = TextEditingController();
  final calorieController = controllerFor('calories');
  final proteinController = controllerFor('protein');
  final carbsController = controllerFor('carbs');
  final fatController = controllerFor('fat');
  final fiberController = controllerFor('fiber');
  final sugarController = controllerFor('sugar');
  final saturatedFatController = controllerFor('saturatedFat');
  final sodiumController = controllerFor('sodium');
  final leucineController = controllerFor('leucine');

  bool saveForLater = false;
  String unit = food?['unit']?.toString() ?? 'g'; // g, ml or piece

  showDialog(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, updateDialog) {
          return AlertDialog(
            backgroundColor: charcoal,
            title: Text('ADD TO $category'),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Food name',
                      ),
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'g', label: Text('Grams')),
                        ButtonSegment(value: 'ml', label: Text('ml')),
                        ButtonSegment(value: 'piece', label: Text('Number')),
                      ],
                      selected: {unit},
                      onSelectionChanged: (selection) {
                        updateDialog(() {
                          unit = selection.first;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    _field(
                      amountController,
                      unit == 'piece' ? 'Number eaten' : 'Amount eaten ($unit)',
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          unit == 'piece'
                              ? 'Enter nutrition values for 1 piece'
                              : 'Enter nutrition values per 100$unit',
                          style: const TextStyle(color: paleGold),
                        ),
                      ),
                    ),
                    _field(calorieController, 'Calories (kcal)'),
                    _field(proteinController, 'Protein (g)'),
                    _field(carbsController, 'Carbs (g)'),
                    _field(fatController, 'Fat (g)'),
                    _field(fiberController, 'Fiber (g)'),
                    const Divider(color: gold),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Additional nutrients',
                        style: TextStyle(color: paleGold),
                      ),
                    ),
                    _field(sugarController, 'Sugar (g)'),
                    _field(saturatedFatController, 'Saturated fat (g)'),
                    _field(sodiumController, 'Sodium (mg)'),
                    _field(leucineController, 'Leucine (g), if the label lists it'),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      activeColor: gold,
                      title: const Text(
                        'Save this food for later',
                        style: TextStyle(fontSize: 13),
                      ),
                      value: saveForLater,
                      onChanged: (value) {
                        updateDialog(() {
                          saveForLater = value ?? false;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('CANCEL'),
              ),
              ElevatedButton(
                onPressed: () {
                  final name = nameController.text.trim();
                  final amount =
                      double.tryParse(amountController.text.trim()) ?? 0;

                  if (name.isEmpty || amount <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Enter a food name and amount.'),
                      ),
                    );
                    return;
                  }

                  double read(TextEditingController controller) {
                    return double.tryParse(controller.text.trim()) ?? 0;
                  }

                  // Values per 100g, per 100ml or per 1 piece
                  final baseValues = <String, double>{
                    'calories': read(calorieController),
                    'protein': read(proteinController),
                    'carbs': read(carbsController),
                    'fat': read(fatController),
                    'fiber': read(fiberController),
                    'sugar': read(sugarController),
                    'saturatedFat': read(saturatedFatController),
                    'sodium': read(sodiumController),
                    'leucine': read(leucineController),
                  };

                  final basis = unit == 'piece' ? 1 : 100;

                  _refreshDay();

                  setState(() {
                    // Values for the amount actually eaten
                    meals.add({
                      'name': name,
                      'amount': amount,
                      'unit': unit,
                      'category': category,
                      for (final entry in baseValues.entries)
                        entry.key: entry.value * amount / basis,
                    });

                    if (saveForLater) {
                      savedFoods.removeWhere(
                        (item) =>
                            item['name'].toString().toLowerCase() ==
                            name.toLowerCase(),
                      );
                      savedFoods.add({
                        'name': name,
                        'unit': unit,
                        ...baseValues,
                      });
                    }

                    _recalculateNutritionTotals();
                  });

                  Navigator.pop(dialogContext);
                  _saveMeals();
                  if (saveForLater) _saveFoods();
                },
                child: const Text('ADD FOOD'),
              ),
            ],
          );
        },
      );
    },
  );
}



void _recalculateNutritionTotals() {
  calories = 0;
  protein = 0;
  carbs = 0;
  fat = 0;
  fiber = 0;

  for (final meal in meals) {
    calories += (meal['calories'] as num?)?.toDouble() ?? 0;
    protein += (meal['protein'] as num?)?.toDouble() ?? 0;
    carbs += (meal['carbs'] as num?)?.toDouble() ?? 0;
    fat += (meal['fat'] as num?)?.toDouble() ?? 0;
    fiber += (meal['fiber'] as num?)?.toDouble() ?? 0;
  }
}
  Widget _field(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget panel({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: charcoal,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: gold.withAlpha(65)),
      ),
      child: child,
    );
  }

  Widget heading(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          color: gold,
          fontSize: 13,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
        ),
      ),
    );
  }

  Widget metric(String name, double current, double target, String unit) {
    final progress = target <= 0
        ? 0.0
        : (current / target).clamp(0.0, 1.0).toDouble();

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: obsidian,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: const TextStyle(color: paleGold, fontSize: 11),
            ),
            const SizedBox(height: 9),
            Text(
              '${current.toStringAsFixed(0)}',
              style: const TextStyle(
                color: ivory,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '/ ${target.toStringAsFixed(0)} $unit',
              style: const TextStyle(color: Colors.white54, fontSize: 10),
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: Colors.white12,
                color: gold,
              ),
            ),
          ],
        ),
      ),
    );
  }

Widget _stepCounterCard() {
  final progress = (todaySteps / dailyStepGoal).clamp(0.0, 1.0).toDouble();
  final distanceKm = todaySteps * (heightCm * 0.00415) / 1000;
  return glowCard(
    gold,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        cardTitle(Icons.directions_walk, 'Daily Steps',
            trailing: pill('10,000 goal')),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(todaySteps.toString(),
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold)),
            const SizedBox(width: 8),
            const Padding(
              padding: EdgeInsets.only(bottom: 5),
              child: Text('steps',
                  style: TextStyle(color: Colors.white60, fontSize: 13)),
            ),
            const Spacer(),
            Text('${(progress * 100).round()}%',
                style: const TextStyle(
                    color: paleGold,
                    fontSize: 17,
                    fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 9),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: Colors.white12,
            color: gold,
          ),
        ),
        const SizedBox(height: 9),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${(dailyStepGoal - todaySteps).clamp(0, dailyStepGoal)} steps to goal',
                style: const TextStyle(color: Colors.white70, fontSize: 11)),
            Text('${distanceKm.toStringAsFixed(2)} km approx.',
                style: const TextStyle(color: Colors.white70, fontSize: 11)),
          ],
        ),
        const SizedBox(height: 5),
        Text(stepStatus,
            style: const TextStyle(color: Colors.white38, fontSize: 10)),
      ],
    ),
  );
}

 Widget homePage() {
  final selectedKey = _dateKey(_nutritionHistoryDate);
  double shownCalories = calories;
  double shownProtein = protein;
  double shownLeucine = _totalLeucine(meals);
  if (selectedKey != _dateKey(DateTime.now())) {
    final saved = _prefs?.getString('novra_meals_$selectedKey');
    shownCalories = 0;
    shownProtein = 0;
    shownLeucine = 0;
    if (saved != null) {
      try {
        for (final item in jsonDecode(saved) as List) {
          final meal = Map<String, dynamic>.from(item as Map);
          shownCalories += (meal['calories'] as num?)?.toDouble() ?? 0;
          shownProtein += (meal['protein'] as num?)?.toDouble() ?? 0;
          shownLeucine += (meal['leucine'] as num?)?.toDouble() ?? 0;
        }
      } catch (_) {
        // Keep zero totals if an older saved day cannot be read.
      }
    }
  }
  final historyDates = List<DateTime>.generate(
    10,
    (index) => DateTime.now().subtract(Duration(days: index)),
  );
  final selectedLabel = selectedKey == _dateKey(DateTime.now())
      ? 'Today'
      : '${_nutritionHistoryDate.day}/${_nutritionHistoryDate.month}';
  final todayWorkout = workoutAttendance[_dateKey(DateTime.now())] == true;

  return Container(
    color: Colors.black,
    child: ListView(
      padding: const EdgeInsets.all(12),
      children: [
        // Hero
        Stack(
          children: [
            Positioned.fill(
              child: Image.memory(photoBytes['assets/hero.jpg']!,
                  fit: BoxFit.cover, alignment: Alignment.centerRight),
            ),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.black, Color(0x00000000)],
                    stops: [0.3, 0.85],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 8, 0, 12),
              child: GreetingHeader(
                  name: userName == 'Athlete' ? 'Champion' : userName),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Motivation quote
        glowCard(
          gold,
          onTap: () => setState(() => selectedTab = 3),
          child: const Row(
            children: [
              Icon(Icons.bolt, color: gold, size: 34),
              SizedBox(width: 14),
              Expanded(
                child: Text('CONSISTENCY IS THE KEY',
                    style: TextStyle(color: paleGold, fontSize: 16,
                        fontWeight: FontWeight.w800, letterSpacing: 1.1)),
              ),
              Icon(Icons.chevron_right, color: paleGold),
            ],
          ),
        ),

        // Daily nutrition with a selectable 10-day history.
        glowCard(
          gold,
          image: 'assets/body.jpg',
          imageWidth: 150,
          imageAlign: Alignment.center,
          imageOpacity: 0.22,
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.restaurant, color: paleGold),
                  const SizedBox(width: 10),
                  const Expanded(child: Text('Daily Nutrition',
                      style: TextStyle(color: Colors.white, fontSize: 17))),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9),
                    decoration: BoxDecoration(
                      border: Border.all(color: gold.withOpacity(0.75)),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<DateTime>(
                        value: historyDates.firstWhere(
                          (d) => _dateKey(d) == selectedKey,
                          orElse: () => DateTime.now(),
                        ),
                        dropdownColor: const Color(0xFF171513),
                        icon: const Icon(Icons.keyboard_arrow_down, color: gold),
                        style: const TextStyle(color: paleGold, fontSize: 12),
                        items: historyDates.map((date) {
                          final label = _dateKey(date) == _dateKey(DateTime.now())
                              ? 'Today'
                              : '${['Mon','Tue','Wed','Thu','Fri','Sat','Sun'][date.weekday - 1]}, ${date.day}/${date.month}';
                          return DropdownMenuItem<DateTime>(
                            value: date,
                            child: Text(label),
                          );
                        }).toList(),
                        onChanged: (date) {
                          if (date != null) {
                            setState(() => _nutritionHistoryDate = date);
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _homeNutritionProgress(shownCalories, shownProtein, shownLeucine),
              if (selectedKey != _dateKey(DateTime.now()))
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text('Past-day totals from your saved food log',
                      style: TextStyle(color: Colors.white54, fontSize: 10)),
                ),
            ],
          ),
        ),

        // Compact workout tracking summary.
        glowCard(
          gold,
          onTap: () => setState(() => selectedTab = 2),
          child: Row(
            children: [
              const Icon(Icons.fitness_center, color: paleGold, size: 27),
              const SizedBox(width: 12),
              const Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Workout tracking',
                      style: TextStyle(color: Colors.white, fontSize: 15,
                          fontWeight: FontWeight.w600)),
                  SizedBox(height: 3),
                  Text('Keep your training moving',
                      style: TextStyle(color: Colors.white54, fontSize: 11)),
                ],
              )),
              Text(todayWorkout ? 'DONE ✓' : 'OPEN',
                  style: const TextStyle(color: paleGold, fontSize: 12,
                      fontWeight: FontWeight.bold)),
              const Icon(Icons.chevron_right, color: paleGold),
            ],
          ),
        ),

        const Padding(
          padding: EdgeInsets.fromLTRB(4, 4, 4, 10),
          child: Text('YOUR DAILY TOOLS',
              style: TextStyle(color: paleGold, fontSize: 11,
                  fontWeight: FontWeight.bold, letterSpacing: 2)),
        ),
        // Swipe horizontally to explore the smaller dashboard widgets.
        SizedBox(
          height: 190,
          child: ListView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            children: [
              SizedBox(width: 285, child: _stepCounterCard()),
              const SizedBox(width: 10),
              SizedBox(
                width: 235,
                child: glowCard(
                  gold,
                  onTap: () => setState(() => selectedTab = 3),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.trending_up, color: paleGold, size: 28),
                      SizedBox(height: 12),
                      Text('Progress', style: TextStyle(color: Colors.white,
                          fontSize: 16, fontWeight: FontWeight.bold)),
                      SizedBox(height: 5),
                      Text('Review weight, habits and daily steps.',
                          style: TextStyle(color: Colors.white60, fontSize: 11)),
                      Spacer(),
                      Align(alignment: Alignment.centerRight,
                          child: Icon(Icons.arrow_forward, color: paleGold)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 235,
                child: glowCard(
                  gold,
                  onTap: () => setState(() => selectedTab = 4),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.event_note, color: paleGold, size: 28),
                      SizedBox(height: 12),
                      Text('Your Plan', style: TextStyle(color: Colors.white,
                          fontSize: 16, fontWeight: FontWeight.bold)),
                      SizedBox(height: 5),
                      Text('Stay aligned with your fitness goal.',
                          style: TextStyle(color: Colors.white60, fontSize: 11)),
                      Spacer(),
                      Align(alignment: Alignment.centerRight,
                          child: Icon(Icons.arrow_forward, color: paleGold)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

// Shows one of the pictures stored in photos.dart
Widget photo(String path, double width) {
  final bytes = photoBytes[path];
  if (bytes == null) return SizedBox(width: width);
  return Image.memory(
    bytes,
    width: width,
    fit: BoxFit.cover,
    gaplessPlayback: true,
  );
}

Widget glowCard(Color glow,
    {required Widget child,
    String? image,
    double imageWidth = 130,
    Alignment imageAlign = Alignment.centerRight,
    double imageOpacity = 1,
    VoidCallback? onTap}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(1.5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Colors.white38, Colors.white10, glow],
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(21),
        child: Container(
          color: const Color(0xFF101012),
          child: Stack(
            children: [
              if (image != null)
                Positioned.fill(
                  child: Align(
                    alignment: imageAlign,
                    child: Opacity(
                      opacity: imageOpacity,
                      child: photo(image, imageWidth),
                    ),
                  ),
                ),
              Padding(padding: const EdgeInsets.all(14), child: child),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget cardTitle(IconData icon, String title, {required Widget trailing}) {
  return Row(
    children: [
      Icon(icon, color: Colors.white),
      const SizedBox(width: 12),
      Expanded(
        child: Text(title,
            style: const TextStyle(color: Colors.white, fontSize: 17)),
      ),
      trailing,
    ],
  );
}

Widget pill(String text) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      border: Border.all(color: Colors.white30),
      borderRadius: BorderRadius.circular(20),
    ),
    child:
        Text(text, style: const TextStyle(color: Colors.white, fontSize: 12)),
  );
}

Widget designRing(String title, double value, double target, String unit,
    Color color, Widget icon) {
  final progress =
      target <= 0 ? 0.0 : (value / target).clamp(0.0, 1.0).toDouble();

  return Column(
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 80,
            height: 80,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 6,
                  color: color,
                  backgroundColor: color.withValues(alpha: 0.25),
                ),
                Center(child: icon),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              children: [
                FittedBox(
                  child: Text(value.toStringAsFixed(0),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.bold)),
                ),
                FittedBox(
                  child: Text('/ ${target.toStringAsFixed(0)} $unit',
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 12)),
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Text(title, style: const TextStyle(color: Colors.white)),
    ],
  );
}

Widget designNutrient(String emoji, double value, String name) {
  return Column(
    children: [
      Text(emoji, style: const TextStyle(fontSize: 24)),
      Text('${value.toStringAsFixed(0)} g',
          style: const TextStyle(color: Colors.white, fontSize: 18)),
      Text(name, style: const TextStyle(color: Colors.white60, fontSize: 11)),
    ],
  );
}

Widget waterButton(String label, double change) {
  return OutlinedButton.icon(
    style: OutlinedButton.styleFrom(
      foregroundColor: Colors.white,
      side: const BorderSide(color: Colors.lightBlueAccent),
    ),
    onPressed: () {
      _refreshDay();
      setState(() {
        water = (water + change).clamp(0.0, 100.0).toDouble();
      });
      _saveWater();
    },
    icon: const Icon(Icons.local_drink, size: 18),
    label: Text(label),
  );
}
 
  

  Widget nutrient(String name, double value, String unit) {
    return Column(
      children: [
        Text(
          value.toStringAsFixed(0),
          style: const TextStyle(
            color: ivory,
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          '$name ($unit)',
          style: const TextStyle(color: Colors.white54, fontSize: 11),
        ),
      ],
    );
  }

  Widget nutritionPage() {
  final totalSugar = meals.fold<double>(
    0,
    (sum, item) =>
        sum + ((item['sugar'] as num?)?.toDouble() ?? 0),
  );

  final totalSaturatedFat = meals.fold<double>(
    0,
    (sum, item) =>
        sum + ((item['saturatedFat'] as num?)?.toDouble() ?? 0),
  );

  final totalSodium = meals.fold<double>(
    0,
    (sum, item) =>
        sum + ((item['sodium'] as num?)?.toDouble() ?? 0),
  );

  return ListView(
    padding: const EdgeInsets.all(18),
    children: [
      SizedBox(
        height: 140,
        child: Stack(
          children: [
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              child: photo('assets/food.jpg', 160),
            ),
            const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'FUEL YOUR\nBODY.',
                  style: TextStyle(
                    color: ivory,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Track your nutrition.\nBuild your strength.',
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 22),

// CALORIE AND PROTEIN OVERVIEW
      panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            heading('Daily nutrition overview'),
            _liquidNutritionRings(),
            const SizedBox(height: 15),

            // SEVEN DAY FOOD TRACKER
weeklyFoodTracker(),

const SizedBox(height: 22),

            // CARBS, FAT AND FIBER
            Row(
              children: [
                Expanded(
                  child: _macroTile(
                    'CARBS',
                    carbs,
                    carbTarget,
                    'g',
                    const Color(0xFFFFB84D),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _macroTile(
                    'FAT',
                    fat,
                    fatTarget,
                    'g',
                    const Color(0xFFB58AFF),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _macroTile(
                    'FIBER',
                    fiber,
                    fiberTarget,
                    'g',
                    const Color(0xFF55BCEB),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),

      // EXPANDABLE NUTRIENTS
      panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () {
                setState(() {
                  showAllNutrients = !showAllNutrients;
                });
              },
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'ALL NUTRIENTS',
                      style: TextStyle(
                        color: gold,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                  Icon(
                    showAllNutrients
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: gold,
                  ),
                ],
              ),
            ),
            if (showAllNutrients) ...[
              const Divider(color: Colors.white12, height: 25),
              _extraNutrientRow('Sugar', totalSugar, 'g'),
              _extraNutrientRow(
                'Saturated fat',
                totalSaturatedFat,
                'g',
              ),
              _extraNutrientRow('Sodium', totalSodium, 'mg'),
              const SizedBox(height: 8),
              const Text(
                'Additional nutrient totals depend on the values entered for each food.',
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 10,
                ),
              ),
            ],
          ],
        ),
      ),

      // MEALS
      const SizedBox(height: 8),
      const Text(
        'YOUR MEALS',
        style: TextStyle(
          color: ivory,
          fontSize: 21,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
      const SizedBox(height: 5),
      const Text(
        'Add foods to each meal and track your daily intake.',
        style: TextStyle(color: Colors.white54, fontSize: 11),
      ),
      const SizedBox(height: 18),

      mealSection(
        'Breakfast',
        const Color(0xFFE5B65C),
        Icons.wb_twilight,
      ),
      mealSection(
        'Lunch',
        const Color(0xFF36C98F),
        Icons.wb_sunny,
      ),
      mealSection(
        'Dinner',
        const Color(0xFF55BCEB),
        Icons.nightlight_round,
      ),
      mealSection(
        'Snacks',
        const Color(0xFFB58AFF),
        Icons.cookie,
      ),

      const SizedBox(height: 20),
      const Center(
        child: Text(
          'EVOLVE EVERY DAY.',
          style: TextStyle(
            color: gold,
            letterSpacing: 3,
            fontSize: 11,
          ),
        ),
      ),
      const SizedBox(height: 15),
    ],
  );
}

// LARGE CALORIE AND PROTEIN CARDS
Widget _nutritionMainCard(
  String title,
  String value,
  String unit,
  double target,
  Color accent,
  IconData icon,
) {
  final current = double.tryParse(value) ?? 0;
  final progress = target <= 0
      ? 0.0
      : (current / target).clamp(0.0, 1.0).toDouble();

  return Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: obsidian,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: accent.withAlpha(100)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: accent, size: 22),
        const SizedBox(height: 10),
        Text(
          title,
          style: TextStyle(
            color: accent,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 5),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: const TextStyle(
              color: ivory,
              fontSize: 31,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        Text(
          '$unit / ${target.toStringAsFixed(0)} target',
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 10,
          ),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            color: accent,
            backgroundColor: Colors.white12,
          ),
        ),
      ],
    ),
  );
}

// SMALL MACRO CARDS
Widget _macroTile(
  String title,
  double value,
  double target,
  String unit,
  Color accent,
) {
  final progress = target <= 0
      ? 0.0
      : (value / target).clamp(0.0, 1.0).toDouble();

  return Container(
    padding: const EdgeInsets.symmetric(
      horizontal: 9,
      vertical: 13,
    ),
    decoration: BoxDecoration(
      color: accent.withAlpha(25),
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: accent.withAlpha(90)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: accent,
            fontSize: 9,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 7),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '${value.toStringAsFixed(0)} $unit',
            style: const TextStyle(
              color: ivory,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 7),
        LinearProgressIndicator(
          value: progress,
          minHeight: 4,
          color: accent,
          backgroundColor: Colors.white12,
        ),
      ],
    ),
  );
}

Widget _extraNutrientRow(
  String name,
  double value,
  String unit,
) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        Expanded(
          child: Text(
            name,
            style: const TextStyle(color: ivory),
          ),
        ),
        Text(
          '${value.toStringAsFixed(1)} $unit',
          style: const TextStyle(
            color: paleGold,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
  );
}

// INDIVIDUAL MEAL SECTIONS
Widget mealSection(
  String category,
  Color accent,
  IconData icon,
) {
  final categoryMeals = meals
      .where((meal) => meal['category'] == category)
      .toList();

  final query = (mealSearch[category] ?? '').toLowerCase();

  final matchingFoods = savedFoods.where((food) {
    return food['name']
        .toString()
        .toLowerCase()
        .contains(query);
  }).toList();

  final mealCalories = categoryMeals.fold<double>(
    0,
    (sum, item) =>
        sum + ((item['calories'] as num?)?.toDouble() ?? 0),
  );

  return Container(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: charcoal,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: accent.withAlpha(100)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: accent, size: 23),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                category.toUpperCase(),
                style: TextStyle(
                  color: accent,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                  fontSize: 14,
                ),
              ),
            ),
            Text(
              '${mealCalories.toStringAsFixed(0)} kcal',
              style: const TextStyle(
                color: ivory,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),

        // SEARCH SAVED FOODS
        TextField(
          onChanged: (value) {
            setState(() {
              mealSearch[category] = value;
            });
          },
          decoration: InputDecoration(
            hintText: 'Search your saved foods...',
            hintStyle: const TextStyle(
              color: Colors.white38,
              fontSize: 12,
            ),
            prefixIcon: const Icon(
              Icons.search,
              color: gold,
            ),
            filled: true,
            fillColor: obsidian,
            contentPadding: const EdgeInsets.symmetric(
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),

        if (query.isNotEmpty && matchingFoods.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 6),
            decoration: BoxDecoration(
              color: obsidian,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: matchingFoods.map((food) {
                return ListTile(
                  dense: true,
                  title: Text(
                    food['name'].toString(),
                    style: const TextStyle(
                      color: ivory,
                      fontSize: 13,
                    ),
                  ),
                  subtitle: Text(
                    '${_short(food['calories'])} kcal per '
                    '${food['unit'] == 'piece' ? 'piece' : '100${food['unit'] ?? 'g'}'}',
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 10,
                    ),
                  ),
                  trailing: Icon(
                    Icons.add_circle,
                    color: accent,
                  ),
                  onTap: () {
                    setState(() => mealSearch[category] = '');
                    addMeal(category, food: food);
                  },
                );
              }).toList(),
            ),
          ),

        if (query.isNotEmpty && matchingFoods.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'No saved food found. Add a new food below.',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 11,
              ),
            ),
          ),

        const SizedBox(height: 12),

        // ADD FOOD BUTTON
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => addMeal(category),
            icon: const Icon(Icons.add),
            label: const Text('ADD FOOD'),
            style: OutlinedButton.styleFrom(
              foregroundColor: accent,
              side: BorderSide(color: accent),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),

        const SizedBox(height: 8),

        if (categoryMeals.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Text(
              'No foods added yet.',
              style: TextStyle(
                color: Colors.white38,
                fontSize: 12,
              ),
            ),
          ),

        ...categoryMeals.map((meal) {
          return Container(
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: obsidian,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.restaurant, color: accent, size: 19),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        meal['name'].toString(),
                        style: const TextStyle(
                          color: ivory,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${meal['amount'] == null ? '' : '${_short(meal['amount'])} ${meal['unit']}  •  '}'
                        '${_short(meal['calories'])} kcal  •  '
                        'P ${_short(meal['protein'])}g  •  '
                        'C ${_short(meal['carbs'])}g  •  '
                        'F ${_short(meal['fat'])}g',
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.redAccent,
                    size: 19,
                  ),
                  onPressed: () {
                    _refreshDay();
                    setState(() {
                      meals.remove(meal);
                      _recalculateNutritionTotals();
                    });
                    _saveMeals();
                  },
                ),
              ],
            ),
          );
        }),
      ],
    ),
  );
}

  Future<void> _saveWorkoutLogs() async {
    await _prefs?.setString('novra_workout_attendance_v1', jsonEncode(workoutAttendance));
    await _prefs?.setString('novra_movement_logs_v1', jsonEncode(movementLogs));
  }

  Future<void> _setGymAttendance(bool attended) async {
    final key = _dateKey(DateTime.now());
    setState(() => workoutAttendance[key] = attended);
    await _saveWorkoutLogs();
  }

  Future<void> _editMovement(String movement) async {
    final key = _dateKey(DateTime.now());
    final controller = TextEditingController(text: (movementLogs[key]?[movement] ?? 0).toStringAsFixed(0));
    final isPlank = movement == 'Plank';
    final result = await showDialog<double>(context: context, builder: (dialogContext) => AlertDialog(
      backgroundColor: charcoal,
      title: Text(movement, style: const TextStyle(color: ivory)),
      content: TextField(controller: controller, autofocus: true, keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: isPlank ? 'Time in seconds' : 'Repetitions', suffixText: isPlank ? 'sec' : 'reps')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('CANCEL')),
        FilledButton(onPressed: () { final value = double.tryParse(controller.text.trim()); if (value == null || value < 0) return; Navigator.pop(dialogContext, value); }, child: const Text('SAVE')),
      ],
    ));
    controller.dispose();
    if (result == null) return;
    setState(() { movementLogs.putIfAbsent(key, () => {}); movementLogs[key]![movement] = result; });
    await _saveWorkoutLogs();
  }

  Widget _workoutCalendar(DateTime today) {
    final first = DateTime(today.year, today.month, 1);
    final days = DateTime(today.year, today.month + 1, 0).day;
    final offset = first.weekday - 1;
    final count = ((offset + days + 6) ~/ 7) * 7;
    const weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: weekdays.map((d) => SizedBox(width: 32, child: Text(d, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white54, fontSize: 11)))).toList()),
      const SizedBox(height: 8),
      GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: count,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, mainAxisSpacing: 5, crossAxisSpacing: 4),
        itemBuilder: (context, index) {
          final day = index - offset + 1;
          if (day < 1 || day > days) return const SizedBox.shrink();
          final key = _dateKey(DateTime(today.year, today.month, day));
          final attended = workoutAttendance[key] == true;
          final isToday = day == today.day;
          return Container(alignment: Alignment.center,
            decoration: BoxDecoration(color: attended ? gold.withOpacity(.25) : Colors.transparent, shape: BoxShape.circle,
              border: Border.all(color: isToday ? gold : attended ? gold : Colors.white12)),
            child: Text('$day', style: TextStyle(color: attended ? paleGold : ivory, fontSize: 11, fontWeight: attended || isToday ? FontWeight.bold : FontWeight.normal)));
        }),
    ]);
  }

  Widget workoutPage() {
    final today = DateTime.now();
    final todayKey = _dateKey(today);
    final attendance = workoutAttendance[todayKey];
    final weekStart = DateTime(today.year, today.month, today.day).subtract(Duration(days: today.weekday - 1));
    final weekCount = List.generate(7, (i) => _dateKey(weekStart.add(Duration(days: i)))).where((k) => workoutAttendance[k] == true).length;
    final monthCount = workoutAttendance.entries.where((e) => e.value && e.key.startsWith('${today.year}-${today.month.toString().padLeft(2, '0')}')).length;
    final todayLog = movementLogs[todayKey] ?? {};
    return ListView(padding: const EdgeInsets.fromLTRB(18, 18, 18, 28), children: [
      const Text('TRAINING', style: TextStyle(color: paleGold, fontSize: 12, letterSpacing: 3, fontWeight: FontWeight.w700)),
      const SizedBox(height: 5),
      const Text('YOUR CONSISTENCY', style: TextStyle(color: ivory, fontSize: 25, fontWeight: FontWeight.w900)),
      const SizedBox(height: 18),
      Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(color: const Color(0xFF171615), borderRadius: BorderRadius.circular(20), border: Border.all(color: gold.withOpacity(.42))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('WORKOUT DAYS', style: TextStyle(color: paleGold, fontSize: 11, letterSpacing: 1.7, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(children: [Expanded(child: _workoutCountCard('$weekCount/7', 'THIS WEEK')), const SizedBox(width: 10), Expanded(child: _workoutCountCard('$monthCount/${DateTime(today.year, today.month + 1, 0).day}', 'THIS MONTH'))]),
          const SizedBox(height: 18),
          Text('${today.month}/${today.year}', style: const TextStyle(color: ivory, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10), _workoutCalendar(today),
          const SizedBox(height: 18),
          const Text('HAVE YOU GONE TO THE GYM TODAY?', style: TextStyle(color: ivory, fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 12),
          Row(children: [Expanded(child: _attendanceButton('YES', '😊', true, attendance == true)), const SizedBox(width: 10), Expanded(child: _attendanceButton('NO', '😠', false, attendance == false))]),
        ])),
      const SizedBox(height: 18),
      Container(padding: const EdgeInsets.symmetric(vertical: 19, horizontal: 16), decoration: BoxDecoration(color: const Color(0xFF211F19), borderRadius: BorderRadius.circular(16), border: Border.all(color: gold.withOpacity(.28))),
        child: const Column(children: [Text('“Small steps every day lead to big results.”', textAlign: TextAlign.center, style: TextStyle(color: paleGold, fontSize: 16, fontWeight: FontWeight.w700, height: 1.4)), SizedBox(height: 6), Text('SHOW UP FOR YOURSELF.', style: TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold))])),
      const SizedBox(height: 22),
      const Text('BEAST MODE: LOADING…', style: TextStyle(color: ivory, fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
      const SizedBox(height: 10),
      ...movementNames.map((movement) {
        final value = todayLog[movement] ?? 0;
        final plank = movement == 'Plank';
        return Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
          decoration: BoxDecoration(color: const Color(0xFF171615), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white12)),
          child: Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(movement, style: const TextStyle(color: ivory, fontWeight: FontWeight.bold, fontSize: 15)), const SizedBox(height: 4), Text(plank ? 'Plank duration' : 'Repetitions', style: const TextStyle(color: Colors.white54, fontSize: 11))])),
            Text(plank ? '${value.toStringAsFixed(0)} sec' : value.toStringAsFixed(0), style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 16)),
            IconButton(onPressed: () => _editMovement(movement), icon: const Icon(Icons.edit_outlined, color: paleGold))]));
      }),
      const SizedBox(height: 5),
      const Center(child: Text('CONSISTENCY IS THE KEY', style: TextStyle(color: paleGold, fontSize: 11, letterSpacing: 2, fontWeight: FontWeight.w800))),
    ]);
  }

  Widget _workoutCountCard(String value, String label) => Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFF292722), borderRadius: BorderRadius.circular(13)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(value, style: const TextStyle(color: gold, fontSize: 25, fontWeight: FontWeight.w800)), const SizedBox(height: 4), Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 1))]));

  Widget _attendanceButton(String label, String emoji, bool attended, bool selected) => InkWell(borderRadius: BorderRadius.circular(13), onTap: () => _setGymAttendance(attended),
    child: Container(padding: const EdgeInsets.symmetric(vertical: 13), decoration: BoxDecoration(color: selected ? gold.withOpacity(.20) : Colors.black26, borderRadius: BorderRadius.circular(13), border: Border.all(color: selected ? gold : Colors.white24)),
      child: Column(children: [Text(emoji, style: const TextStyle(fontSize: 25)), const SizedBox(height: 4), Text(label, style: TextStyle(color: selected ? paleGold : ivory, fontWeight: FontWeight.bold))])));

static const Color platinum = Color(0xFFD9DDE3);

Widget profilePage() {
  if (!_showProfileDetails) {
    return ProfileScreen(
      avatar: profilePhoto('assets/avatar.jpg', 120),
      onChangePhoto: _pickAvatar,
      onOpen: _openProfileItem,
    );
  }
  return PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, result) =>
        setState(() => _showProfileDetails = false),
    child: Column(children: [
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () => setState(() => _showProfileDetails = false),
          icon: const Icon(Icons.arrow_back, color: gold),
          label: const Text('Back', style: TextStyle(color: gold)),
        ),
      ),
      Expanded(child: profileDetailsPage()),
    ]),
  );
}

void _openProfileItem(String title) {
  if (title == 'About NOVRA') {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF151515),
        title: const Text('About NOVRA', style: TextStyle(color: gold)),
        content: const Text('Version 1.0.0\n\nCreated by no one!',
            style: TextStyle(color: ivory)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close', style: TextStyle(color: gold)),
          ),
        ],
      ),
    );
  } else if (title == 'App Settings') {
    _openSettings();
  } else if (title == 'Help & Support') {
    // Change this to your own email address.
    const supportEmail = 'your-email@example.com';
    showGoldSheet(
        context,
        Icons.help,
        'Help & Support',
        const [
          (Icons.lock_outline, 'Where is my data?\nOn this phone.', null),
          (Icons.track_changes, 'Change my goal?\nOpen Your Goals and save.', null),
          (Icons.restart_alt, 'Clear today?\nApp Settings > Reset Today.', null),
          (Icons.mail_outline, 'Contact us\n$supportEmail', null),
        ],
        close: 'Close');
  } else {
    setState(() => _showProfileDetails = true);
  }
}

Future<void> _openSettings() async {
  final action = await showGoldSheet(
      context,
      Icons.settings,
      'App Settings',
      const [
        (Icons.dark_mode, 'Theme: Black & Gold', null),
        (Icons.straighten, 'Units: kg, cm', null),
        (Icons.notifications_off, 'Notifications: not available yet', null),
        (Icons.restart_alt, 'Reset Today', 'reset'),
      ],
      close: 'Close');
  if (action == 'reset' && mounted) _confirmReset();
}

Future<void> _pickAvatar() async {
  final action = await showGoldSheet(
      context, Icons.image_outlined, 'Change Profile Picture', const [
    (Icons.photo_camera, 'Take a Photo', 'camera'),
    (Icons.image_outlined, 'Choose from Gallery', 'gallery'),
    (Icons.delete_outline, 'Remove Photo', 'remove'),
  ]);
  if (action == null) return;
  if (action == 'remove') {
    final old = _prefs?.getString('novra_avatar');
    await _prefs?.remove('novra_avatar');
    if (old != null && File(old).existsSync()) await File(old).delete();
    if (mounted) setState(() {});
    return;
  }
  final picked = await ImagePicker().pickImage(
      source: action == 'camera' ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 800);
  if (picked == null) return;
  final dir = await getApplicationDocumentsDirectory();
  final saved = await File(picked.path).copy(
      '${dir.path}/avatar_${DateTime.now().millisecondsSinceEpoch}.jpg');
  await _prefs?.setString('novra_avatar', saved.path);
  if (mounted) setState(() {});
}

Widget profileDetailsPage() {
  final goalText = goal == 'Maintenance'
      ? 'Hold your weight while training consistently.'
      : goal == 'Cutting'
      ? 'Reduce body fat while maintaining muscle.'
      : goal == 'Bulking'
          ? 'Build size and strength with extra calories.'
          : 'Build muscle with a controlled calorie surplus.';

  const gold = Color(0xFFC6A15B);
  const muted = Color(0xFF9A9A9A);
  const panel = Color(0xFF151515);
  const heading = TextStyle(
    color: Colors.white,
    fontSize: 15,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.25,
  );

  return Theme(
    data: Theme.of(context).copyWith(
      colorScheme: Theme.of(context).colorScheme.copyWith(primary: gold),
      inputDecorationTheme: InputDecorationTheme(
        labelStyle: const TextStyle(color: muted, fontSize: 12,
            fontWeight: FontWeight.w600, letterSpacing: 0.35),
        hintStyle: const TextStyle(color: muted),
        filled: true,
        fillColor: const Color(0xFF202020),
        contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: Colors.white12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: gold, width: 1.5),
        ),
      ),
    ),
    child: Container(
      color: Colors.black,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          // Editorial-style profile header
          Container(
            height: 174,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: panel,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: gold.withValues(alpha: 0.55)),
              image: const DecorationImage(
                image: AssetImage('assets/profile_hero.jpg'),
                fit: BoxFit.cover,
                alignment: Alignment.centerRight,
                opacity: 0.48,
              ),
            ),
            child: Container(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: LinearGradient(
                  colors: [Colors.black.withValues(alpha: 0.94),
                    Colors.black.withValues(alpha: 0.18)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text('NOVRA / ACCOUNT', style: TextStyle(color: gold,
                    fontSize: 10, fontWeight: FontWeight.w800,
                    letterSpacing: 2.2)),
                  SizedBox(height: 7),
                  Text('YOUR PROFILE', style: TextStyle(color: Colors.white,
                    fontSize: 29, fontWeight: FontWeight.w900,
                    letterSpacing: 1.1, height: 1.0)),
                  SizedBox(height: 7),
                  Text('Your body. Your targets. Your progress.',
                    style: TextStyle(color: Colors.white70, fontSize: 12,
                      letterSpacing: 0.25)),
                ],
              ),
            ),
          ),

          // Identity card
          _profilePanel(
            child: Row(
              children: [
                Container(
                  width: 76,
                  height: 76,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(shape: BoxShape.circle,
                    border: Border.all(color: gold, width: 1.5)),
                  child: ClipOval(child: profilePhoto('assets/avatar.jpg', 70)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('ATHLETE PROFILE', style: TextStyle(
                        color: gold, fontSize: 10, fontWeight: FontWeight.w800,
                        letterSpacing: 1.7)),
                      const SizedBox(height: 5),
                      TextFormField(
                        initialValue: userName,
                        style: const TextStyle(color: Colors.white,
                          fontSize: 21, fontWeight: FontWeight.w800,
                          letterSpacing: 0.2),
                        decoration: const InputDecoration(
                          labelText: 'Your name',
                          suffixIcon: Icon(Icons.edit_outlined, color: gold),
                        ),
                        onChanged: (value) { userName = value; _saveProfile(); },
                      ),
                      const SizedBox(height: 5),
                      const Text('Consistency builds results.', style: TextStyle(
                        color: muted, fontSize: 11, letterSpacing: 0.3)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          _profilePanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _profileHeading(Icons.badge_outlined, 'PERSONAL DETAILS', heading),
                const SizedBox(height: 15),
                Row(children: [
                  detailTile(Icons.calendar_month_outlined, 'Age (years)', ageController),
                  const SizedBox(width: 10),
                  detailTile(Icons.height, 'Height (cm)', heightController),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  detailTile(Icons.monitor_weight_outlined, 'Weight (kg)', currentWeightController),
                  const SizedBox(width: 10),
                  detailTile(Icons.flag_outlined, 'Target (kg)', targetWeightController),
                ]),
              ],
            ),
          ),

          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: choiceCard('SEX', sex, ['Male', 'Female'], (value) {
              setState(() { sex = value; calculateNutritionTargets(); });
              _saveProfile();
            })),
            const SizedBox(width: 10),
            Expanded(child: choiceCard('ACTIVITY LEVEL', activityLevel, [
              'Sedentary', 'Lightly active', 'Moderately active', 'Very active',
            ], (value) {
              setState(() { activityLevel = value; calculateNutritionTargets(); });
              _saveProfile();
            })),
          ]),

          _profilePanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _profileHeading(Icons.track_changes, 'FITNESS GOAL',
                    heading.copyWith(fontFamily: 'serif')),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DropdownButton<String>(
                        value: goal,
                        isExpanded: true,
                        underline: const SizedBox(),
                        dropdownColor: const Color(0xFF202020),
                        style: const TextStyle(color: Colors.white,
                          fontFamily: 'serif', fontSize: 24,
                          fontWeight: FontWeight.w700),
                        items: ['Cutting', 'Lean Bulking', 'Bulking', 'Maintenance']
                          .map((item) => DropdownMenuItem(value: item,
                            child: Text(item))).toList(),
                        onChanged: (value) { if (value != null) updateGoal(value); },
                      ),
                      Text(goalText, style: const TextStyle(color: muted,
                        fontFamily: 'serif', fontSize: 13, height: 1.4)),
                    ],
                  )),
                ]),
              ],
            ),
          ),

          _profilePanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _profileHeading(Icons.monitor_heart_outlined,
                  'DAILY TARGETS', heading),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      colors: [gold.withValues(alpha: .16), Colors.white.withValues(alpha: .025)],
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                    ),
                    border: Border.all(color: gold.withValues(alpha: .22)),
                  ),
                  child: Row(children: [
                    const Icon(Icons.flag_circle_outlined, color: gold, size: 25),
                    const SizedBox(width: 10),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('YOUR DAILY BLUEPRINT', style: TextStyle(color: gold, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.4)),
                      const SizedBox(height: 3),
                      Text('${calorieTarget.toStringAsFixed(0)} kcal  •  ${proteinTarget.toStringAsFixed(0)} g protein', style: const TextStyle(color: ivory, fontSize: 13, fontWeight: FontWeight.w800)),
                    ])),
                  ]),
                ),
                const SizedBox(height: 16),
                _rangeWheels(),
                const SizedBox(height: 12),
                Row(children: [
                  targetArc(Icons.grass, const Color(0xFF63BDEB),
                    '${carbTarget.toStringAsFixed(0)}', 'Carbs', 'g'),
                  const SizedBox(width: 10),
                  targetArc(Icons.opacity, const Color(0xFFE6B94F),
                    '${fatTarget.toStringAsFixed(0)}', 'Fat', 'g'),
                ]),
                const SizedBox(height: 13),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: .045), borderRadius: BorderRadius.circular(12)),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.eco_outlined, color: gold, size: 17),
                    const SizedBox(width: 8),
                    Text('FIBRE  ${fiberTarget.toStringAsFixed(1)} g / day', style: const TextStyle(color: ivory, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.0)),
                  ]),
                ),
              ],
            ),
          ),

          const SizedBox(height: 4),
          SizedBox(
            height: 54,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: gold, foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                elevation: 0,
              ),
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('SAVE PROFILE & RECALCULATE', style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
              onPressed: () {
                final a = int.tryParse(ageController.text);
                final h = double.tryParse(heightController.text);
                final w = double.tryParse(currentWeightController.text);
                final t = double.tryParse(targetWeightController.text);
                if (a == null || h == null || w == null || t == null ||
                    a < 18 || h <= 0 || w <= 0 || t <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Enter valid adult profile details.')),
                  );
                  return;
                }
                setState(() { calculateNutritionTargets(); });
                _saveProfile();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Profile saved and targets updated!')),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: gold,
              side: BorderSide(color: gold.withValues(alpha: 0.65)),
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            onPressed: _openPlan,
            icon: const Icon(Icons.insights_outlined),
            label: const Text('BODYBUILDING CALCULATOR', style: TextStyle(
              fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.0)),
          ),
          const SizedBox(height: 12),
          const Text(
            'Targets are estimates based on a standard energy equation. '
            'They are not medical prescriptions. This calculator is intended '
            'for adults and is not suitable for pregnancy or certain medical '
            'conditions.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white38, fontSize: 10, height: 1.5),
          ),
        ],
      ),
    ),
  );
}

Widget _profilePanel({required Widget child}) {
  return Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: const Color(0xFF151515),
      borderRadius: BorderRadius.circular(19),
      border: Border.all(color: const Color(0xFFC6A15B).withValues(alpha: 0.42)),
    ),
    child: child,
  );
}

Widget _profileHeading(IconData icon, String title, TextStyle style) {
  return Row(children: [
    Icon(icon, color: const Color(0xFFC6A15B), size: 19),
    const SizedBox(width: 9),
    Text(title, style: style),
  ]);
}

Widget profilePhoto(String path, double width) {
  final saved = _prefs?.getString('novra_avatar');
  if (saved != null && File(saved).existsSync()) {
    return Image.file(File(saved),
        width: width, height: width, fit: BoxFit.cover);
  }
  return photo(path, width);
}

Widget platinumCard({required Widget child}) {
  return Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFF101012),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: platinum.withValues(alpha: 0.5)),
      boxShadow: [
        BoxShadow(color: platinum.withValues(alpha: 0.15), blurRadius: 10),
      ],
    ),
    child: child,
  );
}

Widget profileTitle(IconData icon, String title) {
  return Row(
    children: [
      Icon(icon, color: platinum),
      const SizedBox(width: 10),
      Text(title,
          style: const TextStyle(
              color: platinum, fontSize: 16, fontWeight: FontWeight.bold)),
    ],
  );
}

Widget detailTile(
    IconData icon, String label, TextEditingController controller) {
  return Expanded(
    child: TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFFC6A15B), size: 19),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(13)),
      ),
    ),
  );
}

Widget choiceCard(String title, String current, List<String> options,
    void Function(String) onPick) {
  return platinumCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(color: Color(0xFFC6A15B), fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.1)),
        DropdownButton<String>(
          value: current,
          isExpanded: true,
          underline: const SizedBox(),
          dropdownColor: charcoal,
          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
          items: options
              .map((item) => DropdownMenuItem(value: item, child: Text(item)))
              .toList(),
          onChanged: (value) {
            if (value != null) onPick(value);
          },
        ),
      ],
    ),
  );
}

Widget targetArc(IconData icon, Color color, String value, String label, String unit) {
  return Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1B1A18),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: color.withValues(alpha: .25)),
      ),
      child: Row(children: [
        SizedBox(
          width: 54, height: 54,
          child: Stack(alignment: Alignment.center, children: [
            SizedBox.expand(child: CircularProgressIndicator(
              value: 1, strokeWidth: 5,
              backgroundColor: color.withValues(alpha: .16),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            )),
            Icon(icon, color: color, size: 21),
          ]),
        ),
        const SizedBox(width: 9),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white60, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: .8)),
          const SizedBox(height: 3),
          FittedBox(alignment: Alignment.centerLeft, fit: BoxFit.scaleDown,
            child: Text(value, style: TextStyle(color: ivory, fontSize: 18, fontWeight: FontWeight.w900))),
          Text(unit, style: TextStyle(color:Colors.white54 , fontSize: 10)),
        ])),
      ]),
    ),
  );
}


  Widget bottomBar(Color accent) {
    const items = [
      (Icons.home, 'Home'),
      (Icons.restaurant, 'Nutrition'),
      (Icons.directions_run, 'Workout'),
      (Icons.trending_up, 'Progress'),
      (Icons.flag, 'Plan'),
      (Icons.person, 'Profile'),
    ];

    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(8, 0, 8, 8),
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: const Color(0xFF101012),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white24),
        ),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => selectedTab = i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: selectedTab == i ? accent : Colors.transparent,
                      ),
                      boxShadow: [
                        if (selectedTab == i)
                          BoxShadow(
                            color: accent.withValues(alpha: 0.2),
                            blurRadius: 10,
                          ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          items[i].$1,
                          color: selectedTab == i ? accent : Colors.white,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          items[i].$2,
                          style: TextStyle(
                            fontSize: 11,
                            color: selectedTab == i ? accent : Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Wait until saved data is loaded
    if (_prefs == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: gold)),
      );
    }

    final pages = [
      homePage(),
      nutritionPage(),
      workoutPage(),
      ProgressScreen(initialWeight: currentWeight, calorieTarget: calorieTarget, proteinTarget: proteinTarget, todaySteps: todaySteps, onWeightChanged: _onProgressWeight),
      planPage(),
      profilePage(),
    ];
    const accent = gold;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        surfaceTintColor: Colors.transparent,
        toolbarHeight: 78,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text.rich(
              TextSpan(
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 3,
                ),
                children: [
                  const TextSpan(
                    text: 'NOVR',
                    style: TextStyle(color: Color(0xFFE6E6E8)),
                  ),
                  TextSpan(text: 'A', style: TextStyle(color: accent)),
                ],
              ),
            ),
            const Text(
              'SMALL STEPS. BIG RESULTS.',
              style: TextStyle(
                color: Colors.white60,
                fontSize: 9,
                letterSpacing: 3,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _confirmReset,
            icon: Icon(Icons.refresh, color: accent),
            tooltip: 'Reset today',
          ),
        ],
      ),
      body: SafeArea(child: pages[selectedTab]),
      bottomNavigationBar: bottomBar(accent),
    );
  }
}

class WeightChart extends CustomPainter {
  final List<double> values;

  WeightChart(this.values);

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;

    final linePaint = Paint()
      ..color = gold
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final dotPaint = Paint()
      ..color = paleGold
      ..style = PaintingStyle.fill;

    final minValue = values.reduce((a, b) => a < b ? a : b) - 1;
    final maxValue = values.reduce((a, b) => a > b ? a : b) + 1;
    final range = maxValue - minValue;

    final path = Path();

    for (int i = 0; i < values.length; i++) {
      final x = i * size.width / (values.length - 1);
      final y = size.height -
          ((values[i] - minValue) / range) * size.height;

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }

      canvas.drawCircle(Offset(x, y), 4, dotPaint);
    }

    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant WeightChart oldDelegate) {
    return oldDelegate.values != values;
  }
}
                                                                                                                          

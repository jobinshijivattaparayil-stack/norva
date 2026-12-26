import 'dart:convert';                                                                                                                                                                                                                                                                                                                     
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const NovraApp());
}

const Color obsidian = Color(0xFF10100E);
const Color gold = Color(0xFFC5A15B);
const Color paleGold = Color(0xFFE5C98B);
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

class _WelcomeScreenState extends State<WelcomeScreen> {
  int stage = 0;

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
                  const Icon(
                    Icons.bolt,
                    color: gold,
                    size: 90,
                  ),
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

  double calorieTarget = 2000;
  double proteinTarget = 140;

  int completedExercises = 0;

  final List<Map<String, dynamic>> meals = [];
  final List<Map<String, dynamic>> exercises = [
    {'name': 'Push-ups', 'sets': 3, 'reps': 12, 'weight': 0.0, 'done': false},
    {'name': 'Squats', 'sets': 3, 'reps': 15, 'weight': 0.0, 'done': false},
    {'name': 'Bench Press', 'sets': 3, 'reps': 10, 'weight': 20.0, 'done': false},
    {'name': 'Dumbbell Rows', 'sets': 3, 'reps': 12, 'weight': 10.0, 'done': false},
  ];

  final List<double> weightHistory = [72, 71.8, 72.2, 71.5, 71.2, 71.0];

  final List<String> tabNames = [
    'Home',
    'Nutrition',
    'Workout',
    'Progress',
    'Profile',
  ];
  final List<Map<String, dynamic>> savedFoods = [];

  final Map<String, String> mealSearch = {};

  bool showAllNutrients = false;
  final Set<String> trackedFoodDates = {};

@override
void initState() {
  super.initState();
  _loadFoodLogDates();
  _loadSavedFoods();
  _loadMeals();
}

Future<void> _loadSavedFoods() async {
  final prefs = await SharedPreferences.getInstance();
  final text = prefs.getString('novra_saved_foods');
  if (text == null || !mounted) return;

  setState(() {
    for (final item in jsonDecode(text) as List) {
      savedFoods.add(Map<String, dynamic>.from(item as Map));
    }
  });
}

Future<void> _saveFoods() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('novra_saved_foods', jsonEncode(savedFoods));
}

String _dateKey(DateTime date) {
  return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}

Future<void> _loadFoodLogDates() async {
  final prefs = await SharedPreferences.getInstance();
  final dates = prefs.getStringList('novra_food_log_dates') ?? [];

  if (!mounted) return;

  setState(() {
    trackedFoodDates.addAll(dates);
  });
}
String get _mealsKey => 'novra_meals_${_dateKey(DateTime.now())}';

Future<void> _loadMeals() async {
  final prefs = await SharedPreferences.getInstance();
  final text = prefs.getString(_mealsKey);
  if (text == null || !mounted) return;

  setState(() {
    for (final item in jsonDecode(text) as List) {
      meals.add(Map<String, dynamic>.from(item as Map));
    }
    _recalculateNutritionTotals();
  });
}

Future<void> _saveMeals() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_mealsKey, jsonEncode(meals));
}
Future<void> _markFoodLogged() async {
  final today = _dateKey(DateTime.now());

  trackedFoodDates.add(today);

  final prefs = await SharedPreferences.getInstance();
  await prefs.setStringList(
    'novra_food_log_dates',
    trackedFoodDates.toList(),
  );

  if (mounted) setState(() {});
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

            return Column(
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

  if (goal == 'Cutting') {
    calorieTarget = maintenanceCalories - 300;
  } else if (goal == 'Bulking') {
    calorieTarget = maintenanceCalories + 250;
  } else {
    calorieTarget = maintenanceCalories + 150;
  }

  final proteinFactor = goal == 'Cutting' ? 2.0 : 1.8;

  proteinTarget = currentWeight * proteinFactor;
  fatTarget = currentWeight * 0.8;

  carbTarget = ((calorieTarget -
          (proteinTarget * 4) -
          (fatTarget * 9)) /
      4).clamp(0.0, 1000.0).toDouble();

  fiberTarget = (calorieTarget / 1000) * 14;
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
                  };

                  final basis = unit == 'piece' ? 1 : 100;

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
                  _markFoodLogged();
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
        keyboardType: TextInputType.number,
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

  Widget homePage() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'WELCOME BACK,',
          style: TextStyle(
            color: paleGold,
            letterSpacing: 2,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          userName.toUpperCase(),
          style: const TextStyle(
            color: ivory,
            fontSize: 29,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'EVOLVE EVERY DAY.',
          style: TextStyle(color: gold, letterSpacing: 3, fontSize: 10),
        ),
        const SizedBox(height: 25),
        panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              heading('Daily nutrition'),
              Row(
                children: [
                  metric('CALORIES', calories, calorieTarget, 'kcal'),
                  const SizedBox(width: 12),
                  metric('PROTEIN', protein, proteinTarget, 'g'),
                ],
              ),
            ],
          ),
        ),
        panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              heading('Other nutrients'),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  nutrient('Fiber', fiber, 'g'),
                  nutrient('Carbs', carbs, 'g'),
                  nutrient('Fat', fat, 'g'),
                ],
              ),
            ],
          ),
        ),
        panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              heading('Water intake'),
              Text(
                '${water.toStringAsFixed(1)} L',
                style: const TextStyle(
                  color: ivory,
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'Daily goal: 2.5 L (example)',
                style: TextStyle(color: Colors.white54, fontSize: 11),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        setState(() {
                          water = (water - 0.25).clamp(0.0, 20.0).toDouble();
                        });
                      },
                      child: const Text('- 250 ml'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() => water += 0.25);
                      },
                      child: const Text('+ 250 ml'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              heading('Workout overview'),
              Text(
                '$completedExercises / ${exercises.length} exercises completed',
                style: const TextStyle(color: ivory, fontSize: 16),
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: exercises.isEmpty
                    ? 0
                    : completedExercises / exercises.length,
                color: gold,
                backgroundColor: Colors.white12,
              ),
              const SizedBox(height: 12),
              const Text(
                'Consistency creates progress.',
                style: TextStyle(color: paleGold),
              ),
            ],
          ),
        ),
      ],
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
      const Text(
        'FUEL YOUR BODY.',
        style: TextStyle(
          color: ivory,
          fontSize: 26,
          fontWeight: FontWeight.w900,
          letterSpacing: 1,
        ),
      ),
      const SizedBox(height: 5),
      const Text(
        'Track your nutrition. Build your strength.',
        style: TextStyle(color: Colors.white54, fontSize: 12),
      ),
      const SizedBox(height: 22),

// CALORIE AND PROTEIN OVERVIEW
      panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            heading('Daily nutrition overview'),
            Row(
              children: [
                Expanded(
                  child: _nutritionMainCard(
                    'CALORIES',
                    calories.toStringAsFixed(0),
                    'kcal',
                    calorieTarget,
                    const Color(0xFFFF9F43),
                    Icons.local_fire_department,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _nutritionMainCard(
                    'PROTEIN',
                    protein.toStringAsFixed(1),
                    'grams',
                    proteinTarget,
                    const Color(0xFF36C98F),
                    Icons.fitness_center,
                  ),
                ),
              ],
            ),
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
                    '${food['calories']} kcal',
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
                    setState(() {
                      meals.add({
                        ...food,
                        'category': category,
                      });
                      mealSearch[category] = '';
                      _recalculateNutritionTotals();
                    });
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
                        '${meal['calories']} kcal  •  '
                        'P ${meal['protein']}g  •  '
                        'C ${meal['carbs']}g  •  '
                        'F ${meal['fat']}g',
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
                    setState(() {
                      meals.remove(meal);
                      _recalculateNutritionTotals();
                    });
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

  Widget workoutPage() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          "TODAY'S WORKOUT",
          style: TextStyle(
            color: ivory,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          '$completedExercises of ${exercises.length} exercises completed',
          style: const TextStyle(color: paleGold),
        ),
        const SizedBox(height: 20),
        ...List.generate(exercises.length, (index) {
          final exercise = exercises[index];

          return panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        exercise['name'] as String,
                        style: const TextStyle(
                          color: ivory,
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                    ),
                    Checkbox(
                      activeColor: gold,
                      value: exercise['done'] as bool,
                      onChanged: (value) {
                        setState(() {
                          exercise['done'] = value ?? false;
                          completedExercises = exercises
                              .where((e) => e['done'] == true)
                              .length;
                        });
                      },
                    ),
                  ],
                ),
                Text(
                  '${exercise['sets']} sets  •  ${exercise['reps']} reps',
                  style: const TextStyle(color: paleGold),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text(
                      'Weight (kg): ',
                      style: TextStyle(color: Colors.white70),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          final w = exercise['weight'] as double;
                          exercise['weight'] = (w - 2.5).clamp(0.0, 500.0);
                        });
                      },
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Text(
                      '${exercise['weight']}',
                      style: const TextStyle(color: ivory),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          exercise['weight'] =
                              (exercise['weight'] as double) + 2.5;
                        });
                      },
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
        panel(
          child: const Text(
            'Workout tracking is currently stored only while the app is open.',
            style: TextStyle(color: Colors.white54, fontSize: 11),
          ),
        ),
      ],
    );
  }

  Widget progressPage() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'YOUR EVOLUTION',
          style: TextStyle(
            color: ivory,
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),
        panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              heading('Weight history'),
              const Text(
                'Example weight history (kg)',
                style: TextStyle(color: Colors.white54, fontSize: 11),
              ),
              const SizedBox(height: 15),
              SizedBox(
                height: 170,
                width: double.infinity,
                child: CustomPaint(
                  painter: WeightChart(weightHistory),
                ),
              ),
              const Text(
                'Replace example values with your own measurements.',
                style: TextStyle(color: Colors.white54, fontSize: 10),
              ),
            ],
          ),
        ),
        panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              heading("Today's summary"),
              Text('Calories: ${calories.toStringAsFixed(0)} kcal'),
              Text('Protein: ${protein.toStringAsFixed(1)} g'),
              Text('Water: ${water.toStringAsFixed(1)} L'),
              Text('Exercises completed: $completedExercises'),
            ],
          ),
        ),
        panel(
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'BODY COMPOSITION',
                style: TextStyle(
                  color: gold,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'AI body-fat estimation will be added in a future update. It is not available in this prototype.',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget profilePage() {
  return ListView(
    padding: const EdgeInsets.all(20),
    children: [
      const Text(
        'YOUR PROFILE',
        style: TextStyle(
          color: ivory,
          fontSize: 25,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 20),

      panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            heading('Personal information'),

            TextField(
              controller: TextEditingController(text: userName),
              decoration: const InputDecoration(labelText: 'Your name'),
              onChanged: (value) => userName = value,
            ),

            const SizedBox(height: 15),

            _field(ageController, 'Age (years)'),
            _field(heightController, 'Height (cm)'),
            _field(currentWeightController, 'Current weight (kg)'),
            _field(targetWeightController, 'Target weight (kg)'),

            const SizedBox(height: 10),

            const Text('Sex',
                style: TextStyle(color: paleGold)),

            DropdownButtonFormField<String>(
              value: sex,
              dropdownColor: charcoal,
              items: const [
                DropdownMenuItem(
                  value: 'Male',
                  child: Text('Male'),
                ),
                DropdownMenuItem(
                  value: 'Female',
                  child: Text('Female'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    sex = value;
                    calculateNutritionTargets();
                  });
                }
              },
            ),

            const SizedBox(height: 18),

            const Text('Activity level',
                style: TextStyle(color: paleGold)),

            DropdownButtonFormField<String>(
              value: activityLevel,
              dropdownColor: charcoal,
              items: const [
                DropdownMenuItem(
                  value: 'Sedentary',
                  child: Text('Sedentary'),
                ),
                DropdownMenuItem(
                  value: 'Lightly active',
                  child: Text('Lightly active'),
                ),
                DropdownMenuItem(
                  value: 'Moderately active',
                  child: Text('Moderately active'),
                ),
                DropdownMenuItem(
                  value: 'Very active',
                  child: Text('Very active'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    activityLevel = value;
                    calculateNutritionTargets();
                  });
                }
              },
            ),
          ],
        ),
      ),

      panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            heading('Fitness goal'),

            DropdownButtonFormField<String>(
              value: goal,
              dropdownColor: charcoal,
              items: const [
                DropdownMenuItem(
                  value: 'Cutting',
                  child: Text('Cutting'),
                ),
                DropdownMenuItem(
                  value: 'Bulking',
                  child: Text('Bulking'),
                ),
                DropdownMenuItem(
                  value: 'Lean Bulking',
                  child: Text('Lean Bulking'),
                ),
              ],
              onChanged: (value) {
                if (value != null) updateGoal(value);
              },
            ),

            const SizedBox(height: 20),

            const Text(
              'YOUR DAILY NUTRITION TARGETS',
              style: TextStyle(
                color: gold,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),

            const SizedBox(height: 15),

            Text('Calories: ${calorieTarget.toStringAsFixed(0)} kcal'),
            Text('Protein: ${proteinTarget.toStringAsFixed(1)} g'),
            Text('Carbohydrates: ${carbTarget.toStringAsFixed(1)} g'),
            Text('Fat: ${fatTarget.toStringAsFixed(1)} g'),
            Text('Fiber: ${fiberTarget.toStringAsFixed(1)} g'),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final a = int.tryParse(ageController.text);
                  final h = double.tryParse(heightController.text);
                  final w = double.tryParse(currentWeightController.text);
                  final t = double.tryParse(targetWeightController.text);

                  if (a == null || h == null || w == null ||
                      t == null || a < 18 || h <= 0 || w <= 0 || t <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Enter valid adult profile details.',
                        ),
                      ),
                    );
                    return;
                  }

                  setState(() {
                    calculateNutritionTargets();
                  });

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Nutrition targets updated!'),
                    ),
                  );
                },
                child: const Text('SAVE PROFILE & CALCULATE'),
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Targets are estimates based on a standard energy equation. '
              'They are not medical prescriptions. This calculator is intended '
              'for adults and is not suitable for pregnancy or certain medical conditions.',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

  @override
  Widget build(BuildContext context) {
    final pages = [
      homePage(),
      nutritionPage(),
      workoutPage(),
      progressPage(),
      profilePage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'NOVRA',
          style: TextStyle(
            color: gold,
            fontWeight: FontWeight.w900,
            letterSpacing: 5,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                calories = 0;
                protein = 0;
                carbs = 0;
                fat = 0;
                fiber = 0;
                water = 0;
                meals.clear();
                for (final exercise in exercises) {
                  exercise['done'] = false;
                }
                completedExercises = 0;
              });
            },
            icon: const Icon(Icons.refresh, color: paleGold),
            tooltip: 'Reset today',
          ),
        ],
      ),
      body: SafeArea(child: pages[selectedTab]),
      bottomNavigationBar: NavigationBar(
        backgroundColor: charcoal,
        indicatorColor: gold.withAlpha(45),
        selectedIndex: selectedTab,
        onDestinationSelected: (index) {
          setState(() => selectedTab = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: gold),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.restaurant_outlined),
            selectedIcon: Icon(Icons.restaurant, color: gold),
            label: 'Nutrition',
          ),
          NavigationDestination(
            icon: Icon(Icons.fitness_center_outlined),
            selectedIcon: Icon(Icons.fitness_center, color: gold),
            label: 'Workout',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights, color: gold),
            label: 'Progress',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: gold),
            label: 'Profile',
          ),
        ],
      ),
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
                                                                                                                          

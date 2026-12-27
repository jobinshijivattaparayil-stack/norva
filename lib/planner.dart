import 'dart:math';
import 'package:flutter/material.dart';

const _gold = Color(0xFFC5A15B);
const _card = Color(0xFF151518);

class PlanScreen extends StatefulWidget {
  const PlanScreen({
    super.key,
    required this.age,
    required this.height,
    required this.weight,
    required this.male,
    required this.activity,
    required this.eatenCalories,
    required this.eatenProtein,
    this.initialGoal = 'Cut',
  });

  final int age;
  final double height, weight, eatenCalories, eatenProtein;
  final bool male;
  final String activity;
  final String initialGoal;

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  late String goal;

  @override
  void initState() {
    super.initState();
    goal = ['Cut', 'Lean bulk', 'Bulk', 'Maintain'].contains(widget.initialGoal) ? widget.initialGoal : 'Cut';
  }
  bool caution = false;
  String? error;
  Map<String, double>? result;
  List<String> notes = [], steps = [];

  final bodyFat = TextEditingController();
  final target = TextEditingController();
  final weeks = TextEditingController();
  final targetWeight = TextEditingController();
  final neck = TextEditingController();
  final waist = TextEditingController();
  final hip = TextEditingController();

  double? read(TextEditingController c) => double.tryParse(c.text.trim());
  String f(double v, [int d = 0]) => v.toStringAsFixed(d);

  // US Navy tape method (measurements in cm)
  void tape() {
    final n = read(neck), w = read(waist), h = read(hip);
    final male = widget.male;
    final girth = n == null || w == null || (!male && h == null)
        ? 0.0
        : (w + (male ? 0 : h!) - n);
    if (girth <= 0 || widget.height <= 0) {
      setState(() => error = 'Check your tape measurements.');
      return;
    }
    double log10(double v) => log(v) / ln10;
    final a = log10(girth / 2.54), b = log10(widget.height / 2.54);
    final value = male
        ? 86.010 * a - 70.041 * b + 36.76
        : 163.205 * a - 97.684 * b - 78.387;
    setState(() {
      error = null;
      bodyFat.text = f(value, 1);
    });
  }

  void calculate() {
    final male = widget.male, w = widget.weight;
    final bf = read(bodyFat), goalBf = read(target), time = read(weeks);
    final goalKg = read(targetWeight);
    String? problem;
    if (widget.age < 18) problem = 'This planner is for adults only.';
    if (caution) {
      problem = 'Please plan with a doctor or dietitian instead.';
    }
    if (bf != null && (bf < 3 || bf > 60)) problem = 'Check body fat %.';
    if (goalKg != null && (goalKg < 25 || goalKg > 350)) problem = 'Check target weight (25–350 kg).';
    if (time != null && time <= 0) problem = 'Weeks must be greater than zero.';
    if (goal == 'Cut' && goalBf != null) {
      if (goalBf < (male ? 8 : 16)) {
        problem = 'Target is too low. Minimum here is ${male ? 8 : 16}%.';
      } else if (bf != null && goalBf >= bf) {
        problem = 'Target must be below your current body fat.';
      }
    }
    if (problem != null) {
      setState(() {
        error = problem;
        result = null;
      });
      return;
    }

    final bmr = 10 * w + 6.25 * widget.height - 5 * widget.age +
        (male ? 5 : -161);
    final factor = {
          'Sedentary': 1.2,
          'Lightly active': 1.375,
          'Very active': 1.725,
        }[widget.activity] ??
        1.55;
    final tdee = bmr * factor;
    // Use practical bodybuilding ranges rather than pretending one exact
    // calorie or protein number is correct for every person.
    final calorieBand = {
      'Cut': (-0.20, -0.10),       // 10–20% below maintenance
      'Lean bulk': (0.05, 0.08),  // 5–8% above maintenance
      'Bulk': (0.08, 0.15),      // 8–15% above maintenance
      'Maintain': (-0.05, 0.05), // around maintenance
    }[goal] ?? (0.0, 0.0);
    final floor = male ? 1500.0 : 1200.0;
    final caloriesMin = max(tdee * (1 + calorieBand.$1), floor);
    final caloriesMax = max(tdee * (1 + calorieBand.$2), floor);
    final calories = (caloriesMin + caloriesMax) / 2;

    final proteinBand = {
      'Cut': (1.8, 2.4),
      'Lean bulk': (1.6, 2.2),
      'Bulk': (1.6, 2.2),
      'Maintain': (1.6, 2.0),
    }[goal] ?? (1.6, 2.2);
    final proteinMin = w * proteinBand.$1;
    final proteinMax = w * proteinBand.$2;
    final protein = (proteinMin + proteinMax) / 2;

    final fat = max(0.8 * w, 0.25 * calories / 9);
    final carbs = max(0.0, (calories - protein * 4 - fat * 9) / 4);
    final weekly = (calories - tdee) * 7 / 7700;

    notes = [];
    steps = [
      'BMR (Mifflin-St Jeor) = 10×${f(w, 1)} + 6.25×${f(widget.height)} '
          '− 5×${widget.age} ${male ? '+ 5' : '− 161'} = ${f(bmr)} kcal',
      'TDEE = BMR × $factor = ${f(tdee)} kcal',
      'Calorie range for $goal = ${f(calorieBand.$1 * 100)}% to '
          '${f(calorieBand.$2 * 100)}% of maintenance, with a screening '
          'floor of ${f(floor)} kcal = ${f(caloriesMin)}–${f(caloriesMax)} kcal',
      'Protein range = ${f(proteinBand.$1, 1)}–${f(proteinBand.$2, 1)} g/kg '
          '× ${f(w, 1)} kg = ${f(proteinMin)}–${f(proteinMax)} g/day',
      'Fat = the higher of 0.8 g/kg or 25% of midpoint calories = ${f(fat)} g',
      'Carbs = remaining midpoint calories after protein and fat = ${f(carbs)} g',
      'Weekly change estimate at midpoint = daily difference × 7 ÷ 7700 = '
          '${f(weekly, 2)} kg',
    ];

    if (goal == 'Cut' && bf != null && goalBf != null) {
      final lean = w * (1 - bf / 100);
      final goalWeight = lean / (1 - goalBf / 100);
      final loss = w - goalWeight;
      steps.add('Lean mass = ${f(lean, 1)} kg. Target weight = lean ÷ '
          '(1 − ${f(goalBf)}%) = ${f(goalWeight, 1)} kg');
      if (weekly < -0.01) {
        final need = loss / -weekly;
        notes.add('About ${f(need)} weeks (roughly ${f(need * 0.8)} to '
            '${f(need * 1.4)}) to lose ${f(loss, 1)} kg.');
        steps.add('Time = ${f(loss, 1)} kg ÷ ${f(-weekly, 2)} kg per week');
      } else {
        notes.add('No safe deficit at these numbers, so no time estimate.');
      }
      if (time != null && time > 0) {
        final rate = loss / time;
        if (rate > w * 0.01) {
          notes.add('${f(time)} weeks would need ${f(rate, 1)} kg a week. '
              'That is unrealistic and unsafe.');
        }
      }
    } else if (goal == 'Cut') {
      notes.add('Add current and target body fat to estimate a body-fat-based target weight.');
    } else if (goal != 'Maintain') {
      notes.add('Expect about ${f(weekly, 2)} kg gain a week. Some of it may be fat.');
    }
    if (goalKg != null) {
      final delta = goalKg - w;
      if (goal == 'Maintain' || delta == 0) {
        notes.add('Target weight is the same as current weight; use maintenance and monitor trends.');
      } else if ((goal == 'Cut' && delta < 0) || (goal != 'Cut' && delta > 0)) {
        final rate = weekly.abs();
        if (rate > 0.01) {
          final estimate = delta.abs() / rate;
          notes.add('At the estimated rate, reaching ${f(goalKg, 1)} kg may take about ${f(estimate)} weeks. This is only a rough estimate; reassess using actual 2–3 week trends.');
          if (time != null && time > 0 && estimate > time) notes.add('Your selected timeline is shorter than this estimate. Avoid forcing a faster rate.');
        }
      } else {
        notes.add('The entered target weight does not match the direction of the selected goal.');
      }
    }

    setState(() {
      error = null;
      result = {
        'calories': calories,
        'caloriesMin': caloriesMin,
        'caloriesMax': caloriesMax,
        'protein': protein,
        'proteinMin': proteinMin,
        'proteinMax': proteinMax,
        'carbs': carbs,
        'fat': fat,
        'fiber': calories / 1000 * 14,
        'tdee': tdee,
        'goalCode': ['Cut', 'Lean bulk', 'Bulk', 'Maintain'].indexOf(goal).toDouble(),
      };
    });
  }

  Widget box(String title, List<Widget> children) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _gold.withAlpha(90)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: const TextStyle(color: _gold, fontSize: 16)),
            const SizedBox(height: 10),
            ...children,
          ],
        ),
      );

  Widget input(String label, TextEditingController c) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: TextField(
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
              labelText: label, border: const OutlineInputBorder()),
        ),
      );

  Widget ring(String name, double eaten, double goalValue, Color color) =>
      Column(children: [
        SizedBox(
          width: 110,
          height: 110,
          child: Stack(fit: StackFit.expand, children: [
            CircularProgressIndicator(
              value: (eaten / goalValue).clamp(0.0, 1.0).toDouble(),
              strokeWidth: 10,
              color: color,
              backgroundColor: color.withAlpha(60),
            ),
            Center(child: Text('${f(eaten)}\n/ ${f(goalValue)}',
                textAlign: TextAlign.center)),
          ]),
        ),
        const SizedBox(height: 8),
        Text(name),
      ]);

  @override
  Widget build(BuildContext context) {
    final r = result;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text('My plan')),
      body: ListView(padding: const EdgeInsets.all(12), children: [
        box('Goal', [
          SegmentedButton<String>(
            showSelectedIcon: false,
            segments: [
              for (final g in ['Cut', 'Lean bulk', 'Bulk', 'Maintain'])
                ButtonSegment(value: g, label: Text(g)),
            ],
            selected: {goal},
            onSelectionChanged: (s) => setState(() {
              goal = s.first;
              result = null;
            }),
          ),
          const SizedBox(height: 12),
          input('Body fat % now', bodyFat),
          if (goal == 'Cut') input('Target body fat % (optional)', target),
          input('Target weight (optional, kg)', targetWeight),
          input('Timeline (optional, weeks)', weeks),
          ExpansionTile(
            title: const Text('Estimate body fat with a tape'),
            children: [
              input('Neck (cm)', neck),
              input('Waist at navel (cm)', waist),
              if (!widget.male) input('Hip (cm)', hip),
              OutlinedButton(onPressed: tape, child: const Text('ESTIMATE')),
              const Text('A rough estimate, not a scan.'),
            ],
          ),
          CheckboxListTile(
            value: caution,
            title: const Text(
              'Pregnant, breastfeeding, past eating disorder or a '
              'medical condition',
              style: TextStyle(fontSize: 12),
            ),
            onChanged: (v) => setState(() {
              caution = v ?? false;
              result = null;
            }),
          ),
          if (error != null)
            Text(error!, style: const TextStyle(color: Colors.orangeAccent)),
          ElevatedButton(
              onPressed: calculate, child: const Text('CALCULATE MY PLAN')),
        ]),
        if (r != null) ...[
          box('Daily targets', [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ring('Calories', widget.eatenCalories, r['calories']!,
                    Colors.redAccent),
                ring('Protein (g)', widget.eatenProtein, r['protein']!,
                    Colors.lightGreenAccent),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Calorie target range: ${f(r['caloriesMin']!)}–'
              '${f(r['caloriesMax']!)} kcal/day',
              textAlign: TextAlign.center,
              style: const TextStyle(color: _gold, fontWeight: FontWeight.bold),
            ),
            Text(
              'Protein target range: ${f(r['proteinMin']!)}–'
              '${f(r['proteinMax']!)} g/day',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.lightGreenAccent,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text('Maintenance ${f(r['tdee']!)} kcal • Carbs ${f(r['carbs']!)} g • '
                'Fat ${f(r['fat']!)} g • Fiber ${f(r['fiber']!)} g'),
            for (final n in notes)
              Padding(padding: const EdgeInsets.only(top: 8), child: Text(n)),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, r),
              child: const Text('USE THESE TARGETS'),
            ),
          ]),
          box('How this was calculated', [
            for (final s in steps)
              Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(s)),
            const Text(
              'These are starting estimates, not exact requirements. '
              'Use the range, monitor your 2–3 week average weight trend, '
              'training performance and recovery, then adjust gradually. '
              'The calorie floor is only a screening safeguard, not a guarantee '
              'that a target is appropriate for you.',
              style: TextStyle(color: Colors.white54, fontSize: 11),
            ),
          ]),
        ],
      ]),
    );
  }
}

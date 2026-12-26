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
  });

  final int age;
  final double height, weight, eatenCalories, eatenProtein;
  final bool male;
  final String activity;

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  String goal = 'Cut';
  bool caution = false;
  String? error;
  Map<String, double>? result;
  List<String> notes = [], steps = [];

  final bodyFat = TextEditingController();
  final target = TextEditingController();
  final weeks = TextEditingController();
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
    String? problem;
    if (widget.age < 18) problem = 'This planner is for adults only.';
    if (caution) {
      problem = 'Please plan with a doctor or dietitian instead.';
    }
    if (bf != null && (bf < 3 || bf > 60)) problem = 'Check body fat %.';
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
    final change = {'Cut': -0.20, 'Lean bulk': 0.07, 'Bulk': 0.15}[goal] ?? 0.0;
    final floor = male ? 1500.0 : 1200.0;
    final calories = max(tdee * (1 + change), floor);
    final perKg = {'Cut': 2.2, 'Maintain': 1.6}[goal] ?? 1.8;
    final protein = w * perKg;
    final fat = max(0.8 * w, 0.25 * calories / 9);
    final carbs = max(0.0, (calories - protein * 4 - fat * 9) / 4);
    final weekly = (calories - tdee) * 7 / 7700;

    notes = [];
    steps = [
      'BMR (Mifflin-St Jeor) = 10×${f(w, 1)} + 6.25×${f(widget.height)} '
          '− 5×${widget.age} ${male ? '+ 5' : '− 161'} = ${f(bmr)} kcal',
      'TDEE = BMR × $factor = ${f(tdee)} kcal',
      'Calories for $goal = TDEE ${f(change * 100)}% = ${f(calories)} kcal '
          '(never below ${f(floor)})',
      'Daily difference = ${f(calories - tdee)} kcal',
      'Protein = $perKg g × ${f(w, 1)} kg = ${f(protein)} g',
      'Fat = the higher of 0.8 g/kg or 25% of calories = ${f(fat)} g',
      'Carbs = remaining calories ÷ 4 = ${f(carbs)} g',
      'Weekly change = daily difference × 7 ÷ 7700 = ${f(weekly, 2)} kg',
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
      notes.add('Add current and target body fat to see the time needed.');
    } else if (goal != 'Maintain') {
      notes.add('Expect about ${f(weekly, 2)} kg gain a week. '
          'Some of it may be fat.');
    }

    setState(() {
      error = null;
      result = {
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
        'fiber': calories / 1000 * 14,
        'tdee': tdee,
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
          if (goal == 'Cut') input('Target body fat %', target),
          if (goal == 'Cut') input('Weeks you have (optional)', weeks),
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
            Text('TDEE ${f(r['tdee']!)} kcal • Carbs ${f(r['carbs']!)} g • '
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
              'Estimates only, not medical advice. Real needs can differ, so '
              'adjust using your 2 to 3 week weight trend.',
              style: TextStyle(color: Colors.white54, fontSize: 11),
            ),
          ]),
        ],
      ]),
    );
  }
}

import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _gold = Color(0xFFC5A15B);
const _factors = {
  'Sedentary': 1.2,
  'Lightly active': 1.375,
  'Moderately active': 1.55,
  'Very active': 1.725,
};
const _refs = [
  'Mifflin et al., 1990, Am J Clin Nutr: BMR equation.',
  'Thomas, Erdman and Burke, 2016, J Acad Nutr Diet: athlete energy and protein.',
  'Jäger et al., 2017, J Int Soc Sports Nutr: protein and meal spread.',
  'Morton et al., 2018, Br J Sports Med: protein and muscle gain.',
  'Helms, Aragon and Fitschen, 2014, J Int Soc Sports Nutr: cutting.',
  'Iraki et al., 2019, Sports: bulking surplus and gain rates.',
  'Hall, 2008, Int J Obes: limits of the 7,700 kcal per kg rule.',
  'Institute of Medicine, 2005: fibre 14 g per 1,000 kcal.',
  'Kreider et al., 2017, J Int Soc Sports Nutr: creatine.',
];

// [minimum, target, maximum] grams of leucine a day (planning figures)
List<double> leucineRange(double weight, String goal) {
  final g = goal.toLowerCase();
  final perKg = g.startsWith('cut')
      ? 0.14
      : g.startsWith('maint')
          ? 0.11
          : 0.125;
  return [weight * 0.08, weight * perKg, weight * 0.155];
}

// A wheel showing minimum, target and maximum, with what you have eaten
Widget rangeWheel(String name, double eaten, double low, double target,
        double high, Color color) {
  String g(double v) => high < 20 ? v.toStringAsFixed(1) : '${v.round()}';
  return Column(children: [
      SizedBox(
        width: 130,
        height: 130,
        child: CustomPaint(
          painter: _RangePainter(eaten, low, target, high, color),
          child: Center(
            child: Text('${g(eaten)}\neaten',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18)),
          ),
        ),
      ),
      const SizedBox(height: 6),
      Text(name, style: TextStyle(color: color)),
      Text('${g(low)} - ${g(target)} - ${g(high)}',
          style: const TextStyle(fontSize: 12)),
    ]);
}

class _RangePainter extends CustomPainter {
  _RangePainter(this.eaten, this.low, this.target, this.high, this.color);
  final double eaten, low, target, high;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final area = (Offset.zero & size).deflate(8);
    final full = high * 1.15;
    double angle(double v) => (v / full).clamp(0.0, 1.0).toDouble() * 2 * pi;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12;
    canvas.drawArc(area, 0, 2 * pi, false, line..color = Colors.white12);
    canvas.drawArc(area, -pi / 2 + angle(low), angle(high) - angle(low), false,
        line..color = color.withAlpha(100));
    canvas.drawArc(area, -pi / 2 + angle(target) - 0.03, 0.06, false,
        line..color = Colors.white);
    canvas.drawArc(
        area,
        -pi / 2,
        angle(eaten),
        false,
        line
          ..color = color
          ..strokeWidth = 5);
  }

  @override
  bool shouldRepaint(_RangePainter old) => true;
}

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
    this.initialGoal,
  });

  final Object? initialGoal;

  final int age;
  final double height, weight, eatenCalories, eatenProtein;
  final bool male;
  final String activity;

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  String goal = 'Cut', experience = 'Intermediate';
  int meals = 4, days = 4;
  bool bigger = false, pregnant = false, disorder = false, medical = false;
  bool show = false;
  Map<String, List<dynamic>> history = {};
  Map<String, dynamic>? track;
  double? profileTarget;
  DateTime month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime? date;
  final bodyFat = TextEditingController();
  final target = TextEditingController();
  final neck = TextEditingController();
  final waist = TextEditingController();
  final hip = TextEditingController();

  @override
  void initState() {
    super.initState();
    applyStartGoal();
    restore();
  }

  void applyStartGoal() {
    final start = '${widget.initialGoal}'.toLowerCase();
    if (start.contains('lean')) {
      goal = 'Lean bulk';
    } else if (start.contains('bulk')) {
      goal = 'Bulk';
    } else if (start.contains('maint')) {
      goal = 'Maintenance';
    } else if (start.contains('cut')) {
      goal = 'Cut';
    }
  }

  Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      for (final k in prefs.getKeys()) {
        if (k.startsWith('novra_meals_')) {
          history[k.substring(12)] =
              jsonDecode(prefs.getString(k)!) as List<dynamic>;
        }
      }
      final profile = prefs.getString('novra_profile');
      if (profile != null) {
        profileTarget = (jsonDecode(profile)['target'] as num?)?.toDouble();
      }
      final saved = prefs.getString('novra_plan_track');
      if (saved != null) track = jsonDecode(saved) as Map<String, dynamic>;
    });
    final text = prefs.getString('novra_plan_v2');
    if (text == null) return;
    final d = jsonDecode(text) as Map<String, dynamic>;
    setState(() {
      goal = d['goal'] as String;
      experience = d['experience'] as String;
      meals = d['meals'] as int;
      days = d['days'] as int;
      bigger = d['bigger'] as bool;
      pregnant = d['pregnant'] as bool;
      disorder = d['disorder'] as bool;
      medical = d['medical'] as bool;
      show = d['show'] as bool;
      date = DateTime.tryParse(d['date'] as String);
      bodyFat.text = d['bodyFat'] as String;
      target.text = d['target'] as String;
      applyStartGoal();
    });
  }

  Future<void> save() async {
    final data = jsonEncode({
      'goal': goal,
      'experience': experience,
      'meals': meals,
      'days': days,
      'bigger': bigger,
      'pregnant': pregnant,
      'disorder': disorder,
      'medical': medical,
      'show': show,
      'date': date?.toIso8601String() ?? '',
      'bodyFat': bodyFat.text,
      'target': target.text,
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('novra_plan_v2', data);
  }

  void change(VoidCallback update) {
    setState(update);
    save();
  }

  double? read(TextEditingController c) => double.tryParse(c.text.trim());
  String f(double v, [int d = 0]) => v.toStringAsFixed(d);

  // US Navy tape method (cm)
  void tape() {
    final n = read(neck), w = read(waist), h = widget.male ? 0.0 : read(hip);
    if (n == null || w == null || h == null || w + h <= n) return;
    final a = log((w + h - n) / 2.54) / ln10;
    final b = log(widget.height / 2.54) / ln10;
    final value = widget.male
        ? 86.010 * a - 70.041 * b + 36.76
        : 163.205 * a - 97.684 * b - 78.387;
    change(() => bodyFat.text = f(value, 1));
  }

  Widget box(String title, Color color, List<Widget> children) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF151518),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withAlpha(150), width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title,
                style: TextStyle(
                    color: color, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ...children,
          ],
        ),
      );

  Widget row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Text(label),
          const SizedBox(width: 12),
          Expanded(child: Text(value, textAlign: TextAlign.end)),
        ]),
      );

  Widget note(String text) => Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 4),
        child: Text(text,
            style: const TextStyle(color: Colors.white60, fontSize: 12)),
      );

  Widget input(String label, TextEditingController c) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => change(() {}),
          decoration: InputDecoration(
              labelText: label, border: const OutlineInputBorder()),
        ),
      );

  Widget pick<T>(String label, T value, List<T> items, void Function(T) set) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: InputDecorator(
          decoration: InputDecoration(
              labelText: label, border: const OutlineInputBorder()),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              isExpanded: true,
              isDense: true,
              items: items
                  .map((i) => DropdownMenuItem<T>(value: i, child: Text('$i')))
                  .toList(),
              onChanged: (v) {
                if (v != null) change(() => set(v));
              },
            ),
          ),
        ),
      );

  Widget check(String label, bool value, void Function(bool) set) =>
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        value: value,
        title: Text(label, style: const TextStyle(fontSize: 13)),
        onChanged: (v) => change(() => set(v ?? false)),
      );

  String key(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  double total(List<dynamic> foods, String name) => foods.fold(
      0.0, (sum, item) => sum + ((item[name] as num?)?.toDouble() ?? 0));

  bool inRange(List<dynamic> foods) {
    final c = total(foods, 'calories');
    return c >= (track!['calLow'] as num) && c <= (track!['calHigh'] as num);
  }

  bool proteinMet(List<dynamic> foods) =>
      total(foods, 'protein').round() >= (track!['proMin'] as num);

  Future<void> saveTrack(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('novra_plan_track', jsonEncode(data));
    if (mounted) setState(() => track = data);
  }

  void showDay(DateTime day) {
    final foods = history[key(day)] ?? [];
    showModalBottomSheet(
      context: context,
      builder: (_) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(20),
        children: [
          Text('${day.day}/${day.month}/${day.year}',
              style: const TextStyle(color: _gold, fontSize: 20)),
          Text('${f(total(foods, 'calories'))} kcal, '
              '${f(total(foods, 'protein'))} g protein, '
              '${f(total(foods, 'leucine'), 1)} g leucine'),
          if (foods.isEmpty) note('No food saved for this day.'),
          for (final item in foods)
            row('${item['name']}',
                '${f((item['calories'] as num?)?.toDouble() ?? 0)} kcal, '
                    '${f((item['protein'] as num?)?.toDouble() ?? 0)} g'),
        ],
      ),
    );
  }

  Widget calendar() {
    final today = DateUtils.dateOnly(DateTime.now());
    final start = DateTime.tryParse('${track?['start']}');
    var logged = 0, calorieDays = 0, proteinDays = 0;
    if (start != null) {
      for (final entry in history.entries) {
        final d = DateTime.tryParse(entry.key);
        if (d == null || entry.value.isEmpty) continue;
        if (d.isBefore(start) || !d.isBefore(today)) continue;
        logged++;
        if (inRange(entry.value)) calorieDays++;
        if (proteinMet(entry.value)) proteinDays++;
      }
    }

    Widget cell(int number) {
      final day = DateTime(month.year, month.month, number);
      final foods = history[key(day)] ?? [];
      var color = foods.isEmpty ? Colors.white10 : Colors.white30;
      if (foods.isNotEmpty &&
          start != null &&
          !day.isBefore(start) &&
          day.isBefore(today)) {
        final hits =
            (inRange(foods) ? 1 : 0) + (proteinMet(foods) ? 1 : 0);
        color = [Colors.red, Colors.orange, Colors.green][hits];
      }
      return GestureDetector(
        onTap: day.isAfter(today) ? null : () => showDay(day),
        child: Container(
          margin: const EdgeInsets.all(3),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: day == today ? Border.all(color: _gold, width: 2) : null,
          ),
          child: Text('$number'),
        ),
      );
    }

    void move(int by) =>
        setState(() => month = DateTime(month.year, month.month + by));

    return box('My days', _gold, [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        IconButton(
            onPressed: () => move(-1), icon: const Icon(Icons.chevron_left)),
        Text('${month.month}/${month.year}'),
        IconButton(
            onPressed: () => move(1), icon: const Icon(Icons.chevron_right)),
      ]),
      GridView.count(
        crossAxisCount: 7,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          for (final d in ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
            Center(child: Text(d)),
          for (var i = 1; i < month.weekday; i++) const SizedBox(),
          for (var i = 1;
              i <= DateUtils.getDaysInMonth(month.year, month.month);
              i++)
            cell(i),
        ],
      ),
      if (start == null)
        note('Tap USE THESE TARGETS below to start tracking your plan.')
      else ...[
        row('Days logged since ${start.day}/${start.month}', '$logged'),
        row('Within calorie range', '$calorieDays'),
        row('Protein minimum reached', '$proteinDays'),
        note('Green: both met. Orange: one. Red: neither. Eating below the '
            'calorie minimum does not count. Today counts once it ends.'),
        TextButton(
          onPressed: () => saveTrack({...track!, 'start': key(today)}),
          child: const Text('RESTART FROM TODAY'),
        ),
      ],
      note('Tap any day to see what you ate.'),
    ]);
  }

  List<Widget> results() {
    final male = widget.male, w = widget.weight;
    final cut = goal == 'Cut';
    final bf = read(bodyFat), goalBf = cut ? read(target) : null;
    final lowest = male ? 8 : 16;

    String? problem;
    if (widget.age < 18) {
      problem = 'This planner is for adults only.';
    } else if (pregnant || disorder || medical) {
      problem = 'Please plan this with a doctor or dietitian instead.';
    } else if (bf != null && (bf < 3 || bf > 60)) {
      problem = 'Check your body fat %.';
    } else if (goalBf != null && goalBf < lowest) {
      problem = 'The lowest target this planner allows is $lowest%.';
    } else if (goalBf != null && bf != null && goalBf >= bf) {
      problem = 'Your target must be below your current body fat.';
    }
    if (problem != null) {
      return [box('Check these', Colors.orangeAccent, [Text(problem)])];
    }

    final bmr = 10 * w + 6.25 * widget.height - 5 * widget.age +
        (male ? 5 : -161);
    final factor = _factors[widget.activity] ?? 1.55;
    final tdee = bmr * factor;
    final large = bigger && (bf == null || bf >= (male ? 15 : 23));
    final percent = {
          'Cut': large ? -0.20 : -0.15,
          'Lean bulk': 0.08,
          'Bulk': 0.15,
        }[goal] ??
        0.0;
    final floor = male ? 1500.0 : 1200.0;
    final calories = (max(tdee * (1 + percent), floor) / 10).round() * 10.0;
    final difference = calories - tdee;
    final actual = difference / tdee * 100;
    final weekly = difference * 7 / 7700;
    final perKg = cut
        ? [1.8, 2.0, 2.4]
        : goal == 'Maintenance'
            ? [1.4, 1.6, 2.0]
            : [1.6, 1.8, 2.2];
    final protein = (w * perKg[1]).roundToDouble();
    final fat = max(0.8 * w, 0.25 * calories / 9).roundToDouble();
    final carbs =
        max(0.0, (calories - protein * 4 - fat * 9) / 4).roundToDouble();
    final fibre = (calories / 1000 * 14).roundToDouble();
    final lowBy = {'Cut': 0.75, 'Lean bulk': 1.05, 'Bulk': 1.10}[goal] ?? 0.95;
    final highBy = {'Cut': 0.90, 'Lean bulk': 1.10, 'Bulk': 1.20}[goal] ?? 1.05;
    final calLow =
        min(calories, (max(tdee * lowBy, floor) / 10).round() * 10.0);
    final calHigh = max(calories, (tdee * highBy / 10).round() * 10.0);
    final proMin = (w * perKg[0]).roundToDouble();
    final proMax = (w * perKg[2]).roundToDouble();

    final warnings = <String>[];
    var planWeight = profileTarget;
    final lr = leucineRange(w, goal);
    final goalRows = <Widget>[];
    if (days < 2) warnings.add('Lift at least 2 days a week to keep muscle.');
    if (cut && weekly > -0.01) {
      warnings.add('There is no safe calorie deficit at these numbers.');
    }
    if (bf != null && goalBf != null) {
      final lean = w * (1 - bf / 100);
      final goalWeight = lean / (1 - goalBf / 100);
      final loss = w - goalWeight;
      planWeight = goalWeight;
      goalRows.addAll([
        row('Fat-free mass', '${f(lean, 1)} kg'),
        row('Target weight', '${f(goalWeight, 1)} kg'),
        row('Change needed', '-${f(loss, 1)} kg'),
      ]);
      final base = weekly < -0.01 ? loss / -weekly : null;
      if (base != null) {
        goalRows.add(row('Estimated time',
            'about ${f(base * 1.15)} weeks (${f(base * 0.9)} to ${f(base * 1.6)})'));
      }
      final weeks = date == null
          ? 0.0
          : date!.difference(DateUtils.dateOnly(DateTime.now())).inDays / 7;
      if (weeks > 0) {
        final need = loss / weeks;
        final daily = need * 1100;
        goalRows.addAll([
          row('Needed per week', '-${f(need, 1)} kg'),
          row('Needed per day', '-${f(daily)} kcal (rough)'),
        ]);
        if (need > w * 0.01) {
          warnings.add('Losing ${f(need, 1)} kg a week (${f(need / w * 100, 1)}% '
              'of body weight) is over the 1% limit. This date is unrealistic.');
        }
        if (daily > tdee * 0.25) {
          warnings.add('That date needs about ${f(daily)} kcal less a day, over '
              '25% of maintenance. Not recommended.');
        }
        if (base != null && base * 1.15 > weeks) {
          warnings.add('At your calorie target it takes about ${f(base * 1.15)} '
              'weeks, longer than the ${f(weeks)} you have.');
        }
      }
      goalRows.add(note('Assumes you keep your lean mass. The time allows for '
          'progress slowing. It is an estimate, not a promise.'));
    } else if (cut) {
      goalRows.add(note('Add your current and target body fat to see the time.'));
    } else if (goal != 'Maintenance') {
      goalRows.add(note('Aim to gain about 0.25 to 0.5% of body weight a week, '
          'slower if you are advanced. Some of it may be fat.'));
    }

    final low = min(weekly * 0.7, weekly * 1.3);
    final high = max(weekly * 0.7, weekly * 1.3);
    final steps = [
      'BMR = 10 × ${f(w, 1)} + 6.25 × ${f(widget.height)} − 5 × ${widget.age} '
          '${male ? '+ 5' : '− 161'} = ${f(bmr)} kcal (Mifflin-St Jeor)',
      'TDEE = BMR × $factor = ${f(tdee)} kcal',
      'Calories = TDEE ${f(actual, 1)}% = ${f(calories)} kcal '
          '(never below ${f(floor)})',
      'Protein = ${perKg[1]} g × ${f(w, 1)} kg = ${f(protein)} g',
      'Fat = higher of 0.8 g/kg or 25% of calories = ${f(fat)} g',
      'Carbs = remaining calories ÷ 4 = ${f(carbs)} g',
      'Weekly change = ${f(difference)} × 7 ÷ 7700 = ${f(weekly, 2)} kg',
      'Real needs can differ by 10% or more. General information, not '
          'medical advice.',
    ];

    return [
      if (warnings.isNotEmpty)
        box('Check these', Colors.orangeAccent, [
          for (final text in warnings)
            Padding(
                padding: const EdgeInsets.only(bottom: 10), child: Text(text)),
        ]),
      box('Energy', Colors.greenAccent, [
        row('BMR', '${f(bmr)} kcal'),
        row('TDEE', '${f(tdee)} kcal'),
        row('Target calories', '${f(calories)} kcal'),
        row('Versus maintenance', '${f(actual, 1)}%'),
        row('Estimated change', '${f(low, 1)} to ${f(high, 1)} kg a week'),
        note('Adjust using your 2 to 3 week weight trend.'),
      ]),
      if (goalRows.isNotEmpty)
        box(cut ? 'Body-fat goal' : 'Progress', Colors.lightBlueAccent,
            goalRows),
      box('Protein', Colors.purpleAccent, [
        row('Minimum', '${f(w * perKg[0])} g (${perKg[0]} g/kg)'),
        row('Recommended', '${f(protein)} g (${perKg[1]} g/kg)'),
        row('Upper target', '${f(w * perKg[2])} g (${perKg[2]} g/kg)'),
        note('About ${f(protein / meals)} g in each of $meals meals.'),
      ]),
      box('Leucine', Colors.amber, [
        row('Daily range', '${f(lr[0], 1)} to ${f(lr[2], 1)} g'),
        row('Target', '${f(lr[1], 1)} g'),
        note('About ${f(lr[1] / meals, 1)} g in each of $meals meals. Aim for '
            '2 to 3 g in a meal.'),
        for (final g in ['Cut', 'Lean bulk', 'Bulk', 'Maintenance'])
          row(
              g,
              '${f(leucineRange(w, g)[1], 1)} g now'
              '${planWeight == null ? '' : ', ${f(leucineRange(planWeight, g)[1], 1)} g at ${f(planWeight, 1)} kg'}'),
        note('Practical figures, not an official requirement. Enough '
            'high-quality protein usually covers it without supplements.'),
      ]),
      box('Daily macros', _gold, [
        Wrap(alignment: WrapAlignment.spaceEvenly, spacing: 16, children: [
          rangeWheel('Calories', widget.eatenCalories, calLow, calories,
              calHigh, Colors.redAccent),
          rangeWheel('Protein (g)', widget.eatenProtein, proMin, protein,
              proMax, Colors.lightGreen),
          rangeWheel(
              'Leucine (g)',
              total(history[key(DateTime.now())] ?? [], 'leucine'),
              lr[0],
              lr[1],
              lr[2],
              Colors.amber),
        ]),
        note('Each wheel reads minimum - target - maximum.'),
        row('Protein', '${f(protein)} g'),
        row('Carbohydrate', '${f(carbs)} g'),
        row('Fat', '${f(fat)} g'),
        row('Fibre', '${f(fibre)} g'),
        note('Optional: creatine monohydrate, 3 to 5 g a day.'),
        ElevatedButton(
          onPressed: () async {
            await saveTrack({
              'start': track?['start'] ?? key(DateTime.now()),
              'calLow': calLow,
              'calHigh': calHigh,
              'proMin': proMin,
            });
            if (!mounted) return;
            Navigator.pop(context, <String, double>{
            'goalCode': ['Cut', 'Lean bulk', 'Bulk', 'Maintenance']
                .indexOf(goal)
                .toDouble(),
            'calories': calories,
            'protein': protein,
            'carbs': carbs,
            'fat': fat,
            'fiber': fibre,
            });
          },
          child: const Text('USE THESE TARGETS'),
        ),
      ]),
      box('How this was worked out', Colors.white70, [
        ExpansionTile(
          title: const Text('Show the steps'),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [for (final s in steps) note(s)],
        ),
        ExpansionTile(
          title: const Text('References'),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [for (final r in _refs) note(r)],
        ),
      ]),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final d = date;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text('My plan')),
      body: ListView(padding: const EdgeInsets.all(12), children: [
        calendar(),
        box('Your plan', _gold, [
          note('From your Profile: ${widget.age} years, '
              '${widget.male ? 'male' : 'female'}, ${f(widget.height)} cm, '
              '${f(widget.weight, 1)} kg, ${widget.activity}.'),
          const SizedBox(height: 8),
          pick('Goal', goal, ['Cut', 'Lean bulk', 'Bulk', 'Maintenance'],
              (v) => goal = v),
          pick('Training experience', experience,
              ['Beginner', 'Intermediate', 'Advanced'], (v) => experience = v),
          pick('Lifting days a week', days, [0, 1, 2, 3, 4, 5, 6],
              (v) => days = v),
          pick('Meals a day', meals, [2, 3, 4, 5, 6], (v) => meals = v),
          input('Body fat % (optional)', bodyFat),
          ExpansionTile(
            title: const Text('Estimate body fat with a tape'),
            children: [
              input('Neck (cm)', neck),
              input('Waist at navel (cm)', waist),
              if (!widget.male) input('Hip (cm)', hip),
              OutlinedButton(onPressed: tape, child: const Text('ESTIMATE')),
              note('A rough estimate, not a scan.'),
            ],
          ),
          if (goal == 'Cut') input('Target body fat % (optional)', target),
          if (goal == 'Cut')
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Target date (optional)'),
              subtitle:
                  Text(d == null ? 'Not set' : '${d.day}/${d.month}/${d.year}'),
              trailing: const Icon(Icons.calendar_today, color: _gold),
              onTap: () async {
                final today = DateUtils.dateOnly(DateTime.now());
                final picked = await showDatePicker(
                  context: context,
                  firstDate: today,
                  lastDate: today.add(const Duration(days: 730)),
                );
                if (picked != null && mounted) change(() => date = picked);
              },
            ),
          if (goal == 'Cut')
            check('Allow a larger deficit when it is safe', bigger,
                (v) => bigger = v),
          check('I am pregnant or breastfeeding', pregnant,
              (v) => pregnant = v),
          check('I have a history of an eating disorder', disorder,
              (v) => disorder = v),
          check('I have a medical condition, such as diabetes or kidney disease',
              medical, (v) => medical = v),
          ElevatedButton(
            onPressed: () => change(() => show = true),
            child: const Text('CALCULATE MY PLAN'),
          ),
        ]),
        if (show) ...results(),
      ]),
    );
  }
}

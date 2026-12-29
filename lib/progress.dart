import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'gold_ui.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key, required this.initialWeight, required this.calorieTarget, required this.proteinTarget, required this.todaySteps, this.onWeightChanged});
  final double initialWeight;
  final double calorieTarget;
  final double proteinTarget;
  final int todaySteps;
  final ValueChanged<double>? onWeightChanged;
  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  SharedPreferences? _prefs;
  final TextEditingController _weightController = TextEditingController();
  List<Map<String, dynamic>> weights = [];
  Map<String, bool> attendance = {};
  Map<String, double> caloriesByDay = {};
  Map<String, double> proteinByDay = {};
  Map<String, int> stepsByDay = {};
  String period = 'Monthly';
  bool loading = true;

  @override
  void dispose() { _weightController.dispose(); super.dispose(); }

  @override
  void initState() { super.initState(); _loadData(); }

  String _key(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _loadData() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString('novra_progress_v1');
    if (raw != null) {
      final d = jsonDecode(raw) as Map<String, dynamic>;
      weights = (d['weights'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    final attendanceRaw = p.getString('novra_workout_attendance_v1');
    if (attendanceRaw != null) {
      final d = jsonDecode(attendanceRaw) as Map<String, dynamic>;
      attendance = d.map((k, v) => MapEntry(k, v == true));
    }
    for (final key in p.getKeys()) {
      if (key.startsWith('novra_meals_')) {
        final date = key.substring('novra_meals_'.length);
        try {
          final meals = jsonDecode(p.getString(key) ?? '[]') as List;
          double c = 0, pr = 0;
          for (final item in meals) {
            final meal = Map<String, dynamic>.from(item as Map);
            c += (meal['calories'] as num?)?.toDouble() ?? 0;
            pr += (meal['protein'] as num?)?.toDouble() ?? 0;
          }
          if (meals.isNotEmpty) {
            caloriesByDay[date] = c;
            proteinByDay[date] = pr;
          }
        } catch (_) {}
      } else if (key.startsWith('novra_steps_') && key != 'novra_steps_last_raw') {
        final date = key.substring('novra_steps_'.length);
        stepsByDay[date] = p.getInt(key) ?? 0;
      }
    }
    weights.sort((a, b) => a['date'].toString().compareTo(b['date'].toString()));
    if (weights.isEmpty) weights.add({'date': _key(DateTime.now()), 'weight': widget.initialWeight});
    if (!mounted) return;
    setState(() { _prefs = p; loading = false; });
  }


  Future<void> _saveWeight() async {
    final value = double.tryParse(_weightController.text.trim());
    if (value == null || value < 25 || value > 350) return;
    final date = _key(DateTime.now());
    weights.removeWhere((e) => e['date'] == date);
    weights.add({'date': date, 'weight': value});
    weights.sort((a, b) => a['date'].toString().compareTo(b['date'].toString()));
    await _prefs?.setString('novra_progress_v1', jsonEncode({'weights': weights}));
    _weightController.clear();
    widget.onWeightChanged?.call(value);
    if (mounted) setState(() {});
  }

  List<Map<String, dynamic>> get _visibleWeights {
    final now = DateTime.now();
    final days = period == 'Weekly' ? 7 : period == 'Monthly' ? 30 : 999999;
    return weights.where((e) { final d = DateTime.tryParse(e['date'].toString()); return d != null && now.difference(d).inDays <= days; }).toList();
  }

  int _countInPeriod(Iterable<String> dates) {
    final now = DateTime.now();
    final days = period == 'Weekly' ? 7 : period == 'Monthly' ? 30 : 999999;
    return dates.where((date) { final d = DateTime.tryParse(date); return d != null && now.difference(d).inDays <= days && !d.isAfter(now); }).length;
  }

  Future<void> _logWeight() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text("Log today's weight"),
        content: TextField(
            controller: _weightController,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(suffixText: 'kg')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('CANCEL')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('SAVE')),
        ],
      ),
    );
    if (ok == true) await _saveWeight();
  }

  Widget _info(IconData icon, String label, String value) => Expanded(
        child: Row(children: [
          Icon(icon, color: kSilver, size: 28),
          const SizedBox(width: 8),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: kMuted),
              Text(value, style: kBig),
            ]),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator(color: kSilver));
    final shown = _visibleWeights;
    final latest = weights.isEmpty ? widget.initialWeight : (weights.last['weight'] as num).toDouble();
    final change = latest - (shown.isEmpty ? latest : (shown.first['weight'] as num).toDouble());
    int count(Map<String, double> m, bool Function(double) test) =>
        _countInPeriod(m.entries.where((e) => test(e.value)).map((e) => e.key));
    final steps = [for (final e in stepsByDay.entries) if (_countInPeriod([e.key]) == 1) e.value];
    final avgSteps = steps.isEmpty ? 0 : (steps.reduce((a, b) => a + b) / steps.length).round();
    const names = {'Weekly': 'Last 7 Days', 'Monthly': 'Last 4 Weeks', 'Overall': 'All Time'};

    return ListView(padding: const EdgeInsets.all(14), children: [
      const Row(children: [
        Icon(Icons.bar_chart, color: kSilver, size: 64),
        SizedBox(width: 16),
        Expanded(
          child: Text.rich(TextSpan(
              style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900),
              children: [
                TextSpan(text: 'YOUR\n'),
                TextSpan(text: 'EVOLUTION\n', style: TextStyle(color: kSilver, fontSize: 34, fontStyle: FontStyle.italic)),
                TextSpan(text: 'Track. Improve. Achieve.', style: TextStyle(fontSize: 14, fontStyle: FontStyle.italic)),
              ])),
        ),
      ]),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(child: novraCard(Row(children: [_info(Icons.fitness_center, 'WEIGHT', '${latest.toStringAsFixed(1)} kg')]))),
        const SizedBox(width: 10),
        Expanded(child: novraCard(Row(children: [_info(Icons.trending_up, 'CHANGE', '${change >= 0 ? '+' : ''}${change.toStringAsFixed(1)} kg')]))),
      ]),
      novraCard(Column(children: [
        novraTitle(
            Icons.balance,
            'WEIGHT PROGRESS',
            DropdownButton<String>(
              value: period,
              underline: const SizedBox(),
              dropdownColor: const Color(0xFF151515),
              style: const TextStyle(color: Colors.white, fontSize: 12),
              items: [for (final e in names.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
              onChanged: (v) => setState(() => period = v!),
            )),
        const SizedBox(height: 10),
        SizedBox(
          height: 150,
          child: CustomPaint(
              painter: _ProgressChart(shown.map((e) => (e['weight'] as num).toDouble()).toList()),
              child: const SizedBox.expand()),
        ),
        const SizedBox(height: 10),
        SizedBox(width: double.infinity, child: novraButton(Icons.edit, "Log Today's Weight", _logWeight)),
      ])),
      Row(children: [
        for (final p in names.keys)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: FilledButton(
                onPressed: () => setState(() => period = p),
                style: FilledButton.styleFrom(
                    padding: EdgeInsets.zero,
                    backgroundColor: period == p ? kSilver : const Color(0xFF111111),
                    foregroundColor: period == p ? Colors.black : Colors.white,
                    side: const BorderSide(color: Color(0x88C9CED6))),
                child: Text(p),
              ),
            ),
          ),
      ]),
      const SizedBox(height: 12),
      if (shown.length < 2)
        novraCard(const Row(children: [
          Icon(Icons.lightbulb_outline, color: kSilver),
          SizedBox(width: 10),
          Expanded(child: Text('Add at least two dated weigh-ins to see your weight trend. 💪', style: TextStyle(color: Colors.white, fontSize: 13))),
        ])),
      novraCard(Column(children: [
        novraTitle(Icons.emoji_events, 'CONSISTENCY OVERVIEW'),
        const SizedBox(height: 10),
        Row(children: [
          _info(Icons.calendar_month, 'Workout days', '${_countInPeriod(attendance.entries.where((e) => e.value).map((e) => e.key))}'),
          _info(Icons.local_fire_department, 'Calories in target', '${count(caloriesByDay, (v) => v <= widget.calorieTarget)}'),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          _info(Icons.egg_alt, 'Protein goal days', '${count(proteinByDay, (v) => v >= widget.proteinTarget)}'),
          _info(Icons.directions_walk, 'Average steps', '$avgSteps'),
        ]),
      ])),
    ]);
  }
}

class _ProgressChart extends CustomPainter {
  _ProgressChart(this.values);
  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final lo = values.reduce((a, b) => a < b ? a : b) - 3;
    final hi = values.reduce((a, b) => a > b ? a : b) + 3;
    const left = 30.0;
    for (var i = 0; i < 3; i++) {
      final y = 8 + (size.height - 16) * i / 2;
      canvas.drawLine(Offset(left, y), Offset(size.width, y), Paint()..color = Colors.white12);
      final t = TextPainter(
          text: TextSpan(text: (hi - (hi - lo) * i / 2).toStringAsFixed(0), style: kMuted),
          textDirection: TextDirection.ltr)
        ..layout();
      t.paint(canvas, Offset(0, y - 8));
    }
    final points = [
      for (var i = 0; i < values.length; i++)
        Offset(
            values.length == 1 ? size.width - 8 : left + (size.width - left - 8) * i / (values.length - 1),
            8 + (size.height - 16) * (hi - values[i]) / (hi - lo)),
    ];
    final line = Path()..addPolygon(points, false);
    final area = Path.from(line)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();
    canvas.drawPath(area, Paint()..color = const Color(0x33C9CED6));
    canvas.drawPath(line, Paint()..color = kSilver..style = PaintingStyle.stroke..strokeWidth = 3);
    for (final p in points) {
      canvas.drawCircle(p, 4, Paint()..color = kSilver);
    }
  }

  @override
  bool shouldRepaint(covariant _ProgressChart old) => true;
}

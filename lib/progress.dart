import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _gold = Color(0xFFC5A15B);
const _ivory = Color(0xFFF5F0E5);
const _card = Color(0xFF20201D);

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
  String period = 'Overall';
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
    onWeightChanged?.call(value);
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

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator(color: _gold));
    final shown = _visibleWeights;
    final latest = weights.isEmpty ? widget.initialWeight : (weights.last['weight'] as num).toDouble();
    final first = shown.isEmpty ? latest : (shown.first['weight'] as num).toDouble();
    final change = latest - first;
    final calorieDays = _countInPeriod(caloriesByDay.entries.where((e) => e.value <= widget.calorieTarget).map((e) => e.key));
    final proteinDays = _countInPeriod(proteinByDay.entries.where((e) => e.value >= widget.proteinTarget).map((e) => e.key));
    final workoutDays = _countInPeriod(attendance.entries.where((e) => e.value).map((e) => e.key));
    final stepDates = stepsByDay.keys.toList();
    final stepTotal = stepsByDay.values.fold<int>(0, (a, b) => a + b);
    final stepAverage = stepsByDay.isEmpty ? 0 : (stepTotal / stepsByDay.length).round();
    final shownStepDates = stepDates.where((date) { final d = DateTime.tryParse(date); final days = period == 'Weekly' ? 7 : period == 'Monthly' ? 30 : 999999; return d != null && DateTime.now().difference(d).inDays <= days; }).toList();
    final shownStepAverage = shownStepDates.isEmpty ? 0 : (shownStepDates.map((d) => stepsByDay[d] ?? 0).reduce((a, b) => a + b) / shownStepDates.length).round();

    return ListView(padding: const EdgeInsets.all(18), children: [
      const Text('YOUR EVOLUTION', style: TextStyle(color: _ivory, fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
      const SizedBox(height: 14),
      Row(children: [_stat('CURRENT WEIGHT', '${latest.toStringAsFixed(1)} kg'), const SizedBox(width: 10), _stat('CHANGE', '${change >= 0 ? '+' : ''}${change.toStringAsFixed(1)} kg')]),
      _panel('WEIGHT PROGRESS', [
        TextField(controller: _weightController, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Log today's weight', suffixText: 'kg', border: OutlineInputBorder())),
        const SizedBox(height: 8),
        SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _saveWeight, child: const Text('SAVE WEIGHT'))),
        const SizedBox(height: 12),
        SegmentedButton<String>(showSelectedIcon: false, segments: const [ButtonSegment(value: 'Weekly', label: Text('Week')), ButtonSegment(value: 'Monthly', label: Text('Month')), ButtonSegment(value: 'Overall', label: Text('All'))], selected: {period}, onSelectionChanged: (s) => setState(() => period = s.first)),
        const SizedBox(height: 14),
        if (shown.length < 2) const Text('Add at least two dated weigh-ins to see your weight trend.', style: TextStyle(color: Colors.white60)) else SizedBox(height: 160, child: CustomPaint(painter: _ProgressChart(shown.map((e) => (e['weight'] as num).toDouble()).toList()), child: const SizedBox.expand())),
        Text('${shown.length} weigh-in(s) • change ${shown.length < 2 ? '—' : '${( (shown.last['weight'] as num).toDouble() - (shown.first['weight'] as num).toDouble()).toStringAsFixed(1)} kg'}', style: const TextStyle(color: Colors.white54, fontSize: 11)),
      ]),
      _panel('CONSISTENCY OVERVIEW', [
        _metric(Icons.calendar_month, 'Workout days', '$workoutDays', 'Days recorded as gym attendance'),
        _metric(Icons.local_fire_department, 'Calories within target', '$calorieDays', 'Days at or below current calorie target'),
        _metric(Icons.egg_alt, 'Protein goal achieved', '$proteinDays', 'Days reaching current protein target'),
        _metric(Icons.directions_walk, 'Daily steps', '${widget.todaySteps}', 'Today • average in selected period: $shownStepAverage'),
      ]),
      _panel('STEP PROGRESS', [
        Row(children: [_stat('TODAY', '${widget.todaySteps}'), const SizedBox(width: 10), _stat('PERIOD AVG.', '$shownStepAverage')]),
        const SizedBox(height: 8),
        Text('${shownStepDates.length} day(s) with step data • all-time average $stepAverage steps', style: const TextStyle(color: Colors.white54, fontSize: 11)),
      ]),
      const SizedBox(height: 6),
      const Text('Only recorded days are counted. Missing entries are not treated as failures.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 11)),
    ]);
  }

  Widget _panel(String title, List<Widget> children) => Container(margin: const EdgeInsets.only(bottom: 14), padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(18), border: Border.all(color: _gold.withAlpha(75))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: _gold, fontWeight: FontWeight.bold, letterSpacing: 1.2)), const SizedBox(height: 13), ...children]));
  Widget _stat(String label, String value) => Expanded(child: Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(14)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 1)), const SizedBox(height: 6), Text(value, style: const TextStyle(color: _ivory, fontSize: 19, fontWeight: FontWeight.bold))])));
  Widget _metric(IconData icon, String title, String value, String subtitle) => Padding(padding: const EdgeInsets.only(bottom: 14), child: Row(children: [Icon(icon, color: _gold, size: 22), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: _ivory, fontWeight: FontWeight.w600)), Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 10))])), Text(value, style: const TextStyle(color: _gold, fontSize: 20, fontWeight: FontWeight.bold))]));
}

class _ProgressChart extends CustomPainter {
  _ProgressChart(this.values); final List<double> values;
  @override void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final minV = values.reduce((a, b) => a < b ? a : b) - .5;
    final maxV = values.reduce((a, b) => a > b ? a : b) + .5;
    final span = (maxV - minV).abs() < .01 ? 1.0 : maxV - minV;
    final grid = Paint()..color = Colors.white12..strokeWidth = 1;
    for (int i = 0; i < 4; i++) { final y = size.height * i / 3; canvas.drawLine(Offset(0, y), Offset(size.width, y), grid); }
    final path = Path();
    for (int i = 0; i < values.length; i++) { final x = size.width * i / (values.length - 1); final y = size.height - (values[i] - minV) / span * size.height; if (i == 0) path.moveTo(x, y); else path.lineTo(x, y); }
    canvas.drawPath(path, Paint()..color = _gold..strokeWidth = 2.8..style = PaintingStyle.stroke..strokeCap = StrokeCap.round);
    for (int i = 0; i < values.length; i++) { final x = size.width * i / (values.length - 1); final y = size.height - (values[i] - minV) / span * size.height; canvas.drawCircle(Offset(x, y), 3.5, Paint()..color = _ivory); }
  }
  @override bool shouldRepaint(covariant _ProgressChart old) => old.values != values;
}

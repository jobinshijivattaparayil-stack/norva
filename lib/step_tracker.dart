import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _bar = Color(0xFF2EA64E), _panel = Color(0xFF1A1A1A);

class StepTrackerScreen extends StatefulWidget {
  const StepTrackerScreen({super.key, required this.prefs, required this.keyFor, required this.goal, required this.heightCm, required this.editGoal});
  final SharedPreferences prefs;
  final String Function(DateTime) keyFor;
  final int goal;
  final double heightCm;
  final Future<int?> Function(int) editGoal;
  @override
  State<StepTrackerScreen> createState() => _StepTrackerState();
}

class _StepTrackerState extends State<StepTrackerScreen> {
  int tab = 0;
  late int goal = widget.goal;

  int steps(DateTime d) => widget.prefs.getInt('novra_steps_${widget.keyFor(d)}') ?? 0;
  String km(num s) => '${(s * widget.heightCm * .00415 / 1000).toStringAsFixed(2)} km';

  @override
  Widget build(BuildContext context) {
    final n = DateTime.now();
    final today = DateTime(n.year, n.month, n.day);
    // Totals for every day of the past two years, grouped by the chosen tab.
    final groups = <DateTime, List<int>>{};
    for (var i = 730; i >= 0; i--) {
      final d = DateTime(today.year, today.month, today.day - i);
      final start = switch (tab) {
        0 => d,
        1 => DateTime(d.year, d.month, d.day - d.weekday + 1),
        _ => DateTime(d.year, d.month),
      };
      (groups[start] ??= []).add(steps(d));
    }
    int sum(List<int> l) => l.fold(0, (a, b) => a + b);
    int avg(List<int> l) => sum(l) ~/ l.length;
    final entries = groups.entries.toList().reversed.toList();
    final now = entries.first.value;
    final best = entries.reduce((a, b) => sum(b.value) > sum(a.value) ? b : a);
    String date(DateTime d) => tab == 2 ? '${d.month}/${d.year}' : '${d.day}/${d.month}';

    Widget stat(String label, String value) => Expanded(
        child: Column(children: [
          Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 22)),
        ]));

    return Theme(
      data: ThemeData.dark(),
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(backgroundColor: Colors.black, title: const Text('Step tracker'), actions: [
          IconButton(
              icon: const Icon(Icons.share),
              tooltip: 'Copy summary',
              onPressed: () => Clipboard.setData(ClipboardData(text: '${steps(today)} steps today (goal $goal)'))),
          PopupMenuButton<int>(
            onSelected: (_) async {
              final v = await widget.editGoal(goal);
              if (v != null && mounted) setState(() => goal = v);
            },
            itemBuilder: (_) => const [PopupMenuItem(value: 0, child: Text('Step goal'))],
          ),
        ]),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Text('${steps(today)} steps', style: const TextStyle(fontSize: 30)),
          Text('Goal: $goal steps', style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 24),
          Row(children: [
            for (final (i, t) in ['Day', 'Week', 'Month'].indexed)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: tab == i ? const Color(0xFFE6E6E6) : _panel,
                        foregroundColor: tab == i ? Colors.black : Colors.white),
                    onPressed: () => setState(() => tab = i),
                    child: Text(t),
                  ),
                ),
              ),
          ]),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(28)),
            child: Column(children: [
              SizedBox(
                height: 260,
                child: ListView.builder(
                  key: ValueKey(tab),
                  scrollDirection: Axis.horizontal,
                  reverse: true,
                  itemCount: entries.length,
                  itemBuilder: (_, i) {
                    final v = tab == 0 ? sum(entries[i].value) : avg(entries[i].value);
                    return SizedBox(
                      width: tab == 1 ? 60 : 32,
                      child: Column(children: [
                        Expanded(
                          child: Container(
                            width: tab == 1 ? 32 : 14,
                            alignment: Alignment.bottomCenter,
                            decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(10)),
                            child: FractionallySizedBox(
                              heightFactor: (v / goal).clamp(0.0, 1.0),
                              child: Container(decoration: BoxDecoration(color: _bar, borderRadius: BorderRadius.circular(10))),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(i == 0 ? 'Now' : date(entries[i].key), style: const TextStyle(fontSize: 10, color: Colors.grey)),
                      ]),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                stat(tab == 0 ? 'Step count' : 'Avg daily steps', '${avg(now)}'),
                stat(tab == 0 ? 'Distance' : 'Avg daily distance', km(avg(now))),
                if (tab > 0) stat('Steps', '${sum(now)}'),
              ]),
            ]),
          ),
          const SizedBox(height: 24),
          Text('Highest single-${['day', 'week', 'month'][tab]} record', style: const TextStyle(color: Colors.grey)),
          Card(
            color: _panel,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(date(best.key)),
                Text('${sum(best.value)} steps'),
                Text(km(sum(best.value))),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

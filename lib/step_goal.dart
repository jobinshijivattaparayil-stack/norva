import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _goalKey = 'step_goal';
const _sheetColor = Color(0xFF1F1F1F);
const _green = Color(0xFF2DA64F);

class StepTrackerScreen extends StatefulWidget {
  const StepTrackerScreen({super.key, required this.steps});

  /// Today's step count from your pedometer or health service.
  final int steps;

  @override
  State<StepTrackerScreen> createState() => _StepTrackerScreenState();
}

class _StepTrackerScreenState extends State<StepTrackerScreen> {
  int? _goal;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadGoal();
  }

  Future<void> _loadGoal() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _goal = prefs.getInt(_goalKey);
      _loading = false;
    });
    // First visit: ask the user to set a goal.
    if (_goal == null) _editGoal();
  }

  Future<void> _editGoal() async {
    final goal = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: _sheetColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
      ),
      builder: (_) => _StepGoalSheet(initial: _goal ?? 8000),
    );
    if (goal == null) return; // Cancelled

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_goalKey, goal);
    if (mounted) setState(() => _goal = goal);
  }

  @override
  Widget build(BuildContext context) {
    final goal = _goal;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Step tracker'),
        actions: [
          if (!_loading)
            PopupMenuButton<String>(
              color: _sheetColor,
              onSelected: (_) => _editGoal(),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'goal',
                  child: Text(
                    goal == null ? 'Set goal' : 'Edit goal',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _green))
          : Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${widget.steps} steps',
                    style: const TextStyle(color: Colors.white, fontSize: 32),
                  ),
                  const SizedBox(height: 8),
                  if (goal == null)
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: _green),
                      onPressed: _editGoal,
                      child: const Text('Set step goal'),
                    )
                  else ...[
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.grey,
                        padding: EdgeInsets.zero,
                      ),
                      onPressed: _editGoal,
                      icon: const Icon(Icons.edit, size: 18),
                      label: Text('Goal: $goal steps'),
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: (widget.steps / goal).clamp(0.0, 1.0),
                      minHeight: 12,
                      color: _green,
                      backgroundColor: const Color(0xFF2A2A2A),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}

class _StepGoalSheet extends StatefulWidget {
  const _StepGoalSheet({required this.initial});

  final int initial;

  @override
  State<_StepGoalSheet> createState() => _StepGoalSheetState();
}

class _StepGoalSheetState extends State<_StepGoalSheet> {
  // 1000 to 30000 in steps of 1000
  static final _options = List.generate(30, (i) => (i + 1) * 1000);

  late int _selected = widget.initial;
  late final _controller = FixedExtentScrollController(
    initialItem: _options.indexOf(widget.initial),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _button(String label, VoidCallback onPressed) {
    return Expanded(
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF333333),
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(56),
        ),
        onPressed: onPressed,
        child: Text(label, style: const TextStyle(fontSize: 18)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Step goal',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(
              height: 192,
              child: CupertinoPicker(
                scrollController: _controller,
                itemExtent: 64,
                diameterRatio: 100,
                squeeze: 1,
                selectionOverlay: const DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.symmetric(
                      horizontal: BorderSide(color: Color(0xFF4A4A4A)),
                    ),
                  ),
                ),
                onSelectedItemChanged: (i) =>
                    setState(() => _selected = _options[i]),
                children: [
                  for (final value in _options)
                    Center(
                      child: Text(
                        '$value',
                        style: TextStyle(
                          color: value == _selected ? Colors.white : Colors.grey,
                          fontSize: value == _selected ? 28 : 22,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _button('Cancel', () => Navigator.pop(context)),
                const SizedBox(width: 12),
                _button('Save', () => Navigator.pop(context, _selected)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

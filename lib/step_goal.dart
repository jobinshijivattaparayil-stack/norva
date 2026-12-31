import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Opens the step goal picker. Returns null if the user cancels.
Future<int?> showStepGoalSheet(BuildContext context, int initial) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF1F1F1F),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
    ),
    builder: (_) => _StepGoalSheet(initial: initial),
  );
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

  Widget _button(String label, Color color, Color text, VoidCallback onTap) {
    return Expanded(
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: color,
          foregroundColor: text,
          minimumSize: const Size.fromHeight(56),
        ),
        onPressed: onTap,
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
                _button('Cancel', const Color(0xFF333333), Colors.white,
                    () => Navigator.pop(context)),
                const SizedBox(width: 12),
                _button('Save', const Color(0xFFD8BD8A), Colors.black,
                    () => Navigator.pop(context, _selected)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

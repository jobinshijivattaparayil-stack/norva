import 'package:flutter/material.dart';

const _green = Color(0xFF2F8F7B), _bg = Color(0xFF000000), _ink = Color(0xFFF5F0E5);

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingState();
}

class _OnboardingState extends State<OnboardingScreen> {
  int step = 0, age = 25, cm = 170;
  double weight = 70, target = 65;
  String name = '', sex = 'Male', activity = 'Moderately active';
  bool ftIn = true, kg = true;

  bool get minor => age < 18;
  double bmiKg(double bmi) => bmi * cm * cm / 10000;
  bool get tooLow => !minor && target < bmiKg(18.5);

  void next() {
    if (step < 6) return setState(() => step++);
    final t = minor ? weight : target;
    Navigator.pop(context, {
      'name': name.trim().isEmpty ? 'Athlete' : name.trim(),
      'sex': sex, 'activity': activity, 'age': age, 'height': cm,
      'weight': weight, 'target': t,
      'goal': t < weight ? 'Cutting' : t > weight ? 'Lean Bulking' : 'Maintenance',
    });
  }

  Widget unitToggle(String a, String b, bool first, ValueChanged<bool> set) =>
      Container(
        decoration: BoxDecoration(color: const Color(0xFF1C1C1C), borderRadius: BorderRadius.circular(40)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          for (final (label, v) in [(a, true), (b, false)])
            GestureDetector(
              onTap: () => setState(() => set(v)),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                    color: first == v ? _green : Colors.transparent,
                    borderRadius: BorderRadius.circular(40)),
                child: Text(label, style: TextStyle(fontSize: 18, color: first == v ? Colors.white : _green)),
              ),
            ),
        ]),
      );

  Widget pointers(List<Widget> wheels) => SizedBox(
        height: 360,
        child: Stack(alignment: Alignment.center, children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: wheels),
          for (final left in [true, false])
            Align(
              alignment: left ? Alignment.centerLeft : Alignment.centerRight,
              child: ClipPath(clipper: _Tri(left), child: Container(width: 20, height: 22, color: _green)),
            ),
        ]),
      );

  Widget weightPicker(double value, ValueChanged<double> set) {
    final shown = ((kg ? value : value * 2.20462) * 10).round();
    void put(int tenths) => setState(() => set(tenths / 10 / (kg ? 1 : 2.20462)));
    final min = kg ? 25 : 55;
    return pointers([
      _Wheel(key: ValueKey('w$step$kg'), min: min, max: kg ? 250 : 550, value: shown ~/ 10,
          onChanged: (v) => put(v * 10 + shown % 10)),
      const Text('.', style: TextStyle(fontSize: 48, color: _green)),
      _Wheel(key: ValueKey('d$step$kg'), min: 0, max: 9, value: shown % 10,
          onChanged: (v) => put(shown ~/ 10 * 10 + v)),
    ]);
  }

  Widget choice(String label, bool on, VoidCallback tap, [IconData? icon]) => GestureDetector(
        onTap: () => setState(tap),
        child: Container(
          width: icon == null ? double.infinity : 150,
          margin: const EdgeInsets.all(8),
          padding: EdgeInsets.symmetric(vertical: icon == null ? 18 : 36),
          decoration: BoxDecoration(
              color: on ? const Color(0xFF13302A) : const Color(0xFF1C1C1C),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: on ? _green : Colors.white24, width: on ? 2 : 1)),
          child: Column(children: [
            if (icon != null) Icon(icon, size: 48, color: _ink),
            Text(label, style: const TextStyle(fontSize: 18, color: _ink)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final inches = (cm / 2.54).round();
    final range = '${bmiKg(18.5).ceil()}-${bmiKg(24.9).floor()} Kg';
    final (title, sub, Widget body) = switch (step) {
      0 => ('What’s your name?', 'We’ll use it to greet you.',
          TextFormField(initialValue: name, onChanged: (v) => name = v,
              textAlign: TextAlign.center, style: const TextStyle(fontSize: 28, color: _ink))),
      1 => ('What’s your biological sex?', 'We support all forms of gender expression. However, we need this to calculate your body metrics.',
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            choice('Male', sex == 'Male', () => sex = 'Male', Icons.male),
            choice('Female', sex == 'Female', () => sex = 'Female', Icons.female),
          ])),
      2 => ('What’s your Age?', 'Your age determines how much you should consume. (Select your age in years)',
          pointers([_Wheel(key: const ValueKey('age'), min: 13, max: 90, value: age, onChanged: (v) => setState(() => age = v))])),
      3 => ('How tall are you?', 'Your height will help us calculate important body stats to help you reach your goals faster.',
          Column(children: [
            pointers(ftIn
                ? [
                    _Wheel(key: const ValueKey('ft'), min: 3, max: 7, suffix: '′', value: inches ~/ 12,
                        onChanged: (v) => setState(() => cm = ((v * 12 + inches % 12) * 2.54).round())),
                    _Wheel(key: const ValueKey('in'), min: 0, max: 11, suffix: '″', value: inches % 12,
                        onChanged: (v) => setState(() => cm = ((inches ~/ 12 * 12 + v) * 2.54).round())),
                  ]
                : [_Wheel(key: const ValueKey('cm'), min: 91, max: 241, value: cm, onChanged: (v) => setState(() => cm = v))]),
            unitToggle('Ft/In', 'Cm', ftIn, (v) => ftIn = v),
          ])),
      4 => ('What’s your current weight?', 'This is your starting point.',
          Column(children: [weightPicker(weight, (v) => weight = v), unitToggle('Kg', 'Lb', kg, (v) => kg = v)])),
      5 => ('What’s your target weight?', 'Set a realistic weight goal for yourself.',
          minor
              ? const Text('You’re still growing, so we won’t set a weight target. A doctor can tell you what’s healthy for you.',
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 18, color: _green))
              : Column(children: [
                  Text(
                      tooLow ? 'That’s below the healthy range of $range. Please choose a higher target.'
                          : target > bmiKg(24.9) ? 'That’s above the typical range of $range.'
                          : 'Your target is within the typical range of $range.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: tooLow ? Colors.red.shade300 : _green)),
                  weightPicker(target, (v) => target = v),
                  unitToggle('Kg', 'Lb', kg, (v) => kg = v),
                ])),
      _ => ('How active are you?', 'Pick what matches a normal week.',
          Column(children: [
            for (final a in ['Sedentary', 'Lightly active', 'Moderately active', 'Very active'])
              choice(a, activity == a, () => activity = a),
          ])),
    };
    TextButton nav(String t, VoidCallback? f) => TextButton(
        onPressed: f,
        style: TextButton.styleFrom(foregroundColor: _green),
        child: Text(t, style: const TextStyle(fontSize: 18)));
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(children: [
          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < 7; i++)
              Container(width: 24, height: 6, margin: const EdgeInsets.all(3),
                  decoration: BoxDecoration(color: i <= step ? _green : Colors.white24, borderRadius: BorderRadius.circular(6))),
          ]),
          Expanded(
            child: ListView(padding: const EdgeInsets.all(24), children: [
              Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 30, color: _ink, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              Text(sub, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, color: Colors.white60)),
              const SizedBox(height: 32),
              body,
            ]),
          ),
          const Divider(height: 1),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            nav('‹  BACK', step == 0 ? null : () => setState(() => step--)),
            nav('NEXT  ›', step == 5 && tooLow ? null : next),
          ]),
        ]),
      ),
    );
  }
}

class _Wheel extends StatefulWidget {
  const _Wheel({super.key, required this.min, required this.max, required this.value, required this.onChanged, this.suffix = ''});
  final int min, max, value;
  final String suffix;
  final ValueChanged<int> onChanged;
  @override
  State<_Wheel> createState() => _WheelState();
}

class _WheelState extends State<_Wheel> {
  late final c = FixedExtentScrollController(initialItem: widget.value.clamp(widget.min, widget.max) - widget.min);
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 110,
        child: ListWheelScrollView.useDelegate(
          controller: c,
          itemExtent: 72,
          diameterRatio: 100,
          physics: const FixedExtentScrollPhysics(),
          onSelectedItemChanged: (i) => widget.onChanged(widget.min + i),
          childDelegate: ListWheelChildBuilderDelegate(
            childCount: widget.max - widget.min + 1,
            builder: (_, i) {
              final d = (widget.min + i - widget.value).abs();
              return Center(
                child: Text('${widget.min + i}${widget.suffix}',
                    style: TextStyle(
                        fontSize: d == 0 ? 56 : d == 1 ? 44 : 32,
                        color: _ink.withValues(alpha: d == 0 ? 1 : d == 1 ? .6 : .25))),
              );
            },
          ),
        ),
      );
}

class _Tri extends CustomClipper<Path> {
  _Tri(this.left);
  final bool left;
  @override
  Path getClip(Size s) => Path()
    ..addPolygon([
      Offset(left ? 0 : s.width, 0),
      Offset(left ? s.width : 0, s.height / 2),
      Offset(left ? 0 : s.width, s.height),
    ], true);
  @override
  bool shouldReclip(_Tri old) => false;
}

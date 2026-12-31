import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});
  @override
  State<ProfileSetupScreen> createState() => _SetupState();
}

class _SetupState extends State<ProfileSetupScreen> {
  final name = TextEditingController();
  String sex = 'Male', activity = 'Moderately active';
  int step = 0, age = 25, height = 170;
  double weight = 70, target = 70;

  // Lowest target allowed: BMI 18.5.
  int get minTarget => (18.5 * height * height / 10000).ceil();

  Widget wheel(int min, int max, int value, String unit, ValueChanged<int> set) =>
      SizedBox(
        height: 260,
        child: CupertinoPicker(
          key: ValueKey('$step'),
          scrollController:
              FixedExtentScrollController(initialItem: value - min),
          itemExtent: 52,
          onSelectedItemChanged: (i) => setState(() => set(min + i)),
          children: [
            for (var v = min; v <= max; v++)
              Center(child: Text('$v $unit', style: const TextStyle(fontSize: 28)))
          ],
        ),
      );

  Widget choice(List<String> items, String value, ValueChanged<String> set) =>
      Column(children: [
        for (final item in items)
          Card(
            child: ListTile(
              title: Text(item),
              trailing: item == value ? const Icon(Icons.check_circle) : null,
              onTap: () => setState(() => set(item)),
            ),
          )
      ]);

  @override
  Widget build(BuildContext context) {
    final pages = <(String, Widget)>[
      ('Your name', TextField(
          controller: name,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(labelText: 'Name'))),
      ('Your sex', choice(['Male', 'Female'], sex, (v) => sex = v)),
      ('Your age', wheel(13, 90, age, 'years', (v) => age = v)),
      ('Your height', wheel(120, 220, height, 'cm', (v) => height = v)),
      ('Your weight',
          wheel(30, 200, weight.round(), 'kg', (v) => weight = v.toDouble())),
      if (age >= 18)
        ('Target weight', wheel(minTarget, 200,
            target.round().clamp(minTarget, 200), 'kg',
            (v) => target = v.toDouble())),
      ('How active are you?', choice(
          ['Sedentary', 'Moderately active', 'Very active'],
          activity, (v) => activity = v)),
    ];
    final last = step == pages.length - 1;
    return Scaffold(
      appBar: AppBar(
        leading: step == 0 ? null : BackButton(onPressed: () => setState(() => step--)),
        title: Text(pages[step].$1),
      ),
      body: ListView(padding: const EdgeInsets.all(24), children: [
        LinearProgressIndicator(value: (step + 1) / pages.length),
        const SizedBox(height: 32),
        pages[step].$2,
      ]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: name.text.trim().isEmpty
                ? null
                : () {
                    FocusScope.of(context).unfocus();
                    if (!last) return setState(() => step++);
                    Navigator.pop(context, {
                      'name': name.text.trim(), 'sex': sex, 'age': age,
                      'height': height, 'weight': weight, 'activity': activity,
                      'target': age < 18
                          ? weight
                          : target.clamp(minTarget.toDouble(), 200.0),
                    });
                  },
            child: Text(last ? 'Save profile' : 'Next'),
          ),
        ),
      ),
    );
  }
}

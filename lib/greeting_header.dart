import 'package:flutter/material.dart';

const _gold = Color(0xFFF7BE45);
const _coffeeLine = 'Coffee first, excuses never.';

/// One line is shown per day. To always show your favourite,
/// delete every line except the first.
const _dailyLines = [
  "Don't just scroll...\nGo lift, eat well and\nbe awesome today!",
  'Sore today, stronger tomorrow.',
  'One more rep.\nYour excuses can wait.',
  'No pain, no gain…\nbut please stretch.',
  _coffeeLine,
];

class Greeting {
  const Greeting(this.title, this.highlight, this.welcome, this.message);

  final String title; // white part of the headline
  final String highlight; // gold part of the headline
  final String welcome; // empty = hidden
  final String message;
}

Greeting greetingFor(DateTime now, String name) {
  final hour = now.hour;

  // 10 PM to 5 AM
  if (hour >= 22 || hour < 5) {
    return Greeting('Still up, ', '$name?', '', 'Muscles need sleep too. 🌙');
  }

  final day = DateTime.utc(now.year, now.month, now.day)
      .difference(DateTime.utc(2026))
      .inDays;
  var line = _dailyLines[day % _dailyLines.length];
  if (line == _coffeeLine && hour >= 12) line = _dailyLines.first;

  final part = hour < 12
      ? 'Morning! ☀️'
      : hour < 17
          ? 'Afternoon! ☀️'
          : 'Evening! 🌆';

  return Greeting('Good ', part, 'Welcome, $name! 😎', line);
}

class GreetingHeader extends StatefulWidget {
  const GreetingHeader({super.key, this.name = 'Champion', this.scriptFont});

  final String name;
  final String? scriptFont; // your handwritten font family

  @override
  State<GreetingHeader> createState() => _GreetingHeaderState();
}

class _GreetingHeaderState extends State<GreetingHeader>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Refresh the greeting when the user comes back to the app.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final greeting = greetingFor(DateTime.now(), widget.name);
    final script = TextStyle(
      fontFamily: widget.scriptFont,
      fontWeight: FontWeight.w700,
    );

    // Keeps the text clear of the mascot on the right.
    return SizedBox(
      width: MediaQuery.sizeOf(context).width * 0.6,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text.rich(
              TextSpan(
                style: script.copyWith(fontSize: 36, color: Colors.white),
                children: [
                  TextSpan(text: greeting.title),
                  TextSpan(
                    text: greeting.highlight,
                    style: const TextStyle(color: _gold),
                  ),
                ],
              ),
            ),
          ),
          if (greeting.welcome.isNotEmpty)
            Text(
              greeting.welcome,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          const SizedBox(height: 8),
          Text(
            greeting.message,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Small steps today.\nBig gains tomorrow. 💪',
            style: script.copyWith(fontSize: 19, color: _gold),
          ),
        ],
      ),
    );
  }
}

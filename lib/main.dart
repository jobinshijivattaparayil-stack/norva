
import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const NovraApp());
}

const Color lime = Color(0xFFB8F36B);
const Color background = Color(0xFF090B09);
const Color surface = Color(0xFF171B16);

class NovraApp extends StatelessWidget {
  const NovraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NOVRA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: lime,
          brightness: Brightness.dark,
        ),
      ),
      home: const BrandSplashScreen(),
    );
  }
}

// 1. BRAND INTRO SCREEN

class BrandSplashScreen extends StatefulWidget {
  const BrandSplashScreen({super.key});

  @override
  State<BrandSplashScreen> createState() =>
      _BrandSplashScreenState();
}

class _BrandSplashScreenState extends State<BrandSplashScreen> {
  @override
  void initState() {
    super.initState();

    Timer(const Duration(milliseconds: 1600), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const LogoFlashScreen(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'NOVRA',
              style: TextStyle(
                color: lime,
                fontSize: 45,
                fontWeight: FontWeight.w900,
                letterSpacing: 12,
              ),
            ),
            SizedBox(height: 12),
            Text(
              'EVOLVE EVERY DAY.',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 11,
                letterSpacing: 4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 2. QUICK NEON LOGO FLASH

class LogoFlashScreen extends StatefulWidget {
  const LogoFlashScreen({super.key});

  @override
  State<LogoFlashScreen> createState() =>
      _LogoFlashScreenState();
}

class _LogoFlashScreenState extends State<LogoFlashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;
  Timer? navigationTimer;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    controller.forward();

    navigationTimer = Timer(
      const Duration(milliseconds: 1100),
      () {
        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const DailyQuoteScreen(),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    navigationTimer?.cancel();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: AnimatedBuilder(
          animation: controller,
          builder: (context, child) {
            final flash = 1 -
                (controller.value - 0.5).abs() * 2;

            return Transform.scale(
              scale: 0.75 + controller.value * 0.3,
              child: Container(
                height: 130,
                width: 130,
                decoration: BoxDecoration(
                  color: lime.withOpacity(
                    0.08 + flash * 0.35,
                  ),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: lime.withOpacity(
                      0.4 + flash * 0.6,
                    ),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: lime.withOpacity(
                        flash.clamp(0.0, 1.0) * 0.8,
                      ),
                      blurRadius: 55,
                      spreadRadius: 8,
                    ),
                  ],
                ),
                child: const Center(
                  child: Text(
                    'N',
                    style: TextStyle(
                      color: lime,
                      fontSize: 78,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// 3. DAILY MOTIVATIONAL QUOTE

class DailyQuoteScreen extends StatelessWidget {
  const DailyQuoteScreen({super.key});

  static const List<String> quotes = [
    'Your only competition is who you were yesterday.',
    'Discipline creates the results motivation cannot.',
    'Small progress is still progress. Keep moving.',
    'Build your body. Strengthen your mind.',
    'Consistency is the real secret to transformation.',
    'The body achieves what the mind believes.',
    'Become stronger than your excuses.',
    'Progress begins when comfort ends.',
  ];

  String getDailyQuote() {
    final dayNumber =
        DateTime.now().difference(DateTime(2024, 1, 1)).inDays;

    return quotes[dayNumber % quotes.length];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'TODAY\'S MINDSET',
                style: TextStyle(
                  color: lime,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 4,
                ),
              ),
              const SizedBox(height: 35),
              const Icon(
                Icons.format_quote,
                color: lime,
                size: 48,
              ),
              const SizedBox(height: 20),
              Text(
                getDailyQuote(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                '— NO ONE',
                style: TextStyle(
                  color: Colors.white38,
                  letterSpacing: 3,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 65),
              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DashboardScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: lime,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    'LET\'S EVOLVE',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// 4. MAIN DASHBOARD

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Widget dashboardCard(
    IconData icon,
    String title,
    String subtitle,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: lime.withOpacity(0.13),
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              color: lime.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: lime,
              size: 27,
            ),
          ),
          const SizedBox(width: 17),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios,
            color: lime,
            size: 16,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 15),
              const Text(
                'NOVRA',
                style: TextStyle(
                  color: lime,
                  fontSize: 29,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 6,
                ),
              ),
              const SizedBox(height: 38),
              const Text(
                'YOUR JOURNEY',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                  letterSpacing: 3,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Evolve every day.',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Train with purpose. Build with discipline.',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 35),
              dashboardCard(
                Icons.fitness_center,
                'Workout',
                'Plan and track your training',
              ),
              const SizedBox(height: 15),
              dashboardCard(
                Icons.restaurant,
                'Nutrition',
                'Fuel your transformation',
              ),
              const SizedBox(height: 15),
              dashboardCard(
                Icons.insights,
                'Progress',
                'Track your fitness journey',
              ),
              const SizedBox(height: 15),
              dashboardCard(
                Icons.person_outline,
                'Profile',
                'Your personal space',
              ),
              const SizedBox(height: 45),
              const Center(
                child: Text(
                  'TRAIN SMARTER. EAT BETTER. EVOLVE.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 9,
                    letterSpacing: 2,
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                          

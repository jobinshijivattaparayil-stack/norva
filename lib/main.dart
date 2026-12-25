      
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
      home: const WelcomeScreen(),
    );
  }
}

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  int quoteIndex = 0;
  Timer? quoteTimer;

  final List<String> quotes = [
    'Your only competition is who you were yesterday.',
    'Discipline creates the results motivation cannot.',
    'Small progress is still progress. Keep moving.',
    'Build your body. Strengthen your mind.',
    'Consistency is the real secret to transformation.',
  ];

  @override
  void initState() {
    super.initState();

    quoteTimer = Timer.periodic(
      const Duration(seconds: 5),
      (timer) {
        if (mounted) {
          setState(() {
            quoteIndex = (quoteIndex + 1) % quotes.length;
          });
        }
      },
    );
  }

  @override
  void dispose() {
    quoteTimer?.cancel();
    super.dispose();
  }

  void showComingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Google authentication will be activated in Stage 2.',
        ),
        backgroundColor: surface,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 27,
                    vertical: 20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 32),

                      // NOVRA BRANDING

                      const Text(
                        'NOVRA',
                        style: TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 11,
                          color: lime,
                        ),
                      ),

                      const SizedBox(height: 9),

                      const Text(
                        'EVOLVE EVERY DAY.',
                        style: TextStyle(
                          fontSize: 11,
                          letterSpacing: 4,
                          fontWeight: FontWeight.w600,
                          color: Colors.white70,
                        ),
                      ),

                      const SizedBox(height: 55),

                      // FITNESS ICON

                      Container(
                        height: 190,
                        width: 190,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: lime.withOpacity(0.06),
                          border: Border.all(
                            color: lime.withOpacity(0.25),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: lime.withOpacity(0.10),
                              blurRadius: 55,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.fitness_center,
                          color: lime,
                          size: 85,
                        ),
                      ),

                      const SizedBox(height: 45),

                      // WELCOME TEXT

                      const Text(
                        'BECOME YOUR',
                        style: TextStyle(
                          fontSize: 29,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                        ),
                      ),

                      const Text(
                        'STRONGEST SELF.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 29,
                          fontWeight: FontWeight.w900,
                          color: lime,
                          letterSpacing: 1,
                        ),
                      ),

                      const SizedBox(height: 16),

                      const Text(
                        'Your personal space for bodybuilding, '
                        'nutrition and transformation.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white60,
                          fontSize: 14,
                          height: 1.7,
                        ),
                      ),

                      const SizedBox(height: 30),

                      // MOTIVATIONAL QUOTE

                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 600),
                        child: Container(
                          key: ValueKey(quoteIndex),
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: lime.withOpacity(0.15),
                            ),
                          ),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.format_quote,
                                color: lime,
                                size: 25,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                quotes[quoteIndex],
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontStyle: FontStyle.italic,
                                  height: 1.6,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 35),

                      // GET STARTED

                      SizedBox(
                        width: double.infinity,
                        height: 57,
                        child: ElevatedButton(
                          onPressed: showComingSoon,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: lime,
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'GET STARTED',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // GOOGLE SIGN IN

                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: OutlinedButton.icon(
                          onPressed: showComingSoon,
                          icon: const Icon(
                            Icons.g_mobiledata,
                            size: 30,
                            color: Colors.white,
                          ),
                          label: const Text(
                            'Continue with Google',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(
                              color: Colors.white24,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 35),

                      const Text(
                        'TRAIN SMARTER. EAT BETTER. EVOLVE.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white38,
                          fontSize: 9,
                          letterSpacing: 2,
                        ),
                      ),

                      const SizedBox(height: 15),
                    ],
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
                                                                                                                                                                                                                                                                                                                                                                                                                                                             

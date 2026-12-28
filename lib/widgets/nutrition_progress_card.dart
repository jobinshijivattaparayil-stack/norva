
import 'package:flutter/material.dart';

class NutritionProgressCard extends StatelessWidget {
  final String title;
  final double consumed;
  final double minimum;
  final double maximum;
  final String unit;
  final Color color;
  final IconData icon;

  const NutritionProgressCard({
    super.key,
    required this.title,
    required this.consumed,
    required this.minimum,
    required this.maximum,
    required this.unit,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final safeMax = maximum > 0 ? maximum : 1.0;
    final progress = (consumed / safeMax).clamp(0.0, 1.0).toDouble();
    final minProgress =
        (minimum / safeMax).clamp(0.0, 1.0).toDouble();
    final remaining =
        (minimum - consumed).clamp(0.0, double.infinity);
    final over = consumed > maximum;

    final status = over
        ? 'Above range'
        : consumed >= minimum
            ? 'Target range reached'
            : '${remaining.toStringAsFixed(1)} $unit to minimum';

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF191919),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 19),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
              Text(
                '${(progress * 100).round()}%',
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                consumed.toStringAsFixed(1),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 5),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '/ ${maximum.toStringAsFixed(0)} $unit',
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: 9,
                    decoration: BoxDecoration(
                      color: Colors.white12,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: progress),
                    duration: const Duration(milliseconds: 850),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) {
                      return Container(
                        height: 9,
                        width: constraints.maxWidth * value,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: color.withOpacity(.25),
                              blurRadius: 7,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  Positioned(
                    left: (constraints.maxWidth * minProgress - 1.2)
                        .clamp(0.0, constraints.maxWidth - 2)
                        .toDouble(),
                    top: -3,
                    child: Container(
                      width: 3,
                      height: 15,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'MIN ${minimum.toStringAsFixed(0)}',
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 9,
                ),
              ),
              Text(
                'MAX ${maximum.toStringAsFixed(0)}',
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 9,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            status,
            style: TextStyle(
              color: over ? Colors.orangeAccent : color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}


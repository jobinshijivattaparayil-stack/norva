import 'package:flutter/material.dart';

const kSilver = Color(0xFFC9CED6);
const kRed = Color(0xFFFF4757);
const kMuted = TextStyle(color: Colors.white60, fontSize: 12);
const kBig = TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800);

Widget novraCard(Widget child, [Color accent = kSilver]) => Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        gradient: LinearGradient(
            colors: [
              Color.alphaBlend(accent.withValues(alpha: .1), const Color(0xFF0B0B0B)),
              const Color(0xFF0B0B0B),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: .75)),
        boxShadow: [BoxShadow(color: accent.withValues(alpha: .2), blurRadius: 12)],
      ),
      child: child,
    );

Widget novraTitle(IconData icon, String text,
        [Widget? trailing, Color accent = kSilver]) =>
    Row(children: [
      Icon(icon, color: accent),
      const SizedBox(width: 10),
      Expanded(
          child: Text(text,
              style: TextStyle(
                  color: accent, fontSize: 14, fontWeight: FontWeight.w800))),
      if (trailing != null) trailing,
    ]);

Widget novraButton(IconData icon, String label, VoidCallback onTap,
        [Color accent = kSilver]) =>
    OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, color: accent, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: BorderSide(color: accent),
          shape: const StadiumBorder()),
    );

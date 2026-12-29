import 'package:flutter/material.dart';

const kGold = Color(0xFFF0B83C);
const kMuted = TextStyle(color: Colors.white60, fontSize: 12);
const kBig = TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800);

Widget novraCard(Widget child) => Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFF1E170A), Color(0xFF0B0B0B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xBBF0B83C)),
        boxShadow: const [BoxShadow(color: Color(0x33F0B83C), blurRadius: 12)],
      ),
      child: child,
    );

Widget novraTitle(IconData icon, String text, [Widget? trailing]) =>
    Row(children: [
      Icon(icon, color: kGold),
      const SizedBox(width: 10),
      Expanded(
          child: Text(text,
              style: const TextStyle(
                  color: kGold, fontSize: 14, fontWeight: FontWeight.w800))),
      if (trailing != null) trailing,
    ]);

Widget novraButton(IconData icon, String label, VoidCallback onTap) =>
    OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, color: kGold, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: const BorderSide(color: kGold),
          shape: const StadiumBorder()),
    );

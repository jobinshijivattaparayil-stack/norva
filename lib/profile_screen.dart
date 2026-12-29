import 'package:flutter/material.dart';
import 'photos.dart';

const _gold = Color(0xFFF0B83C);
const _red = Color(0xFFFF5263);
const _card = Color(0xFF0E0E0E);
const _white = TextStyle(color: Colors.white, fontSize: 16);

typedef SheetItem = (IconData, String, String?);

/// Gold-bordered bottom sheet. Returns the tapped item's value.
Future<String?> showGoldSheet(
    BuildContext context, IconData icon, String title, List<SheetItem> items,
    {String close = 'Cancel'}) {
  const line = Divider(color: Colors.white12, height: 1);
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black38,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: Container(
        margin: const EdgeInsets.all(10),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
        decoration: BoxDecoration(
          color: const Color(0xFF17171A),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: _gold),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 40, height: 4, color: Colors.white38),
              const SizedBox(height: 14),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(icon, color: _gold),
                const SizedBox(width: 10),
                Text(title,
                    style: _white.copyWith(fontWeight: FontWeight.bold)),
              ]),
              const SizedBox(height: 14),
              for (final (itemIcon, label, value) in items) ...[
                line,
                ListTile(
                  leading: Icon(itemIcon,
                      color: value == 'remove' ? _red : _gold),
                  title: Text(label,
                      style: value == 'remove'
                          ? _white.copyWith(color: _red)
                          : _white),
                  trailing: value == null
                      ? null
                      : const Icon(Icons.chevron_right, color: Colors.white),
                  onTap: value == null
                      ? null
                      : () => Navigator.pop(context, value),
                ),
              ],
              line,
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: _gold),
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.all(12),
                  ),
                  child: Text(close),
                ),
              ),
            ]),
          ),
        ),
      ),
    ),
  );
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.avatar,
    required this.onChangePhoto,
    required this.onOpen,
  });

  final Widget avatar;
  final VoidCallback onChangePhoto;
  final void Function(String title) onOpen;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
      children: [
        _hero(),
        const SizedBox(height: 8),
        _row(Icons.image_outlined, 'Change Profile Picture',
            'Choose from gallery or take a photo', onTap: onChangePhoto),
        _row(Icons.person, 'Profile Details', 'Name, age, height, weight etc.'),
        _row(Icons.track_changes, 'Your Goals', 'Set and track your goals'),
        _row(Icons.settings, 'App Settings', 'Theme, notifications, units'),
        _row(Icons.help, 'Help & Support', 'FAQs, contact us'),
        _row(Icons.info_outline, 'About NOVRA', 'Version 1.0.0'),
      ],
    );
  }

  Widget _hero() {
    return SizedBox(
      height: 194,
      child: Stack(children: [
        Positioned(
          right: -12,
          top: 0,
          bottom: 0,
          child: Image.memory(photoBytes['assets/never_give_up.png']!),
        ),
        Row(children: [
          _avatar(),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text.rich(
                  TextSpan(
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold),
                    children: [
                      TextSpan(text: 'Your '),
                      TextSpan(
                          text: 'Profile', style: TextStyle(color: _gold)),
                    ],
                  ),
                ),
                CustomPaint(size: const Size(124, 12), painter: _Swoosh()),
                const SizedBox(height: 4),
                const Text('Your journey. Your way.',
                    style: TextStyle(color: Colors.white60, fontSize: 13)),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => onOpen('Edit Profile'),
                  icon: const Icon(Icons.edit, color: _gold, size: 18),
                  label: const Text('Edit Profile'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: _gold, width: 1.5),
                    shape: const StadiumBorder(),
                  ),
                ),
              ],
            ),
          ),
        ]),
      ]),
    );
  }

  Widget _avatar() {
    return Center(
      child: SizedBox(
        width: 124,
        height: 146,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 0,
            top: 24,
            child: GestureDetector(
              onTap: onChangePhoto,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: _gold, width: 3),
                  boxShadow: const [
                    BoxShadow(color: Color(0x99F0B83C), blurRadius: 18),
                  ],
                ),
                child: ClipOval(child: avatar),
              ),
            ),
          ),
          Positioned(
            left: 8,
            top: 2,
            child: Transform.rotate(
              angle: -0.3,
              child:
                  CustomPaint(size: const Size(40, 26), painter: _Crown()),
            ),
          ),
          Positioned(
            right: -2,
            bottom: -2,
            child: IconButton(
              onPressed: onChangePhoto,
              icon: const Icon(Icons.photo_camera, color: _gold, size: 20),
              style: IconButton.styleFrom(
                backgroundColor: _card,
                side: const BorderSide(color: _gold, width: 2),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _row(IconData icon, String title, String subtitle,
      {VoidCallback? onTap}) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: Color(0x80F0B83C)),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: _card,
        shape: shape,
        child: ListTile(
          shape: shape,
          onTap: onTap ?? () => onOpen(title),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20),
          leading: Icon(icon, color: _gold, size: 30),
          title: Text(title,
              style: _white.copyWith(fontWeight: FontWeight.w600)),
          subtitle: Text(subtitle,
              style: const TextStyle(color: Colors.white54, fontSize: 13)),
          trailing: const Icon(Icons.chevron_right, color: _gold),
        ),
      ),
    );
  }
}

Paint _stroke(double width) => Paint()
  ..color = _gold
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

class _Crown extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    Offset p(double x, double y) => Offset(s.width * x, s.height * y);
    final path = Path()
      ..addPolygon([
        p(.2, .8),
        p(0, .25),
        p(.32, .52),
        p(.5, 0),
        p(.68, .52),
        p(1, .25),
        p(.8, .8),
      ], true);
    canvas.drawPath(path, _stroke(2.5));
    canvas.drawLine(p(.22, 1), p(.78, 1), _stroke(2.5));
    for (final tip in [p(0, .25), p(.5, 0), p(1, .25)]) {
      canvas.drawCircle(tip, 2.5, Paint()..color = _gold);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Swoosh extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    canvas.drawPath(
        Path()
          ..moveTo(0, h * .85)
          ..quadraticBezierTo(w * .45, 0, w, h * .45),
        _stroke(2.5));
    canvas.drawPath(
        Path()
          ..moveTo(w * .15, h)
          ..quadraticBezierTo(w * .5, h * .4, w * .85, h * .6),
        _stroke(1.5));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

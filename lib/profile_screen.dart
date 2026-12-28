import 'package:flutter/material.dart';
import 'photos.dart';

const _gold = Color(0xFFE9BD6A);
const _card = Color(0xFF0E0E0E);

/// Body of the Profile tab. Your NOVRA header and bottom bar stay as they are.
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
      height: 200,
      child: Stack(
        children: [
          Positioned(
            right: -12,
            top: 0,
            bottom: 0,
            child: Image.memory(photoBytes['assets/warrior.png']!),
          ),
          Row(
            children: [
              _avatar(),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your Profile',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      width: 118,
                      height: 2.5,
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      color: _gold,
                    ),
                    const Text(
                      'Your journey. Your way.',
                      style: TextStyle(color: Colors.white60, fontSize: 13),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () => onOpen('Edit Profile'),
                      icon: const Icon(Icons.edit, size: 18),
                      label: const Text('Edit Profile'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        iconColor: _gold,
                        side: const BorderSide(color: _gold),
                        shape: const StadiumBorder(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _avatar() {
    return Center(
      child: SizedBox(
        width: 124,
        height: 146,
        child: Stack(
          children: [
            Positioned(
              left: 28,
              top: 2,
              child: Transform.rotate(
                angle: -0.15,
                child: CustomPaint(
                  size: const Size(40, 22),
                  painter: _CrownPainter(),
                ),
              ),
            ),
            Positioned(
              left: 0,
              top: 24,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: _gold, width: 2.5),
                  boxShadow: const [
                    BoxShadow(color: Color(0x88E9BD6A), blurRadius: 14),
                  ],
                ),
                child: ClipOval(child: avatar),
              ),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: IconButton(
                onPressed: onChangePhoto,
                icon: const Icon(Icons.photo_camera, color: _gold, size: 20),
                style: IconButton.styleFrom(
                  backgroundColor: _card,
                  side: const BorderSide(color: _gold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(IconData icon, String title, String subtitle,
      {VoidCallback? onTap}) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: Color(0x80E9BD6A)),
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
          title: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: const TextStyle(color: Colors.white54, fontSize: 13),
          ),
          trailing: const Icon(Icons.chevron_right, color: _gold),
        ),
      ),
    );
  }
}

class _CrownPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final path = Path()
      ..moveTo(s.width * .18, s.height)
      ..lineTo(0, s.height * .25)
      ..lineTo(s.width * .3, s.height * .6)
      ..lineTo(s.width * .5, 0)
      ..lineTo(s.width * .7, s.height * .6)
      ..lineTo(s.width, s.height * .25)
      ..lineTo(s.width * .82, s.height)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = _gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

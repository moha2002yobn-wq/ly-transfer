
import 'package:material_ui/material_ui.dart';

class RecipientAvatar extends StatelessWidget {
  final String name;
  final double radius;

  const RecipientAvatar({super.key, required this.name, this.radius = 22});

  String get _initials {
    final parts =
    name.trim().split(' ').where((part) => part.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFFFFE3D6),
      child: Text(
        _initials,
        style: TextStyle(
          color: const Color(0xFFF26B3A),
          fontWeight: FontWeight.bold,
          fontSize: radius * 0.7,
        ),
      ),
    );
  }
}
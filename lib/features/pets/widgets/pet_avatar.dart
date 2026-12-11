import 'package:flutter/material.dart';

import '../model/pet.dart';

class PetAvatar extends StatelessWidget {
  const PetAvatar({super.key, required this.pet, this.radius = 20});

  final Pet pet;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final photo = pet.photoUrl;
    final fallback = Icon(speciesIcon(pet.species), size: radius);
    Widget child = fallback;
    if (photo != null && photo.isNotEmpty) {
      final uri = Uri.tryParse(photo);
      final data = uri?.data;
      final ImageProvider? image = data != null
          ? MemoryImage(data.contentAsBytes())
          : uri?.scheme == 'http' || uri?.scheme == 'https'
          ? NetworkImage(photo)
          : null;
      if (image != null) {
        child = ClipOval(
          child: Image(
            image: image,
            width: radius * 2,
            height: radius * 2,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => fallback,
          ),
        );
      }
    }
    return CircleAvatar(radius: radius, child: child);
  }
}

IconData speciesIcon(String species) {
  final s = species.toLowerCase();
  if (s.contains('dog')) return Icons.pets;
  if (s.contains('cat')) return Icons.emoji_nature;
  if (s.contains('bird')) return Icons.flutter_dash;
  return Icons.cruelty_free;
}

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../services/photo_service.dart';

/// Rounded photo. Falls back to an icon when there is no photo.
class PhotoBox extends StatelessWidget {
  const PhotoBox({
    super.key,
    required this.photo,
    required this.size,
    this.icon = Icons.pets,
    this.circle = false,
  });

  final String? photo;
  final double size;
  final IconData icon;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final image = PhotoService.instance.image(photo);
    final placeholder = Icon(icon, size: size * 0.45, color: AppColors.navy);
    return ClipRRect(
      borderRadius:
          BorderRadius.circular(circle ? size / 2 : AppSizes.cardRadius),
      child: Container(
        width: size,
        height: size,
        color: AppColors.peach,
        child: image == null
            ? placeholder
            : Image(
                image: image,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => placeholder,
              ),
      ),
    );
  }
}

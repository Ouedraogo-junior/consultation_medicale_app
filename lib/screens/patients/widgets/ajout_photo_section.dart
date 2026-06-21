import 'dart:io';
import 'package:flutter/material.dart';
import '../../../core/app_theme.dart';

class AjoutPhotoSection extends StatelessWidget {
  final File? photo;
  final VoidCallback onTap;

  const AjoutPhotoSection({
    super.key,
    required this.photo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surfaceContainerHigh,
              border: Border.all(
                color: AppColors.outlineVariant,
                width: 2,
                // ignore: deprecated_member_use
                style: BorderStyle.solid,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: photo != null
                ? Image.file(photo!, fit: BoxFit.cover)
                : const Icon(
                    Icons.add_a_photo_outlined,
                    size: 36,
                    color: AppColors.onSurfaceVariant,
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Ajouter une photo',
          style: AppTextStyles.labelSm.copyWith(color: AppColors.onSurfaceVariant),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
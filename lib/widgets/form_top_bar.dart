// lib/widgets/form_top_bar.dart
import 'package:flutter/material.dart';
import '../core/app_theme.dart';

class FormTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String titre;
  final List<Widget>? actions;
  final VoidCallback? onRetour;

  const FormTopBar({
    super.key,
    required this.titre,
    this.actions,
    this.onRetour,
  });

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      scrolledUnderElevation: 1,
      surfaceTintColor: AppColors.surface,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.primary),
        onPressed: onRetour ?? () => Navigator.pop(context),
      ),
      title: Text(
        titre,
        style: AppTextStyles.titleLg.copyWith(color: AppColors.primary),
      ),
      actions: actions,
    );
  }
}
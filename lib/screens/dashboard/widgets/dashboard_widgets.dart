import 'package:flutter/material.dart';
import '../../../core/app_theme.dart';

// ================================================================
// BENTO CARD — Cards résumé en haut du dashboard
// ================================================================
class BentoCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color borderColor;
  final Color backgroundColor;
  final String label;
  final String value;
  final bool isDark;

  const BentoCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.borderColor,
    required this.backgroundColor,
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 128,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: borderColor != Colors.transparent
            ? Border(left: BorderSide(color: borderColor, width: 4))
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: iconColor, size: 24),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.labelSm.copyWith(
                  color: isDark
                      ? Colors.white.withOpacity(0.75)
                      : AppColors.onSurfaceVariant,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTextStyles.titleMd.copyWith(
                  color: isDark ? Colors.white : AppColors.onSurface,
                  fontSize: isDark ? 14 : 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ================================================================
// ALERTE CARD — Cards alertes avec bordure gauche colorée
// ================================================================
enum TypeAlerte { critique, avertissement, info }

class AlerteData {
  final String titre;
  final String description;
  final String temps;
  final TypeAlerte type;

  const AlerteData({
    required this.titre,
    required this.description,
    required this.temps,
    required this.type,
  });
}

class AlerteCard extends StatelessWidget {
  final AlerteData alerte;

  const AlerteCard({super.key, required this.alerte});

  Color get _borderColor {
    switch (alerte.type) {
      case TypeAlerte.critique:      return AppColors.error;
      case TypeAlerte.avertissement: return AppColors.secondaryContainer;
      case TypeAlerte.info:          return AppColors.primary;
    }
  }

  Color get _iconColor {
    switch (alerte.type) {
      case TypeAlerte.critique:      return AppColors.error;
      case TypeAlerte.avertissement: return AppColors.secondary;
      case TypeAlerte.info:          return AppColors.primary;
    }
  }

  IconData get _icon {
    switch (alerte.type) {
      case TypeAlerte.critique:      return Icons.emergency;
      case TypeAlerte.avertissement: return Icons.warning_outlined;
      case TypeAlerte.info:          return Icons.science_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: _borderColor, width: 4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(_icon, color: _iconColor, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(alerte.titre, style: AppTextStyles.labelLg),
                    Text(alerte.temps,
                        style: AppTextStyles.labelSm.copyWith(letterSpacing: 0)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(alerte.description,
                    style: AppTextStyles.bodyMd
                        .copyWith(color: AppColors.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ================================================================
// MINI STAT CARD — Cards statistiques scrollables
// ================================================================
class MiniStatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const MiniStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 96,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: AppTextStyles.labelSm.copyWith(letterSpacing: 0.3)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
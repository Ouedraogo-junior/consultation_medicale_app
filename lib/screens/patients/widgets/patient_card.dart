import 'package:flutter/material.dart';
import '../../../core/app_theme.dart';
import '../../../models/patient.dart';

class PatientCard extends StatelessWidget {
  final Patient patient;
  final VoidCallback onTap;

  const PatientCard({
    super.key,
    required this.patient,
    required this.onTap,
  });

  // ── Helpers statut ───────────────────────────────────────────
  String get _initiales {
    final parts = patient.nomComplet.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return patient.nomComplet.substring(0, 2).toUpperCase();
  }

  String get _derniereVisiteLabel {
    if (patient.derniereVisite == null) return 'Aucune visite';
    final now = DateTime.now();
    final diff = now.difference(patient.derniereVisite!);
    if (diff.inDays == 0) return 'Aujourd\'hui';
    if (diff.inDays == 1) return 'Hier';
    if (diff.inDays < 7)  return 'Il y a ${diff.inDays} jours';
    return 'Le ${_formatDate(patient.derniereVisite!)}';
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final borderColor  = AppStyles.statutColor(patient.statut);
    final avatarBg     = AppStyles.statutBgColor(patient.statut);
    final avatarColor  = AppStyles.statutColor(patient.statut);
    final badgeLabel   = AppStyles.statutLabel(patient.statut);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border(left: BorderSide(color: borderColor, width: 4)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Avatar initiales
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                color: avatarBg,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  _initiales,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: avatarColor,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Infos
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          patient.nomComplet,
                          style: AppTextStyles.titleMd,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _StatutBadge(statut: patient.statut, label: badgeLabel),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined,
                          size: 14, color: AppColors.outline),
                      const SizedBox(width: 4),
                      Text(
                        'Dernière visite : $_derniereVisiteLabel',
                        style: AppTextStyles.labelSm.copyWith(
                            color: AppColors.onSurfaceVariant, letterSpacing: 0.2),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, color: AppColors.outline),
          ],
        ),
      ),
    );
  }
}

// ── Badge statut ─────────────────────────────────────────────
class _StatutBadge extends StatelessWidget {
  final String statut;
  final String label;

  const _StatutBadge({required this.statut, required this.label});

  @override
  Widget build(BuildContext context) {
    final color = AppStyles.statutColor(statut);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
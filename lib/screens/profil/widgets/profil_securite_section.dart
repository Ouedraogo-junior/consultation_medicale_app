import 'package:flutter/material.dart';
import '../../../core/app_theme.dart';

class ProfilSecuriteSection extends StatelessWidget {
  final bool biometrieActivee;
  final ValueChanged<bool> onToggleBiometrie;
  final VoidCallback onChangerMotDePasse;
  final VoidCallback onGererRgpd;

  const ProfilSecuriteSection({
    super.key,
    required this.biometrieActivee,
    required this.onToggleBiometrie,
    required this.onChangerMotDePasse,
    required this.onGererRgpd,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Sécurité & Confidentialité',
              style:
                  AppTextStyles.titleLg.copyWith(color: AppColors.primary)),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerHigh.withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: AppColors.outlineVariant.withOpacity(0.4)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                // Biométrie
                _SecuriteItem(
                  icon: Icons.fingerprint_outlined,
                  titre: 'Biométrie',
                  sousTitre: 'Face ID / Empreinte digitale',
                  hasBorder: true,
                  trailing: Switch(
                    value: biometrieActivee,
                    onChanged: onToggleBiometrie,
                    activeColor: Colors.white,
                    activeTrackColor: AppColors.primaryContainer,
                    inactiveThumbColor: Colors.white,
                    inactiveTrackColor: AppColors.outlineVariant,
                    trackOutlineColor:
                        WidgetStateProperty.all(Colors.transparent),
                  ),
                ),
                // Mot de passe
                _SecuriteItem(
                  icon: Icons.lock_outline,
                  titre: 'Mot de passe',
                  sousTitre: 'Modifier votre mot de passe',
                  hasBorder: true,
                  onTap: onChangerMotDePasse,
                  trailing: const Icon(Icons.chevron_right,
                      color: AppColors.outlineVariant),
                ),
                // RGPD
                _SecuriteItem(
                  icon: Icons.shield_outlined,
                  titre: 'Confidentialité',
                  sousTitre: 'Gérer consentement RGPD',
                  hasBorder: false,
                  onTap: onGererRgpd,
                  trailing: const Icon(Icons.chevron_right,
                      color: AppColors.outlineVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SecuriteItem extends StatelessWidget {
  final IconData icon;
  final String titre;
  final String sousTitre;
  final bool hasBorder;
  final Widget trailing;
  final VoidCallback? onTap;

  const _SecuriteItem({
    required this.icon,
    required this.titre,
    required this.sousTitre,
    required this.hasBorder,
    required this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: hasBorder
          ? const BorderRadius.vertical(top: Radius.circular(12))
          : const BorderRadius.vertical(bottom: Radius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: hasBorder
            ? const BoxDecoration(
                border: Border(
                  bottom:
                      BorderSide(color: AppColors.outlineVariant),
                ),
              )
            : null,
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primaryContainer.withOpacity(0.1),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Icon(icon,
                  color: AppColors.primaryContainer, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titre,
                      style: AppTextStyles.bodyLg
                          .copyWith(fontWeight: FontWeight.w600)),
                  Text(sousTitre,
                      style: AppTextStyles.labelSm
                          .copyWith(letterSpacing: 0.2)),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import '../../../core/app_theme.dart';
import '../../../models/utilisateur.dart';

class ProfilHeaderInfos extends StatelessWidget {
  final Utilisateur user;
  final VoidCallback onModifier;
  final VoidCallback onPhoto;

  const ProfilHeaderInfos({
    super.key,
    required this.user,
    required this.onModifier,
    required this.onPhoto,
  });

  String _initiales(String nom) {
    final parts = nom.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return nom.substring(0, 2).toUpperCase();
  }

  String _roleLabel() {
    switch (user.role) {
      case RoleUtilisateur.medecin:
        return user.specialite ?? 'Médecin';
      case RoleUtilisateur.infirmier:
        return 'Infirmier(e)';
      case RoleUtilisateur.patient:
        return 'Patient';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHero(),
        const SizedBox(height: 24),
        _buildInfosPersonnelles(),
      ],
    );
  }

  Widget _buildHero() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Fond ellipse gradient (opacité 10% comme la maquette)
        ClipPath(
          clipper: _EllipseClipper(),
          child: Container(
            width: double.infinity,
            height: 160,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, AppColors.primaryContainer],
              ),
            ),
            foregroundDecoration: const BoxDecoration(
              color: Color(0xE6FFFFFF), // blanc à ~90% → gradient visible à ~10%
            ),
          ),
        ),
        // Contenu centré
        SizedBox(
          width: double.infinity,
          child: Column(
            children: [
              const SizedBox(height: 32),
              // Avatar
              Stack(
                children: [
                  Container(
                    width: 112,
                    height: 112,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.surface, width: 4),
                      color: AppColors.surfaceContainerHigh,
                    ),
                    child: Center(
                      child: Text(
                        _initiales(user.nomComplet),
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 2,
                    right: 2,
                    child: GestureDetector(
                      onTap: onPhoto,
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.photo_camera_outlined,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Nom
              Text(
                user.nomComplet,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.56,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 6),
              // Badge rôle
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.secondaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.medical_services,
                        size: 14, color: Color(0xFF241A00)),
                    const SizedBox(width: 4),
                    Text(
                      _roleLabel(),
                      style: AppTextStyles.labelSm.copyWith(
                        color: const Color(0xFF241A00),
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfosPersonnelles() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text('Informations personnelles',
                  style: AppTextStyles.titleLg
                      .copyWith(color: AppColors.primary)),
              TextButton.icon(
                onPressed: onModifier,
                icon: const Icon(Icons.edit_outlined,
                    size: 16, color: AppColors.primaryContainer),
                label: Text(
                  'Modifier',
                  style: AppTextStyles.labelLg.copyWith(
                    color: AppColors.primaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (user.specialite != null && user.specialite!.isNotEmpty)
                  _InfoRow(
                      label: 'Spécialité',
                      value: user.specialite!,
                      hasBorder: true),
                if (user.telephone != null && user.telephone!.isNotEmpty)
                  _InfoRow(
                      label: 'Téléphone',
                      value: user.telephone!,
                      hasBorder: true),
                _InfoRow(label: 'Email', value: user.email, hasBorder: false),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Info row ─────────────────────────────────────────────────────
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool hasBorder;

  const _InfoRow({
    required this.label,
    required this.value,
    required this.hasBorder,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: hasBorder
          ? const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.outlineVariant),
              ),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: AppTextStyles.labelSm.copyWith(
              color: AppColors.outline,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 4),
          Text(value, style: AppTextStyles.bodyLg),
        ],
      ),
    );
  }
}

// ── Clipper ellipse (reproduit ellipse(110% 100% at 50% 0%)) ────
class _EllipseClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.addOval(Rect.fromCenter(
      center: Offset(size.width / 2, 0),
      width: size.width * 1.2,
      height: size.height * 2,
    ));
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
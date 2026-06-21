import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:local_auth/local_auth.dart';

import '../../core/app_theme.dart';
import '../../models/utilisateur.dart';
import '../../services/auth_service.dart';
import '../auth/login_screen.dart';
import 'widgets/profil_header_infos.dart';
import 'widgets/profil_securite_section.dart';
import 'widgets/profil_edit_sheet.dart';
import 'widgets/changer_mot_de_passe_sheet.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  final _localAuth = LocalAuthentication();
  Utilisateur? get _user => AuthService.instance.utilisateurCourant;

  // ── Biométrie ────────────────────────────────────────────────
  Future<void> _toggleBiometrie(bool valeur) async {
    if (valeur) {
      final canAuth = await _localAuth.canCheckBiometrics;
      if (!canAuth) {
        _showSnack('Biométrie non disponible sur cet appareil');
        return;
      }
      final ok = await _localAuth.authenticate(
        localizedReason: 'Activez la biométrie pour HealthSync',
        options: const AuthenticationOptions(biometricOnly: true),
      );
      if (!ok) return;
    }
    _user
      ?..biometrieActivee = valeur
      ..save();
    setState(() {});
  }

  // ── Edition profil ───────────────────────────────────────────
  void _ouvrirEdition() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => ProfilEditSheet(
        user: _user!,
        onSaved: () {
          setState(() {});
          _showSnack('Profil mis à jour avec succès');
        },
      ),
    );
  }

  // ── Mot de passe ─────────────────────────────────────────────
  void _changerMotDePasse() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => ChangerMotDePasseSheet(user: _user!),
    );
  }

  // ── RGPD ────────────────────────────────────────────────────
  void _gererRgpd() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Consentement RGPD', style: AppTextStyles.titleMd),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Vous avez accepté la politique de protection des données.',
              style: AppTextStyles.bodyMd
                  .copyWith(color: AppColors.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            Text('Date d\'acceptation :',
                style: AppTextStyles.labelSm
                    .copyWith(letterSpacing: 0.3)),
            const SizedBox(height: 4),
            Text(
              Hive.box('settings').get('rgpd_date_acceptation',
                  defaultValue: 'Non renseignée') as String,
              style: AppTextStyles.bodyMd,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Fermer',
                style: AppTextStyles.labelLg
                    .copyWith(color: AppColors.onSurfaceVariant)),
          ),
          TextButton(
            onPressed: () async {
              await Hive.box('settings').put('rgpd_accepte', false);
              if (mounted) {
                Navigator.pop(context);
                _showSnack('Consentement révoqué. Reconnexion requise.');
                await Future.delayed(const Duration(seconds: 1));
                _deconnecter();
              }
            },
            child: Text('Révoquer',
                style: AppTextStyles.labelLg
                    .copyWith(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  // ── Déconnexion ──────────────────────────────────────────────
  Future<void> _deconnecter() async {
    await AuthService.instance.deconnecter();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    }
  }

  void _confirmerDeconnexion() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Se déconnecter ?', style: AppTextStyles.titleMd),
        content: Text(
          'Vous serez redirigé vers l\'écran de connexion.',
          style: AppTextStyles.bodyMd
              .copyWith(color: AppColors.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler',
                style: AppTextStyles.labelLg
                    .copyWith(color: AppColors.onSurfaceVariant)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deconnecter();
            },
            child: Text('Déconnecter',
                style: AppTextStyles.labelLg
                    .copyWith(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  void _showSnack(String msg) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(msg)));

  // ── Build ────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final user = _user;
    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProfilHeaderInfos(
                user: user,
                onModifier: _ouvrirEdition,
                onPhoto: () {},
              ),
              const SizedBox(height: 32),
              ProfilSecuriteSection(
                biometrieActivee: user.biometrieActivee,
                onToggleBiometrie: _toggleBiometrie,
                onChangerMotDePasse: _changerMotDePasse,
                onGererRgpd: _gererRgpd,
              ),
              const SizedBox(height: 40),
              _buildLogout(),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  'Version 1.0.0 — HealthSync',
                  style: AppTextStyles.labelSm.copyWith(letterSpacing: 0.3),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogout() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton.icon(
          onPressed: _confirmerDeconnexion,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.error,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            elevation: 2,
          ),
          icon: const Icon(Icons.logout_outlined, size: 20),
          label: Text(
            'Se déconnecter',
            style: AppTextStyles.bodyLg
                .copyWith(color: Colors.white, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
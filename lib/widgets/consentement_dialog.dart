import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../core/app_theme.dart';

class ConsentementDialog extends StatefulWidget {
  const ConsentementDialog({super.key});

  static Future<bool> afficher(BuildContext context) async {
    final box = Hive.box('settings');
    final dejaAccepte = box.get('rgpd_accepte', defaultValue: false) as bool;
    if (dejaAccepte) return true;

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const ConsentementDialog(),
    );
    return result ?? false;
  }

  @override
  State<ConsentementDialog> createState() => _ConsentementDialogState();
}

class _ConsentementDialogState extends State<ConsentementDialog> {
  bool _accepted = false;

  Future<void> _accepter() async {
    final box = Hive.box('settings');
    await box.put('rgpd_accepte', true);
    await box.put('rgpd_date_acceptation', DateTime.now().toIso8601String());
    if (mounted) Navigator.of(context).pop(true);
  }

  void _refuser() => Navigator.of(context).pop(false);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(),
          _buildBody(),
          _buildCheckbox(),
          _buildActions(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      decoration: const BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.shield_outlined, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Protection de vos données',
                  style: TextStyle(
                    fontFamily: 'Inter', fontSize: 18,
                    fontWeight: FontWeight.w700, color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Conformément au Règlement Général sur la Protection des Données (RGPD)',
            style: AppTextStyles.caption.copyWith(color: Colors.white.withOpacity(0.75)),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.45),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSection(Icons.storage_outlined,      'Données collectées',
                'Identité (nom, prénom, date de naissance), coordonnées de contact, données médicales (antécédents, signes vitaux, ordonnances) et historique des consultations.'),
            _buildDivider(),
            _buildSection(Icons.medical_services_outlined, 'Finalité du traitement',
                'Vos données sont utilisées exclusivement pour assurer le suivi médical, la gestion des consultations et la prise de rendez-vous dans le cadre de HealthSync.'),
            _buildDivider(),
            _buildSection(Icons.person_outlined,       'Vos droits',
                'Vous disposez d\'un droit d\'accès, de rectification, de suppression et de portabilité de vos données. Vous pouvez exercer ces droits à tout moment depuis votre profil.'),
            _buildDivider(),
            _buildSection(Icons.schedule_outlined,     'Durée de conservation',
                'Vos données médicales sont conservées pendant 10 ans conformément à la réglementation en vigueur. Vous pouvez en demander la suppression anticipée.'),
            _buildDivider(),
            // _buildSection(Icons.business_outlined,     'Responsable du traitement',
            //     'HealthSync — Master Télémédecine & e-Santé.\nEncadrant : Dr Ing. D. Serge Lebian Wilfried NIKIEMA\nContact : lebianwill@gmail.com'),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(IconData icon, String titre, String contenu) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32, height: 32,
            margin: const EdgeInsets.only(top: 2),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, color: AppColors.primary, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titre,
                    style: AppTextStyles.bodyMd.copyWith(
                        fontWeight: FontWeight.w600, color: AppColors.primary)),
                const SizedBox(height: 4),
                Text(contenu, style: AppTextStyles.bodySm),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() => const Divider(color: AppColors.outlineVariant, height: 1);

  Widget _buildCheckbox() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 16, 0),
      child: Row(
        children: [
          Checkbox(
            value: _accepted,
            onChanged: (v) => setState(() => _accepted = v ?? false),
          ),
          const Expanded(
            child: Text(
              'J\'ai lu et j\'accepte la politique de protection des données',
              style: TextStyle(fontFamily: 'Inter', fontSize: 13,
                  color: AppColors.onSurface, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _refuser,
              style: AppStyles.outlinedButton(),
              child: Text('Refuser', style: AppTextStyles.labelLg),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: _accepted ? _accepter : null,
              style: AppStyles.primaryButton(height: 44),
              child: Text('Accepter et continuer',
                  style: AppTextStyles.labelLg.copyWith(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}
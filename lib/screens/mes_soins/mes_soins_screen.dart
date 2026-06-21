import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../core/app_theme.dart';
import '../../models/consultation.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_top_bar.dart';
import '../consultations/widgets/consultation_card.dart';
import '../consultations/widgets/consultations_helpers.dart';

class MesSoinsScreen extends StatefulWidget {
  const MesSoinsScreen({super.key});

  @override
  State<MesSoinsScreen> createState() => _MesSoinsScreenState();
}

class _MesSoinsScreenState extends State<MesSoinsScreen> {
  static const _filtres = ['Toutes', 'Urgences', 'Contrôles', 'Vaccination'];
  String _filtreActif = 'Toutes';

  String? get _patientId =>
      AuthService.instance.utilisateurCourant?.id;

  bool _correspondAuFiltre(Consultation c) {
    if (_filtreActif == 'Toutes') return true;
    final motif = c.motif.toLowerCase();
    switch (_filtreActif) {
      case 'Urgences':    return motif.contains('urgence');
      case 'Contrôles':   return motif.contains('routine') ||
                                 motif.contains('contrôle') ||
                                 motif.contains('controle') ||
                                 motif.contains('suivi');
      case 'Vaccination': return motif.contains('vaccin');
      default:            return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppTopBar(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mes soins',
                    style: AppTextStyles.headlineMd
                        .copyWith(color: AppColors.primary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Historique de vos consultations médicales.',
                    style: AppTextStyles.bodyMd
                        .copyWith(color: AppColors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildFiltres(),
            const SizedBox(height: 12),
            Expanded(child: _buildListe()),
          ],
        ),
      ),
    );
  }

  Widget _buildFiltres() {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _filtres.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final filtre = _filtres[i];
          final actif = filtre == _filtreActif;
          return GestureDetector(
            onTap: () => setState(() => _filtreActif = filtre),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              decoration: BoxDecoration(
                color: actif
                    ? AppColors.primary
                    : AppColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                filtre,
                style: AppTextStyles.labelLg.copyWith(
                  color: actif
                      ? AppColors.onPrimary
                      : AppColors.onSurfaceVariant,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildListe() {
    final patientId = _patientId;
    if (patientId == null) {
      return const SizedBox.shrink();
    }

    return ValueListenableBuilder<Box<Consultation>>(
      valueListenable:
          Hive.box<Consultation>('consultations').listenable(),
      builder: (context, box, _) {
        final consultations = box.values
            .where((c) => c.patientId == patientId)
            .where(_correspondAuFiltre)
            .toList()
          ..sort((a, b) => b.dateHeure.compareTo(a.dateHeure));

        if (consultations.isEmpty) {
          return ConsultationsEmpty(
            estVueGlobale: false,
            nomPatient: AuthService.instance.utilisateurCourant?.nomComplet,
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
          itemCount: consultations.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) => ConsultationCard(
            consultation: consultations[i],
            afficherPatient: false,
          ),
        );
      },
    );
  }
}
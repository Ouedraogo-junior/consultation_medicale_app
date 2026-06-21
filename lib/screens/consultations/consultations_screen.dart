import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../core/app_theme.dart';
import '../../models/consultation.dart';
import '../../models/patient.dart';
// import '../../services/auth_service.dart';
import '../../widgets/app_top_bar.dart';
// import 'ajout_consultation_screen.dart';
import 'widgets/consultation_card.dart';
import 'widgets/consultations_helpers.dart';

class ConsultationsScreen extends StatefulWidget {
  final Patient? patient;
  const ConsultationsScreen({super.key, this.patient});

  @override
  State<ConsultationsScreen> createState() => _ConsultationsScreenState();
}

class _ConsultationsScreenState extends State<ConsultationsScreen> {
  static const _filtres = ['Toutes', 'Urgences', 'Contrôles', 'Vaccination'];
  String _filtreActif = 'Toutes';

  bool get _estVueGlobale => widget.patient == null;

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

  // void _ouvrirRecherchePatient() {
  //   showModalBottomSheet(
  //     context: context,
  //     isScrollControlled: true,
  //     backgroundColor: AppColors.surface,
  //     shape: const RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
  //     ),
  //     builder: (_) => RecherchePatientSheet(
  //       onPatientSelectionne: (patient) {
  //         Navigator.pop(context);
  //         Navigator.push(context, MaterialPageRoute(
  //           builder: (_) => AjoutConsultationScreen(patient: patient),
  //         ));
  //       },
  //     ),
  //   );
  // }

  // void _nouvelleConsultation() {
  //   if (_estVueGlobale) {
  //     _ouvrirRecherchePatient();
  //   } else {
  //     Navigator.push(context, MaterialPageRoute(
  //       builder: (_) => AjoutConsultationScreen(patient: widget.patient!),
  //     ));
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    // final peutAjouter =
    //     AuthService.instance.utilisateurCourant?.peutAjouterConsultation ?? false;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_estVueGlobale) const AppTopBar() else _buildHeader(context),
            _buildSousTitre(),
            const SizedBox(height: 12),
            _buildFiltres(),
            const SizedBox(height: 12),
            Expanded(child: _buildListe()),
          ],
        ),
      ),
      // floatingActionButton: peutAjouter
      //     ? FloatingActionButton.extended(
      //         onPressed: _nouvelleConsultation,
      //         backgroundColor: AppColors.primaryContainer,
      //         foregroundColor: AppColors.onPrimary,
      //         icon: const Icon(Icons.add),
      //         label: const Text('Nouvelle consultation'),
      //       )
      //     : null,
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.primary),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.patient!.nomComplet,
                    style: AppTextStyles.titleLg
                        .copyWith(color: AppColors.primary)),
                Text('Historique des consultations',
                    style: AppTextStyles.labelSm
                        .copyWith(letterSpacing: 0.2)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSousTitre() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        _estVueGlobale
            ? 'Toutes les consultations enregistrées.'
            : 'Historique complet des suivis cliniques.',
        style: AppTextStyles.bodyMd
            .copyWith(color: AppColors.onSurfaceVariant),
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              decoration: BoxDecoration(
                color: actif ? AppColors.primary : AppColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(filtre,
                  style: AppTextStyles.labelLg.copyWith(
                    color: actif
                        ? AppColors.onPrimary
                        : AppColors.onSurfaceVariant,
                  )),
            ),
          );
        },
      ),
    );
  }

  Widget _buildListe() {
    return ValueListenableBuilder<Box<Consultation>>(
      valueListenable: Hive.box<Consultation>('consultations').listenable(),
      builder: (context, box, _) {
        final consultations = box.values
            .where((c) => widget.patient == null ||
                c.patientId == widget.patient!.id)
            .where(_correspondAuFiltre)
            .toList()
          ..sort((a, b) => b.dateHeure.compareTo(a.dateHeure));

        if (consultations.isEmpty) {
          return ConsultationsEmpty(
            estVueGlobale: _estVueGlobale,
            nomPatient: widget.patient?.nomComplet,
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
          itemCount: consultations.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) => ConsultationCard(
            consultation: consultations[i],
            afficherPatient: _estVueGlobale,
          ),
        );
      },
    );
  }
}
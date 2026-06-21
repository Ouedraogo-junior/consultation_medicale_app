import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../core/app_theme.dart';
import '../../models/consultation.dart';
import '../../models/patient.dart';
import '../../models/rendez_vous.dart';
import '../../models/utilisateur.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_top_bar.dart';
import 'widgets/dashboard_bento_section.dart';
import 'widgets/dashboard_alertes_section.dart';
import 'widgets/dashboard_stats_section.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Utilisateur? get _user => AuthService.instance.utilisateurCourant;

  String get _sousTitre {
    switch (_user?.role) {
      case RoleUtilisateur.patient:   return 'Votre espace de suivi médical.';
      case RoleUtilisateur.infirmier: return 'Voici les tâches et alertes du jour.';
      default:                        return 'Voici vos activités pour aujourd\'hui.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Box<Consultation>>(
      valueListenable: Hive.box<Consultation>('consultations').listenable(),
      builder: (context, consultBox, _) {
        return ValueListenableBuilder<Box<RendezVous>>(
          valueListenable: Hive.box<RendezVous>('rendezVous').listenable(),
          builder: (context, rdvBox, _) {
            return ValueListenableBuilder<Box<Patient>>(
              valueListenable: Hive.box<Patient>('patients').listenable(),
              builder: (context, patientBox, _) {
                final consultations = consultBox.values.toList();
                final rdvs         = rdvBox.values.toList();
                final patients     = patientBox.values.toList();

                return Scaffold(
                  backgroundColor: AppColors.surface,
                  body: SafeArea(
                    bottom: false,
                    child: Column(
                      children: [
                        const AppTopBar(),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildWelcome(),
                              const SizedBox(height: 16),
                              DashboardBentoSection(
                                consultations: consultations,
                                rdvs: rdvs,
                                patients: patients,
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                DashboardAlertesSection(
                                  consultations: consultations,
                                  rdvs: rdvs,
                                  patients: patients,
                                ),
                                const SizedBox(height: 24),
                                DashboardStatsSection(
                                  consultations: consultations,
                                  rdvs: rdvs,
                                  patients: patients,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildWelcome() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tableau de bord',
          style: AppTextStyles.headlineMd.copyWith(color: AppColors.primary),
        ),
        const SizedBox(height: 2),
        Text(
          _sousTitre,
          style: AppTextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
        ),
      ],
    );
  }
}
import 'package:flutter/material.dart';
import '../../../core/app_theme.dart';
import '../../../models/consultation.dart';
import '../../../models/patient.dart';
import '../../../models/rendez_vous.dart';
import '../../../models/utilisateur.dart';
import '../../../services/auth_service.dart';
import 'dashboard_widgets.dart';

class DashboardStatsSection extends StatelessWidget {
  final List<Consultation> consultations;
  final List<RendezVous> rdvs;
  final List<Patient> patients;

  const DashboardStatsSection({
    super.key,
    required this.consultations,
    required this.rdvs,
    required this.patients,
  });

  Utilisateur? get _user => AuthService.instance.utilisateurCourant;

  @override
  Widget build(BuildContext context) {
    final user = _user;
    final isPatient   = user?.role == RoleUtilisateur.patient;
    final isInfirmier = user?.role == RoleUtilisateur.infirmier;
    final debutSemaine = _debutSemaine();

    final String grand;
    final String grandLabel;
    final List<(String, String, Color)> miniCards;

    if (isPatient && user != null) {
      final debutMois = DateTime(DateTime.now().year, DateTime.now().month, 1);
      final n = consultations
          .where((c) => c.patientId == user.id && c.dateHeure.isAfter(debutMois))
          .length;
      grand = '$n';
      grandLabel = 'Consultations ce mois';

      final mesConsultations = consultations
          .where((c) => c.patientId == user.id)
          .toList()
        ..sort((a, b) => b.dateHeure.compareTo(a.dateHeure));
      final derniere = mesConsultations.isNotEmpty ? mesConsultations.first : null;
      final glycemie = derniere?.signesVitaux['glycemie'];
      final sys      = derniere?.signesVitaux['tension_sys'];
      final dia      = derniere?.signesVitaux['tension_dia'];

      miniCards = [
        ('Glycémie', glycemie != null ? '${glycemie.toStringAsFixed(1)}g/L' : '—',
            AppColors.secondary),
        ('Tension',
            (sys != null && dia != null) ? '${sys.toInt()}/${dia.toInt()}' : '—',
            AppColors.primary),
        ('IMC', '—', AppColors.statutVert),
      ];
    } else if (isInfirmier) {
      final traites = rdvs
          .where((r) =>
              r.dateHeure.isAfter(debutSemaine) &&
              r.statut == StatutRdv.effectue)
          .length;
      final urgent   = patients.where((p) => p.statut == 'rouge').length;
      final planifies = rdvs
          .where((r) => r.statut == StatutRdv.planifie && r.estAVenir)
          .length;

      grand = '$traites';
      grandLabel = 'RDV traités cette semaine';
      miniCards = [
        ('Urgent',  '$urgent',   AppColors.error),
        ('Planifié','$planifies', AppColors.secondary),
        ('Fait',    '$traites',  AppColors.statutVert),
      ];
    } else {
      final patientsVus = consultations
          .where((c) =>
              c.medecinId == user?.id &&
              c.dateHeure.isAfter(debutSemaine))
          .map((c) => c.patientId)
          .toSet()
          .length;
      final urgent   = patients.where((p) => p.statut == 'rouge').length;
      final suivi    = patients.where((p) => p.statut == 'orange').length;
      final nouveaux = _nouveauxPatients(debutSemaine);

      grand = '$patientsVus';
      grandLabel = 'Patients vus cette semaine';
      miniCards = [
        ('Urgent',  '$urgent',   AppColors.error),
        ('Suivi',   '$suivi',    AppColors.secondary),
        ('Nouveau', '$nouveaux', AppColors.primary),
      ];
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'STATISTIQUES DU JOUR',
            style: AppTextStyles.labelSm
                .copyWith(color: AppColors.primary, letterSpacing: 1.2),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                grand,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 42,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                  height: 1,
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  grandLabel,
                  style: AppTextStyles.bodyMd
                      .copyWith(color: AppColors.onSurfaceVariant),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: miniCards
                  .map((c) => MiniStatCard(
                        label: c.$1,
                        value: c.$2,
                        valueColor: c.$3,
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────
  DateTime _debutSemaine() {
    final now = DateTime.now();
    final lundi = now.subtract(Duration(days: now.weekday - 1));
    return DateTime(lundi.year, lundi.month, lundi.day);
  }

  int _nouveauxPatients(DateTime debutSemaine) {
    final premiere = <String, DateTime>{};
    for (final c in consultations) {
      final existante = premiere[c.patientId];
      if (existante == null || c.dateHeure.isBefore(existante)) {
        premiere[c.patientId] = c.dateHeure;
      }
    }
    return premiere.values.where((d) => d.isAfter(debutSemaine)).length;
  }
}
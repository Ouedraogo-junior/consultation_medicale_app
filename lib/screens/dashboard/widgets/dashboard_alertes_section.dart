import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/app_theme.dart';
import '../../../models/consultation.dart';
import '../../../models/patient.dart';
import '../../../models/rendez_vous.dart';
import '../../../models/utilisateur.dart';
import '../../../services/auth_service.dart';
import 'dashboard_widgets.dart';

class DashboardAlertesSection extends StatelessWidget {
  final List<Consultation> consultations;
  final List<RendezVous> rdvs;
  final List<Patient> patients;

  static const _seuilTensionSys = 140.0;
  static const _seuilTensionDia = 90.0;
  static const _seuilGlycemie   = 1.4;
  static const _seuilFreqBasse  = 50.0;
  static const _seuilFreqHaute  = 100.0;

  const DashboardAlertesSection({
    super.key,
    required this.consultations,
    required this.rdvs,
    required this.patients,
  });

  Utilisateur? get _user => AuthService.instance.utilisateurCourant;

  List<AlerteData> get _toutesAlertes {
    final user = _user;
    if (user?.role == RoleUtilisateur.patient && user != null) {
      return _alertesPatient(user);
    }
    return _alertesVitales();
  }

  @override
  Widget build(BuildContext context) {
    final apercu = _toutesAlertes.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Alertes récentes', style: AppTextStyles.titleLg),
            TextButton(
              onPressed: () => _ouvrirToutesAlertes(context),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 36),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text('Voir tout', style: AppTextStyles.labelLg),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (apercu.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Aucune alerte pour le moment.',
              style: AppTextStyles.bodyMd
                  .copyWith(color: AppColors.onSurfaceVariant),
            ),
          )
        else
          ...apercu.map((a) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AlerteCard(alerte: a),
              )),
      ],
    );
  }

  void _ouvrirToutesAlertes(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _ToutesAlertesSheet(alertes: _toutesAlertes),
    );
  }

  // ── Alertes signes vitaux (médecin/infirmier) ─────────────────
  List<AlerteData> _alertesVitales() {
    final limite = DateTime.now().subtract(const Duration(days: 7));
    final brut = <MapEntry<DateTime, AlerteData>>[];

    for (final c in consultations.where((c) => c.dateHeure.isAfter(limite))) {
      final nom = _nomPatient(c.patientId);
      final sv  = c.signesVitaux;

      final sys = sv['tension_sys'];
      final dia = sv['tension_dia'];
      if ((sys != null && sys >= _seuilTensionSys) ||
          (dia != null && dia >= _seuilTensionDia)) {
        brut.add(MapEntry(
          c.dateHeure,
          AlerteData(
            titre: 'Tension artérielle élevée',
            temps: _ilYA(c.dateHeure),
            type: TypeAlerte.critique,
            description:
                '$nom : ${sys?.toInt() ?? "-"}/${dia?.toInt() ?? "-"} mmHg.',
          ),
        ));
      }

      final glycemie = sv['glycemie'];
      if (glycemie != null && glycemie >= _seuilGlycemie) {
        brut.add(MapEntry(
          c.dateHeure,
          AlerteData(
            titre: 'Glycémie élevée',
            temps: _ilYA(c.dateHeure),
            type: TypeAlerte.avertissement,
            description: '$nom : glycémie à ${glycemie.toStringAsFixed(2)} g/L.',
          ),
        ));
      }

      final freq = sv['frequence'];
      if (freq != null && (freq < _seuilFreqBasse || freq > _seuilFreqHaute)) {
        brut.add(MapEntry(
          c.dateHeure,
          AlerteData(
            titre: 'Fréquence cardiaque anormale',
            temps: _ilYA(c.dateHeure),
            type: TypeAlerte.avertissement,
            description: '$nom : ${freq.toInt()} bpm.',
          ),
        ));
      }
    }

    brut.sort((a, b) => b.key.compareTo(a.key));
    return brut.map((e) => e.value).toList();
  }

  // ── Alertes patient ───────────────────────────────────────────
  List<AlerteData> _alertesPatient(Utilisateur user) {
    final alertes = <AlerteData>[];

    final rdv = _prochainRdv(user);
    if (rdv != null) {
      alertes.add(AlerteData(
        titre: 'Prochain rendez-vous',
        temps: _dansCombienDeTemps(rdv.dateHeure),
        type: TypeAlerte.info,
        description:
            '${rdv.motif} prévu ${_libelleJour(rdv.dateHeure)} à '
            '${DateFormat('HH\'h\'mm').format(rdv.dateHeure)}.',
      ));
    }

    try {
      final fiche = patients.firstWhere((p) => p.id == user.id);
      if (fiche.traitements != null && fiche.traitements!.trim().isNotEmpty) {
        alertes.add(AlerteData(
          titre: 'Traitement en cours',
          temps: '',
          type: TypeAlerte.avertissement,
          description: fiche.traitements!,
        ));
      }
    } catch (_) {}

    return alertes;
  }

  // ── Helpers ───────────────────────────────────────────────────
  String _nomPatient(String id) {
    try {
      return patients.firstWhere((p) => p.id == id).nomComplet;
    } catch (_) {
      return 'Patient inconnu';
    }
  }

  RendezVous? _prochainRdv(Utilisateur user) {
    final pertinents = rdvs
        .where((r) => r.estAVenir && r.patientId == user.id)
        .toList()
      ..sort((a, b) => a.dateHeure.compareTo(b.dateHeure));
    return pertinents.isNotEmpty ? pertinents.first : null;
  }

  String _ilYA(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes}m';
    if (diff.inHours < 24)   return 'Il y a ${diff.inHours}h';
    return 'Il y a ${diff.inDays}j';
  }

  String _dansCombienDeTemps(DateTime date) {
    final diff = date.difference(DateTime.now());
    if (diff.inHours < 24) return 'Dans ${diff.inHours}h';
    return 'Dans ${diff.inDays}j';
  }

  String _libelleJour(DateTime date) {
    final now = DateTime.now();
    final j = DateTime(date.year, date.month, date.day);
    final aujourdHui = DateTime(now.year, now.month, now.day);
    final diff = j.difference(aujourdHui).inDays;
    if (diff == 0) return 'Aujourd\'hui';
    if (diff == 1) return 'Demain';
    return DateFormat('d MMM', 'fr_FR').format(date);
  }
}

// ── Bottom sheet toutes alertes ───────────────────────────────
class _ToutesAlertesSheet extends StatelessWidget {
  final List<AlerteData> alertes;
  const _ToutesAlertesSheet({required this.alertes});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      expand: false,
      builder: (_, controller) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Row(
              children: [
                Text('Toutes les alertes', style: AppTextStyles.titleLg),
                const Spacer(),
                Text('${alertes.length} alerte(s)',
                    style: AppTextStyles.labelSm
                        .copyWith(color: AppColors.onSurfaceVariant)),
              ],
            ),
            const SizedBox(height: 16),
            if (alertes.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Column(
                    children: [
                      const Icon(Icons.check_circle_outline,
                          size: 48, color: AppColors.statutVert),
                      const SizedBox(height: 12),
                      Text('Aucune alerte récente',
                          style: AppTextStyles.bodyMd.copyWith(
                              color: AppColors.onSurfaceVariant)),
                    ],
                  ),
                ),
              )
            else
              Expanded(
                child: ListView.separated(
                  controller: controller,
                  itemCount: alertes.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) => AlerteCard(alerte: alertes[i]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
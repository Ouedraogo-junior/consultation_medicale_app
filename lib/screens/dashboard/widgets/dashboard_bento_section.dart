import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/app_theme.dart';
import '../../../models/consultation.dart';
import '../../../models/patient.dart';
import '../../../models/rendez_vous.dart';
import '../../../models/utilisateur.dart';
import '../../../services/auth_service.dart';
import 'dashboard_widgets.dart';

class DashboardBentoSection extends StatelessWidget {
  final List<Consultation> consultations;
  final List<RendezVous> rdvs;
  final List<Patient> patients;

  const DashboardBentoSection({
    super.key,
    required this.consultations,
    required this.rdvs,
    required this.patients,
  });

  Utilisateur? get _user => AuthService.instance.utilisateurCourant;

  @override
  Widget build(BuildContext context) {
    final user = _user;
    final isPatient = user?.role == RoleUtilisateur.patient;
    final isInfirmier = user?.role == RoleUtilisateur.infirmier;

    final String valeurPrincipale;
    if (isPatient && user != null) {
      final fiche = _ficheDe(user.id);
      valeurPrincipale = switch (fiche?.statut) {
        'rouge'  => 'Critique',
        'orange' => 'À surveiller',
        _        => 'Stable',
      };
    } else if (isInfirmier) {
      final n = rdvs
          .where((r) => _estAujourdHui(r.dateHeure) && r.statut != StatutRdv.annule)
          .length;
      valeurPrincipale = '$n soins';
    } else {
      final n = consultations
          .where((c) => c.medecinId == user?.id && _estAujourdHui(c.dateHeure))
          .length;
      valeurPrincipale = '$n aujourd\'hui';
    }

    final prochainRdv = _prochainRdv();

    return Row(
      children: [
        Expanded(
          child: BentoCard(
            icon: isPatient
                ? Icons.favorite_border
                : Icons.medical_services_outlined,
            iconColor: AppColors.secondary,
            borderColor: AppColors.secondary,
            backgroundColor: AppColors.surface,
            label: isPatient ? 'Mon état' : 'Consultations',
            value: valeurPrincipale,
            isDark: false,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: BentoCard(
            icon: Icons.event_outlined,
            iconColor: const Color(0xFFB5C4FF),
            borderColor: Colors.transparent,
            backgroundColor: AppColors.primaryContainer,
            label: 'Prochain RDV',
            value: _formatProchainRdv(prochainRdv),
            isDark: true,
          ),
        ),
      ],
    );
  }

  Patient? _ficheDe(String id) {
    try {
      return patients.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  RendezVous? _prochainRdv() {
    final user = _user;
    if (user == null) return null;
    final pertinents = rdvs.where((r) {
      if (!r.estAVenir) return false;
      if (user.role == RoleUtilisateur.patient) return r.patientId == user.id;
      return true;
    }).toList()
      ..sort((a, b) => a.dateHeure.compareTo(b.dateHeure));
    return pertinents.isNotEmpty ? pertinents.first : null;
  }

  String _formatProchainRdv(RendezVous? rdv) {
    if (rdv == null) return 'Aucun RDV prévu';
    final heure = DateFormat('HH\'h\'mm').format(rdv.dateHeure);
    if (_user?.role == RoleUtilisateur.patient) {
      return '${_libelleJour(rdv.dateHeure)} $heure';
    }
    final nom = _ficheDe(rdv.patientId)?.nomComplet ?? 'Patient inconnu';
    return '$heure — $nom';
  }

  bool _estAujourdHui(DateTime d) {
    final now = DateTime.now();
    return d.year == now.year && d.month == now.month && d.day == now.day;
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
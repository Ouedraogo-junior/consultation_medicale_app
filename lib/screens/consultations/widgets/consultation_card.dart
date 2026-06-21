import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../../../core/app_theme.dart';
import '../../../models/consultation.dart';
import '../../../models/patient.dart';
import '../../../models/utilisateur.dart';

class ConsultationCard extends StatelessWidget {
  final Consultation consultation;
  final bool afficherPatient;

  const ConsultationCard({
    super.key,
    required this.consultation,
    required this.afficherPatient,
  });

  static const _vertSynchronise     = Color(0xFF15803D);
  static const _vertSynchroniseFond = Color(0x1A22C55E);

  String _nomMedecin() {
    final box = Hive.box<Utilisateur>('utilisateurs');
    final medecins = box.values.where((u) => u.id == consultation.medecinId);
    return medecins.isNotEmpty ? medecins.first.nomComplet : 'Médecin inconnu';
  }

  String _nomPatient() {
    final box = Hive.box<Patient>('patients');
    final patients = box.values.where((p) => p.id == consultation.patientId);
    return patients.isNotEmpty ? patients.first.nomComplet : 'Patient inconnu';
  }

  String _dateRelative() {
    final maintenant = DateTime.now();
    final date = consultation.dateHeure;
    final estAujourdhui = date.year == maintenant.year &&
        date.month == maintenant.month &&
        date.day == maintenant.day;
    final heure = DateFormat('HH:mm').format(date);
    if (estAujourdhui) return "Aujourd'hui, $heure";
    return '${DateFormat('dd MMM yyyy', 'fr_FR').format(date)}, $heure';
  }

  void _ouvrirDetails(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => DetailsConsultationSheet(
        consultation: consultation,
        nomMedecin: _nomMedecin(),
        dateAffichee: _dateRelative(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final synchronisee = consultation.estSynchronisee;
    final couleurAccent =
        synchronisee ? AppColors.primary : AppColors.secondaryContainer;

    return GestureDetector(
      onTap: () => _ouvrirDetails(context),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.outlineVariant),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_dateRelative().toUpperCase(),
                                style: AppTextStyles.labelSm.copyWith(
                                    color: AppColors.onSurfaceVariant)),
                            const SizedBox(height: 2),
                            Text(_nomMedecin(),
                                style: AppTextStyles.titleLg
                                    .copyWith(color: AppColors.primary)),
                            if (afficherPatient) ...[
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  const Icon(Icons.person_outline,
                                      size: 14,
                                      color: AppColors.onSurfaceVariant),
                                  const SizedBox(width: 4),
                                  Text(_nomPatient(),
                                      style: AppTextStyles.bodyMd.copyWith(
                                          color: AppColors.onSurfaceVariant)),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (synchronisee)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: _vertSynchroniseFond,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.check_circle, size: 14, color: _vertSynchronise),
                              const SizedBox(width: 4),
                              Text('Synchronisé',
                                  style: AppTextStyles.labelSm.copyWith(color: _vertSynchronise)),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.secondaryContainer.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text('Motif : ${consultation.motif}',
                        style: AppTextStyles.labelLg
                            .copyWith(color: AppColors.secondary)),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    consultation.notes,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyMd.copyWith(
                      color: AppColors.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => _ouvrirDetails(context),
                      style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Détails'),
                          Icon(Icons.chevron_right, size: 18),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0, top: 0, bottom: 0,
              child: Container(
                width: 4,
                decoration: BoxDecoration(
                  color: couleurAccent,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    bottomLeft: Radius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================================================================
// DÉTAILS CONSULTATION — Bottom sheet
// ================================================================
class DetailsConsultationSheet extends StatelessWidget {
  final Consultation consultation;
  final String nomMedecin;
  final String dateAffichee;

  const DetailsConsultationSheet({
    super.key,
    required this.consultation,
    required this.nomMedecin,
    required this.dateAffichee,
  });

  static const _labelsSigneVital = {
    'glycemie':    'Glycémie',
    'tension_sys': 'Tension sys.',
    'tension_dia': 'Tension dia.',
    'frequence':   'Fréq. cardiaque',
  };

  static const _unitesSigneVital = {
    'glycemie':    'g/L',
    'tension_sys': 'mmHg',
    'tension_dia': 'mmHg',
    'frequence':   'bpm',
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 12, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: AppColors.outlineVariant,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(consultation.motif,
                style: AppTextStyles.headlineMd
                    .copyWith(color: AppColors.primary)),
            const SizedBox(height: 4),
            Text('$nomMedecin · $dateAffichee',
                style: AppTextStyles.bodyMd
                    .copyWith(color: AppColors.onSurfaceVariant)),
            const SizedBox(height: 16),
            Text('Notes cliniques', style: AppTextStyles.titleMd),
            const SizedBox(height: 6),
            Text(consultation.notes, style: AppTextStyles.bodyLg),
            if (consultation.signesVitaux.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('Signes vitaux', style: AppTextStyles.titleMd),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8, runSpacing: 8,
                children: consultation.signesVitaux.entries.map((e) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${_labelsSigneVital[e.key] ?? e.key} : '
                      '${e.value.toStringAsFixed(1)} '
                      '${_unitesSigneVital[e.key] ?? ''}',
                      style: AppTextStyles.caption,
                    ),
                  );
                }).toList(),
              ),
            ],
            if (consultation.ordonnance != null &&
                consultation.ordonnance!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('Ordonnance', style: AppTextStyles.titleMd),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.medication_outlined,
                        size: 18, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(consultation.ordonnance!,
                          style: AppTextStyles.bodyMd),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
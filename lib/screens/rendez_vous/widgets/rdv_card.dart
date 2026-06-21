import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import '../../../core/app_theme.dart';
import '../../../models/patient.dart';
import '../../../models/rendez_vous.dart';
import '../../../models/utilisateur.dart';
import '../../../services/auth_service.dart';
import '../../../services/notification_service.dart';

class RdvCard extends StatelessWidget {
  final RendezVous rdv;

  const RdvCard({super.key, required this.rdv});

  Patient? _getPatient() {
    final box = Hive.box<Patient>('patients');
    try {
      return box.values.firstWhere((p) => p.id == rdv.patientId);
    } catch (_) {
      return null;
    }
  }

  void _ouvrirActions(BuildContext context) {
    final user = AuthService.instance.utilisateurCourant;
    final estMedecin = user?.role == RoleUtilisateur.medecin ||
        user?.role == RoleUtilisateur.infirmier;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      isScrollControlled: true,
      builder: (_) => _RdvActionsSheet(
        rdv: rdv,
        patient: _getPatient(),
        estMedecin: estMedecin,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final patient = _getPatient();
    final dateFmt = DateFormat('EEE dd MMM yyyy', 'fr_FR');
    final heureFmt = DateFormat('HH:mm');

    return GestureDetector(
      onTap: () => _ouvrirActions(context),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.outlineVariant),
        ),
        child: Stack(
          children: [
            Positioned(
              left: 0, top: 0, bottom: 0,
              child: Container(
                width: 4,
                decoration: BoxDecoration(
                  color: _couleurStatut(rdv.statut),
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(12),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
              child: Row(
                children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: _couleurStatut(rdv.statut).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      _iconeStatut(rdv.statut),
                      color: _couleurStatut(rdv.statut),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          patient?.nomComplet ?? 'Patient inconnu',
                          style: AppTextStyles.titleMd,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          rdv.motif,
                          style: AppTextStyles.bodyMd
                              .copyWith(color: AppColors.onSurfaceVariant),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.access_time_outlined,
                                size: 13,
                                color: AppColors.onSurfaceVariant),
                            const SizedBox(width: 4),
                            Text(
                              '${dateFmt.format(rdv.dateHeure)}  ·  ${heureFmt.format(rdv.dateHeure)}',
                              style: AppTextStyles.bodySm.copyWith(
                                  color: AppColors.onSurfaceVariant),
                            ),
                          ],
                        ),
                        if (rdv.statut == StatutRdv.annule &&
                            rdv.motifRefus != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Motif : ${rdv.motifRefus}',
                            style: AppTextStyles.bodySm
                                .copyWith(color: AppColors.error),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _BadgeStatut(statut: rdv.statut),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _couleurStatut(StatutRdv statut) {
    switch (statut) {
      case StatutRdv.planifie:   return AppColors.primary;
      case StatutRdv.effectue:   return AppColors.statutVert;
      case StatutRdv.annule:     return AppColors.error;
      case StatutRdv.en_attente: return AppColors.secondary;
    }
  }

  IconData _iconeStatut(StatutRdv statut) {
    switch (statut) {
      case StatutRdv.planifie:   return Icons.calendar_today_outlined;
      case StatutRdv.effectue:   return Icons.check_circle_outline;
      case StatutRdv.annule:     return Icons.cancel_outlined;
      case StatutRdv.en_attente: return Icons.hourglass_empty_outlined;
    }
  }
}

// ════════════════════════════════════════════════════════════
// Bottom sheet actions
// ════════════════════════════════════════════════════════════
class _RdvActionsSheet extends StatefulWidget {
  final RendezVous rdv;
  final Patient? patient;
  final bool estMedecin;

  const _RdvActionsSheet({
    required this.rdv,
    required this.patient,
    required this.estMedecin,
  });

  @override
  State<_RdvActionsSheet> createState() => _RdvActionsSheetState();
}

class _RdvActionsSheetState extends State<_RdvActionsSheet> {
  final _motifRefusController = TextEditingController();
  bool _afficherChampRefus = false;

  @override
  void dispose() {
    _motifRefusController.dispose();
    super.dispose();
  }

  Future<void> _confirmer() async {
    widget.rdv
      ..statut = StatutRdv.planifie
      ..motifRefus = null;
    await widget.rdv.save();

    // Planifie les rappels pour le PATIENT (pas pour le médecin connecté)
    await NotificationService.instance.planifierRappelsRdv(
      rdvId: widget.rdv.id,
      motif: widget.rdv.motif,
      nomPatient: widget.patient?.nomComplet ?? 'Patient',
      dateHeure: widget.rdv.dateHeure,
      userId: widget.rdv.patientId, // ← ID du patient, pas du médecin
    );

    if (mounted) Navigator.pop(context);

    debugPrint('patientId du RDV: ${widget.rdv.patientId}');
    debugPrint('userId connecté: ${AuthService.instance.utilisateurCourant?.id}');

    // Cherche aussi l'utilisateur lié au patient
    final userBox = Hive.box<Utilisateur>('utilisateurs');
    final userLie = userBox.values.where((u) => u.id == widget.rdv.patientId).toList();
    debugPrint('Utilisateur lié trouvé: ${userLie.isNotEmpty} — ${userLie.firstOrNull?.nomComplet}');
  }

  Future<void> _refuserOuAnnuler({required bool estRefus}) async {
    if (_afficherChampRefus) {
      widget.rdv
        ..statut = StatutRdv.annule
        ..motifRefus = _motifRefusController.text.trim().isEmpty
            ? null
            : _motifRefusController.text.trim();
      await widget.rdv.save();

      await NotificationService.instance.annulerRappelsRdv(widget.rdv.id);

      if (mounted) Navigator.pop(context);
    } else {
      setState(() => _afficherChampRefus = true);
    }
  }

  Future<void> _marquerEffectue() async {
    widget.rdv.statut = StatutRdv.effectue;
    await widget.rdv.save();

    await NotificationService.instance.annulerRappelsRdv(widget.rdv.id);

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final rdv = widget.rdv;
    final dateFmt = DateFormat('EEEE dd MMMM yyyy', 'fr_FR');
    final heureFmt = DateFormat('HH:mm');
    final peutConfirmer =
        widget.estMedecin && rdv.statut == StatutRdv.en_attente;
    final peutAnnuler = rdv.statut == StatutRdv.planifie ||
        rdv.statut == StatutRdv.en_attente;
    final peutMarquerEffectue = widget.estMedecin &&
        rdv.statut == StatutRdv.planifie &&
        rdv.estPasse;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16, 20, 16,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Détail du rendez-vous', style: AppTextStyles.titleLg),
          const SizedBox(height: 16),
          _InfoRow(
            icon: Icons.person_outline,
            label: widget.patient?.nomComplet ?? 'Patient inconnu',
          ),
          const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.calendar_today_outlined,
            label: dateFmt.format(rdv.dateHeure),
          ),
          const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.access_time_outlined,
            label: heureFmt.format(rdv.dateHeure),
          ),
          const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.medical_information_outlined,
            label: rdv.motif,
          ),
          if (rdv.notes != null) ...[
            const SizedBox(height: 8),
            _InfoRow(icon: Icons.notes_outlined, label: rdv.notes!),
          ],
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 12),

          if (_afficherChampRefus) ...[
            Text(
              'Motif (optionnel)',
              style: AppTextStyles.labelLg
                  .copyWith(color: AppColors.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _motifRefusController,
              autofocus: true,
              style: AppTextStyles.bodyMd,
              decoration: AppStyles.inputDecoration(
                widget.estMedecin
                    ? 'Motif du refus'
                    : 'Motif d\'annulation',
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
          ],

          if (peutConfirmer) ...[
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _refuserOuAnnuler(estRefus: true),
                    icon: Icon(
                      _afficherChampRefus ? Icons.check : Icons.close,
                      size: 18,
                    ),
                    label: Text(
                      _afficherChampRefus
                          ? 'Confirmer le refus'
                          : 'Refuser',
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _confirmer,
                    icon: const Icon(Icons.check_circle_outline, size: 18),
                    label: const Text('Confirmer'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.statutVert,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],

          if (peutMarquerEffectue) ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _marquerEffectue,
                icon: const Icon(Icons.check_circle_outline, size: 18),
                label: const Text('Marquer comme effectué'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.statutVert,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],

          if (peutAnnuler) ...[
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _refuserOuAnnuler(estRefus: false),
                icon: Icon(
                  _afficherChampRefus ? Icons.check : Icons.cancel_outlined,
                  size: 18,
                ),
                label: Text(
                  _afficherChampRefus
                      ? 'Confirmer l\'annulation'
                      : 'Annuler ce rendez-vous',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Badge statut ─────────────────────────────────────────────
class _BadgeStatut extends StatelessWidget {
  final StatutRdv statut;
  const _BadgeStatut({required this.statut});

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (statut) {
      StatutRdv.planifie   => ('Planifié',   AppColors.primary.withOpacity(0.1),    AppColors.primary),
      StatutRdv.effectue   => ('Effectué',   AppColors.statutVertBg,                AppColors.statutVert),
      StatutRdv.annule     => ('Annulé',     AppColors.error.withOpacity(0.1),      AppColors.error),
      StatutRdv.en_attente => ('En attente', AppColors.secondary.withOpacity(0.15), AppColors.secondary),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label,
          style: AppTextStyles.labelSm.copyWith(color: fg)),
    );
  }
}

// ── Ligne d'info dans le bottom sheet ────────────────────────
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.onSurfaceVariant),
        const SizedBox(width: 10),
        Expanded(child: Text(label, style: AppTextStyles.bodyMd)),
      ],
    );
  }
}
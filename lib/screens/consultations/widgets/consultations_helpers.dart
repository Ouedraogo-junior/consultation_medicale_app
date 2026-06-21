import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/app_theme.dart';
import '../../../models/patient.dart';
// import '../ajout_consultation_screen.dart';

// ================================================================
// RECHERCHE PATIENT — Bottom sheet
// ================================================================
class RecherchePatientSheet extends StatefulWidget {
  final ValueChanged<Patient> onPatientSelectionne;

  const RecherchePatientSheet({super.key, required this.onPatientSelectionne});

  @override
  State<RecherchePatientSheet> createState() => _RecherchePatientSheetState();
}

class _RecherchePatientSheetState extends State<RecherchePatientSheet> {
  final _searchController = TextEditingController();
  List<Patient> _resultats = [];

  @override
  void initState() {
    super.initState();
    _charger('');
    _searchController.addListener(() => _charger(_searchController.text));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _charger(String query) {
    final box = Hive.box<Patient>('patients');
    final q = query.toLowerCase().trim();
    setState(() {
      _resultats = box.values
          .where((p) => q.isEmpty || p.nomComplet.toLowerCase().contains(q))
          .toList()
        ..sort((a, b) => a.nomComplet.compareTo(b.nomComplet));
    });
  }

  String _initiales(String nom) {
    final parts = nom.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return nom.substring(0, 2).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, controller) => Padding(
        padding: EdgeInsets.fromLTRB(
            16, 12, 16, MediaQuery.of(context).viewInsets.bottom + 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
            Text('Sélectionner un patient', style: AppTextStyles.titleLg),
            const SizedBox(height: 4),
            Text('Recherchez le patient pour cette consultation.',
                style: AppTextStyles.bodyMd
                    .copyWith(color: AppColors.onSurfaceVariant)),
            const SizedBox(height: 12),
            Container(
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Icon(Icons.search, color: AppColors.outline, size: 20),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      autofocus: true,
                      style: AppTextStyles.bodyMd,
                      decoration: InputDecoration(
                        hintText: 'Nom du patient...',
                        hintStyle: AppTextStyles.bodyMd
                            .copyWith(color: AppColors.onSurfaceVariant),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _resultats.isEmpty
                  ? Center(
                      child: Text('Aucun patient trouvé',
                          style: AppTextStyles.bodyMd.copyWith(
                              color: AppColors.onSurfaceVariant)),
                    )
                  : ListView.separated(
                      controller: controller,
                      itemCount: _resultats.length,
                      separatorBuilder: (_, __) => const Divider(
                          height: 1, color: AppColors.outlineVariant),
                      itemBuilder: (_, i) {
                        final patient = _resultats[i];
                        final couleur = AppStyles.statutColor(patient.statut);
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 4),
                          leading: Container(
                            width: 44, height: 44,
                            decoration: BoxDecoration(
                              color: AppStyles.statutBgColor(patient.statut),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(_initiales(patient.nomComplet),
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w700,
                                    color: couleur,
                                    fontSize: 14,
                                  )),
                            ),
                          ),
                          title: Text(patient.nomComplet,
                              style: AppTextStyles.titleMd),
                          subtitle: Text(
                            '${patient.age} ans • ${AppStyles.statutLabel(patient.statut)}',
                            style: AppTextStyles.labelSm
                                .copyWith(color: couleur, letterSpacing: 0.2),
                          ),
                          trailing: const Icon(Icons.chevron_right,
                              color: AppColors.outline),
                          onTap: () => widget.onPatientSelectionne(patient),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================================================================
// ÉTAT VIDE
// ================================================================
class ConsultationsEmpty extends StatelessWidget {
  final bool estVueGlobale;
  final String? nomPatient;

  const ConsultationsEmpty({
    super.key,
    required this.estVueGlobale,
    this.nomPatient,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.event_note_outlined,
                size: 56, color: AppColors.onSurfaceVariant),
            const SizedBox(height: 12),
            Text('Aucune consultation enregistrée',
                style: AppTextStyles.titleMd),
            const SizedBox(height: 4),
            Text(
              estVueGlobale
                  ? 'Les consultations apparaîtront ici.'
                  : 'L\'historique de $nomPatient apparaîtra ici.',
              style: AppTextStyles.bodyMd
                  .copyWith(color: AppColors.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
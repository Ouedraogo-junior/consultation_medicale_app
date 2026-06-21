import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../core/app_theme.dart';
import '../../models/patient.dart';
import 'fiche_patient_screen.dart';
import 'widgets/patient_card.dart';
import '../../widgets/app_top_bar.dart';

class PatientsScreen extends StatefulWidget {
  const PatientsScreen({super.key});

  @override
  State<PatientsScreen> createState() => _PatientsScreenState();
}

class _PatientsScreenState extends State<PatientsScreen> {
  final _searchController = TextEditingController();
  String _filtreStatut = 'tous';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Patient> _filtrer(List<Patient> patients) {
    final query = _searchController.text.toLowerCase().trim();
    return patients.where((p) {
      final matchSearch = query.isEmpty ||
          p.nomComplet.toLowerCase().contains(query) ||
          p.telephone.contains(query);
      final matchStatut = _filtreStatut == 'tous' || p.statut == _filtreStatut;
      return matchSearch && matchStatut;
    }).toList()
      ..sort((a, b) {
        const ordre = {'rouge': 0, 'orange': 1, 'vert': 2};
        return (ordre[a.statut] ?? 3).compareTo(ordre[b.statut] ?? 3);
      });
  }

  void _ouvrirFiltres() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _FiltreBottomSheet(
        filtreActuel: _filtreStatut,
        onFiltre: (f) {
          setState(() => _filtreStatut = f);
          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
           const AppTopBar(),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    _buildSearchBar(),
                    const SizedBox(height: 16),
                    // ValueListenableBuilder écoute la box en temps réel
                    Expanded(
                      child: ValueListenableBuilder(
                        valueListenable: Hive.box<Patient>('patients').listenable(),
                        builder: (context, box, _) {
                          final patients = _filtrer(box.values.toList());
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildTitreCompteur(patients.length),
                              const SizedBox(height: 12),
                              Expanded(child: _buildListe(patients)),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildSearchBar() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Icon(Icons.search, color: AppColors.outline, size: 22),
          ),
          Expanded(
            child: TextField(
              controller: _searchController,
              style: AppTextStyles.bodyMd,
              decoration: InputDecoration(
                hintText: 'Rechercher un patient...',
                hintStyle: AppTextStyles.bodyMd
                    .copyWith(color: AppColors.onSurfaceVariant),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.filter_list, color: AppColors.outline, size: 20),
            onPressed: _ouvrirFiltres,
          ),
        ],
      ),
    );
  }

  Widget _buildTitreCompteur(int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text('Mes Patients', style: AppTextStyles.headlineMd),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text('$count au total',
              style: AppTextStyles.labelSm
                  .copyWith(color: AppColors.outline, letterSpacing: 0.3)),
        ),
      ],
    );
  }

  Widget _buildListe(List<Patient> patients) {
    if (patients.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off_outlined,
                color: AppColors.outlineVariant, size: 48),
            const SizedBox(height: 12),
            Text('Aucun patient trouvé',
                style: AppTextStyles.bodyMd
                    .copyWith(color: AppColors.onSurfaceVariant)),
          ],
        ),
      );
    }

    return ListView.separated(
      itemCount: patients.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      padding: const EdgeInsets.only(bottom: 100),
      itemBuilder: (_, i) {
        final patient = patients[i];
        return PatientCard(
          patient: patient,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FichePatientScreen(patient: patient),
            ),
          ),
        );
      },
    );
  }
}

// ── Filtre Bottom Sheet ──────────────────────────────────────
class _FiltreBottomSheet extends StatelessWidget {
  final String filtreActuel;
  final ValueChanged<String> onFiltre;

  const _FiltreBottomSheet({required this.filtreActuel, required this.onFiltre});

  @override
  Widget build(BuildContext context) {
    final options = [
      ('tous',   'Tous les patients',        AppColors.onSurface),
      ('rouge',  'Urgence',                  AppColors.error),
      ('orange', 'Consultation recommandée', AppColors.secondary),
      ('vert',   'Suivi régulier',           AppColors.statutVert),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Filtrer par statut', style: AppTextStyles.titleLg),
          const SizedBox(height: 16),
          ...options.map((o) {
            final (val, label, color) = o;
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 12, height: 12,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              title: Text(label, style: AppTextStyles.bodyMd),
              trailing: filtreActuel == val
                  ? const Icon(Icons.check, color: AppColors.primary)
                  : null,
              onTap: () => onFiltre(val),
            );
          }),
        ],
      ),
    );
  }
}
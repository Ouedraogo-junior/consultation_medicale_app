import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../core/app_theme.dart';
import '../../models/rendez_vous.dart';
import '../../models/utilisateur.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_top_bar.dart';
import 'widgets/rdv_card.dart';

class RdvScreen extends StatefulWidget {
  const RdvScreen({super.key});

  @override
  State<RdvScreen> createState() => _RdvScreenState();
}

class _RdvScreenState extends State<RdvScreen> {
  String _filtre = 'aVenir';

  Utilisateur? get _user => AuthService.instance.utilisateurCourant;
  bool get _estPatient => _user?.role == RoleUtilisateur.patient;
  bool get _estMedecin =>
      _user?.role == RoleUtilisateur.medecin ||
      _user?.role == RoleUtilisateur.infirmier;

  // ── Filtre les RDV selon le rôle + l'onglet actif ────────────
  List<RendezVous> _filtrer(List<RendezVous> rdvs) {
    final now = DateTime.now();

    final liste = rdvs.where((r) {
      // Patient : uniquement ses propres RDV
      if (_estPatient && r.patientId != _user!.id) return false;

      switch (_filtre) {
        case 'aVenir':
          return (r.statut == StatutRdv.planifie ||
                  r.statut == StatutRdv.en_attente) &&
              r.dateHeure.isAfter(now);
        case 'passes':
          return r.statut == StatutRdv.effectue ||
              (r.statut == StatutRdv.planifie && r.dateHeure.isBefore(now));
        case 'annules':
          return r.statut == StatutRdv.annule;
        default:
          return true;
      }
    }).toList();

    liste.sort((a, b) => _filtre == 'aVenir'
        ? a.dateHeure.compareTo(b.dateHeure)
        : b.dateHeure.compareTo(a.dateHeure));

    return liste;
  }

  // ── RDV en attente de confirmation (médecin uniquement) ──────
  List<RendezVous> _enAttente(List<RendezVous> rdvs) {
    if (!_estMedecin) return [];
    return rdvs
        .where((r) => r.statut == StatutRdv.en_attente)
        .toList()
      ..sort((a, b) => a.dateHeure.compareTo(b.dateHeure));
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
              child: ValueListenableBuilder<Box<RendezVous>>(
                valueListenable:
                    Hive.box<RendezVous>('rendezVous').listenable(),
                builder: (context, box, _) {
                  final tousRdvs = box.values.toList();
                  final enAttente = _enAttente(tousRdvs);
                  final filtres = _filtrer(tousRdvs);

                  return CustomScrollView(
                    slivers: [
                      // ── Section "En attente" médecin ─────────
                      if (enAttente.isNotEmpty)
                        SliverToBoxAdapter(
                          child: _buildSectionEnAttente(enAttente),
                        ),

                      // ── Chips de filtre ──────────────────────
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                          child: _buildFiltreChips(),
                        ),
                      ),

                      // ── Titre + compteur ─────────────────────
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                          child: _buildTitreCompteur(filtres.length),
                        ),
                      ),

                      // ── Liste ────────────────────────────────
                      filtres.isEmpty
                          ? SliverFillRemaining(
                              child: _buildEtatVide(),
                            )
                          : SliverPadding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                              sliver: SliverList(
                                delegate: SliverChildBuilderDelegate(
                                  (_, i) => Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: RdvCard(rdv: filtres[i]),
                                  ),
                                  childCount: filtres.length,
                                ),
                              ),
                            ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Section en attente de confirmation ───────────────────────
  Widget _buildSectionEnAttente(List<RendezVous> rdvs) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      decoration: BoxDecoration(
        color: AppColors.secondary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.secondary.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
            child: Row(
              children: [
                const Icon(
                  Icons.hourglass_empty_outlined,
                  size: 16,
                  color: AppColors.secondary,
                ),
                const SizedBox(width: 8),
                Text(
                  'En attente de confirmation (${rdvs.length})',
                  style: AppTextStyles.titleMd
                      .copyWith(color: AppColors.secondary),
                ),
              ],
            ),
          ),
          ...rdvs.map(
            (r) => Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: RdvCard(rdv: r),
            ),
          ),
        ],
      ),
    );
  }

  // ── Chips de filtre ──────────────────────────────────────────
  Widget _buildFiltreChips() {
    final chips = [
      ('aVenir',  'À venir',  Icons.upcoming_outlined),
      ('passes',  'Passés',   Icons.history_outlined),
      ('annules', 'Annulés',  Icons.cancel_outlined),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: chips.map((c) {
          final (val, label, icon) = c;
          final actif = _filtre == val;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => _filtre = val),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: actif
                      ? AppColors.primary
                      : AppColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icon,
                      size: 15,
                      color: actif
                          ? Colors.white
                          : AppColors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: AppTextStyles.labelLg.copyWith(
                        color: actif
                            ? Colors.white
                            : AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Titre + compteur ─────────────────────────────────────────
  Widget _buildTitreCompteur(int count) {
    final titre = switch (_filtre) {
      'aVenir'  => 'Rendez-vous à venir',
      'passes'  => 'Rendez-vous passés',
      'annules' => 'Rendez-vous annulés',
      _         => 'Rendez-vous',
    };

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(titre, style: AppTextStyles.headlineMd),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            '$count au total',
            style: AppTextStyles.labelSm.copyWith(
              color: AppColors.outline,
              letterSpacing: 0.3,
            ),
          ),
        ),
      ],
    );
  }

  // ── État vide ────────────────────────────────────────────────
  Widget _buildEtatVide() {
    final (icon, message) = switch (_filtre) {
      'aVenir'  => (Icons.event_available_outlined, 'Aucun rendez-vous à venir'),
      'passes'  => (Icons.history_outlined,          'Aucun rendez-vous passé'),
      'annules' => (Icons.cancel_outlined,           'Aucun rendez-vous annulé'),
      _         => (Icons.calendar_today_outlined,   'Aucun rendez-vous'),
    };

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.outlineVariant, size: 48),
          const SizedBox(height: 12),
          Text(
            message,
            style: AppTextStyles.bodyMd.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
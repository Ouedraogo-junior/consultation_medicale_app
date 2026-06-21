import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../../core/app_theme.dart';
import '../../models/patient.dart';
import '../../models/consultation.dart';
import '../consultations/consultations_screen.dart';
import '../patients/ajout_patient_screen.dart';
import 'widgets/vital_signs_section.dart';
import 'widgets/patient_detail_sections.dart';

class FichePatientScreen extends StatefulWidget {
  final Patient patient;

  const FichePatientScreen({super.key, required this.patient});

  @override
  State<FichePatientScreen> createState() => _FichePatientScreenState();
}

class _FichePatientScreenState extends State<FichePatientScreen> {
  late Patient _patient;

  @override
  void initState() {
    super.initState();
    _patient = widget.patient;
  }

  List<Consultation> get _consultations {
    final box = Hive.box<Consultation>('consultations');
    return box.values
        .where((c) => c.patientId == _patient.id)
        .toList()
      ..sort((a, b) => b.dateHeure.compareTo(a.dateHeure));
  }

  Consultation? get _derniereConsultation {
    final list = _consultations;
    return list.isNotEmpty ? list.first : null;
  }

  String get _derniereMAJ {
    if (_derniereConsultation == null) return 'Aucune donnée';
    final diff = DateTime.now().difference(_derniereConsultation!.dateHeure);
    if (diff.inHours < 1)  return 'Il y a ${diff.inMinutes}min';
    if (diff.inHours < 24) return 'Il y a ${diff.inHours}h';
    return 'Il y a ${diff.inDays}j';
  }

  Future<void> _ouvrirEdition() async {
    final modifie = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AjoutPatientScreen(patientAEditer: _patient),
      ),
    );
    // Si le patient a été modifié, rafraîchir l'affichage
    if (modifie == true && mounted) {
      setState(() {
        // _patient est un HiveObject — ses champs sont déjà mis à jour
        // setState suffit à forcer le rebuild
        _patient = _patient;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildAppBar(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                child: Column(
                  children: [
                    _buildProfileHeader(),
                    const SizedBox(height: 20),
                    VitalSignsSection(
                      derniereConsultation: _derniereConsultation,
                      derniereMAJ: _derniereMAJ,
                    ),
                    const SizedBox(height: 12),
                    _buildAccordions(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      color: AppColors.surface,
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.primary),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 4),
          Text('Fiche Patient',
              style: AppTextStyles.titleLg.copyWith(color: AppColors.primary)),
          const Spacer(),
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: AppColors.primaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: IconButton(
              icon: const Icon(Icons.edit_outlined, color: Colors.white, size: 18),
              onPressed: _ouvrirEdition,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader() {
    final initiales = _getInitiales(_patient.nomComplet);
    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 96, height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFDCE1FF), width: 4),
                color: AppColors.surfaceContainerHigh,
              ),
              child: Center(
                child: Text(initiales,
                    style: const TextStyle(fontFamily: 'Inter', fontSize: 28,
                        fontWeight: FontWeight.w700, color: AppColors.primary)),
              ),
            ),
            Positioned(
              bottom: 0, right: 0,
              child: Container(
                width: 28, height: 28,
                decoration: BoxDecoration(
                  color: AppColors.secondaryContainer,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(Icons.verified_outlined,
                    color: Color(0xFF241A00), size: 14),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(_patient.nomComplet,
            style: AppTextStyles.headlineMd.copyWith(color: AppColors.primary)),
        const SizedBox(height: 4),
        Text(
          '${_patient.age} ans • ${_patient.sexe == 'M' ? 'Homme' : 'Femme'} • ID: HS-${_patient.id.substring(0, 5).toUpperCase()}',
          style: AppTextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
        ),
        const SizedBox(height: 8),
        _StatutBadgeLarge(statut: _patient.statut),
      ],
    );
  }

  Widget _buildAccordions(BuildContext context) {
    final apercu = _consultations.take(2).toList();

    return Column(
      children: [
        AccordionSection(
          icon: Icons.fingerprint_outlined,
          titre: 'Identité',
          child: IdentiteSection(patient: _patient),
        ),
        const SizedBox(height: 10),
        AccordionSection(
          icon: Icons.call_outlined,
          titre: 'Contact',
          child: ContactSection(patient: _patient),
        ),
        const SizedBox(height: 10),
        AccordionSection(
          icon: Icons.history_outlined,
          titre: 'Antécédents',
          initiallyOpen: true,
          child: AntecedentsSection(patient: _patient),
        ),
        const SizedBox(height: 10),
        AccordionSection(
          icon: Icons.description_outlined,
          titre: 'Consultations',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ConsultationsTimeline(consultations: apercu),
              if (_consultations.isNotEmpty) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ConsultationsScreen(patient: _patient),
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: Text(
                      'Voir toutes les consultations (${_consultations.length})',
                      style: AppTextStyles.labelLg
                          .copyWith(color: AppColors.primary),
                    ),
                  ),
                ),
              ] else
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text('Aucune consultation enregistrée.',
                      style: AppTextStyles.bodyMd
                          .copyWith(color: AppColors.onSurfaceVariant)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        AccordionSection(
          icon: Icons.event_outlined,
          titre: 'Rendez-vous',
          child: RendezVousSection(patient: _patient),
        ),
      ],
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.08),
              blurRadius: 8, offset: const Offset(0, -2)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavBtn(icon: Icons.dashboard_outlined, label: 'Dashboard',
              isActive: false,
              onTap: () => Navigator.popUntil(context, (r) => r.isFirst)),
          _NavBtn(icon: Icons.group, label: 'Patients',
              isActive: true, onTap: () => Navigator.pop(context)),
          _NavBtn(icon: Icons.event_note_outlined, label: 'Consultations',
              isActive: false,
              onTap: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => ConsultationsScreen(patient: _patient)))),
          _NavBtn(icon: Icons.person_outlined, label: 'Profil',
              isActive: false, onTap: () {}),
        ],
      ),
    );
  }

  String _getInitiales(String nomComplet) {
    final parts = nomComplet.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return nomComplet.substring(0, 2).toUpperCase();
  }
}

// ── Badge statut large ───────────────────────────────────────
class _StatutBadgeLarge extends StatelessWidget {
  final String statut;
  const _StatutBadgeLarge({required this.statut});

  @override
  Widget build(BuildContext context) {
    final color = AppStyles.statutColor(statut);
    final label = AppStyles.statutLabel(statut);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(label,
          style: TextStyle(fontFamily: 'Inter', fontSize: 12,
              fontWeight: FontWeight.w600, color: color)),
    );
  }
}

// ── NavBtn ────────────────────────────────────────────────────
class _NavBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavBtn({required this.icon, required this.label,
      required this.isActive, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        decoration: BoxDecoration(
          color: isActive ? AppColors.secondaryContainer : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                color: isActive ? AppColors.onSurface : AppColors.onSurfaceVariant,
                size: 22),
            const SizedBox(height: 2),
            Text(label,
                style: AppTextStyles.labelSm.copyWith(
                    color: isActive ? AppColors.onSurface : AppColors.onSurfaceVariant,
                    letterSpacing: 0.3)),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../core/app_theme.dart';
import '../../models/patient.dart';
import '../../models/rendez_vous.dart';
import '../../models/utilisateur.dart';
import '../../services/auth_service.dart';
import '../../services/fhir_service.dart';
import '../consultations/widgets/consultations_helpers.dart';
import '../../services/notification_service.dart';

class AjoutRdvScreen extends StatefulWidget {
  final Patient? patient;

  const AjoutRdvScreen({super.key, this.patient});

  @override
  State<AjoutRdvScreen> createState() => _AjoutRdvScreenState();
}

class _AjoutRdvScreenState extends State<AjoutRdvScreen> {
  final _formKey = GlobalKey<FormState>();
  final _motifController = TextEditingController();
  final _notesController = TextEditingController();

  Patient? _patientSelectionne;
  DateTime? _dateSelectionnee;
  TimeOfDay? _heureSelectionnee;
  bool _enregistrement = false;

  Utilisateur? get _user => AuthService.instance.utilisateurCourant;
  bool get _estPatient => _user?.role == RoleUtilisateur.patient;

  @override
  void initState() {
    super.initState();
    _patientSelectionne = widget.patient;
  }

  @override
  void dispose() {
    _motifController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  // ── Sélecteur patient (médecin/infirmier uniquement) ─────────
  void _choisirPatient() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => RecherchePatientSheet(
        onPatientSelectionne: (p) {
          Navigator.pop(context);
          setState(() => _patientSelectionne = p);
        },
      ),
    );
  }

  // ── Sélecteur date ───────────────────────────────────────────
  Future<void> _choisirDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dateSelectionnee ??
          DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (date != null) setState(() => _dateSelectionnee = date);
  }

  // ── Sélecteur heure ──────────────────────────────────────────
  Future<void> _choisirHeure() async {
    final heure = await showTimePicker(
      context: context,
      initialTime: _heureSelectionnee ?? const TimeOfDay(hour: 9, minute: 0),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (heure != null) setState(() => _heureSelectionnee = heure);
  }

  bool get _formulaireValide {
    // Patient : pas besoin de sélectionner un patient (c'est lui-même)
    final patientOk = _estPatient || _patientSelectionne != null;
    return patientOk &&
        _dateSelectionnee != null &&
        _heureSelectionnee != null &&
        _motifController.text.trim().isNotEmpty;
  }

  // ── Enregistrement ───────────────────────────────────────────
  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate() || !_formulaireValide) return;

    setState(() => _enregistrement = true);

    try {
      final dateHeure = DateTime(
        _dateSelectionnee!.year,
        _dateSelectionnee!.month,
        _dateSelectionnee!.day,
        _heureSelectionnee!.hour,
        _heureSelectionnee!.minute,
      );

      // Si c'est un patient, il est lui-même le patientId
      // medecinId est vide (sera assigné lors de la confirmation)
      final patientId = _estPatient ? _user!.id : _patientSelectionne!.id;
      final medecinId = _estPatient ? '' : _user!.id;

      final rdv = RendezVous()
        ..id = const Uuid().v4()
        ..patientId = patientId
        ..medecinId = medecinId
        ..dateHeure = dateHeure
        ..motif = _motifController.text.trim()
        ..notes = _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim()
        ..statut = _estPatient ? StatutRdv.en_attente : StatutRdv.planifie;

      await Hive.box<RendezVous>('rendezVous').put(rdv.id, rdv);

      final nomPatient = _estPatient
          ? _user!.nomComplet
          : _patientSelectionne!.nomComplet;

      await NotificationService.instance.planifierRappelsRdv(
        rdvId: rdv.id,
        motif: rdv.motif,
        nomPatient: nomPatient,
        dateHeure: dateHeure,
        userId: _user!.id,
      );

      // Tentative sync FHIR (silencieuse)
      FhirService.instance.synchroniserRendezVous(rdv);

      if (mounted) {
        final nom = _estPatient
            ? 'votre agenda'
            : _patientSelectionne!.nomComplet;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'RDV enregistré pour $nom',
              style: AppTextStyles.bodyMd.copyWith(color: Colors.white),
            ),
            backgroundColor: AppColors.statutVert,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context, true);
      }
    } finally {
      if (mounted) setState(() => _enregistrement = false);
    }
  }

  // ════════════════════════════════════════════════════════════
  // BUILD
  // ════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Nouveau rendez-vous', style: AppTextStyles.titleLg),
      ),
      bottomNavigationBar: _buildBottomBar(),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            // Sélecteur patient uniquement pour médecin/infirmier
            if (!_estPatient) ...[
              _buildSectionTitre('Patient'),
              const SizedBox(height: 8),
              _buildPatientSelector(),
              const SizedBox(height: 24),
            ],
            _buildSectionTitre('Date et heure'),
            const SizedBox(height: 8),
            _buildDateHeurePicker(),
            const SizedBox(height: 24),
            _buildSectionTitre('Motif'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _motifController,
              style: AppTextStyles.bodyMd,
              onChanged: (_) => setState(() {}),
              decoration: AppStyles.inputDecoration('Motif du rendez-vous'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Champ requis' : null,
            ),
            const SizedBox(height: 24),
            _buildSectionTitre('Notes (optionnel)'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _notesController,
              style: AppTextStyles.bodyMd,
              maxLines: 3,
              decoration:
                  AppStyles.inputDecoration('Informations complémentaires'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitre(String titre) {
    return Text(
      titre,
      style: AppTextStyles.titleMd.copyWith(color: AppColors.primary),
    );
  }

  Widget _buildPatientSelector() {
    return GestureDetector(
      onTap: _choisirPatient,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.outlineVariant),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              _patientSelectionne != null
                  ? Icons.person
                  : Icons.person_search_outlined,
              color: _patientSelectionne != null
                  ? AppColors.primary
                  : AppColors.onSurfaceVariant,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _patientSelectionne?.nomComplet ?? 'Sélectionner un patient',
                style: AppTextStyles.bodyMd.copyWith(
                  color: _patientSelectionne != null
                      ? AppColors.onSurface
                      : AppColors.onSurfaceVariant,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.onSurfaceVariant),
          ],
        ),
      ),
    );
  }

  Widget _buildDateHeurePicker() {
    final dateFmt = DateFormat('dd MMMM yyyy', 'fr_FR');

    return Row(
      children: [
        Expanded(
          child: _PickerTile(
            icon: Icons.calendar_today_outlined,
            label: _dateSelectionnee != null
                ? dateFmt.format(_dateSelectionnee!)
                : 'Choisir une date',
            onTap: _choisirDate,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _PickerTile(
            icon: Icons.access_time_outlined,
            label: _heureSelectionnee != null
                ? _heureSelectionnee!.format(context)
                : 'Choisir l\'heure',
            onTap: _choisirHeure,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        12 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.outlineVariant)),
      ),
      child: ElevatedButton(
        onPressed: (_formulaireValide && !_enregistrement) ? _enregistrer : null,
        style: AppStyles.primaryButton(),
        child: _enregistrement
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Text('Enregistrer le rendez-vous'),
      ),
    );
  }
}

// ── Tuile sélecteur date/heure ───────────────────────────────
class _PickerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _PickerTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.outlineVariant),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.onSurfaceVariant),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.bodySm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
// lib/screens/consultations/ajout_consultation_screen.dart
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../../core/app_theme.dart';
import '../../models/consultation.dart';
import '../../models/patient.dart';
import '../../services/auth_service.dart';
import '../../widgets/form_top_bar.dart';
import '../../services/fhir_service.dart';

/// Formulaire de saisie d'une nouvelle consultation (CDC §4.6, médecin uniquement).
class AjoutConsultationScreen extends StatefulWidget {
  final Patient patient;

  const AjoutConsultationScreen({super.key, required this.patient});

  @override
  State<AjoutConsultationScreen> createState() => _AjoutConsultationScreenState();
}

class _AjoutConsultationScreenState extends State<AjoutConsultationScreen> {
  static const _uuid = Uuid();
  final _formKey = GlobalKey<FormState>();

  final _motifController = TextEditingController();
  final _notesController = TextEditingController();
  final _ordonnanceController = TextEditingController();
  final _glycemieController = TextEditingController();
  final _tensionSysController = TextEditingController();
  final _tensionDiaController = TextEditingController();
  final _frequenceController = TextEditingController();

  static const _motifsSuggeres = [
    'Consultation de routine',
    'Suivi maladie chronique',
    'Urgence',
    'Vaccination',
    'Renouvellement ordonnance',
  ];

  bool _formulaireValide = false;
  bool _enregistrementEnCours = false;

  @override
  void initState() {
    super.initState();
    _motifController.addListener(_verifierValidite);
    _notesController.addListener(_verifierValidite);
  }

  void _verifierValidite() {
    final valide = _motifController.text.trim().isNotEmpty &&
        _notesController.text.trim().isNotEmpty;
    if (valide != _formulaireValide) setState(() => _formulaireValide = valide);
  }

  @override
  void dispose() {
    _motifController.dispose();
    _notesController.dispose();
    _ordonnanceController.dispose();
    _glycemieController.dispose();
    _tensionSysController.dispose();
    _tensionDiaController.dispose();
    _frequenceController.dispose();
    super.dispose();
  }

  double? _parseDouble(String texte) {
    if (texte.trim().isEmpty) return null;
    return double.tryParse(texte.trim().replaceAll(',', '.'));
  }

  String? _validerNumerique(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final n = double.tryParse(v.trim().replaceAll(',', '.'));
    if (n == null || n < 0) return 'Valeur invalide';
    return null;
  }

  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate() || !_formulaireValide) return;

    final medecin = AuthService.instance.utilisateurCourant;
    if (medecin == null) return;

    setState(() => _enregistrementEnCours = true);

    final signesVitaux = <String, double>{};
    final glycemie = _parseDouble(_glycemieController.text);
    final tensionSys = _parseDouble(_tensionSysController.text);
    final tensionDia = _parseDouble(_tensionDiaController.text);
    final frequence = _parseDouble(_frequenceController.text);
    if (glycemie != null) signesVitaux['glycemie'] = glycemie;
    if (tensionSys != null) signesVitaux['tension_sys'] = tensionSys;
    if (tensionDia != null) signesVitaux['tension_dia'] = tensionDia;
    if (frequence != null) signesVitaux['frequence'] = frequence;

    final consultation = Consultation()
      ..id = _uuid.v4()
      ..patientId = widget.patient.id
      ..medecinId = medecin.id
      ..dateHeure = DateTime.now()
      ..motif = _motifController.text.trim()
      ..notes = _notesController.text.trim()
      ..signesVitaux = signesVitaux
      ..ordonnance = _ordonnanceController.text.trim().isEmpty
          ? null
          : _ordonnanceController.text.trim()
      ..estSynchronisee = false;

    await Hive.box<Consultation>('consultations').add(consultation);

    try {
      final fhirId = await FhirService.instance.synchroniserConsultation(consultation);
      print('FHIR sync consultation → $fhirId');
    } catch (e) {
      print('FHIR sync consultation erreur → $e');
    }

    widget.patient
      ..derniereVisite = consultation.dateHeure
      ..estSynchronise = false;
    await widget.patient.save();

    if (mounted) Navigator.pop(context, true);
  }

  String _initiales(String nom) {
  final parts = nom.trim().split(' ');
  if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  return nom.substring(0, 2).toUpperCase();
}

  Widget _buildBandeauPatient() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: const BoxDecoration(
              color: AppColors.surfaceContainerHigh,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                _initiales(widget.patient.nomComplet),
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.patient.nomComplet, style: AppTextStyles.titleMd),
              Text(
                '${widget.patient.age} ans • ${AppStyles.statutLabel(widget.patient.statut)}',
                style: AppTextStyles.labelSm.copyWith(
                  color: AppStyles.statutColor(widget.patient.statut),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: FormTopBar(titre: 'Nouvelle consultation'),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBandeauPatient(),
              const SizedBox(height: 20),
              Text('Motif', style: AppTextStyles.titleMd.copyWith(color: AppColors.primary)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _motifsSuggeres
                    .map((m) => ActionChip(
                          label: Text(m),
                          onPressed: () {
                            _motifController.text = m;
                            _verifierValidite();
                          },
                        ))
                    .toList(),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _motifController,
                decoration: AppStyles.inputDecoration('Motif de la consultation'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Motif requis' : null,
              ),
              const SizedBox(height: 20),
              Text('Notes cliniques', style: AppTextStyles.titleMd.copyWith(color: AppColors.primary)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _notesController,
                decoration: AppStyles.inputDecoration('Résumé de la consultation'),
                maxLines: 4,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Notes requises' : null,
              ),
              const SizedBox(height: 20),
              Text('Signes vitaux (optionnel)', style: AppTextStyles.titleMd.copyWith(color: AppColors.primary)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _glycemieController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: AppStyles.inputDecoration('Glycémie (g/L)'),
                      validator: _validerNumerique,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _frequenceController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: AppStyles.inputDecoration('Fréq. cardiaque (bpm)'),
                      validator: _validerNumerique,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _tensionSysController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: AppStyles.inputDecoration('Tension systolique (mmHg)'),
                      validator: _validerNumerique,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _tensionDiaController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: AppStyles.inputDecoration('Tension diastolique (mmHg)'),
                      validator: _validerNumerique,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text('Ordonnance (optionnel)', style: AppTextStyles.titleMd.copyWith(color: AppColors.primary)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _ordonnanceController,
                decoration: AppStyles.inputDecoration('Prescription'),
                maxLines: 3,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: BoxDecoration(
        color: AppColors.surface.withOpacity(0.95),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: (_formulaireValide && !_enregistrementEnCours)
                ? _enregistrer
                : null,
            style: _formulaireValide
                ? AppStyles.primaryButton()
                : AppStyles.primaryButton().copyWith(
                    backgroundColor:
                        WidgetStateProperty.all(AppColors.outlineVariant),
                    foregroundColor:
                        WidgetStateProperty.all(AppColors.onSurfaceVariant),
                  ),
            child: _enregistrementEnCours
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2),
                  )
                : Text(
                    'Enregistrer la consultation',
                    style: AppTextStyles.labelLg.copyWith(
                      color: _formulaireValide
                          ? Colors.white
                          : AppColors.onSurfaceVariant,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../../core/app_theme.dart';
import '../../models/patient.dart';
import '../../models/utilisateur.dart';
import '../../services/auth_service.dart';
import 'widgets/ajout_photo_section.dart';
import 'widgets/infos_personnelles_section.dart';
import 'widgets/antecedents_section.dart';
import '../../widgets/form_top_bar.dart';
import '../../services/fhir_service.dart';

class AjoutPatientScreen extends StatefulWidget {
  final Patient? patientAEditer;

  const AjoutPatientScreen({super.key, this.patientAEditer});

  @override
  State<AjoutPatientScreen> createState() => _AjoutPatientScreenState();
}

class _AjoutPatientScreenState extends State<AjoutPatientScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomController       = TextEditingController();
  final _prenomController    = TextEditingController();
  final _telephoneController = TextEditingController();
  final _allergiesController = TextEditingController();

  DateTime? _dateNaissance;
  String _sexe = 'M';
  List<String> _maladies = [];
  File? _photo;
  bool _isSaving = false;

  bool get _isEdition => widget.patientAEditer != null;

  @override
  void initState() {
    super.initState();
    if (_isEdition) _preRemplir(widget.patientAEditer!);
    _nomController.addListener(() => setState(() {}));
    _prenomController.addListener(() => setState(() {}));
    _telephoneController.addListener(() => setState(() {}));
  }

  void _preRemplir(Patient p) {
    _nomController.text       = p.nom;
    _prenomController.text    = p.prenom;
    _telephoneController.text = p.telephone;
    _allergiesController.text = p.allergies ?? '';
    _dateNaissance            = p.dateNaissance;
    _sexe                     = p.sexe;
    _maladies                 = List<String>.from(p.maladiesChroniques);
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _telephoneController.dispose();
    _allergiesController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (_) => _PhotoSourceSheet(),
    );
    if (source == null) return;

    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, imageQuality: 80);
    if (picked != null && mounted) {
      setState(() => _photo = File(picked.path));
    }
  }

  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final box = Hive.box<Patient>('patients');

      if (_isEdition) {
        // ── Édition — mise à jour fiche Patient uniquement ───
        final p = widget.patientAEditer!;
        p
          ..nom                = _nomController.text.trim()
          ..prenom             = _prenomController.text.trim()
          ..telephone          = _telephoneController.text.trim()
          ..allergies          = _allergiesController.text.trim().isEmpty
              ? null : _allergiesController.text.trim()
          ..dateNaissance      = _dateNaissance!
          ..sexe               = _sexe
          ..maladiesChroniques = _maladies
          ..estSynchronise     = false;
        await p.save();

        // Sync Utilisateur lié si existant
        final userBox = Hive.box<Utilisateur>('utilisateurs');
        try {
          final user = userBox.get(p.id);
          if (user != null) {
            user
              ..nomComplet = '${_prenomController.text.trim()} ${_nomController.text.trim()}'
              ..telephone  = _telephoneController.text.trim();
            await user.save();
          }
        } catch (_) {}

      } else {
        // ── Création — fiche Patient + compte Utilisateur ────
        final patientId = const Uuid().v4();

        final patient = Patient()
          ..id                 = patientId
          ..nom                = _nomController.text.trim()
          ..prenom             = _prenomController.text.trim()
          ..telephone          = _telephoneController.text.trim()
          ..allergies          = _allergiesController.text.trim().isEmpty
              ? null : _allergiesController.text.trim()
          ..dateNaissance      = _dateNaissance!
          ..sexe               = _sexe
          ..maladiesChroniques = _maladies
          ..statut             = 'vert'
          ..estSynchronise     = false;
        await box.put(patient.id, patient);

        try {
          final fhirId = await FhirService.instance.synchroniserPatient(patient);
          print('FHIR sync patient → $fhirId');
        } catch (e) {
          print('FHIR sync patient erreur → $e');
        }

        // Compte Utilisateur lié — email et mdp = numéro de téléphone nettoyé
        final tel = _telephoneController.text.trim()
            .replaceAll(RegExp(r'[^0-9]'), '');
        final email = '$tel@healthsync.local';

        await AuthService.instance.inscrire(
          nomComplet:         '${_prenomController.text.trim()} ${_nomController.text.trim()}',
          email:              email,
          motDePasse:         tel,
          role:               RoleUtilisateur.patient,
          telephone:          _telephoneController.text.trim(),
          patientIdExistant:  patientId, // lie sans recréer de fiche Patient
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEdition
                ? 'Patient mis à jour avec succès'
                : 'Patient ajouté avec succès'),
            backgroundColor: AppColors.statutVert,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur : $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: FormTopBar(
        titre: _isEdition ? 'Modifier le patient' : 'Nouveau Patient',
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: AppColors.onSurfaceVariant),
            onPressed: () {},
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: AjoutPhotoSection(
                  photo: _photo,
                  onTap: _pickPhoto,
                ),
              ),
              const SizedBox(height: 16),
              InfosPersonnellesSection(
                nomController:       _nomController,
                prenomController:    _prenomController,
                telephoneController: _telephoneController,
                dateNaissance:       _dateNaissance,
                sexe:                _sexe,
                onDateChanged: (d) => setState(() => _dateNaissance = d),
                onSexeChanged: (s) => setState(() => _sexe = s),
              ),
              const SizedBox(height: 28),
              AntecedentsSection(
                allergiesController:   _allergiesController,
                maladiesSelectionnees: _maladies,
                onMaladiesChanged: (m) => setState(() => _maladies = m),
              ),
              const SizedBox(height: 20),
              _buildRgpdNote(),
              // Info identifiants patient (création uniquement)
              if (!_isEdition) ...[
                const SizedBox(height: 12),
                _buildInfoCompte(),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildRgpdNote() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppColors.primary, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Toutes les données saisies sont chiffrées et conformes aux normes de protection des données de santé.',
              style: AppTextStyles.labelSm.copyWith(
                color: AppColors.primaryContainer,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Informe le médecin des identifiants générés pour le patient
  Widget _buildInfoCompte() {
    final tel = _telephoneController.text.trim()
        .replaceAll(RegExp(r'[^0-9]'), '');
    if (tel.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.secondary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.secondary.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.key_outlined, color: AppColors.secondary, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Un compte sera créé pour ce patient.\n'
              'Email : $tel@healthsync.local\n'
              'Mot de passe : $tel',
              style: AppTextStyles.labelSm.copyWith(
                color: AppColors.secondary,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    final canSave = _nomController.text.trim().isNotEmpty &&
        _prenomController.text.trim().isNotEmpty &&
        _dateNaissance != null &&
        _telephoneController.text.trim().isNotEmpty;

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
            onPressed: canSave && !_isSaving ? _enregistrer : null,
            style: canSave
                ? AppStyles.primaryButton()
                : AppStyles.primaryButton().copyWith(
                    backgroundColor: WidgetStateProperty.all(AppColors.outlineVariant),
                    foregroundColor: WidgetStateProperty.all(AppColors.onSurfaceVariant),
                  ),
            child: _isSaving
                ? const SizedBox(
                    width: 20, height: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : Text(
                    _isEdition
                        ? 'Enregistrer les modifications'
                        : 'Enregistrer le patient',
                    style: AppTextStyles.labelLg.copyWith(
                      color: canSave ? Colors.white : AppColors.onSurfaceVariant,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _PhotoSourceSheet extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined, color: AppColors.primary),
              title: Text('Prendre une photo', style: AppTextStyles.bodyLg),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: AppColors.primary),
              title: Text('Choisir depuis la galerie', style: AppTextStyles.bodyLg),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
// import 'package:hive/hive.dart';
import '../../../core/app_theme.dart';
import '../../../models/utilisateur.dart';

class ProfilEditSheet extends StatefulWidget {
  final Utilisateur user;
  final VoidCallback onSaved;

  const ProfilEditSheet({
    super.key,
    required this.user,
    required this.onSaved,
  });

  @override
  State<ProfilEditSheet> createState() => _ProfilEditSheetState();
}

class _ProfilEditSheetState extends State<ProfilEditSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nomController;
  late final TextEditingController _specialiteController;
  late final TextEditingController _telephoneController;
  late final TextEditingController _emailController;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _nomController = TextEditingController(text: widget.user.nomComplet);
    _specialiteController =
        TextEditingController(text: widget.user.specialite ?? '');
    _telephoneController =
        TextEditingController(text: widget.user.telephone ?? '');
    _emailController = TextEditingController(text: widget.user.email);
  }

  @override
  void dispose() {
    _nomController.dispose();
    _specialiteController.dispose();
    _telephoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      widget.user
        ..nomComplet = _nomController.text.trim()
        ..specialite = _specialiteController.text.trim().isEmpty
            ? null
            : _specialiteController.text.trim()
        ..telephone = _telephoneController.text.trim().isEmpty
            ? null
            : _telephoneController.text.trim()
        ..email = _emailController.text.trim();
      await widget.user.save();

      if (mounted) {
        Navigator.pop(context);
        widget.onSaved();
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
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMedecin = widget.user.role == RoleUtilisateur.medecin;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.outlineVariant,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Modifier le profil', style: AppTextStyles.titleLg),
            const SizedBox(height: 20),
            // Nom complet
            TextFormField(
              controller: _nomController,
              style: AppTextStyles.bodyLg,
              decoration: AppStyles.inputDecoration('Nom complet'),
              textCapitalization: TextCapitalization.words,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Requis' : null,
            ),
            if (isMedecin) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _specialiteController,
                style: AppTextStyles.bodyLg,
                decoration: AppStyles.inputDecoration('Spécialité'),
                textCapitalization: TextCapitalization.sentences,
              ),
            ],
            const SizedBox(height: 12),
            TextFormField(
              controller: _telephoneController,
              style: AppTextStyles.bodyLg,
              decoration: AppStyles.inputDecoration('Téléphone'),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailController,
              style: AppTextStyles.bodyLg,
              decoration: AppStyles.inputDecoration('Email'),
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Requis';
                final emailRegex =
                    RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                if (!emailRegex.hasMatch(v.trim())) return 'Email invalide';
                return null;
              },
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _loading ? null : _enregistrer,
                style: AppStyles.primaryButton(),
                child: _loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                    : Text(
                        'Enregistrer les modifications',
                        style: AppTextStyles.labelLg
                            .copyWith(color: Colors.white),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import '../../../core/app_theme.dart';
import '../../../models/utilisateur.dart';
import '../../../services/auth_service.dart';

class ChangerMotDePasseSheet extends StatefulWidget {
  final Utilisateur user;
  const ChangerMotDePasseSheet({super.key, required this.user});

  @override
  State<ChangerMotDePasseSheet> createState() =>
      _ChangerMotDePasseSheetState();
}

class _ChangerMotDePasseSheetState extends State<ChangerMotDePasseSheet> {
  final _formKey = GlobalKey<FormState>();
  final _actuelController = TextEditingController();
  final _nouveauController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _loading = false;
  bool _actuelVisible = false;
  bool _nouveauVisible = false;

  @override
  void dispose() {
    _actuelController.dispose();
    _nouveauController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final erreur = await AuthService.instance.connecter(
      email: widget.user.email,
      motDePasse: _actuelController.text,
    );

    if (erreur != null) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mot de passe actuel incorrect')));
      return;
    }

    await AuthService.instance
        .hashMotDePasse(_nouveauController.text);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Mot de passe modifié avec succès')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
            Text('Modifier le mot de passe', style: AppTextStyles.titleLg),
            const SizedBox(height: 20),
            TextFormField(
              controller: _actuelController,
              obscureText: !_actuelVisible,
              style: AppTextStyles.bodyLg,
              decoration:
                  AppStyles.inputDecoration('Mot de passe actuel').copyWith(
                suffixIcon: IconButton(
                  icon: Icon(
                      _actuelVisible
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: AppColors.onSurfaceVariant),
                  onPressed: () =>
                      setState(() => _actuelVisible = !_actuelVisible),
                ),
              ),
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Requis' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nouveauController,
              obscureText: !_nouveauVisible,
              style: AppTextStyles.bodyLg,
              decoration:
                  AppStyles.inputDecoration('Nouveau mot de passe').copyWith(
                suffixIcon: IconButton(
                  icon: Icon(
                      _nouveauVisible
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: AppColors.onSurfaceVariant),
                  onPressed: () =>
                      setState(() => _nouveauVisible = !_nouveauVisible),
                ),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Requis';
                if (v.length < 6) return 'Minimum 6 caractères';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _confirmController,
              obscureText: true,
              style: AppTextStyles.bodyLg,
              decoration:
                  AppStyles.inputDecoration('Confirmer le mot de passe'),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Requis';
                if (v != _nouveauController.text)
                  return 'Les mots de passe ne correspondent pas';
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
                            color: Colors.white, strokeWidth: 2))
                    : Text('Enregistrer',
                        style: AppTextStyles.labelLg
                            .copyWith(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
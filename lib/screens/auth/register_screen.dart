import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../models/utilisateur.dart';
import '../../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _emailController = TextEditingController();
  final _telController = TextEditingController();
  final _specialiteController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  RoleUtilisateur _role = RoleUtilisateur.patient;
  bool _passwordVisible = false;
  bool _confirmVisible = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _nomController.dispose();
    _emailController.dispose();
    _telController.dispose();
    _specialiteController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _inscrire() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final erreur = await AuthService.instance.inscrire(
      nomComplet: _nomController.text.trim(),
      email: _emailController.text.trim(),
      motDePasse: _passwordController.text,
      role: _role,
      specialite: _role == RoleUtilisateur.medecin
          ? _specialiteController.text.trim()
          : null,
      telephone: _telController.text.trim().isEmpty
          ? null
          : _telController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (erreur == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Compte créé avec succès !')),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(erreur)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Créer un compte', style: AppTextStyles.titleLg),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── En-tête ────────────────────────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.outlineVariant),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.person_add_outlined,
                          color: AppColors.primary, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Renseignez vos informations pour rejoindre HealthSync.',
                          style: AppTextStyles.bodyMd
                              .copyWith(color: AppColors.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Rôle ───────────────────────────────────────
                Text('Vous êtes', style: AppTextStyles.titleMd),
                const SizedBox(height: 8),
                _buildRoleSelector(),
                const SizedBox(height: 20),

                // ── Informations personnelles ───────────────────
                Text('Informations personnelles', style: AppTextStyles.titleMd),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nomController,
                  style: AppTextStyles.bodyLg,
                  textCapitalization: TextCapitalization.words,
                  decoration: AppStyles.inputDecoration('Nom complet'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Nom complet requis'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: AppTextStyles.bodyLg,
                  decoration: AppStyles.inputDecoration('Email'),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Email requis';
                    if (!RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,}$').hasMatch(v)) {
                      return 'Format email invalide';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _telController,
                  keyboardType: TextInputType.phone,
                  style: AppTextStyles.bodyLg,
                  decoration: AppStyles.inputDecoration('Téléphone (optionnel)'),
                ),

                // ── Spécialité (médecin uniquement) ────────────
                if (_role == RoleUtilisateur.medecin) ...[
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _specialiteController,
                    style: AppTextStyles.bodyLg,
                    decoration: AppStyles.inputDecoration('Spécialité'),
                    validator: (v) => (_role == RoleUtilisateur.medecin &&
                            (v == null || v.trim().isEmpty))
                        ? 'Spécialité requise pour un médecin'
                        : null,
                  ),
                ],

                // ── Mot de passe ────────────────────────────────
                const SizedBox(height: 24),
                Text('Sécurité', style: AppTextStyles.titleMd),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _passwordController,
                  obscureText: !_passwordVisible,
                  style: AppTextStyles.bodyLg,
                  decoration: AppStyles.inputDecoration('Mot de passe').copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(
                        _passwordVisible ? Icons.visibility_off : Icons.visibility,
                        color: AppColors.onSurfaceVariant,
                      ),
                      onPressed: () =>
                          setState(() => _passwordVisible = !_passwordVisible),
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Mot de passe requis';
                    if (v.length < 6) return 'Minimum 6 caractères';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _confirmController,
                  obscureText: !_confirmVisible,
                  style: AppTextStyles.bodyLg,
                  decoration:
                      AppStyles.inputDecoration('Confirmer le mot de passe').copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(
                        _confirmVisible ? Icons.visibility_off : Icons.visibility,
                        color: AppColors.onSurfaceVariant,
                      ),
                      onPressed: () =>
                          setState(() => _confirmVisible = !_confirmVisible),
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Confirmation requise';
                    if (v != _passwordController.text) {
                      return 'Les mots de passe ne correspondent pas';
                    }
                    return null;
                  },
                ),

                // ── Bouton ──────────────────────────────────────
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _inscrire,
                    style: AppStyles.primaryButton(),
                    child: _isLoading
                        ? const SizedBox(
                            width: 20, height: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2),
                          )
                        : Text('Créer mon compte',
                            style: AppTextStyles.labelLg
                                .copyWith(color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('J\'ai déjà un compte',
                        style: AppTextStyles.labelLg
                            .copyWith(color: AppColors.primary)),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleSelector() {
    final roles = [
      (RoleUtilisateur.patient, 'Patient', Icons.person_outlined),
      (RoleUtilisateur.medecin, 'Médecin', Icons.medical_services_outlined),
      (RoleUtilisateur.infirmier, 'Infirmier', Icons.health_and_safety_outlined),
    ];

    return Row(
      children: roles.map((r) {
        final (role, label, icon) = r;
        final selected = _role == role;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _role = role),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primaryContainer
                    : AppColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: selected
                      ? AppColors.primaryContainer
                      : AppColors.outlineVariant,
                ),
              ),
              child: Column(
                children: [
                  Icon(icon,
                      color: selected ? Colors.white : AppColors.onSurfaceVariant,
                      size: 22),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: AppTextStyles.labelSm.copyWith(
                      color: selected ? Colors.white : AppColors.onSurfaceVariant,
                      letterSpacing: 0,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../services/auth_service.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  bool _isLoading = false;
  bool _emailEnvoye = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _envoyerReinitialisation() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    // Simule un délai réseau
    await Future.delayed(const Duration(milliseconds: 800));

    final existe = await AuthService.instance
        .demanderReinitialisationMotDePasse(_emailController.text.trim());

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _emailEnvoye = true; // On affiche toujours la confirmation (sécurité)
    });

    // En démo : on informe si le compte existe ou non
    if (!existe) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Aucun compte associé à cet email.'),
          backgroundColor: AppColors.error,
        ),
      );
      setState(() => _emailEnvoye = false);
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
        title: Text('Mot de passe oublié', style: AppTextStyles.titleLg),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: _emailEnvoye ? _buildConfirmation() : _buildForm(),
        ),
      ),
    );
  }

  // ── Formulaire ───────────────────────────────────────────────
  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Illustration
          Center(
            child: Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerHigh,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.lock_reset_outlined,
                  color: AppColors.primary, size: 40),
            ),
          ),
          const SizedBox(height: 24),

          Text('Réinitialiser votre mot de passe',
              style: AppTextStyles.headlineMd),
          const SizedBox(height: 8),
          Text(
            'Entrez l\'adresse email associée à votre compte. Vous recevrez un lien de réinitialisation.',
            style: AppTextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: 32),

          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            style: AppTextStyles.bodyLg,
            decoration: AppStyles.inputDecoration('Adresse email'),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Email requis';
              if (!RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,}$').hasMatch(v)) {
                return 'Format email invalide';
              }
              return null;
            },
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _envoyerReinitialisation,
              style: AppStyles.primaryButton(),
              child: _isLoading
                  ? const SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2),
                    )
                  : Text('Envoyer le lien',
                      style: AppTextStyles.labelLg.copyWith(color: Colors.white)),
            ),
          ),
          const SizedBox(height: 16),

          Center(
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Retour à la connexion',
                  style: AppTextStyles.labelLg.copyWith(color: AppColors.primary)),
            ),
          ),
        ],
      ),
    );
  }

  // ── Confirmation ─────────────────────────────────────────────
  Widget _buildConfirmation() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 96, height: 96,
          decoration: const BoxDecoration(
            color: AppColors.statutVertBg,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.mark_email_read_outlined,
              color: AppColors.statutVert, size: 48),
        ),
        const SizedBox(height: 24),

        Text('Email envoyé !',
            style: AppTextStyles.headlineMd, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        Text(
          'Un lien de réinitialisation a été envoyé à\n${_emailController.text.trim()}',
          style: AppTextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.secondaryContainer.withOpacity(0.4),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline,
                  color: AppColors.secondary, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Note : ceci est une démo. Aucun email réel n\'est envoyé.',
                  style: AppTextStyles.bodySm
                      .copyWith(color: AppColors.secondary, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),

        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: AppStyles.primaryButton(),
            child: Text('Retour à la connexion',
                style: AppTextStyles.labelLg.copyWith(color: Colors.white)),
          ),
        ),
      ],
    );
  }
}
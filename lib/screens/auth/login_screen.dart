import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import '../../core/app_theme.dart';
import '../../services/auth_service.dart';
import '../../widgets/consentement_dialog.dart';
import '../main_screen.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _localAuth = LocalAuthentication();

  bool _passwordVisible = false;
  bool _isLoading = false;
  int _failedAttempts = 0;
  bool _isBlocked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final accepte = await ConsentementDialog.afficher(context);
      if (!accepte) {
        if (mounted) SystemNavigator.pop();
        return;
      }
      await _tenterReprisesBiometrique();
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ── Reprise de session par biométrie ────────────────────────
  // Déclenchée automatiquement à l'arrivée sur l'écran (cold start
  // avec session active, ou verrouillage après inactivité) si la
  // biométrie est activée sur le compte. Échec/indisponibilité →
  // l'utilisateur reste simplement sur le formulaire email/mdp,
  // sans message d'erreur intrusif.
  Future<void> _tenterReprisesBiometrique() async {
    final user = AuthService.instance.utilisateurCourant;
    if (AuthService.instance.estConnecte && user?.biometrieActivee == true) {
      await _authenticateBiometric(silencieux: true);
    }
  }

  // ── Biométrie ────────────────────────────────────────────────
  Future<void> _authenticateBiometric({bool silencieux = false}) async {
    if (!AuthService.instance.estConnecte) {
      if (!silencieux) {
        _showSnack('Connectez-vous une première fois avec votre email et mot de passe.');
      }
      return;
    }
    final user = AuthService.instance.utilisateurCourant;
    if (user?.biometrieActivee != true) {
      if (!silencieux) {
        _showSnack('Activez la biométrie depuis votre profil pour utiliser cette option.');
      }
      return;
    }
    try {
      final bool canAuth = await _localAuth.canCheckBiometrics;
      if (!canAuth) {
        if (!silencieux) _showSnack('Biométrie non disponible sur cet appareil');
        return;
      }
      final bool authenticated = await _localAuth.authenticate(
        localizedReason: 'Identifiez-vous pour accéder à HealthSync',
        options: const AuthenticationOptions(biometricOnly: true, stickyAuth: true),
      );
      if (authenticated && mounted) _navigateToDashboard();
    } on PlatformException catch (e) {
      if (!silencieux) _showSnack('Erreur biométrie : ${e.message}');
    }
  }

  // ── Connexion ────────────────────────────────────────────────
  Future<void> _login() async {
    if (_isBlocked) {
      _showSnack('Accès bloqué. Réessayez dans 30 secondes.');
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final erreur = await AuthService.instance.connecter(
      email: _emailController.text,
      motDePasse: _passwordController.text,
    );

    if (!mounted) return;

    if (erreur == null) {
      _failedAttempts = 0;
      _navigateToDashboard();
    } else {
      _failedAttempts++;
      if (_failedAttempts >= 3) {
        setState(() { _isBlocked = true; _isLoading = false; });
        _showSnack('3 tentatives échouées. Accès bloqué 30s.');
        Future.delayed(const Duration(seconds: 30), () {
          if (mounted) setState(() => _isBlocked = false);
        });
      } else {
        setState(() => _isLoading = false);
        _showSnack('$erreur (${3 - _failedAttempts} tentatives restantes)');
      }
    }
  }

  void _navigateToDashboard() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainScreen()),
    );
  }

  void _showSnack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  // ── Build ────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height -
                  MediaQuery.of(context).padding.top -
                  MediaQuery.of(context).padding.bottom,
            ),
            child: IntrinsicHeight(
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const SizedBox(height: 64),
                    _buildLogo(),
                    const SizedBox(height: 48),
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
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Mot de passe requis' : null,
                    ),
                    const SizedBox(height: 8),
                    _buildForgotPassword(),
                    const SizedBox(height: 16),
                    _buildLoginButton(),
                    const SizedBox(height: 48),
                    _buildBiometricSection(),
                    const Spacer(),
                    _buildFooter(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Column(
      children: [
        SizedBox(
          width: 96, height: 96,
          child: CustomPaint(painter: _HealthSyncLogoPainter()),
        ),
        const SizedBox(height: 16),
        Text('HealthSync', style: AppTextStyles.headlineLg),
        const SizedBox(height: 4),
        Text(
          'Plateforme de soins connectée',
          style: AppTextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildForgotPassword() {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()),
        ),
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          padding: EdgeInsets.zero,
          minimumSize: const Size(0, 36),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text('Mot de passe oublié ?', style: AppTextStyles.labelLg),
      ),
    );
  }

  Widget _buildLoginButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: _isLoading || _isBlocked ? null : _login,
        style: AppStyles.primaryButton(),
        child: _isLoading
            ? const SizedBox(
                width: 20, height: 20,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
            : Text('Se connecter',
                style: AppTextStyles.labelLg.copyWith(color: Colors.white)),
      ),
    );
  }

  Widget _buildBiometricSection() {
    return Column(
      children: [
        Text('OU UTILISER LA BIOMÉTRIE', style: AppTextStyles.labelSm),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildBiometricButton(Icons.fingerprint),
            const SizedBox(width: 48),
            _buildBiometricButton(Icons.face),
          ],
        ),
      ],
    );
  }

  Widget _buildBiometricButton(IconData icon) {
    return GestureDetector(
      onTap: () => _authenticateBiometric(),
      child: Container(
        width: 56, height: 56,
        decoration: const BoxDecoration(
          color: AppColors.surfaceContainerHigh,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.primary, size: 32),
      ),
    );
  }

  Widget _buildFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('Pas encore de compte ? ',
            style: AppTextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant)),
        GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const RegisterScreen()),
          ),
          child: Text('Créer un compte',
              style: AppTextStyles.labelLg.copyWith(
                color: AppColors.secondary,
                fontWeight: FontWeight.w700,
              )),
        ),
      ],
    );
  }
}

// ── Logo custom ──────────────────────────────────────────────
class _HealthSyncLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2 - 2.5;

    canvas.drawCircle(Offset(cx, cy), r,
        Paint()
          ..color = AppColors.primaryContainer
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5);

    for (final offset in [
      [Offset(cx, cy - r * 0.55), Offset(cx, cy + r * 0.55)],
      [Offset(cx - r * 0.55, cy), Offset(cx + r * 0.55, cy)],
    ]) {
      canvas.drawLine(offset[0], offset[1],
          Paint()
            ..color = AppColors.logoGold
            ..style = PaintingStyle.stroke
            ..strokeWidth = 8
            ..strokeCap = StrokeCap.round);
    }

    final arcPaint = Paint()
      ..color = AppColors.primaryContainer.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
        Path()
          ..moveTo(cx - r * 0.55, cy - r * 0.55)
          ..quadraticBezierTo(cx - r * 0.8, cy, cx - r * 0.55, cy + r * 0.55),
        arcPaint);
    canvas.drawPath(
        Path()
          ..moveTo(cx + r * 0.55, cy - r * 0.55)
          ..quadraticBezierTo(cx + r * 0.8, cy, cx + r * 0.55, cy + r * 0.55),
        arcPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
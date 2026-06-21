import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../core/app_theme.dart';
import '../models/utilisateur.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';

class AppTopBar extends StatefulWidget {
  final VoidCallback? onNotification;
  const AppTopBar({super.key, this.onNotification});

  @override
  State<AppTopBar> createState() => _AppTopBarState();
}

class _AppTopBarState extends State<AppTopBar> with RouteAware {
  int _count = 0;
  Timer? _timer;

  Utilisateur? get _user => AuthService.instance.utilisateurCourant;

  String get _roleLabel {
    switch (_user?.role) {
      case RoleUtilisateur.medecin:   return _user?.specialite ?? 'Médecin';
      case RoleUtilisateur.infirmier: return 'Infirmier(e)';
      default:                        return 'Patient';
    }
  }

  String _getInitiales(String nom) {
    final parts = nom.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return nom.substring(0, 2).toUpperCase();
  }

  @override
  void initState() {
    super.initState();
    _chargerCount();
    // Rafraîchissement périodique de secours (toutes les minutes)
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => _chargerCount());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Rafraîchit le badge à chaque fois que le widget est revisité
    // (retour depuis AjoutRdvScreen, RdvCard, etc.)
    _chargerCount();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _chargerCount() async {
  final userId = _user?.id ?? '';
  final all = await NotificationService.instance.toutesNotificationsPendantes();
  debugPrint('=== NOTIFS DEBUG ===');
  debugPrint('userId connecté: $userId');
  debugPrint('total pending: ${all.length}');
  for (final n in all) {
    debugPrint('  id=${n.id} payload=${n.payload} title=${n.title}');
  }
  if (userId.isEmpty) return;
  final n = await NotificationService.instance.nombreNotificationsPendantes(userId);
  if (mounted) setState(() => _count = n);
}

  Future<void> _ouvrirNotifications() async {
    final userId = _user?.id ?? '';
    final liste =
        await NotificationService.instance.notificationsPendantes(userId);
    // Rafraîchit le badge après ouverture du sheet
    await _chargerCount();
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _NotificationsSheet(notifications: liste),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            // Avatar initiales
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border:
                    Border.all(color: AppColors.primaryContainer, width: 2),
                color: AppColors.surfaceContainerHigh,
              ),
              child: Center(
                child: Text(
                  _getInitiales(_user?.nomComplet ?? 'U'),
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('HealthSync', style: AppTextStyles.titleLg),
                Text(
                  _roleLabel,
                  style: AppTextStyles.labelSm
                      .copyWith(color: AppColors.onSurfaceVariant),
                ),
              ],
            ),
            const Spacer(),
            // Cloche avec badge
            Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined,
                      color: AppColors.onSurfaceVariant),
                  onPressed: _ouvrirNotifications,
                ),
                if (_count > 0)
                  Positioned(
                    right: 6,
                    top: 6,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          _count > 9 ? '9+' : '$_count',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Bottom sheet liste des notifications pendantes ───────────
class _NotificationsSheet extends StatelessWidget {
  final List<PendingNotificationRequest> notifications;
  const _NotificationsSheet({required this.notifications});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppColors.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Row(
            children: [
              Text('Rappels planifiés', style: AppTextStyles.titleLg),
              const Spacer(),
              Text(
                '${notifications.length} rappel(s)',
                style: AppTextStyles.labelSm
                    .copyWith(color: AppColors.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (notifications.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Column(
                  children: [
                    const Icon(Icons.notifications_none,
                        size: 40, color: AppColors.onSurfaceVariant),
                    const SizedBox(height: 8),
                    Text(
                      'Aucun rappel planifié',
                      style: AppTextStyles.bodyMd
                          .copyWith(color: AppColors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            )
          else
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.4,
              ),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: notifications.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1),
                itemBuilder: (_, i) {
                  final n = notifications[i];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.alarm_outlined,
                          color: AppColors.primary, size: 20),
                    ),
                    title: Text(n.title ?? '',
                        style: AppTextStyles.titleMd),
                    subtitle: Text(
                      n.body ?? '',
                      style: AppTextStyles.bodySm
                          .copyWith(color: AppColors.onSurfaceVariant),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
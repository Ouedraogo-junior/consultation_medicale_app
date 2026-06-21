import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hive/hive.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
// import '../models/patient.dart';
import '../models/rendez_vous.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialise = false;

  // ── Initialisation ───────────────────────────────────────────
  Future<void> initialiser() async {
    if (_initialise) return;

    tz_data.initializeTimeZones();

    try {
      tz.setLocalLocation(tz.getLocation(DateTime.now().timeZoneName));
    } catch (_) {
      try {
        tz.setLocalLocation(tz.getLocation('Africa/Ouagadougou'));
      } catch (_) {
        tz.setLocalLocation(tz.UTC);
      }
    }

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    _initialise = true;
  }

 
  Future<Set<String>> _resoudreIdsAvecNotifs(String userId) async {
    final ids = <String>{userId};

    try {
      final rdvBox = Hive.box<RendezVous>('rendezVous');
      for (final rdv in rdvBox.values) {
        ids.add(rdv.patientId);
      }
    } catch (_) {}

    final pending = await _plugin.pendingNotificationRequests();
    final payloadsAvecNotifs =
        pending.map((n) => n.payload ?? '').toSet();

    // Intersection : IDs qui ont effectivement des notifs
    // + userId toujours inclus (pour les futures notifs)
    return {...ids.intersection(payloadsAvecNotifs), userId};
  }

  // ── Planifier les 3 rappels pour un RDV ─────────────────────
  Future<void> planifierRappelsRdv({
    required String rdvId,
    required String motif,
    required String nomPatient,
    required DateTime dateHeure,
    required String userId,
  }) async {
    await initialiser();

    final baseId = rdvId.hashCode.abs() % 100000;

    final rappels = [
      (id: baseId,     avant: const Duration(days: 1),     label: '1 jour'),
      (id: baseId + 1, avant: const Duration(hours: 1),    label: '1 heure'),
      (id: baseId + 2, avant: const Duration(minutes: 30), label: '30 min'),
    ];

    for (final rappel in rappels) {
      final momentNotif = dateHeure.subtract(rappel.avant);
      if (momentNotif.isBefore(DateTime.now())) continue;

      await _plugin.zonedSchedule(
        rappel.id,
        'Rappel RDV — dans ${rappel.label}',
        '$motif · $nomPatient',
        tz.TZDateTime.from(momentNotif, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'rdv_rappels',
            'Rappels de rendez-vous',
            channelDescription: 'Notifications de rappel avant les RDV',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: userId,
      );
    }
  }

  // ── Annuler les rappels d'un RDV ─────────────────────────────
  Future<void> annulerRappelsRdv(String rdvId) async {
    await initialiser();
    final baseId = rdvId.hashCode.abs() % 100000;
    await _plugin.cancel(baseId);
    await _plugin.cancel(baseId + 1);
    await _plugin.cancel(baseId + 2);
  }

  // ── Annuler toutes les notifications ─────────────────────────
  Future<void> annulerTout() async {
    await initialiser();
    await _plugin.cancelAll();
  }

  // ── Nombre de notifs pour un utilisateur ─────────────────────
  Future<int> nombreNotificationsPendantes(String userId) async {
    await initialiser();
    final ids = await _resoudreIdsAvecNotifs(userId);
    final pending = await _plugin.pendingNotificationRequests();
    return pending.where((n) => ids.contains(n.payload ?? '')).length;
  }

  // ── Liste des notifs pour un utilisateur ─────────────────────
  Future<List<PendingNotificationRequest>> notificationsPendantes(
      String userId) async {
    await initialiser();
    final ids = await _resoudreIdsAvecNotifs(userId);
    final pending = await _plugin.pendingNotificationRequests();
    return pending
        .where((n) => ids.contains(n.payload ?? ''))
        .toList();
  }

  // ── Toutes les notifs (debug) ─────────────────────────────────
  Future<List<PendingNotificationRequest>> toutesNotificationsPendantes() async {
    await initialiser();
    return _plugin.pendingNotificationRequests();
  }
}
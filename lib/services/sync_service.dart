import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'fhir_service.dart';

class SyncService {
  SyncService._();
  static final SyncService instance = SyncService._();

  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _estConnecte = false;
  bool _syncEnCours = false;

  // Callback optionnel pour notifier l'UI du résultat
  void Function(SyncResult)? onSyncTerminee;

  /// Démarre l'écoute des changements de connectivité
  Future<void> demarrer() async {
    // Vérifie l'état initial
    final result = await Connectivity().checkConnectivity();
    _estConnecte = _aConnexion(result);

    // Écoute les changements
    _subscription = Connectivity()
        .onConnectivityChanged
        .listen(_onConnectiviteChangee);
  }

  /// Arrête l'écoute (appeler dans dispose)
  void arreter() {
    _subscription?.cancel();
    _subscription = null;
  }

  /// Déclenché à chaque changement de connectivité
  Future<void> _onConnectiviteChangee(List<ConnectivityResult> results) async {
    final connecte = _aConnexion(results);

    // Réseau vient de revenir
    if (connecte && !_estConnecte) {
      _estConnecte = true;
      await _lancerSync();
    } else {
      _estConnecte = connecte;
    }
  }

  /// Lance la synchronisation si pas déjà en cours
  Future<void> _lancerSync() async {
    if (_syncEnCours) return;
    _syncEnCours = true;

    try {
      print('SyncService → synchronisation démarrée');
      final result = await FhirService.instance.synchroniserTout();
      print('SyncService → ${result.total} élément(s) synchronisé(s)');
      onSyncTerminee?.call(result);
    } catch (e) {
      print('SyncService ERREUR: $e');
    } finally {
      _syncEnCours = false;
    }
  }

  /// Synchronisation manuelle (bouton dans le profil par exemple)
  Future<SyncResult?> synchroniserManuellement() async {
    if (!_estConnecte) {
      print('SyncService → pas de connexion');
      return null;
    }
    await _lancerSync();
    return null;
  }

  bool get estConnecte => _estConnecte;

  bool _aConnexion(List<ConnectivityResult> results) {
    return results.any((r) =>
        r == ConnectivityResult.mobile ||
        r == ConnectivityResult.wifi ||
        r == ConnectivityResult.ethernet);
  }
}
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import '../models/utilisateur.dart';
import '../models/patient.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  static const _boxName = 'utilisateurs';
  static const _settingsBox = 'settings';
  static const _uuid = Uuid();

  Box<Utilisateur> get _box => Hive.box<Utilisateur>(_boxName);
  Box get _settings => Hive.box(_settingsBox);

  // ── Utilitaires ─────────────────────────────────────────────

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  String hashMotDePasse(String motDePasse) => _hashPassword(motDePasse);

  // ── Utilisateur courant ──────────────────────────────────────

  Utilisateur? get utilisateurCourant {
    final id = _settings.get('session_user_id') as String?;
    if (id == null) return null;
    return _box.get(id);
  }

  bool get estConnecte => utilisateurCourant != null;

  // ── Inscription ──────────────────────────────────────────────

  /// [patientIdExistant] : si fourni, lie le compte à une fiche Patient
  /// déjà créée (cas médecin créant un patient) sans en recréer une.
  Future<String?> inscrire({
    required String nomComplet,
    required String email,
    required String motDePasse,
    required RoleUtilisateur role,
    String? specialite,
    String? telephone,
    String? patientIdExistant,
  }) async {
    // Unicité email
    final existant = _box.values.any(
      (u) => u.email.toLowerCase() == email.toLowerCase(),
    );
    if (existant) return 'Un compte existe déjà avec cet email.';

    // L'ID du compte = patientIdExistant si fourni, sinon nouvel UUID
    // → garantit que Utilisateur.id == Patient.id dans tous les cas
    final id = patientIdExistant ?? _uuid.v4();

    final utilisateur = Utilisateur()
      ..id = id
      ..nomComplet = nomComplet
      ..email = email.toLowerCase().trim()
      ..role = role
      ..specialite = specialite
      ..telephone = telephone
      ..biometrieActivee = false
      ..consentementRgpd = true;

    await _box.put(utilisateur.id, utilisateur);
    await _settings.put('pwd_${utilisateur.id}', _hashPassword(motDePasse));

    // Créer la fiche Patient uniquement si pas de fiche existante
    if (role == RoleUtilisateur.patient && patientIdExistant == null) {
      final parties = nomComplet.trim().split(' ');
      final fichePatient = Patient()
        ..id = id
        ..prenom = parties.first
        ..nom = parties.length > 1 ? parties.sublist(1).join(' ') : ''
        ..dateNaissance = DateTime(2000) // placeholder — à compléter via profil
        ..sexe = 'M'
        ..telephone = telephone ?? ''
        ..statut = 'vert'
        ..estSynchronise = false;
      await Hive.box<Patient>('patients').put(fichePatient.id, fichePatient);
    }

    return null;
  }

  // ── Connexion ────────────────────────────────────────────────

  Future<String?> connecter({
    required String email,
    required String motDePasse,
  }) async {
    final utilisateur = _box.values.firstWhere(
      (u) => u.email.toLowerCase() == email.toLowerCase().trim(),
      orElse: () => Utilisateur()..id = '',
    );

    if (utilisateur.id.isEmpty) return 'Aucun compte trouvé avec cet email.';

    final hashStocke = _settings.get('pwd_${utilisateur.id}') as String?;
    if (hashStocke == null || hashStocke != _hashPassword(motDePasse)) {
      return 'Mot de passe incorrect.';
    }

    await _settings.put('session_user_id', utilisateur.id);
    return null;
  }

  // ── Déconnexion ──────────────────────────────────────────────

  Future<void> deconnecter() async {
    await _settings.delete('session_user_id');
  }

  // ── Réinitialisation mot de passe ────────────────────────────

  Future<bool> demanderReinitialisationMotDePasse(String email) async {
    return _box.values.any(
      (u) => u.email.toLowerCase() == email.toLowerCase().trim(),
    );
  }

  // ── Comptes démo ─────────────────────────────────────────────

  Future<void> initialiserComptesDemo() async {
    if (_box.isNotEmpty) return;

    await inscrire(
      nomComplet: 'Dr. Amadou Traoré',
      email: 'doc@test.com',
      motDePasse: 'password',
      role: RoleUtilisateur.medecin,
      specialite: 'Médecine générale',
      telephone: '+226 70 00 00 01',
    );

    await inscrire(
      nomComplet: 'Fatima Ouédraogo',
      email: 'patient@test.com',
      motDePasse: 'password',
      role: RoleUtilisateur.patient,
      telephone: '+226 70 00 00 02',
    );

    await inscrire(
      nomComplet: 'Mariam Kaboré',
      email: 'infirmier@test.com',
      motDePasse: 'password',
      role: RoleUtilisateur.infirmier,
      telephone: '+226 70 00 00 03',
    );
  }
}
import 'package:hive/hive.dart';

part 'utilisateur.g.dart';

@HiveType(typeId: 2)
enum RoleUtilisateur {
  @HiveField(0)
  medecin,

  @HiveField(1)
  patient,

  @HiveField(2)
  infirmier,
}

@HiveType(typeId: 3)
class Utilisateur extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String email;

  @HiveField(2)
  late RoleUtilisateur role;

  @HiveField(3)
  late String nomComplet;

  @HiveField(4)
  String? specialite; // Pour les médecins

  @HiveField(5)
  String? telephone;

  @HiveField(6)
  String? photoUrl;

  @HiveField(7)
  bool biometrieActivee = false;

  @HiveField(8)
  bool consentementRgpd = false;

  // ── Permissions selon le rôle ────────────────────────────────

  bool get peutVoirTousLesPatients =>
      role == RoleUtilisateur.medecin || role == RoleUtilisateur.infirmier;

  bool get peutAjouterConsultation => role == RoleUtilisateur.medecin;

  bool get peutModifierSignesVitaux =>
      role == RoleUtilisateur.medecin || role == RoleUtilisateur.infirmier;
}
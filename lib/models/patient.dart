import 'package:hive/hive.dart';

part 'patient.g.dart';

@HiveType(typeId: 0)
class Patient extends HiveObject {
  @HiveField(0)
  late String id; // UUID

  @HiveField(1)
  late String nom;

  @HiveField(2)
  late String prenom;

  @HiveField(3)
  late DateTime dateNaissance;

  @HiveField(4)
  late String sexe; // 'M' ou 'F'

  @HiveField(5)
  late String telephone;

  @HiveField(6)
  String? adresse;

  @HiveField(7)
  String? contactUrgence;

  @HiveField(8)
  List<String> maladiesChroniques = [];

  @HiveField(9)
  String? allergies;

  @HiveField(10)
  String? traitements;

  @HiveField(11)
  bool estSynchronise = false;

  @HiveField(12)
  DateTime? derniereVisite;

  @HiveField(13)
  String statut = 'vert'; // 'vert' | 'orange' | 'rouge'

  @HiveField(14)
  String? fhirId; // ID retourné par HAPI après synchronisation

  // ── Logique métier ──────────────────────────────────────────

  int get age {
    final now = DateTime.now();
    int a = now.year - dateNaissance.year;
    if (now.month < dateNaissance.month ||
        (now.month == dateNaissance.month && now.day < dateNaissance.day)) {
      a--;
    }
    return a;
  }

  String get nomComplet => '$prenom $nom';
}
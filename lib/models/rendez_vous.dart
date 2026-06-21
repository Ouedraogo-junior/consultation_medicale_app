import 'package:hive/hive.dart';
part 'rendez_vous.g.dart';

@HiveType(typeId: 4)
enum StatutRdv {
  @HiveField(0)
  planifie,
  @HiveField(1)
  annule,
  @HiveField(2)
  effectue,
  @HiveField(3)
  en_attente,
}

@HiveType(typeId: 5)
class RendezVous extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String patientId;

  @HiveField(2)
  late String medecinId;

  @HiveField(3)
  late DateTime dateHeure;

  @HiveField(4)
  late String motif;

  @HiveField(5)
  StatutRdv statut = StatutRdv.planifie;

  @HiveField(6)
  String? notes;

  @HiveField(7)
  bool estSynchronise = false;

  @HiveField(8)
  String? motifRefus; // Renseigné par le médecin en cas de refus

  // ── Logique métier ───────────────────────────────────────────
  bool get estAVenir  => dateHeure.isAfter(DateTime.now());
  bool get estPasse   => dateHeure.isBefore(DateTime.now());

  String get statutLabel {
    switch (statut) {
      case StatutRdv.planifie:    return 'Planifié';
      case StatutRdv.annule:      return 'Annulé';
      case StatutRdv.effectue:    return 'Effectué';
      case StatutRdv.en_attente:  return 'En attente';
    }
  }
}
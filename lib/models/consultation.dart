import 'package:hive/hive.dart';

part 'consultation.g.dart';

@HiveType(typeId: 1)
class Consultation extends HiveObject {
  @HiveField(0)
  late String id; // UUID

  @HiveField(1)
  late String patientId;

  @HiveField(2)
  late String medecinId;

  @HiveField(3)
  late DateTime dateHeure;

  @HiveField(4)
  late String motif;

  @HiveField(5)
  late String notes; // Notes cliniques

  @HiveField(6)
  Map<String, double> signesVitaux = {};
  // Clés attendues : 'glycemie', 'tension_sys', 'tension_dia', 'frequence'

  @HiveField(7)
  String? ordonnance;

  @HiveField(8)
  bool estSynchronisee = false;
}
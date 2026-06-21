// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'patient.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PatientAdapter extends TypeAdapter<Patient> {
  @override
  final int typeId = 0;

  @override
  Patient read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Patient()
      ..id = fields[0] as String
      ..nom = fields[1] as String
      ..prenom = fields[2] as String
      ..dateNaissance = fields[3] as DateTime
      ..sexe = fields[4] as String
      ..telephone = fields[5] as String
      ..adresse = fields[6] as String?
      ..contactUrgence = fields[7] as String?
      ..maladiesChroniques = (fields[8] as List).cast<String>()
      ..allergies = fields[9] as String?
      ..traitements = fields[10] as String?
      ..estSynchronise = fields[11] as bool
      ..derniereVisite = fields[12] as DateTime?
      ..statut = fields[13] as String
      ..fhirId = fields[14] as String?;
  }

  @override
  void write(BinaryWriter writer, Patient obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.nom)
      ..writeByte(2)
      ..write(obj.prenom)
      ..writeByte(3)
      ..write(obj.dateNaissance)
      ..writeByte(4)
      ..write(obj.sexe)
      ..writeByte(5)
      ..write(obj.telephone)
      ..writeByte(6)
      ..write(obj.adresse)
      ..writeByte(7)
      ..write(obj.contactUrgence)
      ..writeByte(8)
      ..write(obj.maladiesChroniques)
      ..writeByte(9)
      ..write(obj.allergies)
      ..writeByte(10)
      ..write(obj.traitements)
      ..writeByte(11)
      ..write(obj.estSynchronise)
      ..writeByte(12)
      ..write(obj.derniereVisite)
      ..writeByte(13)
      ..write(obj.statut)
      ..writeByte(14)
      ..write(obj.fhirId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PatientAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

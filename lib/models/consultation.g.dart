// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'consultation.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ConsultationAdapter extends TypeAdapter<Consultation> {
  @override
  final int typeId = 1;

  @override
  Consultation read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Consultation()
      ..id = fields[0] as String
      ..patientId = fields[1] as String
      ..medecinId = fields[2] as String
      ..dateHeure = fields[3] as DateTime
      ..motif = fields[4] as String
      ..notes = fields[5] as String
      ..signesVitaux = (fields[6] as Map).cast<String, double>()
      ..ordonnance = fields[7] as String?
      ..estSynchronisee = fields[8] as bool;
  }

  @override
  void write(BinaryWriter writer, Consultation obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.patientId)
      ..writeByte(2)
      ..write(obj.medecinId)
      ..writeByte(3)
      ..write(obj.dateHeure)
      ..writeByte(4)
      ..write(obj.motif)
      ..writeByte(5)
      ..write(obj.notes)
      ..writeByte(6)
      ..write(obj.signesVitaux)
      ..writeByte(7)
      ..write(obj.ordonnance)
      ..writeByte(8)
      ..write(obj.estSynchronisee);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConsultationAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

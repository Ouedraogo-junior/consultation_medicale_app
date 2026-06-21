// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rendez_vous.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class RendezVousAdapter extends TypeAdapter<RendezVous> {
  @override
  final int typeId = 5;

  @override
  RendezVous read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RendezVous()
      ..id = fields[0] as String
      ..patientId = fields[1] as String
      ..medecinId = fields[2] as String
      ..dateHeure = fields[3] as DateTime
      ..motif = fields[4] as String
      ..statut = fields[5] as StatutRdv
      ..notes = fields[6] as String?
      ..estSynchronise = fields[7] as bool
      ..motifRefus = fields[8] as String?;
  }

  @override
  void write(BinaryWriter writer, RendezVous obj) {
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
      ..write(obj.statut)
      ..writeByte(6)
      ..write(obj.notes)
      ..writeByte(7)
      ..write(obj.estSynchronise)
      ..writeByte(8)
      ..write(obj.motifRefus);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RendezVousAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class StatutRdvAdapter extends TypeAdapter<StatutRdv> {
  @override
  final int typeId = 4;

  @override
  StatutRdv read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return StatutRdv.planifie;
      case 1:
        return StatutRdv.annule;
      case 2:
        return StatutRdv.effectue;
      case 3:
        return StatutRdv.en_attente;
      default:
        return StatutRdv.planifie;
    }
  }

  @override
  void write(BinaryWriter writer, StatutRdv obj) {
    switch (obj) {
      case StatutRdv.planifie:
        writer.writeByte(0);
        break;
      case StatutRdv.annule:
        writer.writeByte(1);
        break;
      case StatutRdv.effectue:
        writer.writeByte(2);
        break;
      case StatutRdv.en_attente:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StatutRdvAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

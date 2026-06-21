// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'utilisateur.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UtilisateurAdapter extends TypeAdapter<Utilisateur> {
  @override
  final int typeId = 3;

  @override
  Utilisateur read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Utilisateur()
      ..id = fields[0] as String
      ..email = fields[1] as String
      ..role = fields[2] as RoleUtilisateur
      ..nomComplet = fields[3] as String
      ..specialite = fields[4] as String?
      ..telephone = fields[5] as String?
      ..photoUrl = fields[6] as String?
      ..biometrieActivee = fields[7] as bool
      ..consentementRgpd = fields[8] as bool;
  }

  @override
  void write(BinaryWriter writer, Utilisateur obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.email)
      ..writeByte(2)
      ..write(obj.role)
      ..writeByte(3)
      ..write(obj.nomComplet)
      ..writeByte(4)
      ..write(obj.specialite)
      ..writeByte(5)
      ..write(obj.telephone)
      ..writeByte(6)
      ..write(obj.photoUrl)
      ..writeByte(7)
      ..write(obj.biometrieActivee)
      ..writeByte(8)
      ..write(obj.consentementRgpd);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UtilisateurAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class RoleUtilisateurAdapter extends TypeAdapter<RoleUtilisateur> {
  @override
  final int typeId = 2;

  @override
  RoleUtilisateur read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return RoleUtilisateur.medecin;
      case 1:
        return RoleUtilisateur.patient;
      case 2:
        return RoleUtilisateur.infirmier;
      default:
        return RoleUtilisateur.medecin;
    }
  }

  @override
  void write(BinaryWriter writer, RoleUtilisateur obj) {
    switch (obj) {
      case RoleUtilisateur.medecin:
        writer.writeByte(0);
        break;
      case RoleUtilisateur.patient:
        writer.writeByte(1);
        break;
      case RoleUtilisateur.infirmier:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RoleUtilisateurAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

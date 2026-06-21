import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'dart:convert';
import 'models/patient.dart';
import 'models/consultation.dart';
import 'models/utilisateur.dart';
import 'models/rendez_vous.dart';
import 'core/app_theme.dart';
import 'services/auth_service.dart';
import 'screens/auth/login_screen.dart';
import 'services/sync_service.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialisation locale fr_FR pour DateFormat
  await initializeDateFormatting('fr_FR');

  await Hive.initFlutter();

  // Enregistrement des adaptateurs
  Hive.registerAdapter(PatientAdapter());
  Hive.registerAdapter(ConsultationAdapter());
  Hive.registerAdapter(RoleUtilisateurAdapter());
  Hive.registerAdapter(UtilisateurAdapter());
  Hive.registerAdapter(StatutRdvAdapter());
  Hive.registerAdapter(RendezVousAdapter());

  // Clé AES-256
  const secureStorage = FlutterSecureStorage();
  String? encryptionKeyStr = await secureStorage.read(key: 'hive_aes_key');
  if (encryptionKeyStr == null) {
    final key = Hive.generateSecureKey();
    await secureStorage.write(
      key: 'hive_aes_key',
      value: base64UrlEncode(key),
    );
    encryptionKeyStr = base64UrlEncode(key);
  }
  final encryptionKey = base64Url.decode(encryptionKeyStr);
  final encryptionCipher = HiveAesCipher(encryptionKey);

  // Ouverture des boxes chiffrées
  await Hive.openBox<Patient>('patients', encryptionCipher: encryptionCipher);
  await Hive.openBox<Consultation>('consultations', encryptionCipher: encryptionCipher);
  await Hive.openBox<Utilisateur>('utilisateurs', encryptionCipher: encryptionCipher);
  await Hive.openBox<RendezVous>('rendezVous', encryptionCipher: encryptionCipher);
  await Hive.openBox('settings');

  await AuthService.instance.initialiserComptesDemo();
  await SyncService.instance.demarrer();
  await NotificationService.instance.initialiser();

  runApp(const ConsultationMedicaleApp());
}

class ConsultationMedicaleApp extends StatelessWidget {
  const ConsultationMedicaleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Consultation Médicale',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: const Locale('fr', 'FR'),
      home: const LoginScreen(),
    );
  }
}
import 'dart:async';
import 'package:flutter/material.dart';
import '../models/utilisateur.dart';
import '../services/auth_service.dart';
import '../widgets/app_bottom_nav_bar.dart';
import 'auth/login_screen.dart';
import 'dashboard/dashboard_screen.dart';
import 'patients/patients_screen.dart';
import 'patients/ajout_patient_screen.dart';
import 'patients/widgets/fab_patients_menu.dart';
import 'consultations/consultations_screen.dart';
import 'consultations/widgets/consultations_helpers.dart';
import 'consultations/ajout_consultation_screen.dart';
import 'rendez_vous/rdv_screen.dart';
import 'rendez_vous/ajout_rdv_screen.dart';
import 'profil/profil_screen.dart';
import 'mes_soins/mes_soins_screen.dart';
import '../core/app_theme.dart';
import '../services/sync_service.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  static const _dureeInactivite = Duration(minutes: 5);
  Timer? _timerInactivite;

  Utilisateur? get _user => AuthService.instance.utilisateurCourant;
  bool get _estPatient => _user?.role == RoleUtilisateur.patient;

  @override
  void initState() {
    super.initState();
    _demarrerTimerInactivite();

    SyncService.instance.onSyncTerminee = (result) {
      if (!mounted || result.aucunElement) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text('${result.total} élément(s) synchronisé(s) avec FHIR'),
          backgroundColor: AppColors.statutVert,
          duration: const Duration(seconds: 3),
        ),
      );
    };
  }

  @override
  void dispose() {
    _timerInactivite?.cancel();
    SyncService.instance.onSyncTerminee = null;
    super.dispose();
  }

  void _demarrerTimerInactivite() {
    _timerInactivite?.cancel();
    _timerInactivite = Timer(_dureeInactivite, _verrouillerAuto);
  }

  void _reinitialiserTimerInactivite([PointerEvent? _]) {
    _demarrerTimerInactivite();
  }

  void _verrouillerAuto() {
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  // ── Index selon le rôle ──────────────────────────────────────
  // Médecin/Infirmier : 0=Dashboard 1=Patients 2=Consultations 3=RDV 4=Profil
  // Patient           : 0=Dashboard 1=MesSoins 2=RDV 3=Profil

  bool get _surOngletPatients =>
      !_estPatient && _currentIndex == 1;

  bool get _surOngletConsultations =>
      !_estPatient && _currentIndex == 2;

  bool get _surOngletRdv =>
      (_estPatient && _currentIndex == 2) ||
      (!_estPatient && _currentIndex == 3);

  List<Widget> get _screens {
    if (_estPatient) {
      return const [
        DashboardScreen(),
        MesSoinsScreen(),
        RdvScreen(),
        ProfilScreen(),
      ];
    }
    return const [
      DashboardScreen(),
      PatientsScreen(),
      ConsultationsScreen(),
      RdvScreen(),
      ProfilScreen(),
    ];
  }

  // ── Recherche patient pour nouvelle consultation ─────────────
  void _ouvrirRecherchePatient() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => RecherchePatientSheet(
        onPatientSelectionne: (patient) {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AjoutConsultationScreen(patient: patient),
            ),
          );
        },
      ),
    );
  }

  // ── FABs ─────────────────────────────────────────────────────
  Widget? _buildFab() {
    if (_surOngletPatients && _user?.peutAjouterConsultation == true) {
      return FabPatientsMenu(
        onAjouterPatient: () async {
          final refresh = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AjoutPatientScreen()),
          );
          if (refresh == true) setState(() {});
        },
      );
    }

    if (_surOngletConsultations && _user?.peutAjouterConsultation == true) {
      return FloatingActionButton(
        heroTag: 'fab_consultations',
        onPressed: _ouvrirRecherchePatient,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: const Icon(Icons.add),
      );
    }

    if (_surOngletRdv) {
      return FloatingActionButton(
        heroTag: 'fab_rdv',
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AjoutRdvScreen()),
          );
        },
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: const Icon(Icons.add),
      );
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _reinitialiserTimerInactivite,
      onPointerMove: _reinitialiserTimerInactivite,
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: _screens,
        ),
        floatingActionButton: _buildFab(),
        bottomNavigationBar: AppBottomNavBar(
          currentIndex: _currentIndex,
          role: _user?.role,
          onTap: (i) => setState(() => _currentIndex = i),
        ),
      ),
    );
  }
}
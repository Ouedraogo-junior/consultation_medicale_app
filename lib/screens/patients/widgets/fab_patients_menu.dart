import 'package:flutter/material.dart';
import '../../../core/app_theme.dart';

/// FAB simple pour l'onglet Patients — Ajouter un patient
class FabPatientsMenu extends StatelessWidget {
  final VoidCallback onAjouterPatient;

  const FabPatientsMenu({
    super.key,
    required this.onAjouterPatient,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      heroTag: 'fab_patients',
      onPressed: onAjouterPatient,
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: const Icon(Icons.person_add_outlined),
    );
  }
}
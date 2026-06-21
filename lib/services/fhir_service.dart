import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:hive/hive.dart';
import '../models/patient.dart';
import '../models/consultation.dart';
import '../models/rendez_vous.dart';

class FhirService {
  FhirService._();
  static final FhirService instance = FhirService._();

  static const String _baseUrl = 'https://hapi.fhir.org/baseR4';

  static const Map<String, String> _headers = {
    'Accept': 'application/fhir+json',
    'Content-Type': 'application/fhir+json',
  };

  // ── Boîtes Hive ─────────────────────────────────────────────
  Box<Patient> get _patientsBox => Hive.box<Patient>('patients');
  Box<Consultation> get _consultationsBox =>
      Hive.box<Consultation>('consultations');
  Box<RendezVous> get _rdvBox => Hive.box<RendezVous>('rendezVous');

  // ════════════════════════════════════════════════════════════
  // PATIENT
  // ════════════════════════════════════════════════════════════

  Future<List<Map<String, dynamic>>> rechercherPatientsFhir(String nom) async {
    try {
      final uri = Uri.parse('$_baseUrl/Patient?name=$nom&_count=20');
      final response = await http.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final bundle = jsonDecode(response.body) as Map<String, dynamic>;
        final entries = bundle['entry'] as List<dynamic>? ?? [];
        return entries
            .map((e) => e['resource'] as Map<String, dynamic>)
            .toList();
      }
      throw Exception('Erreur FHIR GET Patient: ${response.statusCode}');
    } catch (e) {
      throw Exception('Impossible de contacter le serveur FHIR: $e');
    }
  }

  Future<String?> synchroniserPatient(Patient patient) async {
    try {
      final body = _patientToFhir(patient);
      final uri = Uri.parse('$_baseUrl/Patient');
      final response = await http.post(
        uri,
        headers: _headers,
        body: jsonEncode(body),
      );

      print('FHIR POST Patient [${patient.nomComplet}] → ${response.statusCode}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final fhirId = data['id'] as String?;

        patient.estSynchronise = true;
        patient.fhirId = fhirId; // ← stocke l'ID HAPI
        await patient.save();

        print('FHIR Patient fhirId stocké: $fhirId');
        return fhirId;
      }
      throw Exception('Erreur FHIR POST Patient: ${response.statusCode}');
    } catch (e) {
      print('FHIR ERREUR Patient: $e');
      return null;
    }
  }

  Map<String, dynamic> _patientToFhir(Patient patient) {
    return {
      'resourceType': 'Patient',
      // pas d'id — HAPI génère le sien
      'name': [
        {
          'use': 'official',
          'family': patient.nom,
          'given': [patient.prenom],
        }
      ],
      'birthDate': patient.dateNaissance.toIso8601String().substring(0, 10),
      'gender': patient.sexe == 'M' ? 'male' : 'female',
      'telecom': [
        {
          'system': 'phone',
          'value': patient.telephone,
          'use': 'mobile',
        }
      ],
      if (patient.adresse != null)
        'address': [
          {'text': patient.adresse}
        ],
      if (patient.allergies != null)
        'extension': [
          {
            'url': 'http://example.org/fhir/StructureDefinition/allergies',
            'valueString': patient.allergies,
          }
        ],
    };
  }

  // ════════════════════════════════════════════════════════════
  // CONSULTATION (Encounter)
  // ════════════════════════════════════════════════════════════

  Future<String?> synchroniserConsultation(Consultation consultation) async {
    try {
      // Sync patient préalable + récupération fhirId
      final patient = _patientsBox.values.firstWhere(
        (p) => p.id == consultation.patientId,
        orElse: () => throw Exception('Patient introuvable'),
      );
      if (!patient.estSynchronise) await synchroniserPatient(patient);

      // Utilise le fhirId HAPI, pas l'UUID local
      final patientRef = patient.fhirId ?? patient.id;
      print('Encounter → Patient ref: $patientRef');

      final body = _consultationToFhir(consultation, patientRef);
      final uri = Uri.parse('$_baseUrl/Encounter');
      final response = await http.post(
        uri,
        headers: _headers,
        body: jsonEncode(body),
      );

      print('FHIR POST Encounter [${consultation.motif}] → ${response.statusCode}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final fhirId = data['id'] as String?;

        if (consultation.signesVitaux.isNotEmpty && fhirId != null) {
          await _synchroniserObservations(consultation, fhirId, patientRef);
        }

        consultation.estSynchronisee = true;
        await consultation.save();

        return fhirId;
      }
      print('FHIR BODY Encounter: ${response.body}');
      throw Exception('Erreur FHIR POST Encounter: ${response.statusCode}');
    } catch (e) {
      print('FHIR ERREUR Consultation: $e');
      return null;
    }
  }

  Map<String, dynamic> _consultationToFhir(
      Consultation consultation, String patientRef) {
    return {
      'resourceType': 'Encounter',
      // pas d'id
      'status': 'finished',
      'class': {
        'system': 'http://terminology.hl7.org/CodeSystem/v3-ActCode',
        'code': 'AMB',
        'display': 'ambulatory',
      },
      'subject': {'reference': 'Patient/$patientRef'}, // ← fhirId HAPI
      'period': {
        'start': consultation.dateHeure.toIso8601String(),
        'end': consultation.dateHeure
            .add(const Duration(minutes: 30))
            .toIso8601String(),
      },
      'reasonCode': [{'text': consultation.motif}],
      if (consultation.notes.isNotEmpty)
        'note': [{'text': consultation.notes}],
    };
  }

  // ════════════════════════════════════════════════════════════
  // SIGNES VITAUX (Observation)
  // ════════════════════════════════════════════════════════════

  Future<void> _synchroniserObservations(
    Consultation consultation,
    String encounterId,
    String patientRef, // ← fhirId passé en paramètre
  ) async {
    const loinc = {
      'glycemie': {
        'code': '2339-0',
        'display': 'Glucose [Mass/volume] in Blood',
        'unit': 'g/L'
      },
      'tension_sys': {
        'code': '8480-6',
        'display': 'Systolic blood pressure',
        'unit': 'mmHg'
      },
      'tension_dia': {
        'code': '8462-4',
        'display': 'Diastolic blood pressure',
        'unit': 'mmHg'
      },
      'frequence': {
        'code': '8867-4',
        'display': 'Heart rate',
        'unit': '/min'
      },
    };

    for (final entry in consultation.signesVitaux.entries) {
      final meta = loinc[entry.key];
      if (meta == null) continue;

      final body = {
        'resourceType': 'Observation',
        'status': 'final',
        'category': [
          {
            'coding': [
              {
                'system':
                    'http://terminology.hl7.org/CodeSystem/observation-category',
                'code': 'vital-signs',
              }
            ]
          }
        ],
        'code': {
          'coding': [
            {
              'system': 'http://loinc.org',
              'code': meta['code'],
              'display': meta['display'],
            }
          ]
        },
        'subject': {'reference': 'Patient/$patientRef'}, // ← fhirId HAPI
        'encounter': {'reference': 'Encounter/$encounterId'},
        'effectiveDateTime': consultation.dateHeure.toIso8601String(),
        'valueQuantity': {
          'value': entry.value,
          'unit': meta['unit'],
          'system': 'http://unitsofmeasure.org',
        },
      };

      try {
        await http.post(
          Uri.parse('$_baseUrl/Observation'),
          headers: _headers,
          body: jsonEncode(body),
        );
      } catch (_) {
        // Échec silencieux sur une observation individuelle
      }
    }
  }

  // ════════════════════════════════════════════════════════════
  // RENDEZ-VOUS (Appointment)
  // ════════════════════════════════════════════════════════════

  Future<String?> synchroniserRendezVous(RendezVous rdv) async {
    try {
      // Sync patient préalable + récupération fhirId
      final patient = _patientsBox.values.firstWhere(
        (p) => p.id == rdv.patientId,
        orElse: () => throw Exception('Patient introuvable'),
      );
      if (!patient.estSynchronise) await synchroniserPatient(patient);

      // Utilise le fhirId HAPI, pas l'UUID local
      final patientRef = patient.fhirId ?? patient.id;
      print('Appointment → Patient ref: $patientRef');

      final body = _rdvToFhir(rdv, patientRef);
      final uri = Uri.parse('$_baseUrl/Appointment');
      final response = await http.post(
        uri,
        headers: _headers,
        body: jsonEncode(body),
      );

      print('FHIR POST Appointment → ${response.statusCode}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final fhirId = data['id'] as String?;

        rdv.estSynchronise = true;
        await rdv.save();

        return fhirId;
      }
      print('FHIR BODY Appointment: ${response.body}');
      throw Exception('Erreur FHIR POST Appointment: ${response.statusCode}');
    } catch (e) {
      print('FHIR ERREUR RDV: $e');
      return null;
    }
  }

  Map<String, dynamic> _rdvToFhir(RendezVous rdv, String patientRef) {
    const statutMap = {
      StatutRdv.en_attente: 'pending',
      StatutRdv.planifie: 'booked',
      StatutRdv.annule: 'cancelled',
      StatutRdv.effectue: 'fulfilled',
    };

    return {
      'resourceType': 'Appointment',
      // pas d'id
      'status': statutMap[rdv.statut] ?? 'pending',
      'description': rdv.motif,
      'start': rdv.dateHeure.toIso8601String(),
      'end':
          rdv.dateHeure.add(const Duration(minutes: 30)).toIso8601String(),
      'participant': [
        {
          'actor': {
            'reference': 'Patient/$patientRef', // ← fhirId HAPI
            'display': 'Patient',
          },
          'status': 'accepted',
          'required': 'required',
        },
      ],
      if (rdv.notes != null && rdv.notes!.isNotEmpty) 'comment': rdv.notes,
    };
  }

  // ════════════════════════════════════════════════════════════
  // SYNCHRONISATION GLOBALE
  // ════════════════════════════════════════════════════════════

  Future<SyncResult> synchroniserTout() async {
    int patients = 0;
    int consultations = 0;
    int rdvs = 0;

    for (final p in _patientsBox.values.where((p) => !p.estSynchronise)) {
      final r = await synchroniserPatient(p);
      if (r != null) patients++;
    }

    for (final c
        in _consultationsBox.values.where((c) => !c.estSynchronisee)) {
      final r = await synchroniserConsultation(c);
      if (r != null) consultations++;
    }

    for (final r in _rdvBox.values.where((r) => !r.estSynchronise)) {
      final res = await synchroniserRendezVous(r);
      if (res != null) rdvs++;
    }

    return SyncResult(
      patients: patients,
      consultations: consultations,
      rendezVous: rdvs,
    );
  }
}

/// Résultat de la synchronisation globale
class SyncResult {
  final int patients;
  final int consultations;
  final int rendezVous;

  const SyncResult({
    required this.patients,
    required this.consultations,
    required this.rendezVous,
  });

  int get total => patients + consultations + rendezVous;
  bool get aucunElement => total == 0;
}
<!--
  Remplacez "<NOM_APPLICATION>" par le nom réel de votre application
  (recherche/remplacement global dans ce fichier) avant publication.
-->

# &lt;NOM_APPLICATION&gt;

> Application mobile Flutter de consultation médicale : gestion des patients, des consultations et des rendez-vous, avec stockage chiffré et synchronisation FHIR.

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)
![Platform](https://img.shields.io/badge/platform-Android-3DDC84?logo=android&logoColor=white)
![Status](https://img.shields.io/badge/status-projet%20acad%C3%A9mique-yellow)

## ✨ Fonctionnalités

- 🔐 **Authentification biométrique** (empreinte digitale / reconnaissance faciale)
- 👥 **Gestion des patients** : création, édition, recherche, statut de suivi par code couleur
- 🩺 **Consultations** : motif, notes cliniques, signes vitaux, ordonnance
- 📅 **Rendez-vous** avec workflow de confirmation (`en attente` → `planifié` / `annulé` → `effectué`)
- 🔔 **Rappels automatiques** avant chaque rendez-vous (J-1, H-1, 30 min)
- 📂 **Mes soins** : historique complet des consultations côté patient
- 🌐 **Synchronisation FHIR** (`Patient`, `Encounter`, `Observation`, `Appointment`), y compris en mode hors-ligne
- 🔒 **Stockage local chiffré** (Hive + AES-256) et **conformité RGPD** (consentement, droits, révocation)

## 📱 Aperçu

*Captures d'écran à ajouter — les écrans sensibles sont protégés par `FLAG_SECURE`, voir la section [Sécurité](#-sécurité--rgpd).*

## 🧱 Stack technique

| Composant | Package |
|---|---|
| Framework UI | Flutter / Dart |
| Stockage local chiffré | `hive`, `hive_flutter` |
| Biométrie | `local_auth` |
| Stockage sécurisé (clés, tokens) | `flutter_secure_storage` |
| Réseau / API FHIR | `http` |
| Détection réseau | `connectivity_plus` |
| Gestion d'état | `provider` |
| Notifications locales | `flutter_local_notifications`, `timezone` |
| Graphiques | `fl_chart` |
| Identifiants | `uuid` |
| Dates | `intl` |

## 🏗️ Architecture

```
Frontend Flutter (écrans)
        ↓
Gestion d'état (Provider)
        ↓
Stockage local Hive chiffré   ⇄   API FHIR (HTTP)
        ↓
Couche Sécurité (biométrie, AES, RGPD)
```

## 📂 Structure du projet

```
lib/
├── main.dart
├── core/app_theme.dart
├── models/                 Patient, Consultation, Utilisateur, RendezVous
├── services/
│   ├── auth_service.dart
│   ├── fhir_service.dart
│   ├── sync_service.dart
│   └── notification_service.dart
├── screens/
│   ├── auth/
│   ├── dashboard/
│   ├── patients/
│   ├── consultations/      vue médecin
│   ├── mes_soins/          vue patient
│   ├── rendez_vous/
│   └── profil/
└── widgets/
```

## 🚀 Démarrage rapide

```bash
git clone <url-du-repo>
cd <dossier-du-projet>
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter run
```

### Comptes de démonstration

| Email | Mot de passe | Rôle |
|---|---|---|
| `doc@test.com` | `password` | Médecin |
| `patient@test.com` | `password` | Patient |
| `infirmier@test.com` | `password` | Infirmier |

## 🔐 Sécurité & RGPD

- Chiffrement du stockage local (Hive, AES-256)
- Authentification biométrique + verrouillage après 3 échecs
- Déconnexion automatique après 5 minutes d'inactivité
- Masquage des écrans sensibles (`FLAG_SECURE`)
- Dialogue de consentement RGPD au premier lancement, révocable depuis le profil

## 🧪 Tests

```bash
flutter test
```

Couvre notamment : calcul de l'âge du patient, génération du nom complet, et permissions par rôle (médecin / patient).

## 🗺️ Roadmap

| Fonctionnalité | Statut |
|---|---|
| Graphique d'évolution des signes vitaux | À faire |
| Export PDF du dossier patient | À faire |

## 📄 Licence

Projet académique — licence à définir.

## 🎓 Contexte

Réalisé dans le cadre du Master Télémédecine & e-Santé — Technologie Mobile.
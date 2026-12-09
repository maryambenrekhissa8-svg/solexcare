# ☀️ SolexCare

**SolexCare** est une application mobile Flutter destinée aux clients de **Solex PV** (Sfax, Tunisie) qui possèdent une installation photovoltaïque. Elle leur permet de suivre leur production solaire, d'estimer leurs économies, de signaler une panne et de prendre rendez-vous avec un technicien, directement depuis leur smartphone.

> Projet réalisé en binôme dans le cadre de la matière **Développement mobile** – IIT Sfax.

---

## 📱 Fonctionnalités

| Écran | Fonctionnalités |
|---|---|
| **Accueil** | Puissance actuelle, production et consommation du jour, économies du mois, couverture solaire, graphique des 7 derniers jours, actions rapides, prochain rendez-vous, CO₂ évité |
| **Installation** | Caractéristiques de l'installation, localisation sur Google Maps, grille des équipements (double appui = favori) |
| **Détail équipement** | Photo, garantie avec barre de progression, caractéristiques, conseil d'entretien, site du fabricant (« Ouvrir avec ») |
| **Énergie** | Période 7 / 30 jours, courbes production / consommation, économies par jour, meilleure journée, actualisation, partage du rapport |
| **Maintenance** | Compteurs, filtres, historique des interventions (appui long = menu, balayage = archiver) |
| **Signaler une panne** | Formulaire avec validation : type de problème, urgence, description, disponibilités |
| **Prendre rendez-vous** | Motif, choix de la date et du créneau, précisions, rappel |
| **Détail intervention** | Suivi en 4 étapes, rendez-vous, technicien, annulation, contact WhatsApp |
| **Profil** | Contact Solex (appel, WhatsApp, e-mail, itinéraire), préférences, site web, partage, à propos |

## 📸 Captures d'écran

<!-- Ajouter les captures dans docs/captures/ puis vérifier les noms ci-dessous -->
| Accueil | Installation | Énergie | Maintenance | Profil |
|---|---|---|---|---|
| ![Accueil](docs/captures/accueil.png) | ![Installation](docs/captures/installation.png) | ![Énergie](docs/captures/energie.png) | ![Maintenance](docs/captures/maintenance.png) | ![Profil](docs/captures/profil.png) |

## 🧱 Architecture

```
lib/
├── main.dart            Point d'entrée : thème + état global
├── models/              Modèles de données (Installation, Composant, ProductionJour, Intervention)
├── data/                Données simulées et coordonnées de Solex
├── state/               État global réactif (ChangeNotifier + InheritedNotifier)
├── services/            url_launcher, share_plus, Intent Android
├── theme/               Couleurs (charte Solex) et thème Material 3
├── utils/               Formatage des dates/nombres, transitions
├── widgets/             Composants réutilisables (cartes, graphiques, badges…)
└── screens/             Les 10 écrans de l'application
assets/images/           Logo Solex et photos des équipements
```

## 🛠️ Technologies et notions Flutter utilisées

- **Flutter / Dart**, Material 3, thème personnalisé aux couleurs du logo Solex
- **StatelessWidget** et **StatefulWidget**, gestion d'état réactive (`ChangeNotifier`)
- Mise en page : `Row`, `Column`, `Stack`, `Padding`, `Container`
- Formulaires : `TextField`, `RadioGroup` / `RadioListTile`, `CheckboxListTile`, `ElevatedButton`, `TextButton`
- Gestes : `GestureDetector`, `InkWell` (appui, double appui, appui prolongé), `Dismissible` (balayage)
- Listes performantes : `ListView.builder`, `SliverGrid`, `GridView`
- Navigation : `Navigator.push` / `Navigator.pop` avec passage d'objets (constructeur et valeur de retour)
- Packages : [`url_launcher`](https://pub.dev/packages/url_launcher), [`share_plus`](https://pub.dev/packages/share_plus), [`fl_chart`](https://pub.dev/packages/fl_chart), [`android_intent_plus`](https://pub.dev/packages/android_intent_plus)

## ▶️ Lancer le projet

Prérequis : Flutter SDK, Android Studio (SDK Android) et un émulateur ou un téléphone Android.

```bash
git clone https://github.com/maryambenrekhissa8-svg/solexcare.git
cd solexcare
flutter pub get
flutter run
```

## 👥 Équipe et répartition des tâches

| Membre | Contributions principales |
|---|---|
| **Mariem** | Thème et charte graphique, modèles, données, état global, widgets, Accueil, Installation, Détail équipement, Énergie, navigation |
| **Farah** | Maintenance, Signalement de panne, Prise de rendez-vous, Détail intervention, Profil, documentation |

## 📄 Livrables

- Cahier des charges : `docs/`
- Rapport d'intégration de l'IA : `docs/`
- Rapport de présentation (captures) : `docs/`

---

*Les données de production sont simulées (pas de backend). Les coordonnées et le matériel sont ceux de Solex PV.*

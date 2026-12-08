# CyberCheck

Application mobile Flutter qui aide le grand public à sécuriser ses comptes en ligne : elle vérifie qu'un mot de passe est robuste et qu'il n'a jamais fuité, et elle en génère de sûrs.

**Auteurs :** Ylan BOURGA et Rayane HAKIMI
**Formation :** Bachelor Cybersécurité, ESAIP École d'Ingénieurs
**Enseignant :** Pascal LAMY

---

## Fonctionnalités

| Écran | Ce qu'il permet |
| --- | --- |
| Connexion | Créer un compte ou se connecter par email et mot de passe (Supabase). À l'inscription, un mot de passe faible ou déjà fuité est refusé. |
| Vérifier | Calculer la robustesse d'un mot de passe en direct et compter ses apparitions dans des fuites de données (API Pwned Passwords). |
| Générer | Créer un mot de passe aléatoire sécurisé selon la longueur et les types de caractères choisis, puis le copier. |
| Historique | Consulter les analyses passées, même hors connexion (Hive). Les mots de passe ne sont jamais stockés. |
| Compte | Voir son email et se déconnecter. |

L'application fonctionne hors connexion (score, générateur, historique), s'adapte aux téléphones, tablettes et ordinateurs, et suit le thème clair ou sombre de l'appareil.

## Sécurité

- **k-anonymat** : le mot de passe n'est jamais envoyé sur Internet. L'application calcule son empreinte SHA-1, envoie seulement les 5 premiers caractères à l'API Pwned Passwords, puis compare elle-même la suite de l'empreinte avec la liste reçue.
- **Aucun mot de passe stocké** : l'historique ne contient que la date, le niveau de robustesse et le nombre de fuites.
- **Clé publique uniquement** : l'application utilise la clé *publishable* de Supabase ; la clé secrète n'est jamais présente dans le code.

---

## Prérequis

- **Flutter SDK** (version 3 ou plus récente) : https://docs.flutter.dev/get-started/install
- **Google Chrome** (pour la version web) ou un **émulateur Android** (Android Studio → Device Manager)
- Une connexion Internet pour la vérification des fuites et la connexion au compte

## Installation

1. Décompresser l'archive et ouvrir le dossier `cybercheck` dans Android Studio ou VS Code.
2. Télécharger les paquets :

```
flutter pub get
```

> **Sous Windows**, si la commande `flutter` est bloquée ou introuvable, utiliser le chemin complet vers la version Windows, par exemple : `C:\flutter\bin\flutter.bat pub get`

## Configuration de Supabase

L'adresse du projet Supabase et sa clé publique se trouvent dans `lib/config.dart`. Le projet fourni est déjà configuré.

Pour utiliser votre propre projet Supabase :

1. Créer un projet gratuit sur https://supabase.com.
2. Dans **Authentication → Sign In / Providers → Email**, désactiver **Confirm email**.
3. Dans **Project Settings → API Keys**, copier l'adresse du projet et la clé **publishable**.
4. Les coller dans `lib/config.dart`.

> Avec l'offre gratuite, Supabase met le projet en pause après environ une semaine sans utilisation. Si la connexion échoue, ouvrir le projet sur supabase.com et cliquer sur **Restore**.

## Lancer l'application

Sur Chrome :

```
flutter run -d chrome
```

Sur un émulateur Android (démarré au préalable) :

```
flutter run
```

Il est aussi possible de choisir l'appareil dans la barre d'outils d'Android Studio, puis de cliquer sur **Run ▶**.

## Lancer les tests

```
flutter test
```

Pour afficher le nom de chaque test :

```
flutter test -r expanded
```

Le projet contient **22 tests automatiques** : calcul du score et générateur, algorithme du k-anonymat, stockage de l'historique et affichage de la barre de robustesse.

---

## Structure du projet

```
lib/
├── main.dart          → démarrage, thèmes, choix du premier écran
├── config.dart        → réglages Supabase
├── models/            → les données (Analyse)
├── services/          → appels aux API et calculs (Pwned Passwords, score, générateur, authentification)
├── storage/           → base de données locale Hive
├── screens/           → les écrans (connexion, accueil, vérifier, générer, historique, compte)
└── widgets/           → éléments réutilisables (barre de score, carte de résultat, champ de mot de passe…)
test/                  → tests automatiques
```

## Technologies et paquets

| Paquet | Usage |
| --- | --- |
| `http` | Requêtes vers l'API Pwned Passwords |
| `crypto` | Calcul de l'empreinte SHA-1 |
| `hive`, `hive_flutter` | Base de données locale |
| `connectivity_plus` | Détection de l'absence de réseau |
| `supabase_flutter` | Authentification et sessions |

**API utilisées :**

- [Pwned Passwords](https://haveibeenpwned.com/Passwords) (Have I Been Pwned) : gratuite, sans clé
- [Supabase](https://supabase.com) : authentification, offre gratuite

Le détail de l'architecture, des classes, du modèle de données et des algorithmes se trouve dans le rapport PDF fourni avec le code.

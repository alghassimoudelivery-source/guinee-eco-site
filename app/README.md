# Guinée Eco : application mobile Flutter

Application native (Android, iOS) de Guinée Eco, design 1 « Le Quotidien ». Chaque écran est un vrai écran
Flutter : aucune WebView, aucun renvoi vers le site. Application réalisée par [ConforDev](https://confordev.com).

## Écrans

Démarrage animé, accueil guidé (rubriques favorites, notifications), accueil (une, En continu, sélection, marchés,
mines, idées, plus lus, podcasts, contenus partenaires, onglets par rubrique), article (abonnés, partage, signet,
taille du texte, barre de lecture, articles liés), rubriques, recherche, marchés (cours, détail, convertisseur GNF),
direct, Mes articles (signets, historique), compte (connexion, création de compte, mot de passe oublié), abonnement,
newsletters, podcasts et vidéos (lecteur), notifications (reçues, réglages), paramètres (clair, sombre, automatique),
menu latéral, pages légales.

## Lancer et compiler

```bash
cd app
flutter pub get
flutter run                 # téléphone ou émulateur
flutter build apk --release # APK Android
flutter build appbundle     # AAB pour Google Play
flutter build ipa           # iOS (sur un Mac)
```

L'APK est aussi compilé automatiquement par GitHub Actions (`.github/workflows/app-android.yml`) à chaque
modification du dossier `app/`, et publié dans l'onglet **Releases** du dépôt.

Aperçu web : `apercu-web/` (version web de l'application, sans les bibliothèques CanvasKit, chargées depuis le CDN
de Google). Liens directs vers un écran : `?ecran=article&id=2`, `?ecran=marches`, `&theme=sombre`.

## Données

- `assets/data/*.json` : articles, rubriques, cours, direct, mise en page de l'accueil (les mêmes que la préversion).
- `lib/data/repository.dart` : `LocalJsonRepository` (démo) et `WordPressRepository` (API REST de guinee-eco.com :
  `/wp-json/wp/v2/posts?_embed`, `/categories`). Pour basculer : `AppConfig.useWordPress = true`.

## Emplacements à compléter (aucun identifiant inséré)

| Quoi | Où |
|---|---|
| Liens réseaux sociaux | `lib/config/app_config.dart`, `AppConfig.social` |
| AdMob (identifiants d'application et de blocs) | `lib/config/app_config.dart`, `AdsConfig` ; `android/app/src/main/AndroidManifest.xml` (balise commentée) ; `ios/Runner/Info.plist` (clé `GADApplicationIdentifier`) |
| Blocs publicitaires | widget `AdSlot` (`lib/widgets/common.dart`) : accueil, article, rubrique, marchés. Bannière de démonstration tant que l'identifiant est vide. Pour activer : ajouter le paquet `google_mobile_ads` et afficher un `BannerAd` dans `AdSlot` |
| Notifications push (OneSignal ou Firebase) | `TrackingConfig` dans `app_config.dart` |
| Firebase Analytics | `TrackingConfig.firebaseEnabled` + `google-services.json` |
| Connexion et abonnement | `AppState.signIn` et `AppState.subscribe` (`lib/state/app_state.dart`) : démonstration locale, à brancher sur WordPress et sur le paiement (Orange Money, MTN MoMo, carte) |
| Audio des podcasts, vidéos | `lib/screens/media_screen.dart` (lecture simulée, chaîne YouTube à renseigner) |
| Cours des marchés | `assets/data/markets.json` (valeurs de démonstration, source à choisir) |

## Avant publication sur les stores

- Créer une clé de signature Android (le build `release` utilise pour l'instant la clé de débogage).
- Identifiant de l'application : `com.guineeeco.app` (modifiable dans `android/app/build.gradle.kts`).
- Icône et écran de démarrage : générés depuis `assets/brand/` (`dart run flutter_launcher_icons`,
  `dart run flutter_native_splash:create`).

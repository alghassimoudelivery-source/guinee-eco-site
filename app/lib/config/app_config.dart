/// Réglages à compléter par l'équipe Guinée Eco.
///
/// Aucun identifiant publicitaire ni clé de suivi n'est inséré : renseignez-les ici
/// une fois les comptes créés (voir app/README.md, section « Emplacements à compléter »).
class AppConfig {
  static const siteName = 'Guinée Eco';
  static const siteUrl = 'https://guinee-eco.com';

  /// Source des données : `false` = articles de démonstration en JSON local,
  /// `true` = API REST WordPress de [wordpressUrl].
  static const useWordPress = false;
  static const wordpressUrl = 'https://guinee-eco.com';

  /// Comptes officiels (laisser vide tant qu'ils ne sont pas connus : le bouton
  /// reste visible et affiche « lien à compléter »).
  static const social = <String, String>{
    'facebook': '',
    'x': 'https://x.com/guinee_eco',
    'tiktok': '',
    'instagram': '',
    'youtube': '',
    'linkedin': '',
  };

  static const contactEmail = 'Contact@guinee-eco.com';
  static const adsEmail = 'Pub@guinee-eco.com';
  static const phone = '+224 622 59 78 26';
  static const address = 'BP Tri Post Kaloum, Conakry';

  static const madeBy = 'ConforDev';
  static const madeByUrl = 'https://confordev.com';
}

/// EMPLACEMENTS PUBLICITAIRES (Google AdMob) : identifiants à coller ici.
/// Laisser vide = bannière de démonstration Guinée Eco affichée à la place.
class AdsConfig {
  // EMPLACEMENT : identifiant d'application AdMob (aussi dans
  // android/app/src/main/AndroidManifest.xml et ios/Runner/Info.plist).
  static const androidAppId = '';
  static const iosAppId = '';

  // EMPLACEMENT : blocs d'annonces (format ca-app-pub-xxxxxxxx/yyyyyyyy).
  static const bannerHome = '';
  static const bannerArticle = '';
  static const bannerCategory = '';
  static const interstitial = '';
}

/// EMPLACEMENTS SUIVI ET NOTIFICATIONS : Firebase Analytics, OneSignal ou FCM.
class TrackingConfig {
  static const oneSignalAppId = ''; // EMPLACEMENT OneSignal
  static const firebaseEnabled = false; // EMPLACEMENT Firebase (google-services.json)
}

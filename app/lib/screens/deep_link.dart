import 'package:flutter/material.dart';

import '../state/app_state.dart';
import 'account_screen.dart';
import 'article_screen.dart';
import 'home_screen.dart';
import 'live_screen.dart';
import 'media_screen.dart';
import 'newsletters_screen.dart';
import 'notifications_screen.dart';
import 'onboarding_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';
import 'shell.dart';
import 'splash_screen.dart';
import 'subscription_screen.dart';

/// Réglages passés dans l'adresse (appliqués une seule fois au démarrage).
void applyDeepLinkSettings(AppState state) {
  final q = Uri.base.queryParameters;
  if (q['theme'] == 'sombre') state.themeMode = ThemeMode.dark;
  if (q['abonne'] == '1') state.subscribed = true;
  if (q['connecte'] == '1' && !state.loggedIn) state.signIn('aissatou.diallo@exemple.com', name: 'Aïssatou Diallo');
  for (final id in (q['signets'] ?? '').split(',')) {
    final n = int.tryParse(id);
    if (n != null && !state.isBookmarked(n)) state.bookmarks.add(n);
  }
}

/// Liens directs vers un écran (aperçu web et captures) : ?ecran=article&id=2&theme=sombre
Widget? deepLink(AppState state) {
  final q = Uri.base.queryParameters;
  final e = q['ecran'];
  if (e == null) return null;
  final id = int.tryParse(q['id'] ?? '') ?? 1;
  const tabs = {'accueil': 0, 'rubriques': 1, 'marches': 2, 'mes-articles': 3, 'compte': 4};
  if (e == 'demarrage') return const SplashScreen();
  if (e == 'onboarding') return const OnboardingScreen();
  if (tabs.containsKey(e)) return Shell(key: ValueKey(e), initialTab: tabs[e]!);
  final Widget? w = switch (e) {
    'article' => ArticleScreen(articleId: id),
    'rubrique' => CategoryPage(slug: q['slug'] ?? 'mines'),
    'en-continu' => const LatestScreen(),
    'recherche' => const SearchScreen(),
    'direct' => const LiveScreen(),
    'connexion' => const LoginScreen(),
    'inscription' => const RegisterScreen(),
    'abonnement' => const SubscriptionScreen(),
    'newsletters' => const NewslettersScreen(),
    'podcasts' => const MediaScreen(),
    'videos' => const MediaScreen(initialTab: 1),
    'notifications' => const NotificationsScreen(),
    'parametres' => const SettingsScreen(),
    _ => null,
  };
  return Shell(key: ValueKey(e), initialScreen: w);
}

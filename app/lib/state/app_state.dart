import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';
import '../data/repository.dart';

/// État de l'application (mémorisé sur le téléphone).
class AppState extends ChangeNotifier {
  late final NewsRepository repo;
  SharedPreferences? _p;

  ThemeMode themeMode = ThemeMode.light; // mode clair par défaut
  double textScale = 1.0;
  bool onboardingDone = false;
  bool offlineReading = true;
  List<int> bookmarks = [];
  List<int> history = [];
  List<String> favoriteCategories = [];
  List<String> recentSearches = [];
  Set<String> newsletters = {'matinale'};
  Map<String, bool> alerts = {'info': true, 'marches': true, 'direct': true, 'mines': false, 'abonnes': false};
  String? userName;
  String? userEmail;
  bool subscribed = false;
  Set<int> readNotifications = {};

  bool get loggedIn => userEmail != null;

  Future<void> init() async {
    repo = AppConfig.useWordPress ? WordPressRepository() : LocalJsonRepository();
    await repo.load();
    try {
      _p = await SharedPreferences.getInstance();
      final p = _p!;
      themeMode = ThemeMode.values[p.getInt('theme') ?? ThemeMode.light.index];
      textScale = p.getDouble('textScale') ?? 1.0;
      onboardingDone = p.getBool('onboarding') ?? false;
      offlineReading = p.getBool('offline') ?? true;
      bookmarks = (p.getStringList('bookmarks') ?? []).map(int.parse).toList();
      history = (p.getStringList('history') ?? []).map(int.parse).toList();
      favoriteCategories = p.getStringList('favs') ?? [];
      recentSearches = p.getStringList('searches') ?? [];
      newsletters = (p.getStringList('newsletters') ?? ['matinale']).toSet();
      final a = p.getString('alerts');
      if (a != null) alerts = Map<String, bool>.from(jsonDecode(a) as Map);
      userName = p.getString('userName');
      userEmail = p.getString('userEmail');
      subscribed = p.getBool('subscribed') ?? false;
      readNotifications = (p.getStringList('readNotif') ?? []).map(int.parse).toSet();
    } catch (_) {
      // Stockage indisponible : l'application fonctionne sans mémoriser.
    }
  }

  void _save(void Function(SharedPreferences p) f) {
    final p = _p;
    if (p != null) f(p);
    notifyListeners();
  }

  void setTheme(ThemeMode m) {
    themeMode = m;
    _save((p) => p.setInt('theme', m.index));
  }

  void setTextScale(double v) {
    textScale = v;
    _save((p) => p.setDouble('textScale', v));
  }

  void finishOnboarding(List<String> favs, bool allowAlerts) {
    onboardingDone = true;
    favoriteCategories = favs;
    alerts.updateAll((k, v) => allowAlerts && (k == 'info' || k == 'marches' || k == 'direct'));
    _save((p) {
      p.setBool('onboarding', true);
      p.setStringList('favs', favs);
      p.setString('alerts', jsonEncode(alerts));
    });
  }

  bool isBookmarked(int id) => bookmarks.contains(id);

  void toggleBookmark(int id) {
    bookmarks.contains(id) ? bookmarks.remove(id) : bookmarks.insert(0, id);
    _save((p) => p.setStringList('bookmarks', bookmarks.map((e) => '$e').toList()));
  }

  void markRead(int id) {
    history
      ..remove(id)
      ..insert(0, id);
    if (history.length > 50) history = history.sublist(0, 50);
    _p?.setStringList('history', history.map((e) => '$e').toList());
  }

  void clearHistory() {
    history.clear();
    _save((p) => p.setStringList('history', []));
  }

  void addSearch(String q) {
    q = q.trim();
    if (q.isEmpty) return;
    recentSearches
      ..remove(q)
      ..insert(0, q);
    if (recentSearches.length > 8) recentSearches = recentSearches.sublist(0, 8);
    _save((p) => p.setStringList('searches', recentSearches));
  }

  void clearSearches() {
    recentSearches.clear();
    _save((p) => p.setStringList('searches', []));
  }

  void toggleFavorite(String slug) {
    favoriteCategories.contains(slug) ? favoriteCategories.remove(slug) : favoriteCategories.add(slug);
    _save((p) => p.setStringList('favs', favoriteCategories));
  }

  void toggleNewsletter(String id) {
    newsletters.contains(id) ? newsletters.remove(id) : newsletters.add(id);
    _save((p) => p.setStringList('newsletters', newsletters.toList()));
  }

  void setAlert(String k, bool v) {
    alerts[k] = v;
    _save((p) => p.setString('alerts', jsonEncode(alerts)));
  }

  void setOffline(bool v) {
    offlineReading = v;
    _save((p) => p.setBool('offline', v));
  }

  void markNotificationRead(int id) {
    readNotifications.add(id);
    _save((p) => p.setStringList('readNotif', readNotifications.map((e) => '$e').toList()));
  }

  /// Connexion de démonstration. EMPLACEMENT : brancher l'authentification
  /// WordPress (JWT ou application password) ou le service d'abonnement.
  void signIn(String email, {String? name}) {
    userEmail = email;
    userName = name ?? email.split('@').first;
    _save((p) {
      p.setString('userEmail', email);
      p.setString('userName', userName!);
    });
  }

  void signOut() {
    userEmail = null;
    userName = null;
    subscribed = false;
    _save((p) {
      p.remove('userEmail');
      p.remove('userName');
      p.setBool('subscribed', false);
    });
  }

  /// Abonnement de démonstration. EMPLACEMENT : paiement Orange Money, MTN MoMo ou carte.
  void subscribe() {
    subscribed = true;
    _save((p) => p.setBool('subscribed', true));
  }

  void clearCache() => notifyListeners();
}

/// Accès à l'état depuis n'importe quel écran.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);
  static AppState of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
  static AppState read(BuildContext c) => (c.getElementForInheritedWidgetOfExactType<AppScope>()!.widget as AppScope).notifier!;
}

extension AppX on BuildContext {
  AppState get app => AppScope.of(this);
  AppState get appRead => AppScope.read(this);
}

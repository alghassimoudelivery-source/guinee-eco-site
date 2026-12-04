import 'package:flutter/material.dart';

import '../data/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'shell.dart';

/// Mes articles : signets, historique, lecture hors ligne.
class MyArticlesScreen extends StatelessWidget {
  const MyArticlesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = context.app;
    List<Article> ids(List<int> l) => l.map(app.repo.byId).whereType<Article>().toList();
    final saved = ids(app.bookmarks);
    final hist = ids(app.history);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Mes articles'),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Enregistrés (${saved.length})', height: 44),
              Tab(text: 'Historique (${hist.length})', height: 44),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            saved.isEmpty
                ? _Empty(Icons.bookmark_border, 'Aucun article enregistré', 'Touchez le signet d\'un article pour le retrouver ici, même sans connexion.')
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    children: [
                      if (app.offlineReading)
                        Padding(
                          padding: const EdgeInsets.only(top: 10, bottom: 10),
                          child: Row(
                            children: [
                              Icon(Icons.offline_pin_outlined, size: 18, color: context.pal.accent),
                              const SizedBox(width: 8),
                              Expanded(child: Text('Disponibles hors ligne', style: TS.meta(context))),
                            ],
                          ),
                        ),
                      for (final a in saved)
                        Dismissible(
                          key: ValueKey(a.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(color: GE.red, borderRadius: rCard),
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            child: const Icon(Icons.delete_outline, color: Colors.white),
                          ),
                          onDismissed: (_) => app.toggleBookmark(a.id),
                          child: Padding(padding: const EdgeInsets.only(bottom: 10), child: ArticleRow(a)),
                        ),
                    ],
                  ),
            hist.isEmpty
                ? _Empty(Icons.history, 'Aucun article lu', 'Les articles que vous lisez apparaîtront ici.')
                : ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: app.clearHistory,
                          child: Text('Effacer l\'historique', style: TextStyle(color: context.pal.accent)),
                        ),
                      ),
                      ArticleList(hist),
                    ],
                  ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  final IconData icon;
  final String title, text;
  const _Empty(this.icon, this.title, this.text);
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: context.pal.mute),
          const SizedBox(height: 14),
          Text(title, style: TS.title(context, 20), textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(text, style: TS.excerpt(context), textAlign: TextAlign.center),
          const SizedBox(height: 18),
          OutlinedButton(onPressed: () => Shell.goTab(context, 0), child: const Text('Parcourir la une')),
        ],
      ),
    ),
  );
}

import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../data/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/brand.dart';
import '../widgets/common.dart';
import 'live_screen.dart';
import 'media_screen.dart';
import 'menu_drawer.dart';
import 'notifications_screen.dart';
import 'search_screen.dart';
import 'shell.dart';

/// Accueil : la une, En continu, sélection, marchés et blocs par rubrique.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final repo = app.repo;
    // Rubriques favorites en premier.
    final cats = [...repo.categories]
      ..sort((a, b) {
        final fa = app.favoriteCategories.contains(a.slug) ? 0 : 1;
        final fb = app.favoriteCategories.contains(b.slug) ? 0 : 1;
        return fa - fb;
      });
    final unread = 4 - app.readNotifications.length.clamp(0, 4);
    return DefaultTabController(
      length: cats.length + 1,
      child: Scaffold(
        drawer: const MenuDrawer(),
        appBar: AppBar(
          title: const GeLogo(height: 26),
          titleSpacing: 0,
          leading: Builder(
            builder: (c) => IconButton(tooltip: 'Menu', icon: const Icon(Icons.menu), onPressed: () => Scaffold.of(c).openDrawer()),
          ),
          actions: [
            IconButton(
              tooltip: 'Notifications',
              icon: Badge(isLabelVisible: unread > 0, label: Text('$unread'), backgroundColor: GE.red, child: const Icon(Icons.notifications_none)),
              onPressed: () => push(context, const NotificationsScreen()),
            ),
            IconButton(tooltip: 'Rechercher', icon: const Icon(Icons.search), onPressed: () => push(context, const SearchScreen())),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(40 + 30 + 10),
            child: Column(
              children: [
                TabBar(
                  isScrollable: true,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  labelPadding: const EdgeInsets.symmetric(horizontal: 14),
                  tabs: [
                    const Tab(text: 'À la une', height: 38),
                    for (final c in cats) Tab(text: c.name, height: 38),
                  ],
                ),
                const SizedBox(height: 2),
                Ticker(onTap: () => Shell.goTab(context, 2)),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
        body: TabBarView(
          children: [
            const _Front(),
            for (final c in cats) CategoryFeed(slug: c.slug),
          ],
        ),
      ),
    );
  }
}

class _Front extends StatelessWidget {
  const _Front();
  @override
  Widget build(BuildContext context) {
    final repo = context.app.repo;
    List<Article> ids(List<int> l) => l.map(repo.byId).whereType<Article>().toList();
    final lead = repo.byId(repo.home.lead)!;
    final latest = repo.latest.where((a) => a.id != lead.id).toList();
    final partners = repo.articles.where((a) => a.isPartner).take(3).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        const _Stories(),
        const SizedBox(height: 16),
        LeadTile(lead),
        // En continu
        SectionTitle('En continu', onMore: () => push(context, const LatestScreen()), more: 'Tout le fil'),
        GeCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(
            children: [
              for (final (i, a) in latest.take(6).indexed)
                InkWell(
                  onTap: () => openArticle(context, a),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      border: i == 5 ? null : Border(bottom: BorderSide(color: context.pal.line)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 50,
                          margin: const EdgeInsets.only(right: 12),
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          decoration: BoxDecoration(color: context.pal.soft, borderRadius: BorderRadius.circular(20)),
                          alignment: Alignment.center,
                          child: Text(
                            a.dateLabel.split(' à ').last,
                            style: TextStyle(color: context.pal.accent, fontWeight: FontWeight.w700, fontSize: 12.5),
                          ),
                        ),
                        Expanded(child: Text(a.title, style: TS.title(context, 15.5))),
                        if (a.premium) const Padding(padding: EdgeInsets.only(left: 6, top: 2), child: PremiumBadge()),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const AdSlot(unitId: AdsConfig.bannerHome, kind: 'abo'),
        SectionTitle('La Sélection', onMore: () => push(context, CategoryPage(slug: 'la-selection'))),
        ArticleList(ids(repo.home.selection)),
        SectionTitle('Marchés', onMore: () => Shell.goTab(context, 2), more: 'Tous les cours'),
        _MarketsMini(),
        SectionTitle('Mines', onMore: () => push(context, const CategoryPage(slug: 'mines'))),
        ArticleList(ids(repo.home.mines).take(4).toList()),
        const AdSlot(kind: 'nl', format: '320×50'),
        SectionTitle('Idées', onMore: () => push(context, const CategoryPage(slug: 'idees'))),
        ArticleList(ids(repo.home.ideas), excerpt: true),
        const SectionTitle('Les plus lus'),
        GeCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(
            children: [
              for (final (i, a) in ids(repo.home.popular).indexed)
                InkWell(
                  onTap: () => openArticle(context, a),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          margin: const EdgeInsets.only(right: 12),
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(color: GE.blue2, shape: BoxShape.circle),
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(fontFamily: GE.display, fontWeight: FontWeight.w800, fontSize: 17, color: Colors.white),
                          ),
                        ),
                        Expanded(child: Text(a.title, style: TS.title(context, 15.5))),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (repo.podcasts.isNotEmpty) ...[
          SectionTitle('Podcasts', onMore: () => push(context, const MediaScreen())),
          SizedBox(
            height: 222,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: repo.podcasts.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (c, i) {
                final p = repo.podcasts[i];
                return SizedBox(
                  width: 172,
                  child: GeCard(
                    padding: EdgeInsets.zero,
                    onTap: () => push(context, const MediaScreen()),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          children: [
                            Illustration(p.article.image, aspect: 1.45),
                            Positioned(
                              left: 8,
                              bottom: 8,
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: const BoxDecoration(color: GE.blue2, shape: BoxShape.circle),
                                child: const Icon(Icons.play_arrow_rounded, size: 22, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
                          child: Text(p.article.title, style: TS.title(c, 13.5), maxLines: 3, overflow: TextOverflow.ellipsis),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(10, 2, 10, 0),
                          child: Text(p.duration, style: TS.meta(c)),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
        if (partners.isNotEmpty) ...[SectionTitle('Contenus partenaires', color: context.pal.mute), ArticleList(partners)],
        const SizedBox(height: 24),
        GeCard(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
          child: Column(
            children: [
              Text('Suivez Guinée Eco', style: TS.section(context)),
              const SizedBox(height: 12),
              const SocialRow(),
              const SizedBox(height: 8),
              const MadeBy(),
            ],
          ),
        ),
      ],
    );
  }
}

/// Rangée de « stories » : Direct, En continu, Marchés, Podcasts, Vidéos.
class _Stories extends StatelessWidget {
  const _Stories();
  @override
  Widget build(BuildContext context) {
    final items = <(IconData, String, VoidCallback, bool)>[
      (Icons.sensors, 'Direct', () => push(context, const LiveScreen()), true),
      (Icons.bolt, 'En continu', () => push(context, const LatestScreen()), false),
      (Icons.show_chart, 'Marchés', () => Shell.goTab(context, 2), false),
      (Icons.headphones, 'Podcasts', () => push(context, const MediaScreen()), false),
      (Icons.play_circle_outline, 'Vidéos', () => push(context, const MediaScreen(initialTab: 1)), false),
    ];
    return SizedBox(
      height: 94,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (c, i) {
          final it = items[i];
          return Semantics(
            button: true,
            label: it.$2,
            child: InkWell(
              onTap: it.$3,
              borderRadius: BorderRadius.circular(40),
              child: ExcludeSemantics(
                child: SizedBox(
                  width: 70,
                  child: Column(
                    children: [
                      Container(
                        width: 66,
                        height: 66,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: it.$4 ? null : const SweepGradient(colors: [GE.red, GE.yellow, GE.flagGreen, GE.red]),
                          color: it.$4 ? GE.red : null,
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: it.$4 ? GE.red : GE.blue,
                            border: Border.all(color: context.pal.bg, width: 2.5),
                          ),
                          child: Icon(it.$1, color: Colors.white, size: 26),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        it.$2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12.5, fontWeight: it.$4 ? FontWeight.w700 : FontWeight.w600, color: it.$4 ? GE.red : context.pal.ink),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MarketsMini extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final q = context.app.repo.quotes.take(4).toList();
    return GeCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      child: Column(
        children: [
          for (final (i, x) in q.indexed)
            InkWell(
              onTap: () => Shell.goTab(context, 2),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  border: i == q.length - 1 ? null : Border(bottom: BorderSide(color: context.pal.line)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(x.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                    ),
                    Sparkline(up: x.up, seed: i + 3),
                    const SizedBox(width: 14),
                    SizedBox(
                      width: 96,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(x.value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                          Text(
                            x.change,
                            style: TextStyle(color: x.up ? context.pal.up : context.pal.down, fontSize: 12.5, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Liste d'une rubrique (onglet de l'accueil ou page dédiée).
class CategoryFeed extends StatelessWidget {
  final String slug;
  const CategoryFeed({super.key, required this.slug});
  @override
  Widget build(BuildContext context) {
    final items = context.app.repo.byCategory(slug);
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text('Aucun article dans cette rubrique pour le moment.', style: TS.excerpt(context), textAlign: TextAlign.center),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        LeadTile(items.first, height: 320),
        const SizedBox(height: 12),
        ArticleList(items.skip(1).take(3).toList(), excerpt: true),
        if (items.length > 1) const AdSlot(unitId: AdsConfig.bannerCategory, kind: 'mk', format: '320×50'),
        ArticleList(items.skip(4).toList(), excerpt: true),
      ],
    );
  }
}

class CategoryPage extends StatelessWidget {
  final String slug;
  const CategoryPage({super.key, required this.slug});
  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final fav = app.favoriteCategories.contains(slug);
    return Scaffold(
      appBar: AppBar(
        title: Text(app.repo.categoryName(slug)),
        actions: [
          IconButton(
            tooltip: fav ? 'Retirer des favoris' : 'Ajouter aux favoris',
            icon: Icon(fav ? Icons.star : Icons.star_border, color: fav ? GE.yellow : Colors.white),
            onPressed: () => app.toggleFavorite(slug),
          ),
        ],
      ),
      body: CategoryFeed(slug: slug),
    );
  }
}

/// Fil complet « En continu ».
class LatestScreen extends StatelessWidget {
  const LatestScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final items = context.app.repo.latest;
    return Scaffold(
      appBar: AppBar(title: const Text('En continu')),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (c, i) {
          final a = items[i];
          return GeCard(
            onTap: () => openArticle(c, a),
            padding: const EdgeInsets.all(14),
            child: Padding(
              padding: EdgeInsets.zero,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 64,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          a.dateLabel.split(' à ').last,
                          style: TextStyle(color: c.pal.accent, fontWeight: FontWeight.w800, fontSize: 15),
                        ),
                        Text(a.dateLabel.split(' à ').first.replaceAll(' 2026', ''), style: TS.meta(c).copyWith(fontSize: 11.5)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Kicker(a),
                        const SizedBox(height: 3),
                        Text(a.title, style: TS.title(c, 16)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

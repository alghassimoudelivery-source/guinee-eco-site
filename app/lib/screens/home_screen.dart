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
    final cats = [...repo.categories]..sort((a, b) {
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
          title: const GeLogo(height: 34),
          leading: Builder(builder: (c) => IconButton(tooltip: 'Menu', icon: const Icon(Icons.menu), onPressed: () => Scaffold.of(c).openDrawer())),
          actions: [
            IconButton(
              tooltip: 'Notifications',
              icon: Badge(isLabelVisible: unread > 0, label: Text('$unread'), backgroundColor: GE.red, child: const Icon(Icons.notifications_none)),
              onPressed: () => push(context, const NotificationsScreen()),
            ),
            IconButton(tooltip: 'Rechercher', icon: const Icon(Icons.search), onPressed: () => push(context, const SearchScreen())),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(48 + 34),
            child: Column(children: [
              TabBar(isScrollable: true, padding: const EdgeInsets.symmetric(horizontal: 4), tabs: [const Tab(text: 'À la une', height: 46), for (final c in cats) Tab(text: c.name, height: 46)]),
              Ticker(onTap: () => Shell.goTab(context, 2)),
            ]),
          ),
          shape: const Border(),
        ),
        body: TabBarView(children: [const _Front(), for (final c in cats) CategoryFeed(slug: c.slug)]),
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
    return ListView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 24), children: [
      _LiveBanner(),
      const SizedBox(height: 14),
      LeadTile(lead),
      // En continu
      SectionTitle('En continu', onMore: () => push(context, const LatestScreen()), more: 'Tout le fil'),
      for (final a in latest.take(6))
        InkWell(
          onTap: () => openArticle(context, a),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: context.pal.line))),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: 52, child: Text(a.dateLabel.split(' à ').last, style: const TextStyle(color: GE.red, fontWeight: FontWeight.w700, fontSize: 13.5))),
              Expanded(child: Text(a.title, style: TS.title(context, 15.5))),
              if (a.premium) const Padding(padding: EdgeInsets.only(left: 6, top: 2), child: PremiumBadge()),
            ]),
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
      SectionTitle('Les plus lus'),
      for (final (i, a) in ids(repo.home.popular).indexed)
        InkWell(
          onTap: () => openArticle(context, a),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: 40, child: Text('${i + 1}', style: TextStyle(fontFamily: GE.serif, fontWeight: FontWeight.w800, fontSize: 32, height: 1, color: context.pal.accent))),
              Expanded(child: Text(a.title, style: TS.title(context, 16))),
            ]),
          ),
        ),
      if (repo.podcasts.isNotEmpty) ...[
        SectionTitle('Podcasts', onMore: () => push(context, const MediaScreen())),
        SizedBox(
          height: 214,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: repo.podcasts.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (c, i) {
              final p = repo.podcasts[i];
              return InkWell(
                onTap: () => push(context, const MediaScreen()),
                child: SizedBox(
                  width: 170,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Stack(children: [
                      Illustration(p.article.image, aspect: 1.3),
                      Positioned(left: 8, bottom: 8, child: Container(padding: const EdgeInsets.all(6), color: GE.yellow, child: const Icon(Icons.play_arrow, size: 20, color: GE.ink))),
                    ]),
                    const SizedBox(height: 8),
                    Text(p.article.title, style: TS.title(c, 14), maxLines: 3, overflow: TextOverflow.ellipsis),
                    Text(p.duration, style: TS.meta(c)),
                  ]),
                ),
              );
            },
          ),
        ),
      ],
      if (partners.isNotEmpty) ...[
        SectionTitle('Contenus partenaires', color: context.pal.mute),
        ArticleList(partners),
      ],
      const SizedBox(height: 24),
      const Divider(),
      const SizedBox(height: 18),
      Center(child: Text('Suivez Guinée Eco', style: TS.section(context))),
      const SizedBox(height: 12),
      const Center(child: SocialRow()),
      const SizedBox(height: 14),
      const MadeBy(),
    ]);
  }
}

class _LiveBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final repo = context.app.repo;
    return InkWell(
      onTap: () => push(context, const LiveScreen()),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: context.isDark ? const Color(0xFF3A1418) : const Color(0xFFFDECEE), border: const Border(left: BorderSide(color: GE.red, width: 4))),
        child: Row(children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3), color: GE.red, child: const Text('DIRECT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 11, letterSpacing: .5))),
          const SizedBox(width: 10),
          Expanded(child: Text(repo.liveTitle, style: TS.title(context, 15), maxLines: 2, overflow: TextOverflow.ellipsis)),
          Icon(Icons.chevron_right, color: context.pal.mute),
        ]),
      ),
    );
  }
}

class _MarketsMini extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final q = context.app.repo.quotes.take(4).toList();
    return Column(children: [
      for (final (i, x) in q.indexed)
        InkWell(
          onTap: () => Shell.goTab(context, 2),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: context.pal.line))),
            child: Row(children: [
              Expanded(child: Text(x.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5))),
              Sparkline(up: x.up, seed: i + 3),
              const SizedBox(width: 14),
              SizedBox(
                width: 96,
                child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(x.value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                  Text(x.change, style: TextStyle(color: x.up ? context.pal.up : context.pal.down, fontSize: 12.5, fontWeight: FontWeight.w600)),
                ]),
              ),
            ]),
          ),
        ),
    ]);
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
      return Center(child: Padding(padding: const EdgeInsets.all(32), child: Text('Aucun article dans cette rubrique pour le moment.', style: TS.excerpt(context), textAlign: TextAlign.center)));
    }
    return ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
      LeadTile(items.first),
      const SizedBox(height: 8),
      const Divider(),
      ArticleList(items.skip(1).take(3).toList(), excerpt: true),
      if (items.length > 1) const AdSlot(unitId: AdsConfig.bannerCategory, kind: 'mk', format: '320×50'),
      ArticleList(items.skip(4).toList(), excerpt: true),
    ]);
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
            icon: Icon(fav ? Icons.star : Icons.star_border, color: fav ? GE.yellow : null),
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: items.length,
        separatorBuilder: (_, _) => const Divider(),
        itemBuilder: (c, i) {
          final a = items[i];
          return InkWell(
            onTap: () => openArticle(c, a),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(
                  width: 64,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(a.dateLabel.split(' à ').last, style: const TextStyle(color: GE.red, fontWeight: FontWeight.w700, fontSize: 14)),
                    Text(a.dateLabel.split(' à ').first.replaceAll(' 2026', ''), style: TS.meta(c).copyWith(fontSize: 11.5)),
                  ]),
                ),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Kicker(a), const SizedBox(height: 3), Text(a.title, style: TS.title(c, 16))])),
              ]),
            ),
          );
        },
      ),
    );
  }
}

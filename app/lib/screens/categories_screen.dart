import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'home_screen.dart';
import 'live_screen.dart';
import 'media_screen.dart';
import 'newsletters_screen.dart';
import 'search_screen.dart';

/// Rubriques : les 16 rubriques et les rendez-vous de la rédaction.
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final repo = app.repo;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rubriques'),
        actions: [IconButton(tooltip: 'Rechercher', icon: const Icon(Icons.search), onPressed: () => push(context, const SearchScreen()))],
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
        for (final c in repo.categories)
          InkWell(
            onTap: () => push(context, CategoryPage(slug: c.slug)),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: context.pal.line))),
              child: Row(children: [
                Container(width: 4, height: 22, color: context.pal.accent),
                const SizedBox(width: 12),
                Expanded(child: Text(c.name, style: TS.title(context, 18))),
                if (app.favoriteCategories.contains(c.slug)) const Padding(padding: EdgeInsets.only(right: 8), child: Icon(Icons.star, size: 18, color: GE.yellow)),
                Text('${repo.byCategory(c.slug).length}', style: TS.meta(context)),
                Icon(Icons.chevron_right, color: context.pal.mute),
              ]),
            ),
          ),
        const SectionTitle('Rendez-vous'),
        _Tile(Icons.sensors, 'Direct', 'Suivez l\'actualité minute par minute', () => push(context, const LiveScreen())),
        _Tile(Icons.schedule, 'En continu', 'Tous les articles, du plus récent au plus ancien', () => push(context, const LatestScreen())),
        _Tile(Icons.headphones, 'Podcasts et vidéos', 'Écouter et regarder l\'économie guinéenne', () => push(context, const MediaScreen())),
        _Tile(Icons.mail_outline, 'Newsletters', 'La matinale, les marchés, les mines…', () => push(context, const NewslettersScreen())),
      ]),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title, sub;
  final VoidCallback onTap;
  const _Tile(this.icon, this.title, this.sub, this.onTap);
  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(width: 42, height: 42, color: context.pal.soft, child: Icon(icon, color: context.pal.accent)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(sub, style: TS.meta(context)),
        trailing: Icon(Icons.chevron_right, color: context.pal.mute),
        onTap: onTap,
      );
}

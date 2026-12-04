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
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.1,
            children: [
              for (final (i, c) in repo.categories.indexed)
                GeCard(
                  padding: const EdgeInsets.fromLTRB(14, 12, 10, 10),
                  onTap: () => push(context, CategoryPage(slug: c.slug)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 22,
                            height: 5,
                            decoration: BoxDecoration(color: [GE.blue2, GE.red, GE.yellow, GE.flagGreen][i % 4], borderRadius: BorderRadius.circular(3)),
                          ),
                          const Spacer(),
                          if (app.favoriteCategories.contains(c.slug)) const Icon(Icons.star, size: 16, color: GE.yellow),
                        ],
                      ),
                      const Spacer(),
                      Text(c.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: TS.title(context, 15)),
                      Text('${repo.byCategory(c.slug).length} article${repo.byCategory(c.slug).length > 1 ? 's' : ''}', style: TS.meta(context).copyWith(fontSize: 11.5)),
                    ],
                  ),
                ),
            ],
          ),
          const SectionTitle('Rendez-vous'),
          CardGroup([
            _Tile(Icons.sensors, 'Direct', 'Suivez l\'actualité minute par minute', () => push(context, const LiveScreen())),
            _Tile(Icons.schedule, 'En continu', 'Tous les articles, du plus récent au plus ancien', () => push(context, const LatestScreen())),
            _Tile(Icons.headphones, 'Podcasts et vidéos', 'Écouter et regarder l\'économie guinéenne', () => push(context, const MediaScreen())),
            _Tile(Icons.mail_outline, 'Newsletters', 'La matinale, les marchés, les mines…', () => push(context, const NewslettersScreen())),
          ]),
        ],
      ),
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
    leading: IconBubble(icon, color: icon == Icons.sensors ? GE.red : null),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
    subtitle: Text(sub, style: TS.meta(context)),
    trailing: Icon(Icons.chevron_right, color: context.pal.mute),
    onTap: onTap,
  );
}

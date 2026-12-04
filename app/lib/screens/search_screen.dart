import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Recherche : champ, recherches récentes, suggestions, filtre par rubrique.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final ctrl = TextEditingController();
  String q = '';
  String? cat;

  static const suggestions = ['Simandou', 'Bauxite', 'BCRG', 'Budget 2027', 'Cajou', 'Franc guinéen', 'Port de Conakry', '5G'];

  void run(String v) {
    ctrl.text = v;
    setState(() => q = v);
    context.appRead.addSearch(v);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final results = q.isEmpty && cat == null ? const [] : app.repo.search(q, category: cat);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        actions: const [SizedBox(width: 14)],
        centerTitle: false,
        title: TextField(
          controller: ctrl,
          autofocus: true,
          textInputAction: TextInputAction.search,
          style: const TextStyle(fontSize: 16.5, color: GE.ink),
          cursorColor: GE.blue2,
          decoration: InputDecoration(
            hintText: 'Rechercher un article, un sujet…',
            hintStyle: const TextStyle(color: Color(0xFF6B7280)),
            filled: true,
            fillColor: Colors.white,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            prefixIcon: const Icon(Icons.search, color: GE.blue2),
            suffixIconColor: GE.ink,
            border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(30)), borderSide: BorderSide.none),
            enabledBorder: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(30)), borderSide: BorderSide.none),
            focusedBorder: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(30)), borderSide: BorderSide.none),
            suffixIcon: q.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Effacer',
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      ctrl.clear();
                      setState(() => q = '');
                    },
                  ),
          ),
          onChanged: (v) => setState(() => q = v),
          onSubmitted: run,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final c in [null, ...app.repo.categories])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(c?.name ?? 'Toutes les rubriques'),
                      selected: cat == c?.slug,
                      showCheckmark: false,
                      selectedColor: GE.blue2,
                      labelStyle: TextStyle(color: cat == c?.slug ? Colors.white : context.pal.ink, fontWeight: FontWeight.w600, fontSize: 13),
                      onSelected: (_) => setState(() => cat = c?.slug),
                    ),
                  ),
              ],
            ),
          ),
          if (q.isEmpty && cat == null) ...[
            if (app.recentSearches.isNotEmpty) ...[
              Row(
                children: [
                  Expanded(child: Text('Recherches récentes', style: TS.section(context).copyWith(fontSize: 16))),
                  TextButton(
                    onPressed: app.clearSearches,
                    child: Text('Effacer', style: TextStyle(color: context.pal.accent)),
                  ),
                ],
              ),
              for (final s in app.recentSearches) ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.history), title: Text(s), onTap: () => run(s)),
            ],
            const SizedBox(height: 16),
            Text('Suggestions', style: TS.section(context).copyWith(fontSize: 16)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final s in suggestions) ActionChip(label: Text(s), backgroundColor: context.pal.card, side: BorderSide.none, shape: const StadiumBorder(), onPressed: () => run(s))],
            ),
          ] else ...[
            const SizedBox(height: 14),
            Text(results.isEmpty ? 'Aucun résultat' : '${results.length} résultat${results.length > 1 ? 's' : ''}', style: TS.meta(context)),
            if (results.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Text('Essayez un autre mot, par exemple « bauxite » ou « budget ».', style: TS.excerpt(context)),
              ),
            ArticleList(results.cast(), excerpt: true),
          ],
        ],
      ),
    );
  }
}

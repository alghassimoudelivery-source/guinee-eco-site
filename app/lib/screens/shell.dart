import 'package:flutter/material.dart';

import '../theme.dart';
import 'account_screen.dart';
import 'categories_screen.dart';
import 'home_screen.dart';
import 'markets_screen.dart';
import 'my_articles_screen.dart';

/// Navigation principale : barre d'onglets en bas (5 onglets).
class Shell extends StatefulWidget {
  final int initialTab;
  final Widget? initialScreen; // écran ouvert au démarrage (lien direct ?ecran=…)
  const Shell({super.key, this.initialTab = 0, this.initialScreen});
  static void goTab(BuildContext context, int i) => context.findAncestorStateOfType<_ShellState>()?.setTab(i);
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  late int tab = widget.initialTab;
  final keys = List.generate(5, (_) => GlobalKey<NavigatorState>());

  @override
  void initState() {
    super.initState();
    final w = widget.initialScreen;
    if (w != null) WidgetsBinding.instance.addPostFrameCallback((_) => keys[tab].currentState?.push(MaterialPageRoute(builder: (_) => w)));
  }

  void setTab(int i) {
    if (i == tab) {
      keys[i].currentState?.popUntil((r) => r.isFirst);
    }
    setState(() => tab = i);
  }

  Widget _nav(int i, Widget root) => Navigator(
    key: keys[i],
    onGenerateRoute: (_) => MaterialPageRoute(builder: (_) => root),
  );

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final nav = keys[tab].currentState;
        if (nav != null && nav.canPop()) {
          nav.pop();
        } else if (tab != 0) {
          setState(() => tab = 0);
        } else {
          Navigator.of(context).maybePop();
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: tab,
          children: [_nav(0, const HomeScreen()), _nav(1, const CategoriesScreen()), _nav(2, const MarketsScreen()), _nav(3, const MyArticlesScreen()), _nav(4, const AccountScreen())],
        ),
        bottomNavigationBar: _FloatingNav(tab: tab, onTap: setTab),
      ),
    );
  }
}

/// Barre de navigation flottante bleue (design « Cartes »).
class _FloatingNav extends StatelessWidget {
  final int tab;
  final ValueChanged<int> onTap;
  const _FloatingNav({required this.tab, required this.onTap});
  static const items = [
    (Icons.home_outlined, Icons.home_rounded, 'Accueil'),
    (Icons.grid_view_outlined, Icons.grid_view_rounded, 'Rubriques'),
    (Icons.show_chart, Icons.show_chart, 'Marchés'),
    (Icons.bookmark_border, Icons.bookmark, 'Mes articles'),
    (Icons.person_outline, Icons.person, 'Compte'),
  ];
  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.pal.bg,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 10),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
          child: Material(
            color: context.isDark ? const Color(0xFF13244F) : GE.blue,
            elevation: 8,
            shadowColor: GE.blue.withValues(alpha: .5),
            shape: const StadiumBorder(),
            child: SizedBox(
              height: 64,
              child: Row(
                children: [
                  for (final (i, it) in items.indexed)
                    Expanded(
                      child: Semantics(
                        selected: i == tab,
                        button: true,
                        label: it.$3,
                        child: InkWell(
                          customBorder: const StadiumBorder(),
                          onTap: () => onTap(i),
                          child: ExcludeSemantics(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
                                  decoration: BoxDecoration(color: i == tab ? Colors.white.withValues(alpha: .18) : Colors.transparent, borderRadius: BorderRadius.circular(20)),
                                  child: Icon(i == tab ? it.$2 : it.$1, size: 23, color: i == tab ? Colors.white : const Color(0xFFB9C5EA)),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  it.$3,
                                  maxLines: 1,
                                  overflow: TextOverflow.fade,
                                  softWrap: false,
                                  style: TextStyle(
                                    fontFamily: GE.sans,
                                    fontSize: 11.5,
                                    fontWeight: i == tab ? FontWeight.w700 : FontWeight.w600,
                                    color: i == tab ? Colors.white : const Color(0xFFB9C5EA),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

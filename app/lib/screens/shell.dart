import 'package:flutter/material.dart';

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

  Widget _nav(int i, Widget root) => Navigator(key: keys[i], onGenerateRoute: (_) => MaterialPageRoute(builder: (_) => root));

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
        body: IndexedStack(index: tab, children: [
          _nav(0, const HomeScreen()),
          _nav(1, const CategoriesScreen()),
          _nav(2, const MarketsScreen()),
          _nav(3, const MyArticlesScreen()),
          _nav(4, const AccountScreen()),
        ]),
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(border: Border(top: BorderSide(color: Theme.of(context).dividerTheme.color!))),
          child: NavigationBar(
            selectedIndex: tab,
            onDestinationSelected: setTab,
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Accueil'),
              NavigationDestination(icon: Icon(Icons.grid_view_outlined), selectedIcon: Icon(Icons.grid_view_rounded), label: 'Rubriques'),
              NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart), label: 'Marchés'),
              NavigationDestination(icon: Icon(Icons.bookmark_border), selectedIcon: Icon(Icons.bookmark), label: 'Mes articles'),
              NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Compte'),
            ],
          ),
        ),
      ),
    );
  }
}

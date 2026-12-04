import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/brand.dart';
import '../widgets/common.dart';

/// Accueil guidé : 3 écrans de présentation, rubriques favorites, notifications.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final pc = PageController();
  int page = 0;
  final favs = <String>{'economie', 'mines', 'finance-marches'};
  bool alerts = true;

  static const slides = [
    ('port', 'L\'économie guinéenne, en continu', 'Mines, finances publiques, entreprises, énergie : toute l\'actualité économique vérifiée par la rédaction de Guinée Eco.'),
    ('chart', 'Les marchés en direct', 'Franc guinéen, dollar, or, bauxite, fer : suivez les cours et convertissez vos montants en GNF.'),
    ('phone', 'Vos alertes, vos articles', 'Recevez les informations importantes, enregistrez vos articles et lisez-les même sans connexion.'),
  ];

  void next() {
    if (page < 4) {
      pc.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
    } else {
      context.appRead.finishOnboarding(favs.toList(), alerts);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cats = context.app.repo.categories;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 8, 0),
              child: Row(
                children: [
                  const GeLogo(height: 22, badge: true),
                  const Spacer(),
                  TextButton(
                    onPressed: () => context.appRead.finishOnboarding(favs.toList(), alerts),
                    child: Text(
                      'Passer',
                      style: TextStyle(color: context.pal.mute, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: pc,
                onPageChanged: (p) => setState(() => page = p),
                children: [
                  for (final s in slides)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(borderRadius: rCard, child: Illustration(s.$1, aspect: 1.25)),
                          const SizedBox(height: 26),
                          Text(s.$2, style: TS.headline(context, 30)),
                          const SizedBox(height: 12),
                          Text(s.$3, style: TS.excerpt(context, 16.5)),
                        ],
                      ),
                    ),
                  ListView(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                    children: [
                      Text('Vos rubriques favorites', style: TS.headline(context, 28)),
                      const SizedBox(height: 8),
                      Text('Elles apparaîtront en premier sur l\'accueil. Vous pourrez les changer dans les paramètres.', style: TS.excerpt(context)),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final c in cats)
                            FilterChip(
                              label: Text(c.name),
                              selected: favs.contains(c.slug),
                              showCheckmark: false,
                              selectedColor: GE.blue2,
                              labelStyle: TextStyle(color: favs.contains(c.slug) ? Colors.white : context.pal.ink, fontWeight: FontWeight.w600),
                              onSelected: (v) => setState(() => v ? favs.add(c.slug) : favs.remove(c.slug)),
                            ),
                        ],
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 40, 24, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: context.pal.soft, shape: BoxShape.circle),
                          child: Icon(Icons.notifications_active_outlined, size: 38, color: context.pal.accent),
                        ),
                        const SizedBox(height: 24),
                        Text('Ne manquez pas l\'essentiel', style: TS.headline(context, 30)),
                        const SizedBox(height: 12),
                        Text('Alertes info, ouverture des marchés et directs : trois notifications par jour au maximum.', style: TS.excerpt(context, 16.5)),
                        const SizedBox(height: 22),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Autoriser les notifications', style: TextStyle(fontWeight: FontWeight.w700)),
                          value: alerts,
                          onChanged: (v) => setState(() => alerts = v),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
              child: Row(
                children: [
                  for (var i = 0; i < 5; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.only(right: 6),
                      width: i == page ? 22 : 8,
                      height: 8,
                      decoration: BoxDecoration(color: i == page ? context.pal.accent : context.pal.line, borderRadius: BorderRadius.circular(4)),
                    ),
                  const Spacer(),
                  page == 4 ? SubscribeButton(onPressed: next, label: 'Commencer la lecture') : FilledButton(onPressed: next, child: const Text('Continuer')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

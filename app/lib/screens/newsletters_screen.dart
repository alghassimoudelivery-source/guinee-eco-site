import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Newsletters : inscription par interrupteur.
class NewslettersScreen extends StatelessWidget {
  const NewslettersScreen({super.key});
  static const letters = [
    ('matinale', 'La lettre du matin', 'Chaque jour à 7 h', 'L\'essentiel de l\'économie guinéenne avant d\'arriver au bureau.'),
    ('marches', 'Marchés', 'Du lundi au vendredi, 17 h', 'Franc guinéen, matières premières et bourses régionales.'),
    ('mines', 'Mines et énergie', 'Chaque mardi', 'Bauxite, fer, or, électricité : les dossiers du secteur.'),
    ('entreprises', 'Entreprises et start-up', 'Chaque jeudi', 'Les sociétés qui bougent, les levées de fonds, les nominations.'),
    ('weekend', 'Le récap du week-end', 'Le samedi', 'Les articles les plus lus et nos enquêtes de la semaine.'),
  ];

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return Scaffold(
      appBar: AppBar(title: const Text('Newsletters')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 30),
        children: [
          Text('Recevez Guinée Eco dans votre boîte mail', style: TS.headline(context, 26)),
          const SizedBox(height: 8),
          Text(app.loggedIn ? 'Envoi à ${app.userEmail}.' : 'Gratuit. Connectez-vous pour choisir l\'adresse de réception.', style: TS.excerpt(context)),
          const SizedBox(height: 14),
          for (final l in letters)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GeCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.$2, style: TS.title(context, 18)),
                          Text(l.$3, style: TS.kicker(context).copyWith(fontSize: 12.5)),
                          const SizedBox(height: 4),
                          Text(l.$4, style: TS.excerpt(context, 14)),
                        ],
                      ),
                    ),
                    Switch(value: app.newsletters.contains(l.$1), onChanged: (_) => app.toggleNewsletter(l.$1)),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 14),
          Text('Vous pouvez vous désinscrire à tout moment grâce au lien présent dans chaque lettre.', style: TS.meta(context)),
        ],
      ),
    );
  }
}

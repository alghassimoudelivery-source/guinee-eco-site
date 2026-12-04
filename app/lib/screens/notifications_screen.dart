import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'live_screen.dart';

/// Centre des notifications et réglages des alertes.
/// EMPLACEMENT PUSH : OneSignal ou Firebase Cloud Messaging (TrackingConfig).
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  static const items = [
    (0, 'DIRECT', 'Simandou\u00a0: le troisième train de minerai est arrivé au port', 'Il y a 12 min', 0),
    (1, 'Alerte info', 'La BCRG maintient son taux directeur à 11\u00a0%', 'Il y a 2 h', 5),
    (2, 'Marchés', 'Ouverture\u00a0: le franc guinéen stable face au dollar (8\u00a0652\u00a0GNF)', 'Aujourd\'hui, 09:00', -1),
    (3, 'Mines', 'Bauxite\u00a0: record d\'exportations au troisième trimestre', 'Hier', 11),
  ];
  static const settings = [
    ('info', 'Alertes info', 'Les informations importantes, dès qu\'elles tombent'),
    ('marches', 'Ouverture des marchés', 'Chaque matin, les cours du franc guinéen'),
    ('direct', 'Directs', 'Le début des directs de la rédaction'),
    ('mines', 'Mines et énergie', 'Les articles de la rubrique Mines'),
    ('abonnes', 'Articles abonnés', 'Les nouvelles enquêtes réservées aux abonnés'),
  ];

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Notifications'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Reçues', height: 44),
              Tab(text: 'Réglages', height: 44),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
              children: [
                for (final n in items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GeCard(
                      padding: EdgeInsets.zero,
                      child: InkWell(
                        onTap: () {
                          app.markNotificationRead(n.$1);
                          if (n.$5 == 0) {
                            push(context, const LiveScreen());
                          } else if (n.$5 > 0 && app.repo.byId(n.$5) != null) {
                            openArticle(context, app.repo.byId(n.$5)!);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                          decoration: BoxDecoration(color: app.readNotifications.contains(n.$1) ? null : context.pal.accent.withValues(alpha: .07)),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                margin: const EdgeInsets.only(top: 6, right: 10),
                                decoration: BoxDecoration(shape: BoxShape.circle, color: app.readNotifications.contains(n.$1) ? Colors.transparent : GE.red),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(n.$2, style: TS.kicker(context).copyWith(color: n.$2 == 'DIRECT' ? GE.red : null)),
                                    const SizedBox(height: 2),
                                    Text(n.$3, style: TS.title(context, 16)),
                                    const SizedBox(height: 4),
                                    Text(n.$4, style: TS.meta(context)),
                                  ],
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
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                CardGroup([
                  for (final s in settings)
                    SwitchListTile(
                      title: Text(s.$2, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(s.$3, style: TS.meta(context)),
                      value: app.alerts[s.$1] ?? false,
                      onChanged: (v) => app.setAlert(s.$1, v),
                    ),
                ]),
                const SizedBox(height: 12),
                Text('Trois notifications par jour au maximum. Le service d\'envoi sera branché lors de la mise en ligne.', style: TS.meta(context)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

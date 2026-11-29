import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/brand.dart';
import '../widgets/common.dart';
import 'account_screen.dart';

/// Abonnement : offres, avantages et moyens de paiement (à brancher).
class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});
  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  int plan = 1;
  String pay = 'om';
  static const plans = [
    ('Mensuel', '1 € le premier mois', 'puis 9 € / mois, sans engagement'),
    ('Annuel', '89 € / an', '2 mois offerts, soit 7,40 € / mois'),
    ('Entreprise', 'Sur devis', 'Accès pour vos équipes, à partir de 5 lecteurs'),
  ];
  static const pays = [('om', 'Orange Money'), ('momo', 'MTN Mobile Money'), ('card', 'Carte bancaire')];

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return Scaffold(
      appBar: AppBar(title: const Text('Abonnement')),
      body: ListView(padding: const EdgeInsets.fromLTRB(18, 0, 18, 30), children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: -18),
          padding: const EdgeInsets.fromLTRB(18, 24, 18, 24),
          color: GE.ink,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const GeLogo(height: 36, light: true),
            const SizedBox(height: 16),
            const Text('Comprendre l\'économie guinéenne, sans limite', style: TextStyle(fontFamily: GE.serif, fontWeight: FontWeight.w700, fontSize: 26, height: 1.15, color: Colors.white)),
            const SizedBox(height: 14),
            for (final b in ['Tous les articles réservés aux abonnés', 'Le journal du jour et les dossiers', 'Les données des marchés et le convertisseur', 'Moins de publicité, lecture hors ligne'])
              Padding(padding: const EdgeInsets.only(bottom: 6), child: Row(children: [const Icon(Icons.check, color: GE.yellow, size: 20), const SizedBox(width: 8), Expanded(child: Text(b, style: const TextStyle(color: Colors.white, fontSize: 15)))])),
          ]),
        ),
        if (app.subscribed)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Column(children: [Icon(Icons.verified, size: 48, color: context.pal.accent), const SizedBox(height: 8), Text('Votre abonnement est actif. Merci de soutenir Guinée Eco !', style: TS.title(context, 19), textAlign: TextAlign.center)]),
          )
        else ...[
          const SizedBox(height: 20),
          Text('Choisissez votre offre', style: TS.section(context)),
          const SizedBox(height: 10),
          for (final (i, p) in plans.indexed)
            GestureDetector(
              onTap: () => setState(() => plan = i),
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(border: Border.all(color: plan == i ? context.pal.accent : context.pal.line, width: plan == i ? 2 : 1)),
                child: Row(children: [
                  Icon(plan == i ? Icons.radio_button_checked : Icons.radio_button_off, color: plan == i ? context.pal.accent : context.pal.mute),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Text(p.$1, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                        if (i == 1) Container(margin: const EdgeInsets.only(left: 8), padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), color: GE.yellow, child: const Text('Le plus choisi', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: GE.ink))),
                      ]),
                      Text(p.$3, style: TS.meta(context)),
                    ]),
                  ),
                  Text(p.$2, style: TS.title(context, 15)),
                ]),
              ),
            ),
          const SizedBox(height: 10),
          Text('Moyen de paiement', style: TS.section(context)),
          const SizedBox(height: 6),
          RadioGroup<String>(
            groupValue: pay,
            onChanged: (v) => setState(() => pay = v!),
            child: Column(children: [for (final p in pays) RadioListTile<String>(contentPadding: EdgeInsets.zero, value: p.$1, title: Text(p.$2), activeColor: context.pal.accent)]),
          ),
          const SizedBox(height: 10),
          SubscribeButton(
            label: plan == 2 ? 'Demander un devis' : 'Je m\'abonne',
            onPressed: () {
              if (plan == 2) {
                openLink(context, 'mailto:Contact@guinee-eco.com?subject=Abonnement%20entreprise');
                return;
              }
              if (!app.loggedIn) {
                push(context, const LoginScreen());
                return;
              }
              // EMPLACEMENT PAIEMENT : appeler ici le prestataire (Orange Money, MTN MoMo, carte).
              app.subscribe();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Abonnement activé (démonstration, aucun paiement)')));
            },
          ),
          const SizedBox(height: 12),
          Text('Démonstration : le paiement sera branché sur le prestataire choisi par Guinée Eco. Résiliable à tout moment.', style: TS.meta(context), textAlign: TextAlign.center),
        ],
      ]),
    );
  }
}

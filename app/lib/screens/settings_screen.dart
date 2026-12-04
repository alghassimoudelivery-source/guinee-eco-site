import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/brand.dart';
import '../widgets/common.dart';
import 'notifications_screen.dart';

/// Paramètres : thème, texte, notifications, hors ligne, informations légales.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = context.app;
    Widget head(String t) => Padding(
      padding: const EdgeInsets.fromLTRB(0, 24, 0, 6),
      child: Text(t, style: TS.section(context).copyWith(fontSize: 16)),
    );
    Widget link(String t, VoidCallback f, {IconData icon = Icons.chevron_right}) => ListTile(
      title: Text(t, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: Icon(icon, color: context.pal.mute, size: 20),
      onTap: f,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 30),
        children: [
          head('Affichage'),
          GeCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SegmentedButton<ThemeMode>(
                  style: SegmentedButton.styleFrom(selectedBackgroundColor: GE.blue2, selectedForegroundColor: Colors.white),
                  segments: const [
                    ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode_outlined), label: Text('Clair')),
                    ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode_outlined), label: Text('Sombre')),
                    ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.brightness_auto_outlined), label: Text('Auto')),
                  ],
                  selected: {app.themeMode},
                  showSelectedIcon: false,
                  onSelectionChanged: (s) => app.setTheme(s.first),
                ),
                const SizedBox(height: 16),
                Text('Taille du texte des articles : ${(app.textScale * 100).round()} %', style: const TextStyle(fontWeight: FontWeight.w600)),
                Slider(value: app.textScale, min: .85, max: 1.4, divisions: 11, onChanged: app.setTextScale),
              ],
            ),
          ),
          head('Lecture'),
          CardGroup([
            SwitchListTile(
              title: const Text('Lecture hors ligne'),
              subtitle: Text('Garder les articles enregistrés sur le téléphone', style: TS.meta(context)),
              value: app.offlineReading,
              onChanged: app.setOffline,
            ),
            link('Notifications', () => push(context, const NotificationsScreen())),
            link('Vider le cache', () {
              app.clearCache();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cache vidé')));
            }, icon: Icons.delete_outline),
          ]),
          head('Guinée Eco'),
          CardGroup([
            link(
              'À propos de Guinée Eco',
              () => push(
                context,
                const TextPage(
                  title: 'À propos',
                  sections: [
                    (
                      'Guinée Eco',
                      'Guinée Eco est un média d\'information économique consacré à la Guinée : mines, finances publiques, entreprises, énergie, agriculture et marchés. La rédaction est basée à Conakry.',
                    ),
                    ('Notre charte', 'Nos articles sont vérifiés et signés. Les contenus partenaires sont toujours signalés comme tels et ne sont pas rédigés par la rédaction.'),
                    ('Contact', '${AppConfig.contactEmail}\n${AppConfig.adsEmail}\n${AppConfig.phone}\n${AppConfig.address}'),
                  ],
                ),
              ),
            ),
            link('Nous contacter', () => openLink(context, 'mailto:${AppConfig.contactEmail}'), icon: Icons.mail_outline),
            link('Publicité et kit média', () => openLink(context, 'mailto:${AppConfig.adsEmail}?subject=Publicit%C3%A9%20Guin%C3%A9e%20Eco'), icon: Icons.campaign_outlined),
            link(
              'Mentions légales',
              () => push(
                context,
                const TextPage(
                  title: 'Mentions légales',
                  sections: [
                    ('Éditeur', 'Guinée Eco, ${AppConfig.address}. Contact : ${AppConfig.contactEmail}.'),
                    ('Réalisation', 'Application conçue et développée par ConforDev (confordev.com).'),
                    ('Propriété intellectuelle', 'Les articles, logos et illustrations sont la propriété de Guinée Eco. Toute reproduction sans autorisation est interdite.'),
                  ],
                ),
              ),
            ),
            link(
              'Confidentialité',
              () => push(
                context,
                const TextPage(
                  title: 'Confidentialité',
                  sections: [
                    (
                      'Données conservées',
                      'L\'application garde sur votre téléphone vos préférences, vos articles enregistrés et votre historique de lecture. Ils ne sont pas transmis tant que vous n\'êtes pas connecté.',
                    ),
                    ('Publicité et mesure d\'audience', 'Des emplacements publicitaires et de mesure d\'audience sont prévus. Ils seront activés avec votre consentement.'),
                    ('Vos droits', 'Vous pouvez demander l\'accès ou la suppression de vos données à ${AppConfig.contactEmail}.'),
                  ],
                ),
              ),
            ),
            link(
              'Conditions d\'utilisation',
              () => push(
                context,
                const TextPage(
                  title: 'Conditions d\'utilisation',
                  sections: [
                    ('', 'L\'utilisation de l\'application Guinée Eco est gratuite. Certains articles sont réservés aux abonnés. L\'abonnement est résiliable à tout moment depuis votre compte.'),
                  ],
                ),
              ),
            ),
          ]),
          head('Suivez-nous'),
          const GeCard(child: SocialRow()),
          const SizedBox(height: 24),
          Center(
            child: Column(
              children: [
                const GeLogo(height: 22, badge: true),
                const SizedBox(height: 6),
                Text('Version 0.1.0 (aperçu)', style: TS.meta(context)),
              ],
            ),
          ),
          const MadeBy(),
        ],
      ),
    );
  }
}

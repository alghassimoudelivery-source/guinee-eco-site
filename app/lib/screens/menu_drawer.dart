import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/brand.dart';
import '../widgets/common.dart';
import 'home_screen.dart';
import 'live_screen.dart';
import 'media_screen.dart';
import 'newsletters_screen.dart';
import 'notifications_screen.dart';
import 'settings_screen.dart';
import 'subscription_screen.dart';

/// Menu latéral : rubriques, rendez-vous, abonnement, réseaux sociaux.
class MenuDrawer extends StatelessWidget {
  const MenuDrawer({super.key});
  @override
  Widget build(BuildContext context) {
    final app = context.app;
    void go(Widget w) {
      Navigator.pop(context);
      push(context, w);
    }

    Widget item(IconData i, String t, Widget w, {Color? color}) => ListTile(
      dense: true,
      leading: Icon(i, color: color ?? context.pal.ink, size: 22),
      title: Text(
        t,
        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: color),
      ),
      onTap: () => go(w),
    );
    return Drawer(
      backgroundColor: context.pal.bg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.horizontal(right: Radius.circular(28))),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(18, MediaQuery.paddingOf(context).top + 16, 8, 16),
            decoration: BoxDecoration(
              color: context.isDark ? const Color(0xFF13244F) : GE.blue,
              borderRadius: const BorderRadius.only(bottomRight: Radius.circular(24)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const GeLogo(height: 24),
                    const Spacer(),
                    IconButton(tooltip: 'Fermer', color: Colors.white, icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                  ],
                ),
                if (!app.subscribed) ...[
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: SubscribeButton(onBlue: true, label: 'S\'abonner à Guinée Eco', onPressed: () => go(const SubscriptionScreen())),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          item(Icons.sensors, 'Direct', const LiveScreen(), color: GE.red),
          item(Icons.schedule, 'En continu', const LatestScreen()),
          item(Icons.headphones, 'Podcasts', const MediaScreen()),
          item(Icons.smart_display_outlined, 'Vidéos', const MediaScreen(initialTab: 1)),
          item(Icons.mail_outline, 'Newsletters', const NewslettersScreen()),
          item(Icons.notifications_none, 'Notifications', const NotificationsScreen()),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 4),
            child: Text('Rubriques', style: TS.section(context).copyWith(fontSize: 15)),
          ),
          for (final c in app.repo.categories)
            ListTile(
              dense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 18),
              title: Text(c.name, style: TS.title(context, 16)),
              onTap: () => go(CategoryPage(slug: c.slug)),
            ),
          const Divider(),
          item(Icons.settings_outlined, 'Paramètres', const SettingsScreen()),
          const SizedBox(height: 12),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 18), child: SocialRow()),
          const SizedBox(height: 8),
          const MadeBy(),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

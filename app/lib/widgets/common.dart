import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import '../data/models.dart';
import '../screens/article_screen.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'brand.dart';

void openArticle(BuildContext context, Article a) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => ArticleScreen(articleId: a.id)));
}

void push(BuildContext context, Widget screen) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

/// Pastille jaune « Abonnés » (comme sur le site).
class PremiumBadge extends StatelessWidget {
  const PremiumBadge({super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        margin: const EdgeInsets.only(right: 6),
        color: GE.yellow,
        child: const Text('ABONNÉS', style: TextStyle(fontFamily: GE.sans, fontWeight: FontWeight.w700, fontSize: 10, color: GE.ink, letterSpacing: .3)),
      );
}

class Kicker extends StatelessWidget {
  final Article a;
  const Kicker(this.a, {super.key});
  @override
  Widget build(BuildContext context) => Row(children: [
        if (a.premium) const PremiumBadge(),
        Flexible(child: Text(a.isPartner ? 'Contenu partenaire · ${a.sponsor}' : a.kicker, style: TS.kicker(context).copyWith(color: a.isPartner ? context.pal.mute : null), maxLines: 1, overflow: TextOverflow.ellipsis)),
      ]);
}

class BookmarkButton extends StatelessWidget {
  final Article a;
  final double size;
  const BookmarkButton(this.a, {super.key, this.size = 22});
  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final on = app.isBookmarked(a.id);
    return IconButton(
      tooltip: on ? 'Retirer de Mes articles' : 'Enregistrer dans Mes articles',
      iconSize: size,
      visualDensity: VisualDensity.compact,
      icon: Icon(on ? Icons.bookmark : Icons.bookmark_border, color: on ? context.pal.accent : context.pal.mute),
      onPressed: () {
        app.toggleBookmark(a.id);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(on ? 'Retiré de Mes articles' : 'Enregistré dans Mes articles'), duration: const Duration(seconds: 2)));
      },
    );
  }
}

/// Grande une : image, surtitre, titre, chapô.
class LeadTile extends StatelessWidget {
  final Article a;
  const LeadTile(this.a, {super.key});
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () => openArticle(context, a),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Illustration(a.image, url: a.imageUrl, alt: a.imageAlt),
          const SizedBox(height: 12),
          Kicker(a),
          const SizedBox(height: 6),
          Text(a.title, style: TS.headline(context, 27)),
          const SizedBox(height: 8),
          Text(a.excerpt, style: TS.excerpt(context)),
          const SizedBox(height: 6),
          Row(children: [Expanded(child: Text('${a.author} · ${a.dateLabel}', style: TS.meta(context))), BookmarkButton(a)]),
        ]),
      );
}

/// Ligne d'article : texte à gauche, vignette à droite.
class ArticleRow extends StatelessWidget {
  final Article a;
  final bool thumb;
  final bool excerpt;
  const ArticleRow(this.a, {super.key, this.thumb = true, this.excerpt = false});
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () => openArticle(context, a),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Kicker(a),
                const SizedBox(height: 4),
                Text(a.title, style: TS.title(context)),
                if (excerpt) ...[const SizedBox(height: 5), Text(a.excerpt, style: TS.excerpt(context, 14), maxLines: 3, overflow: TextOverflow.ellipsis)],
                const SizedBox(height: 5),
                Text(a.dateLabel, style: TS.meta(context)),
              ]),
            ),
            if (thumb) ...[const SizedBox(width: 14), SizedBox(width: 104, child: Illustration(a.image, url: a.imageUrl, aspect: 1.25, alt: a.imageAlt))],
          ]),
        ),
      );
}

class ArticleList extends StatelessWidget {
  final List<Article> items;
  final bool excerpt;
  const ArticleList(this.items, {super.key, this.excerpt = false});
  @override
  Widget build(BuildContext context) => Column(children: [
        for (var i = 0; i < items.length; i++) ...[if (i > 0) const Divider(), ArticleRow(items[i], excerpt: excerpt)],
      ]);
}

/// Titre de section avec filet noir au-dessus (style quotidien).
class SectionTitle extends StatelessWidget {
  final String text;
  final VoidCallback? onMore;
  final String more;
  final Color? color;
  const SectionTitle(this.text, {super.key, this.onMore, this.more = 'Tout voir', this.color});
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 26, bottom: 4),
        padding: const EdgeInsets.only(top: 8),
        decoration: BoxDecoration(border: Border(top: BorderSide(color: color ?? context.pal.ink, width: 2))),
        child: Row(children: [
          Expanded(child: Text(text, style: TS.section(context).copyWith(color: color))),
          if (onMore != null)
            InkWell(onTap: onMore, child: Padding(padding: const EdgeInsets.all(4), child: Text('$more ›', style: TextStyle(color: context.pal.accent, fontWeight: FontWeight.w700, fontSize: 13)))),
        ]),
      );
}

/// Mini-courbe des cours.
class Sparkline extends StatelessWidget {
  final bool up;
  final int seed;
  final double width, height;
  const Sparkline({super.key, required this.up, this.seed = 1, this.width = 64, this.height = 24});
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(width, height), painter: _Spark(up ? context.pal.up : context.pal.down, up, seed));
}

class _Spark extends CustomPainter {
  final Color c;
  final bool up;
  final int seed;
  _Spark(this.c, this.up, this.seed);
  @override
  void paint(Canvas canvas, Size s) {
    var r = seed * 7919 + 13;
    double rnd() => ((r = (r * 16807) % 2147483647) % 1000) / 1000;
    final pts = <Offset>[];
    for (var i = 0; i < 12; i++) {
      final trend = up ? 1 - i / 11 : i / 11;
      pts.add(Offset(s.width * i / 11, s.height * (.12 + .76 * (trend * .7 + rnd() * .3))));
    }
    final path = Path()..addPolygon(pts, false);
    canvas.drawPath(path, Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round);
  }

  @override
  bool shouldRepaint(covariant _Spark old) => old.c != c;
}

/// Bandeau des cours sous l'en-tête.
class Ticker extends StatelessWidget {
  final VoidCallback? onTap;
  const Ticker({super.key, this.onTap});
  @override
  Widget build(BuildContext context) {
    final q = context.app.repo.quotes.take(6).toList();
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 34,
        color: context.pal.soft,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: q.length,
          separatorBuilder: (_, _) => const SizedBox(width: 18),
          itemBuilder: (c, i) => Center(
            child: Text.rich(TextSpan(style: TextStyle(fontSize: 12.5, color: c.pal.ink), children: [
              TextSpan(text: '${q[i].name} ', style: const TextStyle(fontWeight: FontWeight.w700)),
              TextSpan(text: '${q[i].value} '),
              TextSpan(text: q[i].change, style: TextStyle(color: q[i].up ? c.pal.up : c.pal.down, fontWeight: FontWeight.w600)),
            ])),
          ),
        ),
      ),
    );
  }
}

/// EMPLACEMENT PUBLICITAIRE AdMob. Tant que l'identifiant [unitId] est vide,
/// une bannière de démonstration Guinée Eco est affichée (comme sur le site).
/// Pour activer AdMob : ajouter le paquet google_mobile_ads et remplacer le
/// contenu de build() par un BannerAd (voir app/README.md).
class AdSlot extends StatelessWidget {
  final String unitId;
  final String format; // '320×50', '300×250'
  final String kind; // abo, nl, mk, media
  const AdSlot({super.key, this.unitId = '', this.format = '300×250', this.kind = 'abo'});
  @override
  Widget build(BuildContext context) {
    const cr = {
      'abo': ('Abonnez-vous à Guinée Eco', 'Articles réservés, journal du jour et données des marchés.', 'Je m\'abonne'),
      'nl': ('La lettre du matin', 'L\'essentiel de l\'économie guinéenne chaque jour à 7 h, gratuitement.', 'Je m\'inscris'),
      'mk': ('Marchés et données', 'Franc guinéen, bauxite, or, fer : les cours et le convertisseur.', 'Voir les cours'),
      'media': ('Annoncez sur Guinée Eco', 'Touchez les décideurs de l\'économie guinéenne et de la diaspora.', 'Kit média'),
    };
    final c = cr[kind]!;
    final big = format == '300×250';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Column(children: [
        Text('Publicité', style: TS.meta(context).copyWith(fontSize: 11)),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(big ? 18 : 10),
          decoration: BoxDecoration(color: kind == 'abo' ? GE.ink : (kind == 'mk' ? const Color(0xFF0F3D2C) : GE.green), border: const Border(bottom: BorderSide(color: GE.yellow, width: 4))),
          child: big
              ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const GeSymbol(size: 36, ink: Colors.white),
                  const SizedBox(height: 10),
                  Text(c.$1, style: const TextStyle(fontFamily: GE.display, fontWeight: FontWeight.w800, fontSize: 20, color: Colors.white)),
                  const SizedBox(height: 6),
                  Text(c.$2, style: const TextStyle(color: Color(0xFFDDDDDD), fontSize: 14)),
                  const SizedBox(height: 12),
                  Container(color: GE.yellow, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9), child: Text(c.$3, style: const TextStyle(fontWeight: FontWeight.w700, color: GE.ink))),
                ])
              : Row(children: [
                  const GeSymbol(size: 28, ink: Colors.white),
                  const SizedBox(width: 10),
                  Expanded(child: Text(c.$1, style: const TextStyle(fontFamily: GE.display, fontWeight: FontWeight.w800, fontSize: 14, color: Colors.white))),
                  Container(color: GE.yellow, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), child: Text(c.$3, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: GE.ink))),
                ]),
        ),
      ]),
    );
  }
}

/// Partage d'un article : réseaux, e-mail, copier le lien, partage du téléphone.
Future<void> showShareSheet(BuildContext context, Article a) {
  final url = a.url;
  final t = Uri.encodeComponent(a.title);
  final u = Uri.encodeComponent(url);
  final targets = <(String, String, String)>[
    ('facebook', 'Facebook', 'https://www.facebook.com/sharer/sharer.php?u=$u'),
    ('x', 'X', 'https://x.com/intent/post?text=$t&url=$u&via=guinee_eco'),
    ('whatsapp', 'WhatsApp', 'https://wa.me/?text=$t%20$u'),
    ('telegram', 'Telegram', 'https://t.me/share/url?url=$u&text=$t'),
    ('linkedin', 'LinkedIn', 'https://www.linkedin.com/sharing/share-offsite/?url=$u'),
  ];
  return showModalBottomSheet(
    context: context,
    showDragHandle: true,
    backgroundColor: context.pal.bg,
    builder: (c) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Partager l\'article', style: TS.section(c)),
          const SizedBox(height: 4),
          Text(a.title, style: TS.meta(c), maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 16),
          Wrap(spacing: 14, runSpacing: 14, children: [
            for (final s in targets) _ShareTarget(icon: SocialIcon(s.$1, size: 24, color: s.$1 == 'x' && c.isDark ? Colors.white : null), label: s.$2, onTap: () => launchUrl(Uri.parse(s.$3), mode: LaunchMode.externalApplication)),
            _ShareTarget(icon: Icon(Icons.mail_outline, color: c.pal.ink), label: 'E-mail', onTap: () => launchUrl(Uri.parse('mailto:?subject=$t&body=$u'))),
            _ShareTarget(
                icon: Icon(Icons.link, color: c.pal.ink),
                label: 'Copier',
                onTap: () {
                  Clipboard.setData(ClipboardData(text: url));
                  Navigator.pop(c);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lien copié')));
                }),
            _ShareTarget(icon: Icon(Icons.ios_share, color: c.pal.ink), label: 'Autres', onTap: () => Share.share('${a.title}\n$url', subject: a.title)),
          ]),
        ]),
      ),
    ),
  );
}

class _ShareTarget extends StatelessWidget {
  final Widget icon;
  final String label;
  final VoidCallback onTap;
  const _ShareTarget({required this.icon, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 70,
          child: Column(children: [
            Container(width: 52, height: 52, alignment: Alignment.center, decoration: BoxDecoration(shape: BoxShape.circle, color: context.pal.soft), child: icon),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(fontSize: 12)),
          ]),
        ),
      );
}

/// Bouton jaune « S'abonner ».
class SubscribeButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String label;
  final bool compact;
  const SubscribeButton({super.key, required this.onPressed, this.label = 'S\'abonner', this.compact = false});
  @override
  Widget build(BuildContext context) => FilledButton(
        style: FilledButton.styleFrom(backgroundColor: GE.yellow, foregroundColor: GE.ink, minimumSize: compact ? const Size(0, 34) : const Size(48, 50), padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 20)),
        onPressed: onPressed,
        child: Text(label, style: TextStyle(fontSize: compact ? 13 : 15, fontWeight: FontWeight.w700)),
      );
}

/// Écran simple de texte (mentions, confidentialité…).
class TextPage extends StatelessWidget {
  final String title;
  final List<(String, String)> sections;
  const TextPage({super.key, required this.title, required this.sections});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          for (final s in sections) ...[
            if (s.$1.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 12, bottom: 6), child: Text(s.$1, style: TS.title(context, 19))),
            Text(s.$2, style: TS.excerpt(context, 15.5)),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 20),
          const MadeBy(),
        ]),
      );
}

String get contactLine => '${AppConfig.contactEmail} · ${AppConfig.phone}';

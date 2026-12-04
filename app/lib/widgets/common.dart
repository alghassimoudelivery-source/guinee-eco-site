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

/// Pastille bleue « Abonnés » (comme sur le site).
class PremiumBadge extends StatelessWidget {
  final bool onImage;
  const PremiumBadge({super.key, this.onImage = false});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    margin: const EdgeInsets.only(right: 6),
    decoration: BoxDecoration(color: onImage ? Colors.white : GE.blue2, borderRadius: BorderRadius.circular(20)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.lock, size: 10, color: onImage ? GE.blue2 : Colors.white),
        const SizedBox(width: 3),
        Text(
          'Abonnés',
          style: TextStyle(fontFamily: GE.sans, fontWeight: FontWeight.w700, fontSize: 10.5, color: onImage ? GE.blue2 : Colors.white),
        ),
      ],
    ),
  );
}

/// Étiquette de rubrique en pastille (sur les images).
class Tag extends StatelessWidget {
  final String text;
  const Tag(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: GE.blue2, borderRadius: BorderRadius.circular(20)),
    child: Text(
      text,
      style: const TextStyle(fontFamily: GE.sans, fontWeight: FontWeight.w700, fontSize: 11.5, color: Colors.white),
    ),
  );
}

class Kicker extends StatelessWidget {
  final Article a;
  const Kicker(this.a, {super.key});
  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (a.premium) const PremiumBadge(),
      Flexible(
        child: Text(
          a.isPartner ? 'Partenaire · ${a.sponsor}' : a.kicker,
          style: TS.kicker(context).copyWith(color: a.isPartner ? context.pal.mute : null),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );
}

class BookmarkButton extends StatelessWidget {
  final Article a;
  final double size;
  final Color? color;
  const BookmarkButton(this.a, {super.key, this.size = 22, this.color});
  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final on = app.isBookmarked(a.id);
    return IconButton(
      tooltip: on ? 'Retirer de Mes articles' : 'Enregistrer dans Mes articles',
      iconSize: size,
      visualDensity: VisualDensity.compact,
      icon: Icon(on ? Icons.bookmark : Icons.bookmark_border, color: color ?? (on ? context.pal.accent : context.pal.mute)),
      onPressed: () {
        app.toggleBookmark(a.id);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(on ? 'Retiré de Mes articles' : 'Enregistré dans Mes articles'), duration: const Duration(seconds: 2)));
      },
    );
  }
}

/// Carte blanche arrondie.
class GeCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? color;
  const GeCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.onTap, this.color});
  @override
  Widget build(BuildContext context) => Material(
    color: color ?? context.pal.card,
    borderRadius: rCard,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}

/// Grande carte de une : image pleine, titre blanc sur dégradé.
class LeadTile extends StatelessWidget {
  final Article a;
  final double height;
  const LeadTile(this.a, {super.key, this.height = 360});
  @override
  Widget build(BuildContext context) => Material(
    borderRadius: rCard,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => openArticle(context, a),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Illustration(a.image, url: a.imageUrl, height: height, alt: a.imageAlt),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x00000000), Color(0x10000000), Color(0xD9000000)], stops: [0, .35, 1]),
              ),
            ),
            Positioned(top: 4, right: 4, child: BookmarkButton(a, color: Colors.white)),
            Positioned(
              left: 18,
              right: 18,
              bottom: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [if (a.premium) const PremiumBadge(onImage: true), Tag(a.isPartner ? 'Partenaire' : a.kicker)]),
                  const SizedBox(height: 10),
                  Text(
                    a.title,
                    style: const TextStyle(fontFamily: GE.display, fontWeight: FontWeight.w800, fontSize: 25, height: 1.06, color: Colors.white, letterSpacing: -.3),
                  ),
                  const SizedBox(height: 8),
                  Text('${a.author} · ${a.dateLabel}', style: const TextStyle(fontSize: 12.5, color: Color(0xFFDDDDDD))),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Carte d'article : vignette arrondie à gauche, texte à droite.
class ArticleRow extends StatelessWidget {
  final Article a;
  final bool excerpt;
  const ArticleRow(this.a, {super.key, this.excerpt = false});
  @override
  Widget build(BuildContext context) => GeCard(
    padding: const EdgeInsets.all(10),
    onTap: () => openArticle(context, a),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: rSmall,
          child: SizedBox(
            width: 96,
            height: 96,
            child: Illustration(a.image, url: a.imageUrl, height: 96, alt: a.imageAlt),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2, right: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Kicker(a),
                const SizedBox(height: 4),
                Text(a.title, style: TS.title(context), maxLines: 3, overflow: TextOverflow.ellipsis),
                if (excerpt) ...[const SizedBox(height: 4), Text(a.excerpt, style: TS.excerpt(context, 13.5), maxLines: 2, overflow: TextOverflow.ellipsis)],
                const SizedBox(height: 4),
                Text(a.dateLabel, style: TS.meta(context).copyWith(fontSize: 11.5)),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class ArticleList extends StatelessWidget {
  final List<Article> items;
  final bool excerpt;
  const ArticleList(this.items, {super.key, this.excerpt = false});
  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final a in items)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: ArticleRow(a, excerpt: excerpt),
        ),
    ],
  );
}

/// Titre de section en Archivo, avec lien « Tout voir » en pastille.
class SectionTitle extends StatelessWidget {
  final String text;
  final VoidCallback? onMore;
  final String more;
  final Color? color;
  const SectionTitle(this.text, {super.key, this.onMore, this.more = 'Tout voir', this.color});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 12),
    child: Row(
      children: [
        Expanded(
          child: Text(text, style: TS.section(context).copyWith(color: color)),
        ),
        if (onMore != null)
          Material(
            color: context.pal.soft,
            shape: pill,
            child: InkWell(
              customBorder: pill,
              onTap: onMore,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Text(
                  more,
                  style: TextStyle(color: context.pal.accent, fontWeight: FontWeight.w700, fontSize: 12.5),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// Mini-courbe des cours.
class Sparkline extends StatelessWidget {
  final bool up;
  final int seed;
  final double width, height;
  final Color? color;
  final bool fill;
  const Sparkline({super.key, required this.up, this.seed = 1, this.width = 64, this.height = 24, this.color, this.fill = false});
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(width, height), painter: _Spark(color ?? (up ? context.pal.up : context.pal.down), up, seed, fill));
}

class _Spark extends CustomPainter {
  final Color c;
  final bool up, fill;
  final int seed;
  _Spark(this.c, this.up, this.seed, this.fill);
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
    if (fill) {
      final area = Path.from(path)
        ..lineTo(s.width, s.height)
        ..lineTo(0, s.height)
        ..close();
      canvas.drawPath(area, Paint()..color = c.withValues(alpha: .22));
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = c
        ..style = PaintingStyle.stroke
        ..strokeWidth = fill ? 3 : 2
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _Spark old) => old.c != c || old.seed != seed;
}

/// Bandeau des cours (dans l'en-tête bleu).
class Ticker extends StatelessWidget {
  final VoidCallback? onTap;
  const Ticker({super.key, this.onTap});
  @override
  Widget build(BuildContext context) {
    final q = context.app.repo.quotes.take(6).toList();
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 30,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: q.length,
          separatorBuilder: (_, _) => const SizedBox(width: 16),
          itemBuilder: (c, i) => Center(
            child: Text.rich(
              TextSpan(
                style: const TextStyle(fontSize: 12.5, color: Colors.white),
                children: [
                  TextSpan(
                    text: '${q[i].name} ',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: '${q[i].value} '),
                  TextSpan(
                    text: q[i].change,
                    style: TextStyle(color: q[i].up ? const Color(0xFF5FE3A1) : const Color(0xFFFF9A9A), fontWeight: FontWeight.w600),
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
    final bg = kind == 'abo' || kind == 'media' ? GE.blue : GE.blueDeep;
    final btn = Container(
      padding: EdgeInsets.symmetric(horizontal: big ? 16 : 12, vertical: big ? 9 : 7),
      decoration: const ShapeDecoration(color: Colors.white, shape: pill),
      child: Text(
        c.$3,
        style: TextStyle(fontWeight: FontWeight.w700, fontSize: big ? 14 : 12, color: GE.blue),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 6, bottom: 4),
            child: Text('Publicité', style: TS.meta(context).copyWith(fontSize: 11)),
          ),
          ClipRRect(
            borderRadius: rCard,
            child: Container(
              color: bg,
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.all(big ? 18 : 12),
                    child: big
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const GeSymbol(size: 38, ink: Colors.white),
                              const SizedBox(height: 10),
                              Text(
                                c.$1,
                                style: const TextStyle(fontFamily: GE.display, fontWeight: FontWeight.w800, fontSize: 22, color: Colors.white),
                              ),
                              const SizedBox(height: 6),
                              Text(c.$2, style: const TextStyle(color: Color(0xFFD5DDF5), fontSize: 14)),
                              const SizedBox(height: 14),
                              btn,
                            ],
                          )
                        : Row(
                            children: [
                              const GeSymbol(size: 28, ink: Colors.white),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  c.$1,
                                  style: const TextStyle(fontFamily: GE.display, fontWeight: FontWeight.w800, fontSize: 15, color: Colors.white),
                                ),
                              ),
                              btn,
                            ],
                          ),
                  ),
                  const FlagStripe(height: 4),
                ],
              ),
            ),
          ),
        ],
      ),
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
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
    builder: (c) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Partager l\'article', style: TS.section(c)),
            const SizedBox(height: 4),
            Text(a.title, style: TS.meta(c), maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 16),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                for (final s in targets)
                  _ShareTarget(
                    icon: SocialIcon(s.$1, size: 24, color: s.$1 == 'x' && c.isDark ? Colors.white : null),
                    label: s.$2,
                    onTap: () => launchUrl(Uri.parse(s.$3), mode: LaunchMode.externalApplication),
                  ),
                _ShareTarget(
                  icon: Icon(Icons.mail_outline, color: c.pal.ink),
                  label: 'E-mail',
                  onTap: () => launchUrl(Uri.parse('mailto:?subject=$t&body=$u')),
                ),
                _ShareTarget(
                  icon: Icon(Icons.link, color: c.pal.ink),
                  label: 'Copier',
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: url));
                    Navigator.pop(c);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lien copié')));
                  },
                ),
                _ShareTarget(
                  icon: Icon(Icons.ios_share, color: c.pal.ink),
                  label: 'Autres',
                  onTap: () => Share.share('${a.title}\n$url', subject: a.title),
                ),
              ],
            ),
          ],
        ),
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
    borderRadius: rSmall,
    child: SizedBox(
      width: 70,
      child: Column(
        children: [
          Container(
            width: 54,
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(borderRadius: rSmall, color: context.pal.soft),
            child: icon,
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    ),
  );
}

/// Bouton « S'abonner » : bleu (ou blanc sur fond bleu avec [onBlue]).
class SubscribeButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String label;
  final bool compact;
  final bool onBlue;
  const SubscribeButton({super.key, required this.onPressed, this.label = 'S\'abonner', this.compact = false, this.onBlue = false});
  @override
  Widget build(BuildContext context) => FilledButton(
    style: FilledButton.styleFrom(
      backgroundColor: onBlue ? Colors.white : GE.blue2,
      foregroundColor: onBlue ? GE.blue : Colors.white,
      minimumSize: compact ? const Size(0, 36) : const Size(48, 50),
      padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 22),
    ),
    onPressed: onPressed,
    child: Text(
      label,
      style: TextStyle(fontSize: compact ? 13 : 15, fontWeight: FontWeight.w700),
    ),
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
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GeCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final s in sections) ...[
                if (s.$1.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 6),
                    child: Text(s.$1, style: TS.title(context, 19)),
                  ),
                Text(s.$2, style: TS.excerpt(context, 15.5)),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        const MadeBy(),
      ],
    ),
  );
}

String get contactLine => '${AppConfig.contactEmail} · ${AppConfig.phone}';

/// Groupe de lignes dans une carte arrondie, séparées par un filet.
class CardGroup extends StatelessWidget {
  final List<Widget> children;
  const CardGroup(this.children, {super.key});
  @override
  Widget build(BuildContext context) => GeCard(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Column(
      children: [
        for (final (i, c) in children.indexed) ...[if (i > 0) Divider(indent: 16, endIndent: 16, color: context.pal.line), c],
      ],
    ),
  );
}

/// Pastille d'icône ronde (bleu clair).
class IconBubble extends StatelessWidget {
  final IconData icon;
  final Color? color;
  const IconBubble(this.icon, {super.key, this.color});
  @override
  Widget build(BuildContext context) => Container(
    width: 42,
    height: 42,
    decoration: BoxDecoration(color: color ?? context.pal.soft, shape: BoxShape.circle),
    child: Icon(icon, size: 21, color: color != null ? Colors.white : context.pal.accent),
  );
}

import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../data/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/brand.dart';
import '../widgets/common.dart';
import 'account_screen.dart';
import 'subscription_screen.dart';

/// Article : partage, signet, taille du texte, réservé aux abonnés, articles liés.
class ArticleScreen extends StatefulWidget {
  final int articleId;
  const ArticleScreen({super.key, required this.articleId});
  @override
  State<ArticleScreen> createState() => _ArticleScreenState();
}

class _ArticleScreenState extends State<ArticleScreen> {
  final sc = ScrollController();
  double progress = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.appRead.markRead(widget.articleId));
    sc.addListener(() {
      final m = sc.position.maxScrollExtent;
      final p = m <= 0 ? 0.0 : (sc.offset / m).clamp(0.0, 1.0);
      if ((p - progress).abs() > .01) setState(() => progress = p);
    });
  }

  @override
  void dispose() {
    sc.dispose();
    super.dispose();
  }

  void _textSize() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: context.pal.bg,
      builder: (c) => ListenableBuilder(
        listenable: context.appRead,
        builder: (c, _) {
          final app = context.appRead;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Taille du texte', style: TS.section(c)),
                  Row(
                    children: [
                      const Text('A', style: TextStyle(fontFamily: GE.serif, fontSize: 15)),
                      Expanded(
                        child: Slider(value: app.textScale, min: .85, max: 1.4, divisions: 11, label: '${(app.textScale * 100).round()} %', onChanged: app.setTextScale),
                      ),
                      const Text('A', style: TextStyle(fontFamily: GE.serif, fontSize: 26)),
                    ],
                  ),
                  Text('Le développement économique passe par une information fiable.', style: TS.body(c, app.textScale)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final a = app.repo.byId(widget.articleId)!;
    final locked = a.premium && !app.subscribed;
    final paras = locked ? a.body.take(1).toList() : a.body;
    final related = app.repo.related(a);
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      body: Stack(
        children: [
          ListView(
            controller: sc,
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              // Grande image d'ouverture
              SizedBox(
                height: 320 + top,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Illustration(a.image, url: a.imageUrl, height: 320 + top, alt: a.imageAlt),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x66000000), Color(0x00000000), Color(0x00000000)], stops: [0, .35, 1]),
                      ),
                    ),
                  ],
                ),
              ),
              // Feuille arrondie qui recouvre l'image
              Transform.translate(
                offset: const Offset(0, -28),
                child: Container(
                  decoration: BoxDecoration(
                    color: context.pal.bg,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (a.isPartner)
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(color: context.pal.soft, borderRadius: rSmall),
                          child: Text('Contenu partenaire, proposé par ${a.sponsor}. La rédaction de Guinée Eco n\'a pas participé à sa rédaction.', style: TS.meta(context)),
                        ),
                      Row(children: [if (a.premium) const PremiumBadge(), Tag(a.isPartner ? 'Partenaire' : app.repo.categoryName(a.category))]),
                      const SizedBox(height: 12),
                      Text(a.title, style: TS.headline(context, 29)),
                      const SizedBox(height: 12),
                      Text(a.excerpt, style: TS.excerpt(context, 17).copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 16),
                      GeCard(
                        padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: GE.blue2,
                              child: Text(
                                a.author.characters.first,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(a.author, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                                  Text('${a.dateLabel} · ${a.readingMinutes} min de lecture', style: TS.meta(context)),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Taille du texte',
                              icon: Icon(Icons.text_fields, color: context.pal.accent),
                              onPressed: _textSize,
                            ),
                          ],
                        ),
                      ),
                      if (a.imageAlt.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(a.imageAlt, style: TS.meta(context).copyWith(fontSize: 12)),
                        ),
                      const SizedBox(height: 18),
                      for (final (i, p) in paras.indexed) ...[
                        if (i == 0) _DropCap(p, scale: app.textScale) else Text(p, style: TS.body(context, app.textScale)),
                        const SizedBox(height: 16),
                        if (i == 1 && !locked) const AdSlot(unitId: AdsConfig.bannerArticle, kind: 'nl'),
                      ],
                      if (locked) _Paywall(a),
                      if (!locked) ...[
                        if (a.isPartner && a.sponsorUrl != null)
                          OutlinedButton.icon(onPressed: () => openLink(context, a.sponsorUrl!), icon: const Icon(Icons.open_in_new, size: 18), label: Text('Découvrir ${a.sponsor}')),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            Chip(
                              label: Text('# ${a.tag}'),
                              backgroundColor: context.pal.soft,
                              labelStyle: TextStyle(color: context.pal.accent, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                        _ShareBar(a),
                      ],
                      if (related.isNotEmpty) ...[const SectionTitle('À lire aussi'), ArticleList(related)],
                    ],
                  ),
                ),
              ),
            ],
          ),
          // Boutons ronds sur l'image
          Positioned(
            top: top + 8,
            left: 12,
            right: 12,
            child: Row(
              children: [
                _RoundBtn(icon: Icons.arrow_back, tooltip: 'Retour', onTap: () => Navigator.of(context).maybePop()),
                const Spacer(),
                _RoundBtn(child: BookmarkButton(a, color: GE.blue2, size: 21)),
                const SizedBox(width: 8),
                _RoundBtn(icon: Icons.ios_share, tooltip: 'Partager', onTap: () => showShareSheet(context, a)),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(value: progress, minHeight: 3, backgroundColor: Colors.transparent, color: GE.yellow),
          ),
        ],
      ),
    );
  }
}

class _RoundBtn extends StatelessWidget {
  final IconData? icon;
  final String? tooltip;
  final VoidCallback? onTap;
  final Widget? child;
  const _RoundBtn({this.icon, this.tooltip, this.onTap, this.child});
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    shape: const CircleBorder(),
    elevation: 2,
    child: SizedBox(
      width: 42,
      height: 42,
      child: child != null
          ? Center(child: child)
          : IconButton(
              tooltip: tooltip,
              onPressed: onTap,
              icon: Icon(icon, color: GE.blue2, size: 21),
            ),
    ),
  );
}

class _DropCap extends StatelessWidget {
  final String text;
  final double scale;
  const _DropCap(this.text, {required this.scale});
  @override
  Widget build(BuildContext context) {
    final st = TS.body(context, scale);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: text.characters.first,
            style: st.copyWith(fontSize: 46 * scale, fontWeight: FontWeight.w800, height: 1, color: context.pal.accent),
          ),
          TextSpan(text: text.characters.skip(1).toString(), style: st),
        ],
      ),
    );
  }
}

class _Paywall extends StatelessWidget {
  final Article a;
  const _Paywall(this.a);
  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return Column(
      children: [
        Container(
          height: 50,
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [context.pal.bg.withValues(alpha: 0), context.pal.bg]),
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
          decoration: BoxDecoration(color: context.isDark ? const Color(0xFF13244F) : GE.blue, borderRadius: rCard),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: .14), shape: BoxShape.circle),
                child: const Icon(Icons.lock_outline, size: 24, color: Colors.white),
              ),
              const SizedBox(height: 10),
              Text(
                'Cet article est réservé aux abonnés',
                style: TS.title(context, 21).copyWith(color: Colors.white),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Accédez à tous les articles, au journal du jour et aux données des marchés.',
                style: TextStyle(fontSize: 15, height: 1.4, color: Color(0xFFDCE3F7)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: SubscribeButton(onBlue: true, label: 'S\'abonner dès 1 € le premier mois', onPressed: () => push(context, const SubscriptionScreen())),
              ),
              if (!app.loggedIn)
                TextButton(
                  onPressed: () => push(context, const LoginScreen()),
                  child: const Text(
                    'Déjà abonné ? Se connecter',
                    style: TextStyle(color: Colors.white, decoration: TextDecoration.underline, decorationColor: Colors.white),
                  ),
                ),
              const SizedBox(height: 6),
              const FlagStripe(height: 3),
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _ShareBar extends StatelessWidget {
  final Article a;
  const _ShareBar(this.a);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: GeCard(
      padding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
      child: Row(
        children: [
          Expanded(child: Text('Partager', style: TS.section(context).copyWith(fontSize: 16))),
          for (final n in ['facebook', 'x', 'whatsapp', 'linkedin'])
            IconButton(
              tooltip: socialIcons[n]!.$3,
              onPressed: () => showShareSheet(context, a),
              icon: SocialIcon(n, size: 20, color: n == 'x' && context.isDark ? Colors.white : null),
            ),
          IconButton(tooltip: 'Plus', onPressed: () => showShareSheet(context, a), icon: const Icon(Icons.more_horiz)),
        ],
      ),
    ),
  );
}

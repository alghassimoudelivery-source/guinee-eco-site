import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import '../theme.dart';

/// Symbole (barres du drapeau et flèche), en vecteur.
String _symbol(String ink) =>
    '<polygon points="10,46 30,46 30,66 10,78" fill="#CE1126"/><polygon points="36,29 56,29 56,50.4 36,62.4" fill="#FCD116"/><polygon points="62,11 82,11 82,34.8 62,46.8" fill="#009460"/><polyline points="6,90 34,73.2 42,80 80,51.5" fill="none" stroke="$ink" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/><polygon points="95,40 75,44.5 86,58" fill="$ink"/>';

/// Logo actuel du site (blanc), prévu pour être posé sur le bleu Guinée Eco.
/// [badge] l'entoure d'un fond bleu arrondi quand il est posé sur un fond clair.
class GeLogo extends StatelessWidget {
  final double height;
  final bool badge;
  const GeLogo({super.key, this.height = 30, this.badge = false});
  @override
  Widget build(BuildContext context) {
    final img = Image.asset('assets/brand/logo-blanc.png', height: height, semanticLabel: 'Guinée Eco', filterQuality: FilterQuality.medium);
    if (!badge) return img;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: height * .45, vertical: height * .32),
      decoration: BoxDecoration(color: GE.blue, borderRadius: BorderRadius.circular(height * .4)),
      child: img,
    );
  }
}

/// Liseré rouge, jaune, vert.
class FlagStripe extends StatelessWidget {
  final double height;
  const FlagStripe({super.key, this.height = 3});
  @override
  Widget build(BuildContext context) => Container(
    height: height,
    decoration: const BoxDecoration(gradient: GE.flag),
  );
}

class GeSymbol extends StatelessWidget {
  final double size;
  final Color ink;
  const GeSymbol({super.key, this.size = 48, this.ink = GE.ink});
  @override
  Widget build(BuildContext context) {
    final hex = '#${(ink.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    return SvgPicture.string('<svg viewBox="0 0 100 100" xmlns="http://www.w3.org/2000/svg">${_symbol(hex)}</svg>', width: size, height: size);
  }
}

/// Illustrations des articles (les mêmes que la préversion, aucune photo réelle).
class Illustration extends StatelessWidget {
  final String kind;
  final String? url;
  final double? height;
  final double aspect;
  final String alt;
  const Illustration(this.kind, {super.key, this.url, this.height, this.aspect = 3 / 2, this.alt = ''});
  @override
  Widget build(BuildContext context) {
    final img = url != null ? Image.network(url!, fit: BoxFit.cover, semanticLabel: alt, errorBuilder: (_, _, _) => _svg()) : _svg();
    final child = ClipRect(child: SizedBox.expand(child: img));
    return Semantics(
      image: true,
      label: alt,
      child: height != null ? SizedBox(height: height, width: double.infinity, child: child) : AspectRatio(aspectRatio: aspect, child: child),
    );
  }

  Widget _svg() => SvgPicture.asset(
    'assets/illustrations/$kind.svg',
    fit: BoxFit.cover,
    placeholderBuilder: (_) => Container(color: const Color(0xFFE8E8E8)),
  );
}

/// Icônes des réseaux sociaux (mêmes tracés que le site).
const socialIcons = <String, (int, String, String)>{
  'facebook': (0xFF1877F2, 'M14 8h3V4h-3c-2.8 0-4.5 1.8-4.5 4.6V11H7v4h2.5v8h4v-8h3l.5-4h-3.5V8.8c0-.5.3-.8.5-.8z', 'Facebook'),
  'x': (0xFF000000, 'M17.8 3h3.1l-6.8 7.8L22 21h-6.2l-4.9-6.4L5.3 21H2.2l7.3-8.3L2 3h6.4l4.4 5.8zm-1.1 16.2h1.7L7.4 4.7H5.6z', 'X'),
  'tiktok': (
    0xFF111111,
    'M16.5 3c.3 2.2 1.6 3.7 3.8 3.9v3.3c-1.4.1-2.6-.3-3.8-1.1v6.4c0 3.3-2.4 5.7-5.6 5.7S5.3 18.8 5.3 15.6c0-3.4 2.8-5.9 6.4-5.5v3.4c-1.6-.4-3 .7-3 2.1 0 1.3 1 2.3 2.3 2.3 1.4 0 2.3-1 2.3-2.6V3z',
    'TikTok',
  ),
  'instagram': (
    0xFFD62976,
    'M7.5 2h9A5.5 5.5 0 0 1 22 7.5v9a5.5 5.5 0 0 1-5.5 5.5h-9A5.5 5.5 0 0 1 2 16.5v-9A5.5 5.5 0 0 1 7.5 2zm0 2A3.5 3.5 0 0 0 4 7.5v9A3.5 3.5 0 0 0 7.5 20h9a3.5 3.5 0 0 0 3.5-3.5v-9A3.5 3.5 0 0 0 16.5 4zM12 7a5 5 0 1 1 0 10 5 5 0 0 1 0-10zm0 2a3 3 0 1 0 0 6 3 3 0 0 0 0-6zm5.3-3.3a1.2 1.2 0 1 1 0 2.4 1.2 1.2 0 0 1 0-2.4z',
    'Instagram',
  ),
  'youtube': (
    0xFFFF0000,
    'M22 8.2c-.2-1.6-1-2.7-2.6-2.9C17 5 12 5 12 5s-5 0-7.4.3C3 5.5 2.2 6.6 2 8.2 1.8 9.5 1.8 12 1.8 12s0 2.5.2 3.8c.2 1.6 1 2.7 2.6 2.9C7 19 12 19 12 19s5 0 7.4-.3c1.6-.2 2.4-1.3 2.6-2.9.2-1.3.2-3.8.2-3.8s0-2.5-.2-3.8zM10 15V9l5.2 3z',
    'YouTube',
  ),
  'linkedin': (
    0xFF0A66C2,
    'M4.5 3a2 2 0 1 1 0 4 2 2 0 0 1 0-4zM3 8.5h3V21H3zM9 8.5h2.9v1.7c.5-.9 1.7-1.9 3.5-1.9 3.6 0 4.3 2.3 4.3 5.4V21h-3v-6.5c0-1.6 0-3.5-2.2-3.5s-2.5 1.7-2.5 3.4V21H9z',
    'LinkedIn',
  ),
  'whatsapp': (
    0xFF25D366,
    'M12 2a10 10 0 0 0-8.6 15l-1.4 5 5.1-1.3A10 10 0 1 0 12 2zm0 18.2c-1.5 0-3-.4-4.3-1.2l-.3-.2-3 .8.8-2.9-.2-.3A8.2 8.2 0 1 1 12 20.2zm4.5-6.1c-.2-.1-1.5-.7-1.7-.8-.2-.1-.4-.1-.6.1l-.8 1c-.1.2-.3.2-.5.1a6.7 6.7 0 0 1-3.3-2.9c-.3-.4.2-.4.7-1.3.1-.2 0-.3 0-.4l-.8-1.8c-.2-.5-.4-.4-.6-.4h-.5a1 1 0 0 0-.7.3 3 3 0 0 0-.9 2.2 5.2 5.2 0 0 0 1.1 2.7 11.7 11.7 0 0 0 4.5 4c1.7.7 2.3.8 3.2.6.5-.1 1.5-.6 1.7-1.2.2-.6.2-1.1.2-1.2-.1-.1-.3-.2-.5-.3z',
    'WhatsApp',
  ),
  'telegram': (
    0xFF229ED9,
    'M21.9 4.3l-3.2 15.1c-.2 1.1-.9 1.3-1.8.8l-4.9-3.6-2.4 2.3c-.3.3-.5.5-1 .5l.3-5 9.2-8.3c.4-.4-.1-.6-.6-.2L6.1 13.1 1.3 11.6c-1-.3-1.1-1 .2-1.5L20.5 2.8c.9-.3 1.7.2 1.4 1.5z',
    'Telegram',
  ),
};

class SocialIcon extends StatelessWidget {
  final String network;
  final double size;
  final Color? color;
  const SocialIcon(this.network, {super.key, this.size = 20, this.color});
  @override
  Widget build(BuildContext context) {
    final d = socialIcons[network]!;
    final c = color ?? Color(d.$1);
    final hex = '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    return SvgPicture.string('<svg viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg"><path fill="$hex" d="${d.$2}"/></svg>', width: size, height: size);
  }
}

/// Boutons des comptes officiels de Guinée Eco (liens dans AppConfig.social).
class SocialRow extends StatelessWidget {
  final bool mono;
  const SocialRow({super.key, this.mono = false});
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final k in AppConfig.social.keys)
          Tooltip(
            message: AppConfig.social[k]!.isEmpty ? '${socialIcons[k]!.$3} (lien à compléter)' : socialIcons[k]!.$3,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => openLink(context, AppConfig.social[k]!, label: socialIcons[k]!.$3),
              child: Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(shape: BoxShape.circle, color: context.pal.card),
                child: SocialIcon(k, size: 19, color: mono || (k == 'x' || k == 'tiktok') && context.isDark ? context.pal.ink : null),
              ),
            ),
          ),
      ],
    );
  }
}

Future<void> openLink(BuildContext context, String url, {String? label}) async {
  if (url.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${label ?? 'Ce lien'} : lien à compléter par Guinée Eco')));
    return;
  }
  await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
}

/// Mention obligatoire « Application réalisée par ConforDev ».
class MadeBy extends StatelessWidget {
  const MadeBy({super.key});
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => openLink(context, AppConfig.madeByUrl),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text.rich(
          TextSpan(
            style: TS.meta(context),
            children: [
              const TextSpan(text: 'Application réalisée par '),
              TextSpan(
                text: AppConfig.madeBy,
                style: TextStyle(color: context.pal.accent, fontWeight: FontWeight.w700, decoration: TextDecoration.underline),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../data/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/brand.dart';
import '../widgets/common.dart';

/// Direct : fil horodaté (LiveBlog), du plus récent au plus ancien.
class LiveScreen extends StatefulWidget {
  const LiveScreen({super.key});
  @override
  State<LiveScreen> createState() => _LiveScreenState();
}

class _LiveScreenState extends State<LiveScreen> with SingleTickerProviderStateMixin {
  late final pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat(reverse: true);

  @override
  void dispose() {
    pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.app.repo;
    final lead = repo.byId(repo.home.lead)!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Direct'),
        actions: [IconButton(tooltip: 'Partager', icon: const Icon(Icons.share_outlined), onPressed: () => showShareSheet(context, lead))],
      ),
      body: RefreshIndicator(
        color: context.pal.accent,
        onRefresh: () => Future.delayed(const Duration(milliseconds: 700)),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 30),
          children: [
            Row(
              children: [
                FadeTransition(
                  opacity: pulse,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(color: GE.red, shape: BoxShape.circle),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'EN DIRECT',
                  style: TextStyle(color: GE.red, fontWeight: FontWeight.w700, letterSpacing: .6),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(repo.liveTitle, style: TS.headline(context, 27)),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: rCard,
              child: Illustration(lead.image, alt: lead.imageAlt),
            ),
            const SizedBox(height: 18),
            for (final (i, e) in repo.live.indexed) _Entry(e, first: i == 0, last: i == repo.live.length - 1),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: () => openArticle(context, lead), child: const Text('Lire notre article de synthèse')),
          ],
        ),
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  final LiveEntry e;
  final bool first, last;
  const _Entry(this.e, {required this.first, required this.last});
  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 22,
          child: Column(
            children: [
              Container(
                width: 12,
                height: 12,
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: first ? GE.red : context.pal.bg,
                  border: Border.all(color: GE.red, width: 2),
                ),
              ),
              if (!last) Expanded(child: Container(width: 2, color: context.pal.line)),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.time,
                  style: const TextStyle(color: GE.red, fontWeight: FontWeight.w700, fontSize: 15),
                ),
                const SizedBox(height: 4),
                Text(e.text, style: TS.body(context, .95)),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

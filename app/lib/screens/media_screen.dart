import 'dart:async';

import 'package:flutter/material.dart';

import '../data/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/brand.dart';
import '../widgets/common.dart';

/// Podcasts et vidéos, avec lecteur audio intégré.
class MediaScreen extends StatefulWidget {
  final int initialTab;
  const MediaScreen({super.key, this.initialTab = 0});
  @override
  State<MediaScreen> createState() => _MediaScreenState();
}

class _MediaScreenState extends State<MediaScreen> {
  Podcast? playing;
  bool paused = false;
  double pos = 0;
  Timer? t;

  // Vidéos de démonstration (à remplacer par la chaîne YouTube de Guinée Eco).
  static const videos = [
    (1, 'Simandou : trois minutes pour comprendre le chantier du siècle', '3:12'),
    (5, 'Taux directeur : ce que la décision de la BCRG change pour vous', '4:40'),
    (7, 'Cajou : reportage dans les plantations de Boké', '6:05'),
    (23, 'Fintech : rencontre avec les fondateurs du paiement mobile', '5:18'),
  ];

  void play(Podcast p) {
    t?.cancel();
    setState(() {
      playing = p;
      paused = false;
      pos = 0;
    });
    // EMPLACEMENT AUDIO : brancher le fichier du podcast (paquet just_audio) ; ici la lecture est simulée.
    t = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (!paused && mounted) setState(() => pos = (pos + .004).clamp(0, 1));
    });
  }

  @override
  void dispose() {
    t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.app.repo;
    return DefaultTabController(
      length: 2,
      initialIndex: widget.initialTab,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Podcasts et vidéos'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Podcasts', height: 44),
              Tab(text: 'Vidéos', height: 44),
            ],
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: TabBarView(
                children: [
                  ListView(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                    children: [
                      for (final p in repo.podcasts)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: GeCard(
                            padding: const EdgeInsets.all(10),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: rSmall,
                                  child: SizedBox(width: 84, child: Illustration(p.article.image, aspect: 1)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Podcast · ${p.duration}', style: TS.kicker(context).copyWith(fontSize: 12)),
                                      const SizedBox(height: 3),
                                      Text(p.article.title, style: TS.title(context, 15.5), maxLines: 3, overflow: TextOverflow.ellipsis),
                                    ],
                                  ),
                                ),
                                IconButton.filled(
                                  tooltip: 'Écouter',
                                  style: IconButton.styleFrom(backgroundColor: GE.blue2, foregroundColor: Colors.white),
                                  icon: Icon(playing == p && !paused ? Icons.pause : Icons.play_arrow),
                                  onPressed: () => playing == p ? setState(() => paused = !paused) : play(p),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                  ListView(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                    children: [
                      for (final v in videos)
                        if (repo.byId(v.$1) != null)
                          InkWell(
                            onTap: () => openLink(context, '', label: 'La chaîne YouTube'),
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      ClipRRect(
                                        borderRadius: rCard,
                                        child: Illustration(repo.byId(v.$1)!.image, aspect: 16 / 9),
                                      ),
                                      Container(
                                        width: 58,
                                        height: 58,
                                        decoration: const BoxDecoration(color: Color(0xCC000000), shape: BoxShape.circle),
                                        child: const Icon(Icons.play_arrow, color: Colors.white, size: 36),
                                      ),
                                      Positioned(
                                        right: 8,
                                        bottom: 8,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(color: const Color(0xCC000000), borderRadius: BorderRadius.circular(20)),
                                          child: Text(
                                            v.$3,
                                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(v.$2, style: TS.title(context, 17)),
                                ],
                              ),
                            ),
                          ),
                    ],
                  ),
                ],
              ),
            ),
            if (playing != null)
              Container(
                color: context.isDark ? const Color(0xFF13244F) : GE.blue,
                padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          const GeSymbol(size: 30, ink: Colors.white),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              playing!.article.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                            ),
                          ),
                          IconButton(tooltip: 'Reculer de 15 s', color: Colors.white, icon: const Icon(Icons.replay_10), onPressed: () => setState(() => pos = (pos - .02).clamp(0, 1))),
                          IconButton(
                            tooltip: paused ? 'Lecture' : 'Pause',
                            color: GE.yellow,
                            iconSize: 32,
                            icon: Icon(paused ? Icons.play_circle_fill : Icons.pause_circle_filled),
                            onPressed: () => setState(() => paused = !paused),
                          ),
                          IconButton(
                            tooltip: 'Fermer',
                            color: Colors.white,
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              t?.cancel();
                              setState(() => playing = null);
                            },
                          ),
                        ],
                      ),
                      LinearProgressIndicator(value: pos, color: GE.yellow, backgroundColor: Colors.white24, minHeight: 3),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

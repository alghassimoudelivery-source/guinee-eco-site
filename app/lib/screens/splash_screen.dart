import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/brand.dart';

/// Écran de démarrage : les trois barres du drapeau montent, puis le logo apparaît.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))..forward();

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bars = [GE.red, GE.yellow, GE.flagGreen];
    return Scaffold(
      backgroundColor: context.isDark ? GE.blueDeep : GE.blue,
      body: Center(
        child: AnimatedBuilder(
          animation: c,
          builder: (context, _) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 90,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < 3; i++)
                      Container(
                        width: 22,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: (34.0 + i * 24) * Curves.easeOutBack.transform(Interval(i * .15, .45 + i * .15).transform(c.value)),
                        decoration: BoxDecoration(color: bars[i], borderRadius: BorderRadius.circular(6)),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              Opacity(opacity: const Interval(.6, 1).transform(c.value), child: const GeLogo(height: 58)),
              const SizedBox(height: 14),
              Opacity(
                opacity: const Interval(.75, 1).transform(c.value),
                child: Text(
                  'L\'actualité économique de la Guinée',
                  style: const TextStyle(fontFamily: GE.sans, fontSize: 15, color: Color(0xFFDCE3F7)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

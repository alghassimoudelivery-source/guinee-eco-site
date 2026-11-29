import 'package:flutter/material.dart';

import '../data/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'home_screen.dart';

/// Marchés : cours par familles, mini-graphiques, détail et convertisseur GNF.
class MarketsScreen extends StatelessWidget {
  const MarketsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final quotes = context.app.repo.quotes;
    const groups = ['Tous', 'Devises', 'Matières premières', 'Bourses'];
    return DefaultTabController(
      length: groups.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Marchés'),
          bottom: TabBar(isScrollable: true, tabs: [for (final g in groups) Tab(text: g, height: 44)]),
          shape: const Border(),
        ),
        body: TabBarView(children: [
          for (final g in groups)
            ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
              for (final (i, q) in quotes.indexed)
                if (g == 'Tous' || q.group == g) _QuoteRow(q, i),
              if (g == 'Tous' || g == 'Devises') ...[const SizedBox(height: 22), const Converter()],
              const AdSlot(kind: 'media', format: '320×50'),
              const SectionTitle('Analyses'),
              ArticleList(context.app.repo.byCategory('finance-marches')),
              TextButton(onPressed: () => push(context, const CategoryPage(slug: 'finance-marches')), child: Text('Toute la rubrique Finance - Marchés ›', style: TextStyle(color: context.pal.accent, fontWeight: FontWeight.w700))),
              const SizedBox(height: 10),
              Text('Cours indicatifs de démonstration. Source et mise à jour à brancher (API de cours).', style: TS.meta(context)),
            ]),
        ]),
      ),
    );
  }
}

class _QuoteRow extends StatelessWidget {
  final Quote q;
  final int i;
  const _QuoteRow(this.q, this.i);
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () => push(context, QuoteDetail(q: q, seed: i)),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: context.pal.line))),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(q.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)), Text(q.group, style: TS.meta(context))])),
            Sparkline(up: q.up, seed: i + 3, width: 70),
            const SizedBox(width: 12),
            SizedBox(
              width: 112,
              child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(q.value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, fontFeatures: [FontFeature.tabularFigures()])),
                Text(q.change, style: TextStyle(color: q.up ? context.pal.up : context.pal.down, fontSize: 13, fontWeight: FontWeight.w600)),
              ]),
            ),
          ]),
        ),
      );
}

class QuoteDetail extends StatefulWidget {
  final Quote q;
  final int seed;
  const QuoteDetail({super.key, required this.q, required this.seed});
  @override
  State<QuoteDetail> createState() => _QuoteDetailState();
}

class _QuoteDetailState extends State<QuoteDetail> {
  int period = 2;
  static const periods = ['1J', '1S', '1M', '1A', '5A'];
  @override
  Widget build(BuildContext context) {
    final q = widget.q;
    return Scaffold(
      appBar: AppBar(title: Text(q.name)),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Text(q.value, style: const TextStyle(fontFamily: GE.serif, fontWeight: FontWeight.w800, fontSize: 40)),
        Text('${q.change} aujourd\'hui', style: TextStyle(color: q.up ? context.pal.up : context.pal.down, fontWeight: FontWeight.w700, fontSize: 15)),
        const SizedBox(height: 18),
        SizedBox(height: 200, child: LayoutBuilder(builder: (c, b) => Sparkline(up: q.up, seed: widget.seed * 5 + period, width: b.maxWidth, height: 200))),
        const SizedBox(height: 14),
        Row(children: [
          for (final (i, p) in periods.indexed)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(label: Text(p), selected: period == i, showCheckmark: false, shape: const RoundedRectangleBorder(), selectedColor: context.pal.ink, labelStyle: TextStyle(color: period == i ? context.pal.bg : context.pal.ink, fontWeight: FontWeight.w700), onSelected: (_) => setState(() => period = i)),
            ),
        ]),
        const SizedBox(height: 22),
        Text('Graphique de démonstration : les historiques seront fournis par la source de cours retenue.', style: TS.meta(context)),
      ]),
    );
  }
}

/// Convertisseur de devises (taux de la préversion).
class Converter extends StatefulWidget {
  const Converter({super.key});
  @override
  State<Converter> createState() => _ConverterState();
}

class _ConverterState extends State<Converter> {
  final ctrl = TextEditingController(text: '100');
  String from = 'USD', to = 'GNF';

  String fmt(double v) {
    final s = v >= 100 ? v.round().toString() : v.toStringAsFixed(2).replaceAll('.', ',');
    final parts = s.split(',');
    final buf = StringBuffer();
    final digits = parts[0];
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buf.write(' ');
      buf.write(digits[i]);
    }
    return parts.length > 1 ? '$buf,${parts[1]}' : buf.toString();
  }

  @override
  Widget build(BuildContext context) {
    final rates = context.app.repo.rates;
    final amount = double.tryParse(ctrl.text.replaceAll(' ', '').replaceAll(',', '.')) ?? 0;
    final result = amount * rates[from]! / rates[to]!;
    DropdownButton<String> dd(String v, ValueChanged<String> f) => DropdownButton(value: v, underline: const SizedBox(), items: [for (final k in rates.keys) DropdownMenuItem(value: k, child: Text(k, style: const TextStyle(fontWeight: FontWeight.w700)))], onChanged: (x) => setState(() => f(x!)));
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(border: Border.all(color: context.pal.ink)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Convertisseur de devises', style: TS.section(context).copyWith(fontSize: 16)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: TextField(controller: ctrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Montant'), onChanged: (_) => setState(() {}))),
          const SizedBox(width: 10),
          dd(from, (x) => from = x),
          IconButton(tooltip: 'Inverser', icon: const Icon(Icons.swap_horiz), onPressed: () => setState(() {
            final f = from;
            from = to;
            to = f;
          })),
          dd(to, (x) => to = x),
        ]),
        const SizedBox(height: 12),
        Text('${fmt(amount)} $from =', style: TS.meta(context).copyWith(fontSize: 14)),
        Text('${fmt(result)} $to', style: TextStyle(fontFamily: GE.serif, fontWeight: FontWeight.w800, fontSize: 30, color: context.pal.accent)),
      ]),
    );
  }
}

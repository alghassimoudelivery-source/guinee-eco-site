import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import 'models.dart';

/// Couche de données : les écrans ne parlent qu'à [NewsRepository].
/// Deux sources interchangeables : JSON local (démo) et API REST WordPress.
abstract class NewsRepository {
  Future<void> load();
  List<Article> get articles;
  List<Category> get categories;
  List<Quote> get quotes;
  Map<String, double> get rates;
  String get liveTitle;
  List<LiveEntry> get live;
  HomeLayout get home;
  List<Podcast> get podcasts;

  Article? byId(int id) {
    for (final a in articles) {
      if (a.id == id) return a;
    }
    return null;
  }

  List<Article> byCategory(String slug) => articles.where((a) => a.category == slug).toList();

  String categoryName(String slug) {
    for (final c in categories) {
      if (c.slug == slug) return c.name;
    }
    return slug;
  }

  /// Fil « En continu » : du plus récent au plus ancien.
  List<Article> get latest {
    final l = [...articles]..sort((a, b) => (b.date ?? DateTime(2000)).compareTo(a.date ?? DateTime(2000)));
    return l;
  }

  List<Article> search(String q, {String? category}) {
    final n = _norm(q);
    return latest.where((a) {
      if (category != null && a.category != category) return false;
      if (n.isEmpty) return true;
      return _norm('${a.title} ${a.excerpt} ${a.kicker} ${a.tag} ${a.body.join(' ')}').contains(n);
    }).toList();
  }

  List<Article> related(Article a) => latest.where((x) => x.id != a.id && (x.category == a.category || x.tag == a.tag)).take(4).toList();

  static String _norm(String s) {
    const from = 'àâäáãçéèêëíìîïñóòôöõúùûüÿœ';
    const to = 'aaaaaceeeeiiiinooooouuuuyo';
    final b = StringBuffer();
    for (final ch in s.toLowerCase().split('')) {
      final i = from.indexOf(ch);
      b.write(i >= 0 ? to[i] : ch);
    }
    return b.toString().trim();
  }
}

class LocalJsonRepository extends NewsRepository {
  @override
  late List<Article> articles;
  @override
  late List<Category> categories;
  @override
  late List<Quote> quotes;
  @override
  late Map<String, double> rates;
  @override
  late String liveTitle;
  @override
  late List<LiveEntry> live;
  @override
  late HomeLayout home;
  @override
  late List<Podcast> podcasts;

  Future<dynamic> _json(String f) async => jsonDecode(await rootBundle.loadString('assets/data/$f'));

  @override
  Future<void> load() async {
    articles = ((await _json('articles.json')) as List).map((e) => Article.fromJson(e as Map<String, dynamic>)).toList();
    categories = ((await _json('categories.json')) as List).map((e) => Category.fromJson(e as Map<String, dynamic>)).toList();
    final m = await _json('markets.json') as Map<String, dynamic>;
    quotes = (m['quotes'] as List).map((e) => Quote.fromJson(e as Map<String, dynamic>)).toList();
    rates = (m['rates'] as Map<String, dynamic>).map((k, v) => MapEntry(k, (v as num).toDouble()));
    final l = await _json('live.json') as Map<String, dynamic>;
    liveTitle = l['title'] as String;
    live = (l['entries'] as List).map((e) => LiveEntry(e['time'] as String, e['text'] as String)).toList();
    final h = await _json('home.json') as Map<String, dynamic>;
    List<int> ids(String k) => (h[k] as List).cast<int>();
    home = HomeLayout(lead: h['lead'] as int, selection: ids('selection'), mines: ids('mines'), ideas: ids('ideas'), popular: ids('popular'));
    podcasts = [
      for (final p in h['podcasts'] as List)
        if (byId(p['articleId'] as int) != null) Podcast(byId(p['articleId'] as int)!, p['duration'] as String),
    ];
  }
}

/// Source WordPress (guinee-eco.com) : /wp-json/wp/v2/posts?_embed et /categories.
/// Les cours, le direct et la mise en page de l'accueil restent en JSON local
/// tant que le site ne les expose pas par l'API.
class WordPressRepository extends LocalJsonRepository {
  final String base;
  WordPressRepository([this.base = AppConfig.wordpressUrl]);

  @override
  Future<void> load() async {
    await super.load(); // valeurs par défaut (cours, direct)
    try {
      final cats = await _get('/wp-json/wp/v2/categories?per_page=100&_fields=id,slug,name') as List;
      final catById = {for (final c in cats) c['id'] as int: c};
      categories = cats.map((c) => Category(c['slug'] as String, _txt(c['name'] as String))).toList();
      final posts = await _get('/wp-json/wp/v2/posts?per_page=40&_embed=wp:featuredmedia,author') as List;
      articles = posts.map((p) {
        final catIds = (p['categories'] as List).cast<int>();
        final cat = catIds.isNotEmpty ? catById[catIds.first] : null;
        final emb = p['_embedded'] as Map<String, dynamic>? ?? {};
        final media = (emb['wp:featuredmedia'] as List?)?.firstOrNull as Map<String, dynamic>?;
        final author = (emb['author'] as List?)?.firstOrNull as Map<String, dynamic>?;
        final date = DateTime.tryParse(p['date'] as String);
        final html = (p['content']['rendered'] as String);
        return Article(
          id: p['id'] as int,
          slug: p['slug'] as String,
          link: p['link'] as String?,
          category: (cat?['slug'] ?? 'economie') as String,
          kicker: _txt((cat?['name'] ?? 'Économie') as String),
          title: _txt(p['title']['rendered'] as String),
          excerpt: _txt(p['excerpt']['rendered'] as String),
          image: 'chart',
          imageUrl: media?['source_url'] as String?,
          imageAlt: (media?['alt_text'] ?? '') as String,
          date: date,
          dateLabel: date == null ? '' : _label(date),
          author: (author?['name'] ?? 'La rédaction') as String,
          tag: _txt((cat?['name'] ?? '') as String),
          // EMPLACEMENT : adapter selon l'extension d'abonnement du site (méta « premium »).
          premium: (p['meta'] is Map && (p['meta'] as Map)['premium'] == true),
          body: RegExp(r'<p[^>]*>(.*?)</p>', dotAll: true).allMatches(html).map((m) => _txt(m.group(1)!)).where((s) => s.isNotEmpty).toList(),
        );
      }).toList();
      if (articles.isNotEmpty) {
        home = HomeLayout(
          lead: articles.first.id,
          selection: articles.skip(1).take(5).map((a) => a.id).toList(),
          mines: byCategory('mines').take(5).map((a) => a.id).toList(),
          ideas: byCategory('idees').take(2).map((a) => a.id).toList(),
          popular: articles.skip(6).take(5).map((a) => a.id).toList(),
        );
        podcasts = [];
      }
    } catch (_) {
      // Hors ligne ou API indisponible : on garde les données locales.
    }
  }

  Future<dynamic> _get(String path) async {
    final r = await http.get(Uri.parse('$base$path')).timeout(const Duration(seconds: 12));
    if (r.statusCode != 200) throw Exception('HTTP ${r.statusCode}');
    return jsonDecode(utf8.decode(r.bodyBytes));
  }

  static String _txt(String html) => html
      .replaceAll(RegExp(r'<[^>]+>'), '')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&#8217;', '’')
      .replaceAll('&#8211;', '–')
      .replaceAll('&rsquo;', '’')
      .replaceAll('&amp;', '&')
      .replaceAll('&laquo;', '«')
      .replaceAll('&raquo;', '»')
      .replaceAll('&#8230;', '…')
      .replaceAll('[&hellip;]', '…')
      .trim();

  static String _label(DateTime d) {
    const m = ['janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin', 'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.'];
    return '${d.day} ${m[d.month - 1]} ${d.year} à ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }
}

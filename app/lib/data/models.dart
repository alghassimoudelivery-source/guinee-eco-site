class Article {
  final int id;
  final String slug, category, kicker, title, excerpt, image, imageAlt, dateLabel, author, tag;
  final String? imageUrl, sponsor, sponsorUrl, link;
  final DateTime? date;
  final bool premium;
  final List<String> body;

  const Article({
    required this.id,
    required this.slug,
    required this.category,
    required this.kicker,
    required this.title,
    required this.excerpt,
    required this.image,
    this.imageUrl,
    this.imageAlt = '',
    required this.dateLabel,
    this.date,
    required this.author,
    required this.tag,
    this.premium = false,
    this.sponsor,
    this.sponsorUrl,
    this.link,
    required this.body,
  });

  factory Article.fromJson(Map<String, dynamic> j) => Article(
        id: j['id'] as int,
        slug: j['slug'] as String,
        category: j['category'] as String,
        kicker: j['kicker'] as String,
        title: j['title'] as String,
        excerpt: j['excerpt'] as String,
        image: j['image'] as String,
        imageAlt: (j['imageAlt'] ?? '') as String,
        dateLabel: j['dateLabel'] as String,
        date: j['date'] == null ? null : DateTime.tryParse(j['date'] as String),
        author: j['author'] as String,
        tag: j['tag'] as String,
        premium: (j['premium'] ?? false) as bool,
        sponsor: j['sponsor'] as String?,
        sponsorUrl: j['sponsorUrl'] as String?,
        body: (j['body'] as List).cast<String>(),
      );

  /// Adresse publique de l'article (format WordPress /AAAA/MM/JJ/slug/).
  String get url {
    if (link != null) return link!;
    final d = date ?? DateTime(2026, 11, 26);
    String two(int n) => n.toString().padLeft(2, '0');
    return 'https://guinee-eco.com/${d.year}/${two(d.month)}/${two(d.day)}/$slug/';
  }

  int get readingMinutes {
    final words = body.fold<int>(0, (s, p) => s + p.split(' ').length) + excerpt.split(' ').length;
    return (words / 200).ceil().clamp(2, 30);
  }

  bool get isPartner => sponsor != null;
}

class Category {
  final String slug, name;
  const Category(this.slug, this.name);
  factory Category.fromJson(Map<String, dynamic> j) => Category(j['slug'] as String, j['name'] as String);
}

class Quote {
  final String name, value, change;
  final bool up;
  final double? raw;
  const Quote(this.name, this.value, this.change, this.up, this.raw);
  factory Quote.fromJson(Map<String, dynamic> j) => Quote(j['name'] as String, j['value'] as String, j['change'] as String, j['up'] as bool, (j['raw'] as num?)?.toDouble());

  String get group {
    if (name.contains('/GNF')) return 'Devises';
    if (name.contains('BRVM')) return 'Bourses';
    return 'Matières premières';
  }
}

class LiveEntry {
  final String time, text;
  const LiveEntry(this.time, this.text);
}

class Podcast {
  final Article article;
  final String duration;
  const Podcast(this.article, this.duration);
}

class HomeLayout {
  final int lead;
  final List<int> selection, mines, ideas, popular;
  const HomeLayout({required this.lead, required this.selection, required this.mines, required this.ideas, required this.popular});
}

import 'package:flutter_test/flutter_test.dart';
import 'package:guinee_eco/data/repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Les données de démonstration se chargent', () async {
    final repo = LocalJsonRepository();
    await repo.load();
    expect(repo.articles.length, greaterThan(30));
    expect(repo.categories.length, 16);
    expect(repo.byId(repo.home.lead), isNotNull);
    expect(repo.search('bauxite'), isNotEmpty);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:narxoz_store/providers/favorites_provider.dart';
import 'package:narxoz_store/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('toggle добавляет и убирает id', () {
    final f = FavoritesProvider();
    f.toggle('a');
    expect(f.isFavorite('a'), isTrue);
    f.toggle('a');
    expect(f.isFavorite('a'), isFalse);
  });

  test('избранное восстанавливается из prefs', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final first = FavoritesProvider(storage: StorageService(prefs));
    first.toggle('nx001');
    first.toggle('nx002');
    await Future<void>.delayed(Duration.zero);

    final second = FavoritesProvider(storage: StorageService(prefs));
    expect(second.ids, {'nx001', 'nx002'});
  });
}

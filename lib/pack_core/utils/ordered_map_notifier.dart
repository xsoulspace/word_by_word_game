import 'package:flutter/material.dart';
import 'package:word_by_word_game/pack_core/utils/ordered_map.dart';

class OrderedMapNotifier<K, V> extends ImmutableOrderedMap<K, V>
    with ChangeNotifier {
  OrderedMapNotifier({required super.toKey});
  @override
  @mustCallSuper
  void upsert(K key, V value, {bool putFirst = true}) {
    super.upsert(key, value, putFirst: putFirst);
    notifyListeners();
  }

  @override
  @mustCallSuper
  void remove(K key) {
    super.remove(key);
    notifyListeners();
  }

  @override
  @mustCallSuper
  void clear() {
    super.clear();
    notifyListeners();
  }
}

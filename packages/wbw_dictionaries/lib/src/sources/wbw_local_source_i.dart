import 'package:sembast/sembast.dart';
import 'package:wbw_locale/wbw_locale.dart';

typedef WordMeaningRequestTuple = ({UiLanguage language, String word});
typedef WordMeaningTuple = ({String word, String meaning});
typedef WordMeaningLanguageTuple = ({UiLanguage language, String meaning});

extension WordMeaningTupleExt on WordMeaningRequestTuple {
  String get _dbKey => '${language.code}:$word';
}

abstract base class WbwDictionaryLocalSourceBase {
  static const _path = 'dic_storage.db';
  DatabaseFactory get dbFactory;
  Database? _db;
  StoreRef<String, Map<String, Object?>> get _store => StoreRef.main();
  bool _isInitialized = false;
  bool get _isNotInitialized => !_isInitialized;
  Future<void> setupDb() async {
    if (_isInitialized) return;
    _isInitialized = true;
    _db = await dbFactory.openDatabase(_path);
  }

  Future<void> deleteDb() async {
    await dispose();
    await dbFactory.deleteDatabase(_path);
  }

  Future<void> cleanup() => dbFactory.deleteDatabase(_path);
  Future<void> dispose() async => _db?.close();
  Database get _eDb {
    if (_db == null) throw Exception('db not initialized');
    return _db!;
  }

  Future<void> writeWordsList<T>({
    required UiLanguage language,
    required List<T> data,
    required WordMeaningTuple? Function(T) converter,
  }) async {
    if (_isNotInitialized) return;
    return _eDb.transaction(
      // ignore: avoid_function_literals_in_foreach_calls
      (txn) async {
        final futures = <Future>{};
        for (final row in data) {
          final tuple = converter(row);
          if (tuple == null) return;
          final future = _store
              .record(_getRecordKeyByMeaning(language, tuple))
              .put(txn, {
                'language': language.code,
                'word': tuple.word,
                'meaning': tuple.meaning,
              });
          futures.add(future);
        }
        await Future.wait(futures);
      },
    );
  }

  Future<void> writeWordsStream<T>({
    required UiLanguage language,
    required Stream<T> Function() callback,
    required WordMeaningTuple? Function(T) converter,
  }) async {
    if (_isNotInitialized) return;
    return _eDb.transaction(
      (txn) async => callback().forEach((e) async {
        final tuple = converter(e);
        if (tuple == null) return;
        await _store.record(_getRecordKeyByMeaning(language, tuple)).put(txn, {
          'language': language.code,
          'word': tuple.word,
          'meaning': tuple.meaning,
        });
      }),
    );
  }

  String _getRecordKeyByMeaning(
    UiLanguage language,
    WordMeaningTuple tuple,
  ) => '${language.code}:${tuple.word}';

  Future<void> writeWord(
    WordMeaningRequestTuple tuple, {
    required String meaning,
  }) async {
    if (_isNotInitialized) return;
    await _store.record(tuple._dbKey).put(_eDb, {
      'language': tuple.language,
      'word': tuple.word,
      'meaning': meaning,
    });
  }

  Future<String> getWordMeaning(WordMeaningRequestTuple tuple) async {
    if (_isNotInitialized) return '';
    final record = await _store.record(tuple._dbKey).get(_eDb);
    final meaning = record?['meaning'];
    final m = meaning == null || meaning is! String ? '' : meaning;
    if (m.isEmpty) return m;
    return m;
  }

  Future<int> getDictionaryLength() => _store.query().count(_eDb);

  /// returns valid or not
  Future<bool> checkWord(WordMeaningRequestTuple tuple) async {
    if (_isNotInitialized) return false;
    final record = await _store.record(tuple._dbKey).get(_eDb);
    return record != null;
  }
}

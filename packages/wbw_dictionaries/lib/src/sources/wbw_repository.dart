import 'package:wbw_core/wbw_core.dart';

import 'wbw_local_source.dart';
import 'wbw_local_source_i.dart';
import 'wbw_remote_source.dart';

class WbwDictionaryRepository {
  WbwDictionaryRepository({
    required this.remote,
    required this.onlineStatusService,
    required this.isAllowedToUseRemote,
    WbwDictionaryLocalSource? local,
  }) : local = local ?? WbwDictionaryLocalSource();
  final WbwDictionaryLocalSource local;
  final WbwDictionaryRemoteSource remote;
  final OnlineStatusService onlineStatusService;
  final bool isAllowedToUseRemote;

  Future<String> getWordMeaning(
    WordMeaningRequestTuple tuple, {
    required bool isLocalAllowed,
  }) async {
    if (isAllowedToUseRemote) {
      final result = await onlineStatusService.onRequest(
        () => remote.getWordMeaning(tuple),
        negativeResponse: Future.value(''),
      );

      if (result.isNotEmpty) return result;
    }
    return local.getWordMeaning(tuple);
  }

  Future<bool> checkWord(
    WordMeaningRequestTuple tuple, {
    required bool isLocalAllowed,
  }) async {
    if (isAllowedToUseRemote) {
      final result = await onlineStatusService.onRequest(
        () => remote.checkWord(tuple),
        negativeResponse: Future.value(false),
      );

      if (result) return true;
    }
    return local.checkWord(tuple);
  }
}

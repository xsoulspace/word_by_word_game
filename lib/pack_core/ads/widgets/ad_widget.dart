import 'package:provider/provider.dart';
import 'package:wbw_ui_kit/wbw_ui_kit.dart';
import 'package:word_by_word_game/envs.dart';
import 'package:word_by_word_game/pack_core/ads/models/models.dart';
import 'package:word_by_word_game/pack_core/ads/states/ad_manager.dart';

abstract class AdWidget extends StatelessWidget {
  const AdWidget({required super.key});
  String getAdUnitId(
    AdPermissions permissions,
    WidthFormFactor screenWidth,
  );
  bool isAdAllowed(AdPermissions permissions);
  Widget builder(BuildContext context, String adUnitId);
  Widget debugBuilder(BuildContext context);
  @override
  Widget build(BuildContext context) {
    final adManager = context.read<AdManager>();
    final permissions = adManager.permissions;
    if (permissions.adsNotAllowed) return const SizedBox();
    if (!isAdAllowed(permissions)) return const SizedBox();

    final screenWidth = UiPersistentFormFactors.of(context).width;
    if (Envs.isDebugAds) {
      return debugBuilder(context);
    }
    final adUnitId = getAdUnitId(permissions, screenWidth);
    if (adUnitId.isEmpty) return const SizedBox();

    return builder(context, adUnitId);
  }
}

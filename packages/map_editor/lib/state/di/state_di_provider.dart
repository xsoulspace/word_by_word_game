import 'package:flame/cache.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:life_hooks/life_hooks.dart';
import 'package:map_editor/logic/logic.dart';
import 'package:map_editor/state/state.dart';
import 'package:map_editor/ui/renderer/resources_loader.dart';
import 'package:provider/provider.dart';
import 'package:wbw_locale/wbw_locale.dart';
import 'package:xsoulspace_foundation/xsoulspace_foundation.dart';

class EditorStateInitializer implements StateInitializer {
  @override
  Future<void> onLoad(BuildContext context) async {
    final read = context.read;
    await read<EditorDrawerCubit>().loadInitialData();
    await read<MapEditorCubit>().load();
  }
}

class StateDiProvider extends StatelessWidget {
  const StateDiProvider({required this.builder, super.key});
  final WidgetBuilder builder;
  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider<LocalDbI>(create: (c) => PrefsDb()),
      Provider(create: EditorMechanicsCollection.v1),
      Provider(create: (context) => Locales.fallback),
    ],
    builder: (context, child) => MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => WorldBloc(read: context.read)),
        BlocProvider(
          create: (context) => EditorDrawerCubit(
            resourcesLoader: ResourcesLoader(
              tilesetAssets: AssetsCache(prefix: 'assets/images/'),
            ),
            dto: DrawerCubitDto.use(context: context),
          ),
        ),
        BlocProvider(
          create: (context) =>
              MapEditorCubit(dto: MapEditorCubitDto.use(context)),
        ),
      ],
      child: Builder(builder: builder),
    ),
  );
}

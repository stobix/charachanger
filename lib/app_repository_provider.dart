import 'package:charachanger/cubits/groupings_cubit.dart';
import 'package:charachanger/cubits/tab_cubit.dart';
import 'package:charachanger/model/groupings.dart';
import 'package:charachanger/model/layout.dart';
import 'package:charachanger/repos/libraries_repo.dart';
import 'package:charachanger/repos/native_interop_repo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:charachanger/repos/layout_repository.dart';
import 'package:charachanger/repos/coordinator_repository.dart';
import 'package:charachanger/repos/tabs_repo.dart';

import 'cubits/layout_cubit.dart';
import 'repos/group_by_repository.dart';
import 'cubits/group_by_cubit.dart';

class AppRepositoryProvider extends StatelessWidget {
  final Widget child;

  const AppRepositoryProvider({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (ctx) => LibrariesRepo()),
        RepositoryProvider(create: (ctx) => NativeInteropRepo()..pollForLayoutChange()),
        RepositoryProvider(create: (ctx) => LayoutRepository(initialLayout: layouts.first, interopRepo: ctx.read<NativeInteropRepo>())),
        RepositoryProvider(create: (ctx) => GroupByRepository(groupings.entries.first.value)),
        RepositoryProvider(create: (ctx) => TabsRepo()),
        RepositoryProvider(
          lazy: false,
          create: (ctx) => CoordinatorRepository(
            groupingsRepo: ctx.read<LibrariesRepo>(),
            layoutRepo: ctx.read<LayoutRepository>(),
            groupingRepo: ctx.read<GroupByRepository>(),
            tabsRepo: ctx.read<TabsRepo>(),
          ),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => GroupingsCubit(
              tabsRepo: context.read<TabsRepo>(),
              repo: context.read<LibrariesRepo>(),
            ),
          ),
          BlocProvider(
            create: (context) => TabSelectionCubit(
              tabsRepo: context.read<TabsRepo>()),
          ),
          BlocProvider(
            create: (context) => LayoutCubit(
              layoutRepository: context.read<LayoutRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => GroupByCubit(
              context.read<GroupByRepository>(),
            ),
          ),
        ],
        child: child,
      ),
    );
  }
}

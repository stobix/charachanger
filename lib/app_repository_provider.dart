import 'package:charachanger/cubits/groupings_cubit.dart';
import 'package:charachanger/cubits/tab_cubit.dart';
import 'package:charachanger/model/groupings.dart';
import 'package:charachanger/model/layout.dart';
import 'package:charachanger/repos/groupings_repo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AppRepositoryProvider extends StatelessWidget {
  final Widget child;

  const AppRepositoryProvider({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (ctx) => GroupingsRepo()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => GroupingsCubit(
              grouping: byChords,
              layout: layouts.first,
              repo: context.read<GroupingsRepo>(),
            ),
          ),
          BlocProvider(
            create: (context) => TabCubit(
              groupingsRepo: context.read<GroupingsRepo>()),
          ),
        ],
        child: child,
      ),
    );
  }
}

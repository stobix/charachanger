import 'package:charachanger/cubits/groupings_cubit.dart';
import 'package:charachanger/cubits/groupings_repo.dart';
import 'package:charachanger/cubits/tab_cubit.dart';
import 'package:charachanger/ui/button_menu.dart';
import 'package:charachanger/ui/chord_libraries_bar.dart';
import 'package:charachanger/ui/chord_view.dart';
import 'package:charachanger/ui/tab_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'model/groupings.dart';
import 'model/layout.dart';

void main() {
  runApp(const CharaChanger());
}

class CharaChanger extends StatelessWidget {
  const CharaChanger({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (ctx) => GroupingsRepo())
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
            create: (context) => TabCubit(groupingsRepo: context.read<GroupingsRepo>()),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'CharaChanger',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.dark),
            useMaterial3: true,
          ),
          home: const CharaChangerScreen(title: 'CharaChanger'),
        ),
      ),
    );
  }
}

class CharaChangerScreen extends StatefulWidget {
  const CharaChangerScreen({super.key, required this.title});
  final String title;

  @override
  State<CharaChangerScreen> createState() => _CharaChangerScreenState();
}

class _CharaChangerScreenState extends State<CharaChangerScreen> with TickerProviderStateMixin {
  bool isCtrlPressed = false;

  @override
  void initState() {
    super.initState();
    RawKeyboard.instance.addListener(_handleKeyEvent);
  }

  @override
  void dispose() {
    RawKeyboard.instance.removeListener(_handleKeyEvent);
    super.dispose();
  }

  void _handleKeyEvent(RawKeyEvent event) {
    setState(() {
      isCtrlPressed = event.isControlPressed;
    });
  }

  @override
  Widget build(BuildContext context) {
    return RawKeyboardListener(
      focusNode: FocusNode(),
      onKey: _handleKeyEvent,
      child: BlocBuilder<GroupingsCubit, GroupingsState>(
        builder: (context, state) {
          return BlocBuilder<TabCubit, TabState>(builder: (context, tabstate) {
            var tablen = switch (state) {
              NoChords() => 0,
              HasGrouping() => state.chordTabs.length,
            };
            var index = switch (tablen) {
              0 => 0,
              _ => tabstate.selectedIndex,
            };
            print("len: $tablen");
            final tabcontroller = TabController(
              initialIndex: index,
              length: tablen,
              vsync: this,
            );

            return Scaffold(
              appBar: AppBar(
                backgroundColor: Theme.of(context).colorScheme.inversePrimary,
                title: Text(widget.title),
                actions: [ButtonMenu()],
              ),
              body: Column(
                children: [
                  buildChordsBody(tabcontroller), 
                  ChordLibrariesBar(
                    shouldCopy: isCtrlPressed,
                  )
                ],
              ),
            );
          });
        },
      ),
    );
  }

  Widget buildChordsBody(TabController tabcontroller) {
    return Flexible(
      flex: 10,
      child: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          BlocBuilder<GroupingsCubit, GroupingsState>(
            builder: (context, state) => BlocBuilder<TabCubit, TabState>(
              builder: (context, tabState) => SliverAppBar(
                pinned: true,
                floating: true,
                expandedHeight: kToolbarHeight,
                bottom: switch (state) {
                  NoChords() => null,
                  HasGrouping() => TabBar(
                    controller: tabcontroller,
                    isScrollable: true,
                    tabs: [
                      ...tabState.tabs.map((tab) => TabHeader(layout: state.layout, cs: tab.tab)),
                    ],
                    onTap: (index) {
                      context.read<TabCubit>().selectTab(index);
                    },
                  ),
                },
              ),
            ),
          )
        ],
        body: BlocBuilder<GroupingsCubit, GroupingsState>(
          builder: (context, state) => buildChordsView(state, tabcontroller),
        ),
      ),
    );
  }

  Widget buildChordsView(GroupingsState state, TabController tabcontroller) {
    return switch (state) {
      NoChords() => Container(),
      HasGrouping(:var chordTabs) => TabBarView(
        controller: tabcontroller,
        children: [
          ...chordTabs.map((group) => LayoutBuilder(
            builder: (context, constraints) {
              return Container(
                constraints: BoxConstraints(maxHeight: constraints.maxHeight),
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 8.0, // Space between tiles
                    runSpacing: 8.0, // Space between rows
                    children: [
                      for (var chordSpec in group.chordSpecs)
                        Container(
                          child: Draggable(
                            data: chordSpec,
                            feedback: ChordView(spec: chordSpec, layout: state.layout),
                            childWhenDragging: isCtrlPressed
                                ? ChordView(spec: chordSpec, layout: state.layout)
                                : Opacity(
                                    opacity: 0.5,
                                    child: ChordView(spec: chordSpec, layout: state.layout),
                                  ),
                            child: ChordView(
                              spec: chordSpec, layout: state.layout,
                            ),
                          ),
                        )
                    ],
                  ),
                ),
              );
            },
          ))
        ],
      ),
    };
  }
}

extension Trans on int {
  String get asChar => String.fromCharCode(this);
}



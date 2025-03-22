import 'package:charachanger/cubits/groupings_cubit.dart';
import 'package:charachanger/cubits/groupings_repo.dart';
import 'package:charachanger/cubits/tab_cubit.dart';
import 'package:charachanger/ui/button_menu.dart';
import 'package:charachanger/ui/chord_libraries_bar.dart';
import 'package:charachanger/ui/chord_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'model/groupings.dart';
import 'model/layout.dart';
import 'widgets/tabbed_scrollable_widget.dart';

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
            create: (context) => TabCubit(
              groupingsRepo: context.read<GroupingsRepo>()),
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
    // ignore: deprecated_member_use
    RawKeyboard.instance.addListener(_handleKeyEvent);
  }

  @override
  void dispose() {
    // ignore: deprecated_member_use
    RawKeyboard.instance.removeListener(_handleKeyEvent);
    super.dispose();
  }

  // ignore: deprecated_member_use
  void _handleKeyEvent(RawKeyEvent event) {
    setState(() {
      // ignore: deprecated_member_use
      isCtrlPressed = event.isControlPressed;
    });
  }

  @override
  Widget build(BuildContext context) {
    // ignore: deprecated_member_use
    return RawKeyboardListener(
      focusNode: FocusNode(),
      onKey: _handleKeyEvent,
      child: BlocBuilder<GroupingsCubit, GroupingsState>(
        builder: (context, state) {
          return BlocBuilder<TabCubit, TabState>(
            builder: (context, tabstate) {
              final List<TabData> tabs = switch (state) {
                NoChords() => [],
                HasGrouping(:var chordTabs) => chordTabs.map((group) {
                  return TabData(
                    title: group.tabString,
                    content: LayoutBuilder(
                      builder: (context, constraints) {
                        return Container(
                          constraints: BoxConstraints(maxHeight: constraints.maxHeight),
                          child: SingleChildScrollView(
                            child: Wrap(
                              spacing: 8.0,
                              runSpacing: 8.0,
                              children: [
                                for (var chordSpec in group.chordSpecs)
                                  Container(
                                    child: Draggable(
                                      data: [chordSpec],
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
                    ),
                  );
                }).toList(),
              };

              return Scaffold(
                appBar: AppBar(
                  backgroundColor: Theme.of(context).colorScheme.inversePrimary,
                  title: Text(widget.title),
                  actions: [ButtonMenu()],
                ),
                body: Column(
                  children: [
                    if (tabs.isNotEmpty)
                      Expanded(
                        flex: 9,
                        child: TabbedScrollableWidget(tabs: tabs, key: ValueKey(tabs),),
                      )
                    else
                    Expanded(
                      flex: 9,
                      child:  Center(child: Text("No Chords"))
                    )
                      ,
                    ChordLibrariesBar(
                      shouldCopy: isCtrlPressed,
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

extension Trans on int {
  String get asChar => String.fromCharCode(this);
}



import 'package:charachanger/app_repository_provider.dart';
import 'package:charachanger/cubits/groupings_cubit.dart';
import 'package:charachanger/cubits/layout_cubit.dart';
import 'package:charachanger/cubits/tab_cubit.dart';
import 'package:charachanger/ui/button_menu.dart';
import 'package:charachanger/ui/chord_libraries_bar.dart';
import 'package:charachanger/ui/chord_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'model/layout.dart';
import 'ui/widgets/tabbed_scrollable_widget.dart';

void main() {
  runApp(const CharaChanger());
}

class CharaChanger extends StatelessWidget {
  const CharaChanger({super.key});

  @override
  Widget build(BuildContext context) {
    return AppRepositoryProvider(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'CharaChanger',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.dark),
          useMaterial3: true,
        ),
        home: const CharaChangerScreen(title: 'CharaChanger'),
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
          return BlocBuilder<TabSelectionCubit, TabSelectionState>(
            builder: (context, tabstate) {
              final List<TabData> tabs = switch (state) {
                NoChords() => [],
                HasGrouping(:var chordTabs) => chordTabs.map((tab) {
                  return TabData(
                    title: tab.tabHeader,
                    content: LayoutBuilder(
                      builder: (context, constraints) {
                        return Container(
                          constraints: BoxConstraints(maxHeight: constraints.maxHeight),
                          child: SingleChildScrollView(
                            child: Wrap(
                              spacing: 8.0,
                              runSpacing: 8.0,
                              children: [
                                for (var chordSpec in tab.chordSpecs)
                                BlocBuilder<LayoutCubit, Layout>(builder: (context, layout) =>
                                  Container(
                                    child: Draggable(
                                      data: [chordSpec],
                                      feedback: ChordView(spec: chordSpec, layout: layout),
                                      childWhenDragging: isCtrlPressed
                                          ? ChordView(spec: chordSpec, layout: layout)
                                          : Opacity(
                                              opacity: 0.5,
                                              child: ChordView(spec: chordSpec, layout: layout),
                                            ),
                                      child: ChordView(
                                        spec: chordSpec, layout: layout,
                                      ),
                                    ),
                                  )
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



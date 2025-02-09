import 'package:charachanger/cubits/groupings_cubit.dart';
import 'package:charachanger/cubits/groupings_repo.dart';
import 'package:charachanger/ui/button_menu.dart';
import 'package:charachanger/ui/tab_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dynamic_libraries/chord_spec.dart';
import 'model/groupings.dart';
import 'ui/char_button.dart';
import 'model/layout.dart';
import 'model/classification.dart';

void main() {
  runApp(const CharaChanger());
}

class CharaChanger extends StatelessWidget {
  const CharaChanger({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (ctx)=>GroupingsRepo())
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
          ],
          child:MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'CharaChanger',
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.dark),
              useMaterial3: true,
            ),
            home: const CharaChangerScreen(title: 'CharaChanger'),
          )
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
  late bool d;
  @override
  void initState() {
    super.initState();
    d = false;
  }


  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GroupingsCubit, GroupingsState>(
      listener: (prev, next ) {
        setState(() {});
      },
      builder: (context, state) {
        var tablen = switch(state){
          NoChords() => 0,
          HasGrouping() => state.chordTabs.length,
        };
        print("len: $tablen");
        final tabcontroller = TabController(
          length: tablen,
          vsync: this,
        );
        return Scaffold(
            appBar: AppBar(
              backgroundColor: Theme.of(context).colorScheme.inversePrimary,
              title: Text(widget.title),
              actions: [
                ButtonMenu()
              ],
            ),
            body: Column(
              children: [
                buildChordsBody(tabcontroller),
                buildChordGroupsView()
              ],
            )
        );
      },
    );
  }


  Widget buildChordsBody(TabController tabcontroller) {
    return Flexible(
      flex: 10,
      child: NestedScrollView(
        headerSliverBuilder: (_,__) => [
          BlocBuilder<GroupingsCubit,GroupingsState>(
              builder: (context, state) =>
                  SliverAppBar(
                      pinned: true,
                      floating: true,
                      expandedHeight: kToolbarHeight,
                      bottom:
                      switch(state){
                        NoChords() => null,
                        HasGrouping() => TabBar(
                            controller: tabcontroller,
                            isScrollable: true,
                            tabs: [
                              ...?state.chordTabs?.map((group) => TabHeader(layout: state.layout, cs: group.tab)),
                            ]
                        ),
                      }
                  )
          )
        ],
        body:BlocBuilder<GroupingsCubit,GroupingsState>(
            builder: (context, state) =>
                buildChordsView(state, tabcontroller)
        ),
      ),
    );
  }
  Widget buildChordsView(GroupingsState state, TabController tabcontroller) {
    return switch(state){
      NoChords() => Container(),
      HasGrouping(:var currentGroup, :var chordTabs) =>
          TabBarView(
            controller: tabcontroller,
            children: [
              ...chordTabs.map((group) =>
                  LayoutBuilder(
                    builder: (context, constraints) {
                      // var roms = 7;
                      var cols = 3;
                      // final itemHeight = constraints.maxHeight/roms;
                      final itemHeight = 35;
                      final itemWidth = constraints.maxWidth/cols;
                      return Container(
                        constraints: BoxConstraints(
                            maxHeight: constraints.maxHeight
                        ),
                        child: GridView.count(
                          key: ValueKey(group),
                          shrinkWrap: true,
                          crossAxisCount: cols,
                          childAspectRatio: itemWidth/itemHeight,
                          children: [
                            for(var chordSpec in group.chordSpecs)
                              Container(
                                // color: isGroup?Colors.orange: isGrouped ? Colors.deepPurple: null,
                                child: buildChord(chordSpec, state.layout),
                              )
                          ],
                        ),
                      );
                    },
                  )
              )
            ],
          )
    };
  }

  Widget buildChord(ChordSpec spec, Layout layout){
    var card =
    Card(
      child: Row(
          children: [
            Row(
                children: [
                  for(var (j,c) in spec.chord.indexed)
                    CharButton(
                        layout: layout,
                        c: c,
                        charToKey: (char)=> setState(() => spec.chord[j] = layout.keycodeFor(char)),
                        keyToChar: (key)=> setState(() => spec.chord[j] = layout.characterFor(key))
                    ),
                ]),
            const Icon(Icons.arrow_right_alt),
            Row(children: [
              for(var (j,c) in spec.output.indexed)
                CharButton(layout: layout,
                    c: c,
                    charToKey: (char)=> setState(() => spec.output[j] = layout.keycodeFor(char)),
                    keyToChar: (key)=> setState(() => spec.output[j] = layout.characterFor(key))
                ),
            ]),
          ]),
    );

    return Draggable(
      data: spec,
      feedback: card,
      child: card ,
    );
  }

  Widget buildChordGroupsView() {
    return
      Flexible(
        flex: 1,
        child:
        BlocBuilder<GroupingsCubit,GroupingsState>(
            builder: (context, state) =>
            switch(state){
              NoChords() => Container(),
              HasGrouping(:var libraryNames) => Row(children: [
                ...libraryNames.map((group)=>
                    DragTarget<ChordSpec>(
                      onWillAcceptWithDetails: (details) {
                        return switch(details.data){
                          // No subgroups for now.
                          ChordSpecGroup() => false,
                          ChordSpecGroupMember(:var groupTag) => groupTag != group.hash,
                          ChordSpecBase() => true
                        };
                      },
                      onAcceptWithDetails: (details) {
                        context.read<GroupingsRepo>().setGroup(details.data, group.hash);
                      } ,
                      builder: (context, candidate, rejected) => ActionChip.elevated(
                        label: Row(
                            children: [
                              for(var (j,c) in group.name.indexed)
                                CharButton(layout: state.layout, c: c,
                                  charToKey: (char)=> context.read<GroupingsRepo>().selectLibrary(group.hash),
                                  keyToChar: (key)=> context.read<GroupingsRepo>().selectLibrary(group.hash),
                                ),
                            ]),
                        onPressed: () => context.read<GroupingsRepo>().selectLibrary(group.hash),
                      ),
                    ),
                ),
                ActionChip.elevated(
                  label: Text("None"),
                  onPressed: () => context.read<GroupingsRepo>().selectLibrary(null),
                )
              ],
              )
            }
        ),

      );
  }
}

extension Trans on int {
  String get asChar => String.fromCharCode(this);
}

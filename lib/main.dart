import 'package:charachanger/cubits/groupings_cubit.dart';
import 'package:charachanger/ui/button_menu.dart';
import 'package:charachanger/ui/tab_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
    return MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => GroupingsCubit(
              grouping: byChords,
              layout: layouts.first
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
    return BlocBuilder<GroupingsCubit, GroupingsState>(
  builder: (context, state) {
    final tabcontroller = TabController(
      length: switch(state){
        NoGrouping() => 0,
        HasGrouping() => state.chordTabs.length,
      },
      vsync: this,
    );
    return Scaffold(
        appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          title: Text(widget.title),
          actions: [
            BlocBuilder<GroupingsCubit,GroupingsState>(
              builder: (context, state) => ButtonMenu(
                file: switch(state){
                  NoGrouping() => null,
                  HasGrouping() => state.file,
                },
                groupings: groupings,
                layouts: layouts,
                grouping: state.grouping,
                selectedLayout: state.layout,
                onGroupingChanged: (g)=> setState(() {
                  context.read<GroupingsCubit>().setGrouping(g);
                }),
                onLayoutChanged: (l)=> setState(() {
                  context.read<GroupingsCubit>().setLayeut(l);
                }),
                onFileSelected: (newFile) => setState(() {
                  context.read<GroupingsCubit>().gotFile(newFile);
                }),
                inputToCharacters: (input)=> setState(() {
                  for(var (i,(:chord, :output)) in input.indexed) {
                    input[i] = (output:output, chord:[...chord.map((c) =>
                    switch(c){
                      Character c => switch(state.layout.keycodeFor(c)){
                        InvalidKeycode() => c,
                        Keycode k => k,
                      },
                      var other => other,
                    })]);
                  }
                }),
                inputToKeycodes: (input)=> setState(() {
                  for(var (i,(:chord, :output)) in input.indexed) {
                    input[i] = (output:output, chord:[...chord.map((c) =>
                    switch(c){
                      Keycode k => switch(state.layout.characterFor(k)){
                        UnmappedCharacter() => k,
                        Character c => c,
                      },
                      var other => other,
                    })]);
                  }
                }),
                outputToCharacters: (input)=> setState(() {
                  for(var (i,(:chord, :output)) in input.indexed) {
                    input[i] = (chord:chord, output:[...output.map((c) =>
                    switch(c){
                      Keycode k => switch(state.layout.characterFor(k)){
                        UnmappedCharacter() => k,
                        Character c => c,
                      },
                      var other => other,
                    })]);
                  }
                }),
                outputToKeycodes: (input)=> setState(() {
                  for(var (i,(:chord, :output)) in input.indexed) {
                    input[i] = (chord:chord, output:[...output.map((c) =>
                    switch(c){
                      Character c => switch(state.layout.keycodeFor(c)){
                        InvalidKeycode() => c,
                        Keycode k => k,
                      },
                      var other => other,
                    })]);
                  }
                }),
              ),
            ),
          ],
        ),
        body: NestedScrollView(
            headerSliverBuilder: (_,__) => [
              BlocBuilder<GroupingsCubit,GroupingsState>(
                  builder: (context, state) =>
                      SliverAppBar(
                pinned: true,
                floating: true,
                expandedHeight: kToolbarHeight,
                bottom:
                    switch(state){
                      NoGrouping() => null,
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
                switch(state){
                  NoGrouping() => Container(),
                  HasGrouping() =>
                    TabBarView(
                      controller: tabcontroller,
                      children: [
                        ...state.chordTabs.map((group) =>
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
                                      for(var (:chord, :output) in group.spec)
                                        Row(
                                            children: [
                                              Row(
                                                  children: [
                                                    for(var (j,c) in chord.indexed)
                                                      CharButton(layout: state.layout, c: c, charToKey: (char)=> setState(() => chord[j] = state.layout.keycodeFor(char)), keyToChar: (key)=> setState(() => chord[j] = state.layout.characterFor(key))),
                                                  ]),
                                              const Icon(Icons.arrow_right_alt),
                                              Row(children: [
                                                for(var (j,c) in output.indexed)
                                                  CharButton(layout: state.layout, c: c, charToKey: (char)=> setState(() => output[j] =state. layout.keycodeFor(char)), keyToChar: (key)=> setState(() => output[j] = state.layout.characterFor(key))),
                                              ]),
                                            ])
                                    ],
                                  ),
                                );
                              },
                            )
                        )
                      ],
                    )
                }
            ),
        )
    );
  },
);
  }
}

extension Trans on int {
  String get asChar => String.fromCharCode(this);
}

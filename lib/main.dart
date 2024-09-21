import 'package:charachanger/ui/button_menu.dart';
import 'package:charachanger/ui/tab_header.dart';
import 'package:flutter/material.dart';
import 'package:collection/collection.dart';
import 'model/groupings.dart';
import 'ui/char_button.dart';
import 'model/layout.dart';
import 'model/backup_file.dart';
import 'model/classification.dart';
import 'typedefs.dart';

void main() {
  runApp(const CharaChanger());
}

class CharaChanger extends StatelessWidget {
  const CharaChanger({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CharaChanger',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.dark),
        useMaterial3: true,
      ),
      home: const CharaChangerScreen(title: 'CharaChanger'),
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
  BackupFile? file;
  List<ChordTab>? chordTabs;
  late TabController tabcontroller;
  late Layout layout;
  late bool d;
  @override
  void initState() {
    super.initState();
    tabcontroller = TabController(
      length: 0,
      vsync: this,
    );
    layout = layouts[1];
    d = false;
  }


  void changeGrouping(){
    var chordGroups = file?.chordList?.groupListsBy((c) => grouping(c,layout)).entries.sortedBy((e) => e.key).toList();
    file?.chordList?.map((c) => byChords(c, layout));
    chordTabs = chordGroups?.fold((acc: <ChordTab>[],curr: null as ChordTab?),(acct,b) {
          var (:acc, :curr) = acct;
          return switch(curr){
            (spec: var prevSpec, tab: var prevTab) when prevTab.length > 10 || b.value.length > 10 =>
            (
              acc:[...acc,(tab: prevTab, spec: prevSpec)],
              curr: (tab: [b.key],spec: b.value)
            ),
            (spec: var prevSpec, tab: var prevTab)  =>
            (
              acc:acc,
              curr: (tab: [...prevTab,b.key],spec: [...prevSpec,...b.value])
            ),
            null =>
            (
              acc: acc,
              curr: (tab: [b.key], spec: b.value)
            ),
          };
        }).acc;
    tabcontroller.dispose();
    tabcontroller = TabController(
      length: chordGroups?.length ?? 0,
      vsync: this,
    );
  }

  late Classification Function(ChordSpec c, Layout layout) grouping = byChords;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          title: Text(widget.title),
          actions: [
            ButtonMenu(
              file: file,
              grouping: grouping,
              groupings: groupings,
              layouts: layouts,
              selectedLayout: layout,
              onGroupingChanged: (g)=> setState(() {
                grouping = g;
                changeGrouping();
              }),
              onLayoutChanged: (l)=> setState(() {
                layout = l;
                changeGrouping();
              }),
              onFileSelected: (newFile) => setState(() {
                file = newFile;
                changeGrouping();
              }),
              inputToCharacters: (input)=> setState(() {
                for(var (i,(:chord, :output)) in input.indexed) {
                  input[i] = (output:output, chord:[...chord.map((c) =>
                  switch(c){
                    Character c => switch(layout.keycodeFor(c)){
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
                    Keycode k => switch(layout.characterFor(k)){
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
                    Keycode k => switch(layout.characterFor(k)){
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
                    Character c => switch(layout.keycodeFor(c)){
                      InvalidKeycode() => c,
                      Keycode k => k,
                    },
                    var other => other,
                  })]);
                }
              }),
            ),
          ],
        ),
        body: NestedScrollView(
            headerSliverBuilder: (_,__) => [
              SliverAppBar(
                pinned: true,
                floating: true,
                expandedHeight: kToolbarHeight,
                bottom: TabBar(
                    controller: tabcontroller,
                    isScrollable: true,
                    tabs: [
                      ...?chordTabs?.map((group) => TabHeader(layout: layout, cs: group.tab)),
                    ]
                ),
              )
            ],
            body: TabBarView(
              controller: tabcontroller,
              children: [
                ...?chordTabs?.map((group) =>
                    SingleChildScrollView(
                      child: Column(
                        children: [
                          for(var (:chord, :output) in group.spec)
                            Row(children: [
                              Row(children: [
                                for(var (j,c) in chord.indexed)
                                  CharButton(layout: layout, c: c, charToKey: (char)=> setState(() => chord[j] = layout.keycodeFor(char)), keyToChar: (key)=> setState(() => chord[j] = layout.characterFor(key))),
                              ]),
                              const Icon(Icons.arrow_right_alt),
                              Row(children: [
                                for(var (j,c) in output.indexed)
                                  CharButton(layout: layout, c: c, charToKey: (char)=> setState(() => output[j] = layout.keycodeFor(char)), keyToChar: (key)=> setState(() => output[j] = layout.characterFor(key))),
                              ]),
                            ])
                        ],
                      ),
                    )
                )
              ],

            )
        )
    );
  }
}

extension Trans on int {
  String get asChar => String.fromCharCode(this);
}

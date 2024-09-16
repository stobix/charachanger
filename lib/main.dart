import 'dart:async';
import 'dart:convert';
import 'dart:io';


import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:keychorder/layout.dart';
import 'package:collection/collection.dart';
import 'backup_file.dart';
import 'classification.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(

        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.dark),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'keychorder'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

typedef chordSpec = ({List<Classification> chord, List<Classification> output});
typedef chordList = List<chordSpec>;
typedef chordTab = ({List<Classification> tab, chordList spec});

class _MyHomePageState extends State<MyHomePage> with TickerProviderStateMixin {
  BackupFile? file;
  List<chordTab>? chordTabs;
  late TabController tabcontroller;
  @override
  void initState() {
    super.initState();
    tabcontroller = TabController(
      length: 0,
      vsync: this,
    );
  }

  Layout layout = ccQwerty;
  var d = false;

  Classification byChords(chordSpec c) =>
      switch(c.chord.firstWhere((c) => c is! ZERO)){
        Keycode k => layout.characterFor(k),
        var other => other,
      };

  Classification byOutput(chordSpec c) =>
      switch(c.output.firstWhere((c) => c is! ZERO)){
        Keycode k => layout.characterFor(k),
        var other => other,
      };

  late var groupings = {
    "chords":byChords,
    "output":byOutput
  };

  void changeGrouping(){
    var chordGroups = file?.chordList?.groupListsBy(grouping).entries.sortedBy((e) => e.key).toList();
    file?.chordList?.map((c) =>  byChords(c));
    chordTabs = chordGroups?.fold((acc: <chordTab>[],curr: null as chordTab?),(acct,b) {
          var (:acc, :curr) = acct;
          return switch(curr){
            (spec: var prevSpec, tab: var prevTab) when prevTab.length > 10 || b.value.length > 10 => (
            acc:[...acc,(tab: prevTab, spec: prevSpec)],
            curr: (tab: [b.key],spec: b.value)
            ),
            (spec: var prevSpec, tab: var prevTab)  => (
            acc:acc,
            curr: (tab: [...prevTab,b.key],spec: [...prevSpec,...b.value])
            ),
            null => (acc: acc, curr: (tab: [b.key], spec: b.value)),
          };
        }).acc;
    tabcontroller.dispose();
    tabcontroller = TabController(
      length: chordGroups?.length ?? 0,
      vsync: this,
    );
  }

  late Classification Function(chordSpec c) grouping = byChords;


  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
        actions: [
          ...?switch(file?.chordList){
            null => null,
            List input => conversionButtons(context, input)},
          IconButton(
            icon: const Icon(Icons.upload),
            onPressed: () async {
              var f = await FilePicker.platform.pickFiles();
              if(f != null){
                var contents = File(f.files.single.path!).readAsStringSync();
                var parsed = BackupFile.fromStr(contents);
                  setState(() {
                    file = parsed;
                    changeGrouping();
                  });
              }
            },
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: DropdownButton(
              icon: Icon(Icons.sort),
              value: grouping,
              items: [
                for(var g in groupings.entries)
                  DropdownMenuItem(
                    value: g.value,
                    enabled: true,
                    child: Text(g.key),
                  )
              ],
              onChanged: (g) {
                if(g!=null) setState(() {
                  grouping = g;
                  changeGrouping();
                });
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: DropdownButton(
              value: layout,
              icon: Icon(Icons.keyboard),
              items: [
                for(var layout in layouts)
                  DropdownMenuItem(
                    value: layout,
                    enabled: true,
                    child: Text(layout.name),
                  )
              ],
              onChanged: (l) {
                if(l!=null) setState(() {
                  layout = l;
                  changeGrouping();
                });
              },
            ),
          ),
          IconButton(
            tooltip: "save",
            icon: const Icon(Icons.save),
            onPressed: file == null ? null : () async {
              var path = await FilePicker.platform.saveFile();
              if(path != null){
                switch(file?.toJson()){
                  case null: break;
                  case var json:
                    var jsonStr = jsonEncode(json);
                    File(path).writeAsString(jsonStr);
                };
              }
            },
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
                  ...?chordTabs?.map((group) => formatTabHeader(group.tab)),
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
                            Row(
                                children: [
                                  Row(children: [
                                    for(var (j,c) in chord.indexed)
                                      formatIn(c,
                                          charToKey: (char){
                                            setState(() {
                                              chord[j] = layout.keycodeFor(char);
                                            });
                                          },
                                          keyToChar: (key){
                                            setState(() {
                                              chord[j] = layout.characterFor(key);
                                            });
                                          }
                                      ),
                                  ]),
                                  const Icon(Icons.arrow_right_alt),
                                  Row(children: [
                                    for(var (j,c) in output.indexed)
                                      formatOut(c,
                                          charToKey: (char){
                                            setState(() {
                                              output[j] = layout.keycodeFor(char);
                                            });
                                          },
                                          keyToChar: (key){
                                            setState(() {
                                              output[j] = layout.characterFor(key);
                                            });
                                          }
                                      ),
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

  List<Widget> conversionButtons(BuildContext context, List<dynamic> input) => [
    TextButton(
      onPressed: (){
        setState(() {
          for(var (i,(:chord, :output)) in input.indexed) {
            input[i] = (output:output, chord:[...chord.map((c) => switch(c){
              Character c => switch(layout.keycodeFor(c)){
                InvalidKeycode() => c,
                Keycode k => k,
              },
              var other => other,
            })]);
          }
        });
      },
      child: const Text("chords to keycodes"),
    ),
    TextButton(
      onPressed: (){
        setState(() {
          for(var (i,(:chord, :output)) in input.indexed) {
            input[i] = (output:output, chord:[...chord.map((c) => switch(c){
              Keycode k => switch(layout.characterFor(k)){
                UnmappedCharacter() => k,
                Character c => c,
              },
              var other => other,
            })]);
          }
        });
      },
      child: const Text("chords to characters"),
    ),
    TextButton(
      onPressed: (){
        setState(() {
          for(var (i,(:chord, :output)) in input.indexed) {
            input[i] = (chord:chord, output:[...output.map((c) => switch(c){
              Character c => switch(layout.keycodeFor(c)){
                InvalidKeycode() => c,
                Keycode k => k,
              },
              var other => other,
            })]);
          }
        });
      },
      child: const Text("output to keycodes"),
    ),
    TextButton(
      onPressed: (){
        setState(() {
          for(var (i,(:chord, :output)) in input.indexed) {
            input[i] = (chord:chord, output:[...output.map((c) => switch(c){
              Keycode k => switch(layout.characterFor(k)){
                UnmappedCharacter() => k,
                Character c => c,
              },
              var other => other,
            })]);
          }
        });
      },
      child: const Text("output to characters"),
    ),
  ];
  Widget formatTabHeader(List<Classification> cs) =>
  Padding(
    padding: const EdgeInsets.only(left: 8.0, right: 8, bottom: 8),
    child: Chip(label:
        switch(cs){
          [var a, var b] =>
              Row(children: [formatTabHeaderLetter(a),Text("-"),formatTabHeaderLetter(b)]),
          [var a] =>
              Row(children: [formatTabHeaderLetter(a),]),
          [] => throw UnimplementedError(),
          [var a, ..., var b] =>
              Row(children: [formatTabHeaderLetter(a),Text("-"),formatTabHeaderLetter(b)]),
        }),
  );

  Widget formatTabHeaderLetter(Classification c) =>
      switch(c){
        Character() => Text(c.char),
        InvalidKeycode(:var invalidChar) =>
            Text(invalidChar, style: TextStyle(color: Colors.redAccent, backgroundColor: Colors.red.shade900)),
        Keycode k => Text(layout.characterFor(k).char),
        Ignored() => Text("${c.value}", style: const TextStyle(color: Colors.yellow)),
        Special() => Icon(c.icon),
        ZERO() => Container(),//const Text("0"),
        SomeChordMagic() => const Icon(Icons.upcoming_sharp),
        CharaChommand() => const Icon(Icons.abc),
        Mouse() => const Icon(Icons.mouse),
      };

  Widget formatIn(Classification c, {
    required FutureOr<void> Function(Character c) charToKey,
    required FutureOr<void> Function(Keycode k) keyToChar,
  }) => switch(c){
    Character() =>
        ActionChip(
          label: Text(c.char),
          labelStyle: const TextStyle(color: Colors.red),
          tooltip: "${c.value}",
          onPressed: () => charToKey(c),
        ),

    InvalidKeycode(:var invalidChar) =>
        Text(invalidChar, style: TextStyle(color: Colors.redAccent, backgroundColor: Colors.red.shade900)),
    Keycode k =>
        ActionChip(
          label: Text(layout.characterFor(k).char),
          labelStyle: const TextStyle(color: Colors.green),
          tooltip: "${k.value} ",
          onPressed: () => keyToChar(k),
        ),
    Ignored() => Text("${c.value}", style: const TextStyle(color: Colors.yellow)),
    Special() => Icon(c.icon),
    ZERO() => Container(),//const Text("0"),
    SomeChordMagic() => const Icon(Icons.upcoming_sharp),
    CharaChommand() => const Icon(Icons.abc),
    Mouse() => const Icon(Icons.mouse),
  };
  Widget formatOut(Classification c,{
    required FutureOr<void> Function(Character c) charToKey,
    required FutureOr<void> Function(Keycode k) keyToChar,
  }
      ) => formatIn(c,charToKey: charToKey, keyToChar: keyToChar);
}

extension Trans on int {
  String get asChar => String.fromCharCode(this);
}

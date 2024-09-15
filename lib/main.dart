import 'dart:async';
import 'dart:convert';
import 'dart:io';


import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:keychorder/layout.dart';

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

class _MyHomePageState extends State<MyHomePage> {
  BackupFile? file;
  Layout layout = ccQwerty;
  var d = false;
  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
        actions: [
          ...?switch(file?.chordList){
            null => null,
            List input => [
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
            ]},
          IconButton(
            icon: const Icon(Icons.upload),
            onPressed: () async {
              var f = await FilePicker.platform.pickFiles();
              if(f != null){
                var contents = File(f.files.single.path!).readAsStringSync();
                var parsed = BackupFile.fromStr(contents);
                  setState(() {
                    file = parsed;
                  });
              }
            },
          ),
          DropdownButton(
            value: layout,
            items: [
              for(var layout in layouts)
                DropdownMenuItem(
                  value: layout,
                  enabled: true,
                  child: Text(layout.name),
                )
            ],
            onChanged: (l) {
              if(l!=null) setState(() {layout = l;});
            },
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
      body: ListView.builder(
        itemCount: file?.chordList?.length??0,
        itemBuilder: (ctx, i ) {
          var (:chord, :output) = file!.chordList![i];
          d=true;
          return Row(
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
              ]);
        },
      ),
    );
  }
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

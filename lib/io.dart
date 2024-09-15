import 'dart:convert';

import 'package:keychorder/null_juggling.dart';

import 'classification.dart';

String? saveLoadFile(List<({List<Classification> chord, List<Classification> output})>? loaded) =>
    switch(loaded){
      null => null,
      var input => jsonEncode({
        "charaVersion":1,
        "type": "chords",
        "chords": <List<List<int>>>[
          for(var (:chord, :output) in input)
            <List<int>>[
              [ for(final c in chord)
                c.value ?? 0
              ],
              [ for(final e in output)
                e.value ?? 0
              ]
            ]
        ]
      }),
    };

List<({List<Classification> chord, List<Classification> output})>? loadSavefile(String file) =>
  switch(jsonDecode(file)){
  {"type": "backup"} => (){
    throw "full backup not supported";
  }(),
    {"chords": List chords, } => (){
        List<List<List<int>>> x = [
          for(var l in chords.whereType<List>())
            [
              for(var ll in l.whereType<List>())
                [
                  for(var lll in ll.whereType<int>())
                    lll
                ]
            ]
        ];

        var u = [
          for(var l in x)
            (
            chord: [
              for(var chordChar in l[0])
                Classification.parse(chordChar)
            ],
            output: [
              for(var chordChar in l[1])
                Classification.parse(chordChar)
            ],
            )
        ];
        return u;
    }(),

  var eh => throw eh,

  _ => null
  };

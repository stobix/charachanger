import 'dart:convert';

import 'classification.dart';

sealed class BackupFile {
  List<({List<Classification> chord, List<Classification> output})>? get chordList;
  set chordList(List<({List<Classification> chord, List<Classification> output})>? l);
  static BackupFile fromStr(String str){
    var json = jsonDecode(str) as Map<String, dynamic>;

    return switch(json){
      {"type": "backup"} => FullBackupFile.fromJson(json),
      {"type": "chords"} => ChordsBackupFile.fromJson(json),
      var eh => throw eh,
    };
  }
  toJson() => {
    "charaVersion":1,
    "type": type,
    ...jsonProps,
  };
  String get type;
  Map<String, dynamic> get jsonProps;
}

class FullBackupFile extends BackupFile {

  @override
  get chordList => chords.chordList;

  get jsonProps => {
    "history": [
      [
        chords.toJson(),
        layout.toJson(),
        settings.toJson(),
      ]
    ]
  };

  late final ChordsBackupFile chords;
  late final SettingsBackupFile settings;
  late final LayoutBackupFile layout;
  @override
  String get type => "backup";

  FullBackupFile.fromJson(dynamic json){
    print(json.runtimeType);

    var {
      "history": hlist
    }=json;

    var h = hlist[0];
    var chordsJson = h.firstWhere((x) => switch(x){{"type":"chords"} => true, _=> false});
    var settingsJson = h.firstWhere((x) => switch(x){{"type":"settings"} => true, _=> false});
    var layoutJson = h.firstWhere((x) => switch(x){{"type":"layout"} => true, _=> false});

    chords = ChordsBackupFile.fromJson(chordsJson);
    settings = SettingsBackupFile.fromJson(settingsJson);
    layout = LayoutBackupFile.fromJson(layoutJson);

  }

  @override
  set chordList(List<({List<Classification> chord, List<Classification> output})>? l) {
    chords.chordList = l;
  }
}


class ChordsBackupFile extends BackupFile {
  late var chordList;

  ChordsBackupFile.fromJson(Map<String,dynamic> json){
    var {"chords": List chords, } = json;
    chordList = chordsFromList(chords);
  }

  get type => "chords";
  get jsonProps => {
    "chords": <List<List<int>>>[
      for(var (:chord, :output) in (chordList!))
        <List<int>>[
          [ for(final c in chord)
            c.value ?? 0
          ],
          [ for(final e in output)
            e.value ?? 0
          ]
        ]
    ]
  };

}

class SettingsBackupFile extends BackupFile {
  get chordList => null;
  set chordList( l) {}

  late final dynamic settings;

  SettingsBackupFile.fromJson(dynamic json){
    var {"settings": settings, } = json;
    this.settings = settings;
  }
  get type => "settings";
  get jsonProps => {
    "settings": settings,
  };

}

class LayoutBackupFile extends BackupFile {
  get chordList => null;
  set chordList( l) {}

  late final dynamic layout;
  late final dynamic device;

  LayoutBackupFile.fromJson(dynamic json){
    var {"layout": layout, "device": device} = json;
    this.layout = layout;
    this.device = device;
  }
  get type => "layout";

  get jsonProps => {
    "layout": layout,
    "device": device,
  };
}

List<({List<Classification> chord, List<Classification> output})> chordsFromList(List chords) {
  // Just some mandatory type juggling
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

  return [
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
}

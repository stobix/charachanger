import 'dart:convert';

import 'package:collection/collection.dart';
import '../dynamic_libraries/chord_spec.dart';
import '../hashing.dart';
import 'classification.dart';

sealed class BackupFile {
  List<ChordSpec>? get chordList;
  set chordList(List<ChordSpec>? l);
  static BackupFile fromStr(String str){
    var json = jsonDecode(str) as Map<String, dynamic>;

    return switch(json){
      {"type": "backup"} => FullBackupFile.fromJson(json),
      {"type": "chords"} => ChordsBackupFile.fromJson(json),
      var eh => throw eh,
    };
  }
  Map<String, dynamic> toJson() => {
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
  set chordList(List<ChordSpec>? l) {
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
      for(var spec in (chordList!))
        spec.toJson()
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

List<ChordSpec> chordsFromList(List chords) {
  print("kör chordsFromList");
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

  // Every ChordSpec now has the correct type, but all LibraryMembers lack their parentName
  var firstPass = [
    for(var l in x)
      ChordSpec.firstPass(
        chord: [
          for(var chordChar in l[0])
            CharClassification.parse(chordChar)
        ],
        output: [
          for(var chordChar in l[1])
            CharClassification.parse(chordChar)
        ],
      )
  ];

  var topLevelLibraries = [
    ...firstPass.whereType<ChordSpecLibraryFirstPass>()
    .where((element) => element is! ChordSpecLibraryMemberFirstPass)
   ];
   print("basbibliotek: $topLevelLibraries");
  var topLevelMembers = firstPass.whereType<ChordSpecBaseFirstPass>();
  // All these need to be assigned their parentNames
  var lowerLevelMembers = firstPass.whereType<ChordSpecLibraryMemberFirstPass>()
    .groupSetsBy((element) => element.groupTag);
  print("potentiella bibliotek: $lowerLevelMembers");
  
  var assigned = assignNames(topLevelLibraries, lowerLevelMembers);

  var finalizedTobLevelLibraries = [ ...topLevelLibraries.map((e) => e.finalize())];
  var finalizedTopLevelMembers = [...topLevelMembers.map((e) => e.finalize())];
var finalizedLowerLevelMembers = [...assigned.map((e) => e.finalize())];
return[
  ...finalizedTobLevelLibraries,
  ...finalizedTopLevelMembers,
  ...finalizedLowerLevelMembers,
];
}

List<ChordSpecLibraryMemberFirstPass> assignNames(List<ChordSpecLibraryFirstPass> parents, 
  Map<ChordHash, Set<ChordSpecLibraryMemberFirstPass>> potentialMembers) {
  var newParents = <ChordSpecLibraryFirstPass>[];
  var assigned = <ChordSpecLibraryMemberFirstPass>[];
  for (var p in parents) {
    potentialMembers.update(p.hashTag, (members){
    var parentNames = switch (p) {
      // Sublibaries have parents
      ChordSpecLibraryMemberFirstPass(:var chord, :var parentNames) => [...parentNames, chord],
      // Top level libraries have no parents
      ChordSpecLibraryFirstPass(:var chord) => [chord],
    };
    newParents.addAll(members.whereType<ChordSpecLibraryFirstPass>());
    var newAssigned = {
      ... members.map((e) {
      print("Assigning parentNames $parentNames to $e, som är av typen ${e.runtimeType}");
      return e..parentNames = parentNames;
    })};
    assigned.addAll(newAssigned);
    return newAssigned;
    }, ifAbsent: () => {}
    );
  }
  if (newParents.isNotEmpty) {
  // If we got some new libraries with parentNames, we need to assign their children
    return [...assigned ,... assignNames(newParents, potentialMembers) ];
  } else {
  // otherwise we're done
    return assigned;
  }
}

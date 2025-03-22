import 'dart:convert';
import 'dart:io';

import 'package:charachanger/dynamic_libraries/chord_group.dart';
import 'package:charachanger/dynamic_libraries/chord_spec.dart';
import 'package:charachanger/hashing.dart';
import 'package:charachanger/model/classification.dart';
import 'package:charachanger/model/layout.dart';
import 'package:collection/collection.dart';
import 'package:rxdart/rxdart.dart';


import '../model/backup_file.dart';
import '../model/chord_grouping.dart';

class GroupingsRepo {
  BackupFile? openedFile;

  Layout layout = layouts.first;

  BehaviorSubject<GroupingState> _currentGroupingStream = BehaviorSubject();
  late Stream<GroupingState> currentGroupingStream = _currentGroupingStream.stream;

  BehaviorSubject<Library> _selectedGroupStream = BehaviorSubject();
  late Stream<Library> selectedGroupStream = _selectedGroupStream.stream;
  late Library selectedGroup;

  BehaviorSubject<List<({ChordHash hash,List<CharClassification> name})>> _libraryNamesStream = BehaviorSubject();
  late Stream<List<({ChordHash hash,List<CharClassification> name})>> libraryNamesStream = _libraryNamesStream.stream;
  late List<({ChordHash hash,List<CharClassification> name})> libraryNames;

  Map<ChordHash?, Library> groups = {};

  Future<void> loadFile(File file) async{
    var contents = file.readAsStringSync();
    openedFile = BackupFile.fromStr(contents);
    var specs = openedFile?.chordList ?? [];
    await populateLibraries(specs);
    await selectLibrary(null);
  }

  Future<void> saveFile(File saveTo) async {
    openedFile?.chordList = groups.values.expand((e) => e.specs).toList();
    switch (openedFile?.toJson()) {
      case null:
        print("Nothing to save");
        break;
      case var json:
        var jsonStr = jsonEncode(json);
        print("Saving to file : $jsonStr");
        await saveTo.writeAsString(jsonStr);
        print("Saved to file");
    }
  }

  Future<void> convertAllChordsToKeycodes(Layout layout) async{
    for(var spec in selectedGroup.specs) {
      spec.convertChordToKeycodes(layout);
    }
  }
  Future<void> convertAllChordsToCharacters(Layout layout) async{
    for(var spec in selectedGroup.specs) {
      spec.convertChordToCharacters(layout);
    }
  }
  Future<void> convertAllOutputToKeycodes(Layout layout) async{
    for(var spec in selectedGroup.specs) {
      spec.convertOutputToKeycodes(layout);
    }
  }
  Future<void> convertAllOutputToCharacters(Layout layout) async{
    for(var spec in selectedGroup.specs) {
      spec.convertOutputToCharacters(layout);
    }
  }

  Future<void> populateLibraries(List<ChordSpec> specs) async {
    groups[null] =
        BaseLibrary(specs: [
          ... specs.whereType<ChordSpecBase>(),
          ... specs.whereType<ChordSpecGroup>(),
        ]);

    for(var group in specs.whereType<ChordSpecGroup>()){
      groups[group.hashTag] =
          DynamicLibrary(
              tag: group.hashTag,
              name: group.chord,
              specs: [
                ... specs
                    .whereType<ChordSpecGroupMember>()
                    .where((e)=>e.groupTag == group.hashTag),
              ]
          );
    }
    libraryNames = [
      for(var group in specs.whereType<ChordSpecGroup>())
        (hash: group.hashTag, name: group.chord)
    ];
    _libraryNamesStream.add(libraryNames);
  }

  Future<void> selectLibrary(ChordHash? library) async {
    selectedGroup = groups[library]!;
    _selectedGroupStream.add(selectedGroup);
  }

/// Set the group of the given specs to the given group
  void setGroup(List<ChordSpec> specs, ChordHash? group) {
    specs.forEach((spec) {
      switch (spec.movedToGroup(group)) {
        case null:
          print("Would've removed from group");
          break;
        case var newSpec:
          print("Changing from ${spec.chord} to ${newSpec.chord}");
          selectedGroup.specs.remove(spec);
          groups[group]!.specs.add(newSpec);
          _selectedGroupStream.add(selectedGroup);
      }
    });
    print("Would've changed groups");
  }

/// Copy the given specs to the given group
  void copyToGroup(ChordSpec spec, ChordHash? group){
    switch(spec.movedToGroup(group)){
      case null: 
        print("Would've removed from group");
      break;
      case var newSpec:
        print("Changing from ${spec.chord} to ${newSpec.chord}");
        groups[group]!.specs.add(newSpec);
        // TODO uppdatera _currentGroupingStream så att den speglar ändringen
    }
    ;
    print("Would've changed groups");
  }


/// (re)create the groupings of the chords in the current library
  Future<void> createGroupings(Library library,
      CharClassification Function(ChordSpec, Layout) grouping,
      Layout layout,
      ) async {

    // Sort the groups depending on the current keyboard layout
    var chordGroups = [
      ...library.specs
          .groupListsBy((c) => grouping(ChordSpec(chord: c.chord, output: c.output),layout))
          .entries.sortedBy((e) => e.key)
    ];

    var acc = <ChordGrouping>[];
    var currentSpecs = <ChordSpec>[];
    var currentChars = <CharClassification>[];

    for(var MapEntry<CharClassification,List<ChordSpec>>(key: groupChar,value: groupSpecs) in chordGroups ??[]) {
      if(currentSpecs.length > 10 || ( groupSpecs.length > 10 && currentChars.isNotEmpty )){
        acc.add(ChordGrouping(initials: currentChars , chordSpecs: currentSpecs));
        currentSpecs = groupSpecs;
        currentChars = <CharClassification>[groupChar];
      } else {
        currentChars.add(groupChar);
        currentSpecs+=groupSpecs;
      }
      print("$currentChars $groupChar");
    }
    if(currentChars.isNotEmpty)
      acc.add(ChordGrouping(initials: currentChars , chordSpecs: currentSpecs));

    _currentGroupingStream.add(GroupingState(chordGroupings: acc));
  }

}

/// The current state of the groupings of the chords on the screen with the current layout and library
class GroupingState {
  final List<ChordGrouping> chordGroupings;

  GroupingState({required this.chordGroupings});
}
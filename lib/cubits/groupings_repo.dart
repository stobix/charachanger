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
import '../grouping.dart';

class GroupingsRepo {
  BackupFile? openedFile;

  Layout layout = layouts.first;

  BehaviorSubject<GroupingState> _currentGroupingStream = BehaviorSubject();
  late Stream<GroupingState> currentGroupingStream = _currentGroupingStream.stream;

  BehaviorSubject<Library> _selectedGroupStream = BehaviorSubject();
  late Stream<Library> selectedGroupStream = _selectedGroupStream.stream;
  late Library selectedGroup;

  BehaviorSubject<List<ChordSpecLibrary>> _libraryNamesStream = BehaviorSubject();
  late Stream<List<ChordSpecLibrary>> libraryNamesStream = _libraryNamesStream.stream;
  late List<ChordSpecLibrary> libraryNames;

  Map<ChordHash?, Library> libraryMap = {};

  Future<void> loadFile(File file) async{
    var contents = file.readAsStringSync();
    openedFile = BackupFile.fromStr(contents);
    var specs = openedFile?.chordList ?? [];
    await populateLibraries(specs);
    await selectLibrary(null);
  }

  Future<void> saveFile(File saveTo) async {
    openedFile?.chordList = libraryMap.values.expand((e) => e.specs).toList();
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
    libraryMap[null] =
        BaseLibrary(specs: [
          ... specs.whereType<ChordSpecBase>(),
          ... specs.whereType<ChordSpecLibrary>().whereNot((e) => e is ChordSpecLibraryMember )
        ]);

    for(var group in specs.whereType<ChordSpecLibrary>()){
      var children = specs.whereType<ChordSpecLibraryMember>().where((e)=>e.isInGroup(group));
      libraryMap[group.hashTag] =
          DynamicLibrary(
              tag: group.hashTag,
              name: group.chord,
              specs: [ ...children ],
          );
    }
    libraryNames = [
      ...specs.whereType<ChordSpecLibrary>()
    ];
    _libraryNamesStream.add(libraryNames);
  }

  Future<void> selectLibrary(ChordSpecLibrary? library) async {
    selectedGroup = libraryMap[library?.hashTag]!;
    _selectedGroupStream.add(selectedGroup);
  }

/// Set the group of the given specs to the given group
  void setLibraryFor(List<ChordSpec> specs, ChordSpecLibrary? group) {
    specs.forEach((spec) {
      switch (spec.movedToGroup(group)) {
        case null:
          print("Would've removed from group");
          break;
        case var newSpec:
          print("Changing from ${spec.chord} to ${newSpec.chord}");
          selectedGroup.specs.remove(spec);
          libraryMap[group]!.specs.add(newSpec);
          _selectedGroupStream.add(selectedGroup);
      }
    });
    print("Would've changed groups");
  }

/// Copy the given specs to the given group
  void copyToGroup(ChordSpec spec, ChordSpecLibrary? group){
    switch(spec.movedToGroup(group)){
      case null: 
        print("Would've removed from group");
      break;
      case var newSpec:
        print("Changing from ${spec.chord} to ${newSpec.chord}");
        libraryMap[group]!.specs.add(newSpec);
        // TODO uppdatera _currentGroupingStream så att den speglar ändringen
    }
    ;
    print("Would've changed groups");
  }


/// (re)create the groupings of the chords in the current library
  Future<void> createGroupings(
      Library library,
      Grouping grouping,
      Layout layout,
      ) async {

    // Sort the groups depending on the current keyboard layout
    var chordGroups = grouping.classifyLibrary(library, layout);

    var acc = <ChordGrouping>[];
    var currentSpecs = <ChordSpec>[];
    var currentChars = <CharClassification>[];

    for (var g in chordGroups) {
      if (currentSpecs.length > 10 || (g.chords.length > 10 && currentChars.isNotEmpty)) {
        acc.add(ChordGrouping(initials: currentChars, chordSpecs: currentSpecs));
        currentSpecs = g.chords;
        currentChars = <CharClassification>[g.classification];
      } else {
        currentChars.add(g.classification);
        currentSpecs += g.chords;
      }
      print("$currentChars ${g.classification}");
    }
    if (currentChars.isNotEmpty)
      acc.add(ChordGrouping(initials: currentChars, chordSpecs: currentSpecs));

    _currentGroupingStream.add(GroupingState(chordGroupings: acc));
  }

}

/// The current state of the groupings of the chords on the screen with the current layout and library
class GroupingState {
  final List<ChordGrouping> chordGroupings;

  GroupingState({required this.chordGroupings});
}
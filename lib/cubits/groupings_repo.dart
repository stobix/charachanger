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

    for(var library in specs.whereType<ChordSpecLibrary>()){
      var children = specs.whereType<ChordSpecLibraryMember>().where((e)=>e.isInLibrary(library));
      libraryMap[library.ownTag] =
          DynamicLibrary(
              tag: library.ownTag,
              name: library.chord,
              specs: [ ...children ],
          );
    }
    libraryNames = [
      ...specs.whereType<ChordSpecLibrary>()
    ];
    _libraryNamesStream.add(libraryNames);
  }

  Future<void> selectLibrary(ChordSpecLibrary? library) async {
    selectedGroup = libraryMap[library?.ownTag]!;
    _selectedGroupStream.add(selectedGroup);
  }

/// Set the group of the given specs to the given group
  void setLibraryFor(List<ChordSpec> specs, ChordSpecLibrary? library) {
    specs.forEach((spec) {
      setLibraryForSpec(spec, library);
    });
  }

  void setLibraryForSpec(ChordSpec spec, ChordSpecLibrary? library) {
    switch (spec) {
      case ChordSpecLibraryAndMember libraryToMove:
        var newSpec = libraryToMove.asMovedToLibrary(library);
        var subSpecs = libraryMap[libraryToMove.ownTag]?.specs;
        if (subSpecs != null) {
          setLibraryFor(subSpecs, newSpec);
        }
        libraryMap[libraryToMove.libraryTag]?.specs.remove(spec);
        libraryMap.remove(libraryToMove.ownTag);
        libraryMap.update(newSpec.ownTag, (lib) => lib, ifAbsent: () => 
          DynamicLibrary(name: newSpec.chord, tag: newSpec.ownTag, specs: [])
        );
        if (library == null)
          libraryMap[null]!.specs.add(newSpec);
        else {
          libraryMap.update(library.ownTag, (lib) => lib..specs.add(newSpec), ifAbsent: () => DynamicLibrary(name: library.chord, tag: library.ownTag, specs: [newSpec]));
        }
        break;
      case ChordSpecLibrary libraryToMove:
        if (library == null) return;
        var newSpec = libraryToMove.asMovedToLibrary(library);
        var subSpecs = libraryMap[libraryToMove.ownTag]?.specs;
        if (subSpecs != null) {
          setLibraryFor(subSpecs, newSpec);
        }
        libraryMap.remove(libraryToMove.ownTag);
        libraryMap.update(newSpec.ownTag, (lib) => lib, ifAbsent: () => 
          DynamicLibrary(name: newSpec.chord, tag: newSpec.ownTag, specs: [])
        );
        libraryMap[null]!.specs.remove(libraryToMove);
        libraryMap.update(library.ownTag, (lib) => lib..specs.add(newSpec), ifAbsent: () => DynamicLibrary(name: library.chord, tag: library.ownTag, specs: [newSpec]));
        break;
      case ChordSpecLibraryMember memberToMove:
        var newSpec = spec.asMovedToLibrary(library);
        libraryMap[memberToMove.libraryTag]?.specs.remove(spec);
        if (library == null)
          libraryMap[null]!.specs.add(newSpec);
        else {
          libraryMap.update(library.ownTag, (lib) => lib..specs.add(newSpec), ifAbsent: () => DynamicLibrary(name: library.chord, tag: library.ownTag, specs: [newSpec]));
        }
        break;
      case ChordSpecBase():
        if (library == null) return;
        var newSpec = spec.asMovedToLibrary(library);
        libraryMap[null]!.specs.remove(spec);
        libraryMap.update(library.ownTag, (lib) => lib..specs.add(newSpec), ifAbsent: () => DynamicLibrary(name: library.chord, tag: library.ownTag, specs: [newSpec]));
    }
  }

/// Copy the given specs to the given group
  void copyToGroup(ChordSpec spec, ChordSpecLibrary? group){
    switch(spec.asMovedToLibrary(group)){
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
import 'dart:convert';
import 'dart:io';

import 'package:charachanger/cubits/tree_structure.dart';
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

  TreeStructure<String, ChordSpecLibrary, ChordSpec> libraryMap = TreeStructure(root: TreeNode(
    nodeData: RootLibrary(),
    address: "root",)
    );

  Future<void> loadFile(File file) async{
    var contents = file.readAsStringSync();
    openedFile = BackupFile.fromStr(contents);
    var specs = openedFile?.chordsTree;
    if(specs == null) return;
    await populateLibraries(specs);
    await selectLibrary(null);
  }

  Future<void> saveFile(File saveTo) async {
    openedFile?.chordsTree = libraryMap.values.expand((e) => e.specs).toList();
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

  Future<void> populateLibraries(TreeStructure<String, ChordSpecLibrary, ChordSpec> specs) async {
    libraryMap = specs;
    libraryNames = [
      ...specs.allNodes.map((e) => e.nodeData),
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
      libraryMap.move(spec.address, library?.address ?? "root");
    });
  }

/// Copy the given specs to the given group
  void copyToGroup(ChordSpec spec, ChordSpecLibrary? group){
    var copy = spec.copy(address: "${group?.address??"root"}/${spec.address}");
    libraryMap[group?.address??"root"]!.specs.add(copy);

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
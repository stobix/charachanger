import 'dart:convert';
import 'dart:io';

import 'package:charachanger/model/tree_structure.dart';
import 'package:charachanger/model/library.dart';
import 'package:charachanger/model/chord_spec.dart';
import 'package:charachanger/model/classification.dart';
import 'package:charachanger/model/layout.dart';
import 'package:charachanger/ui/model/chord_tab.dart';
import 'package:charachanger/ui/model/tab_header.dart';
import 'package:collection/collection.dart';
import 'package:rxdart/rxdart.dart';

import '../data/backup_file.dart';
import '../ui/model/chord_grouping.dart';
import '../model/grouping.dart';

class GroupingsRepo {
  BackupFile? openedFile;

  BehaviorSubject<List<ChordTab>> _currentGroupingStream = BehaviorSubject();
  late Stream<List<ChordTab>> currentGroupingStream = _currentGroupingStream.stream;

  BehaviorSubject<Library> _selectedGroupStream = BehaviorSubject();
  late Stream<Library> selectedGroupStream = _selectedGroupStream.stream;
  late Library _selectedGroup;
  Library get selectedGroup => _selectedGroup;
  set selectedGroup(Library group) {
    _selectedGroup = group;
    _selectedGroupStream.add(group);
  }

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
    openedFile?.chordsTree = libraryMap;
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
    if(library == null) {
      var rootEntries = [
        ...libraryMap.root.nodes.map((e) => e.nodeData),  
        ...libraryMap.root.leaves.map((e) => e.leafData),  
      ];
      selectedGroup = BaseLibrary(specs: rootEntries);
    } else {
      var node = libraryMap.getNode(library.address);
      var nodeEntries =<ChordSpec>[
        ...node?.nodes.map((e) => e.nodeData) ?? [],
        ...node?.leaves.map((e) => e.leafData) ?? [],
      ];
      selectedGroup = DynamicLibrary(specs: nodeEntries, name: library.chord, address: library.address);
    }
  }

/// Set the group of the given specs to the given group
  void setLibraryFor(List<ChordSpec> specs, ChordSpecLibrary? library) {
    var firstSpec = specs.firstOrNull;
    var oldParent = libraryMap.getNode(firstSpec?.address ?? "root");
    specs.forEach((spec) {
      libraryMap.move(spec.address, library?.address ?? "root");
    });
    // Assume all specs are in the same library. Refresh the library after move.
    if(oldParent != null) {
      selectLibrary(oldParent.nodeData);
    }
  }

/// (shallow) copy the given specs to the given group
  void copyToGroup(ChordSpec spec, ChordSpecLibrary? group){
    switch(spec){
      case ChordSpecBase():
      case ChordSpecLibraryMember():
        var copy = spec.copy(address: "${group?.address ?? "root"}/${spec.address}");
        libraryMap.addLeafToAddress(copy.address, TreeLeaf(address: copy.address, leafData: copy));
        break;
        // only copy the library, not the members
      case ChordSpecLibrary l:
        var copy =  l.copy(address: "${group?.address ?? "root"}/${spec.address}");
        libraryMap.addNodeToAddress(copy.address, TreeNode(address: copy.address, nodeData: copy));
    }

  }


/// (re)create the groupings of the chords in the current library
  Future<void> createGroupings(
      Library library,
      GroupByOrdering grouping,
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

    _currentGroupingStream.add(
      [
        for (var group in acc)
          ChordTab(
            tab: group.initials, 
            chordSpecs: group.chordSpecs,
            tabHeader: TabHeader(layout: layout, cs: group.initials)
          )
      ]
      );
  }

}

/// The current state of the groupings of the chords on the screen with the current layout and library
class GroupingState {
  final List<ChordGrouping> chordGroupings;

  GroupingState({required this.chordGroupings});
}
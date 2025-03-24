import 'dart:io';

import 'package:charachanger/model/tree_structure.dart';
import 'package:charachanger/model/library.dart';
import 'package:charachanger/model/chord_spec.dart';
import 'package:charachanger/model/layout.dart';
import 'package:collection/collection.dart';
import 'package:rxdart/rxdart.dart';

import '../storage/storage_interface.dart';

class LibrariesRepo {
  final StorageInterface<File, TreeStructure<String, ChordSpecLibrary, ChordSpec>> storage;

  LibrariesRepo() : storage = BackupFileStorage(); // Adjusted constructor

  BehaviorSubject<Library> _selectedLibraryStream = BehaviorSubject();
  late Stream<Library> selectedLibraryStream = _selectedLibraryStream.stream;
  late Library _selectedGroup;
  Library get selectedGroup => _selectedGroup;
  set selectedGroup(Library group) {
    _selectedGroup = group;
    _selectedLibraryStream.add(group);
  }

  BehaviorSubject<List<ChordSpecLibrary>> _libraryNamesStream = BehaviorSubject();
  late Stream<List<ChordSpecLibrary>> libraryNamesStream = _libraryNamesStream.stream;
  late List<ChordSpecLibrary> libraryNames;

  TreeStructure<String, ChordSpecLibrary, ChordSpec> libraryMap = TreeStructure(root: TreeNode(
    nodeData: RootLibrary(),
    address: "root",)
    );

  Future<void> loadFile(File file) async {
    var chordsTree = await storage.load(file);
    if (chordsTree == null) return;
    await populateLibraries(chordsTree);
    await selectLibrary(null);
  }

  Future<void> saveFile(File saveTo) async {
    await storage.save(saveTo, libraryMap);
    print("Saved to file");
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
    if (firstSpec == null) return;
    var oldParent = libraryMap.getParentNode(firstSpec.address);
    specs.forEach((spec) {
      var success = libraryMap.move(spec.address, library?.address ?? "root");
      if (!success) {
        print("Error: Failed to move spec with address ${spec.address} to ${library?.address ?? "root"}");
      }
    });
    // Assume all specs are in the same library. Refresh the library after move.
    if (oldParent != null) {
      selectLibrary(oldParent.nodeData);
    }
  }

/// (shallow) copy the given specs to the given group
  void copyToLibrary(ChordSpec spec, ChordSpecLibrary? library){
    switch(spec){
      case ChordSpecBase():
      case ChordSpecLibraryMember():
        var copy = spec.copy(address: "${library?.address ?? "root"}/${spec.address}");
        libraryMap.addLeafToAddress(copy.address, TreeLeaf(address: copy.address, leafData: copy));
        break;
        // only copy the library, not the members
      case ChordSpecLibrary l:
        var copy =  l.copy(address: "${library?.address ?? "root"}/${spec.address}");
        libraryMap.addNodeToAddress(copy.address, TreeNode(address: copy.address, nodeData: copy));
    }

  }
}
import 'dart:convert';

import 'package:collection/collection.dart';
import '../../model/tree_structure.dart';
import '../../model/chord_spec.dart';
import '../../utils/hashing.dart';
import '../../model/classification.dart';
import 'package:charachanger/storage/data/chord_spec_first_pass.dart';

sealed class BackupFile {
  TreeStructure<String, ChordSpecLibrary, ChordSpec>? get chordsTree;
  set chordsTree(TreeStructure<String,ChordSpecLibrary,ChordSpec>? l);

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
  get chordsTree => chords.chordsTree;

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
  set chordsTree(TreeStructure<String, ChordSpecLibrary, ChordSpec>? l) {
    chords.chordsTree = l;
  }
}


class ChordsBackupFile extends BackupFile {
  late var chordsTree;

  ChordsBackupFile.fromJson(Map<String, dynamic> json) {
    var {
      "chords": List chords,
    } = json;
    chordsTree = chordsFromList(chords);
  }

  get type => "chords";
  get jsonProps => {
        "chords": <List<List<int>>>[
          for (var baseLib in chordsTree!.root.nodes) 
            ...chordsToJson(baseLib, null),
            for(var baseChord in chordsTree!.root.leaves)
              baseChord.leafData.toJson(null),
        ]
      };


  static List<List<List<int>>> chordsToJson(TreeNode<String, ChordSpecLibrary, ChordSpec> chordsNode, ChordHash? parentHash) {
    var nodeHash = ChordHash.fromChord(ChordHash.prepend(parentHash, chordsNode.nodeData.chord));
    var nodeChord = chordsNode.nodeData;
    return [
      nodeChord.toJson(parentHash),
      for (var leaf in chordsNode.leaves) leaf.leafData.toJson(nodeHash),
      for (var node in chordsNode.nodes) ...chordsToJson(node, nodeHash),
    ];
  }
}




class SettingsBackupFile extends BackupFile {
  get chordsTree => null;
  set chordsTree( l) {}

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
  get chordsTree => null;
  set chordsTree( l) {}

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

TreeStructure<String,ChordSpecLibrary, ChordSpec> chordsFromList(List chords) {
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
      ChordSpecFirstPass.firstPass(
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
  
  var baseNode = TreeNode<String, ChordSpecLibrary, ChordSpec>(
    address: "/", 
    nodeData: RootLibrary(),
    );
    baseNode.addAllLeaves([
      ...topLevelMembers.mapIndexed((i,e) => 
        TreeLeaf<String, ChordSpec>(
          address: "/leaf/$i",
          leafData: e.finalize("/leaf/$i")
        )
      ),
    ]);
    baseNode.addAllNodes([
      ...topLevelLibraries.mapIndexed((i,e) => buildTreeNode(e, "/lib/$i", lowerLevelMembers))
    ]);

return TreeStructure(root: baseNode);
}

TreeNode<String,ChordSpecLibrary, ChordSpec> buildTreeNode(
  ChordSpecLibraryFirstPass parent, 
  String parentAddress,
  Map<ChordHash, Set<ChordSpecLibraryMemberFirstPass>> potentialMembers
  ) {
    var parentNode = TreeNode<String, ChordSpecLibrary, ChordSpec>(
      address: parentAddress,
      nodeData: parent.finalize(parentAddress),
    );
    var members = potentialMembers[parent.hashTag];
    var i = 0;
    var j = 0;
    for(var member in members ?? []){
      switch(member){
        case ChordSpecLibraryFirstPass f : 
          parentNode.addNode(buildTreeNode(f, "$parentAddress/lib/${i++}", potentialMembers));
        case ChordSpecLibraryMemberFirstPass m : 
          var address = "$parentAddress/leaf/${j++}";
          parentNode.addLeaf(TreeLeaf(address: address, leafData: m.finalize(address)));
      }
    }
    return parentNode;
}


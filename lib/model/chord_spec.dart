import 'package:charachanger/model/layout.dart';
import 'package:equatable/equatable.dart';

import '../utils/hashing.dart';
import 'classification.dart';


sealed class ChordSpecFirstPass with EquatableMixin{
  List<CharClassification> chord;
  List<CharClassification> output;

  ChordSpecFirstPass({required this.chord, required this.output});

  ChordSpec finalize(String address);
}

class ChordSpecBaseFirstPass extends ChordSpecFirstPass {
  get props => [chord, output];

  ChordSpecBaseFirstPass({required super.chord, required super.output}) : super();

  finalize(String address) => ChordSpecBase(chord: chord, output: output, address: address);
}

class ChordSpecLibraryFirstPass extends ChordSpecFirstPass with EquatableMixin {
  get props => [chord, output];

  ChordSpecLibraryFirstPass({required super.chord, required super.output}) : super();

  late ChordHash hashTag = ChordHash.fromChord(chord);

  ChordSpecLibrary finalize(String address) => ChordSpecLibrary(chord: chord, output: output, address: address);
}

class ChordSpecLibraryMemberFirstPass extends ChordSpecFirstPass {
  get props => [chord, output, parentNames];

  ChordSpecLibraryMemberFirstPass({required super.chord, required super.output, required this.parentNames}) : super();

  List<List<CharClassification>> parentNames;
  late ChordHash groupTag = ChordHash.fromChordStart(chord);

  ChordSpec finalize(String address) => ChordSpecLibraryMember(chord: chord, output: output, parentNames: parentNames, address: address);
}

class ChordSpecLibraryAndMemberFirstPass extends ChordSpecLibraryMemberFirstPass implements ChordSpecLibraryFirstPass {
  get props => [chord, output, parentNames];

  late ChordHash hashTag = ChordHash.fromChord(chord);

  ChordSpecLibraryAndMemberFirstPass({required super.chord, required super.output, required super.parentNames});

  ChordSpecLibraryAndMember finalize(String address) => ChordSpecLibraryAndMember(chord: chord, output: output, parentNames: parentNames, address: address);
}

/// Specifies the output of a chord. 
/// Subclasses of this class models the libary tree structure.
sealed class ChordSpec with EquatableMixin{
  List<CharClassification> _chord;
  List<CharClassification> output;
  String address;
  get props => [address, chord, output];

  late List<CharClassification> chord = ChordHash.cleanChordStart(_chord);

  static ChordSpecFirstPass firstPass({required List<CharClassification> chord, required List<CharClassification> output}){

    var isGroup = output.any((CharClassification e) => e.value == 558);

    var isGrouped = chord.first.value != 0;
    if(isGroup && isGrouped) return ChordSpecLibraryAndMemberFirstPass(chord: chord, output: output,parentNames: []);
    if(isGroup)return ChordSpecLibraryFirstPass(chord: chord, output: output);
    if(isGrouped) return ChordSpecLibraryMemberFirstPass(chord: chord, output: output, parentNames: []);

    return ChordSpecBaseFirstPass(chord: chord, output: output);
  }

  ChordSpec._({required List<CharClassification> chord, required this.output, required this.address}): _chord = chord;

  void convertChordToKeycodes(Layout layout){
    chord = chord.convertAllToKeycodes(layout);
  }
  void convertChordToCharacters(Layout layout){
    chord = chord.convertAllToCharacters(layout);
  }
  void convertOutputToKeycodes(Layout layout){
    output = output.convertAllToKeycodes(layout);
  }
  void convertOutputToCharacters(Layout layout){
    output = output.convertAllToCharacters(layout);
  }

  ChordSpec asMovedToLibrary(ChordSpecLibrary? group);

  List<List<int>> toJson(ChordHash? parentHash){
    var resultChord = ChordHash.prepend(parentHash, chord);
    return [
      [ for(final c in resultChord)
        c.value ?? 0
      ],
      [ for(final e in output)
        e.value ?? 0
      ]
    ];
  }

  ChordSpec copy({List<CharClassification>? chord, List<CharClassification>? output, String? address});
}

extension ChordConversions on List<CharClassification>{
   List<CharClassification> convertAllToCharacters(Layout layout){
    return map((c)=>switch(c){
      Keycode k => switch(layout.characterFor(k)){
        UnmappedCharacter() => k,
        Character c => c,
      },
      var other => other,
    }).toList();
  }

List<CharClassification> convertAllToKeycodes(Layout layout) {
  return map((c)=>switch(c){
    Character c => switch(layout.keycodeFor(c)){
      InvalidKeycode() => c,
      Keycode k => k,
    },
    var other => other,
  }).toList();
  }
}

/// A chord that is not part of a library except the base library
class ChordSpecBase extends ChordSpec {
  ChordSpecBase({required super.chord, required super.output, required super.address}) : super._();

  asMovedToLibrary(ChordSpecLibrary? group) {
    if(group == null) return ChordSpecBase(chord: chord, output: output, address: address);
    var newChord = chord;
    for(var (i,c) in group.ownTag.asList.indexed){
      newChord[i] = CharClassification.parse(c);
    }
    return ChordSpecLibraryMember(chord: chord, output: output, parentNames: [], address: address);
  }

  ChordSpecBase copy({List<CharClassification>? chord, List<CharClassification>? output, String? address}) {
    return ChordSpecBase(
      chord: chord ?? this.chord,
      output: output ?? this.output,
      address: address ?? this.address,
    );
  }
}

/// placeholder for the base library. Should never be moved or accessed, needs to be in the root of the library tree
class RootLibrary extends ChordSpecLibrary{
  RootLibrary():super(chord: [], output: [], address: "root");
  @override
  asMovedToLibrary(ChordSpecLibrary? group) {
    throw UnimplementedError();
  }

}

/// A chord that is a library
class ChordSpecLibrary extends ChordSpec {
  ChordSpecLibrary({required super.chord, required super.output, required super.address}) : super._();

  late ChordHash ownTag = ChordHash.fromChord(_chord);

  ChordSpecLibrary asMovedToLibrary(ChordSpecLibrary? library){
    if(library == null) return this;
    var newChord = ChordHash.cleanChordStart(chord);
    for(var (i,c) in library.ownTag.asList.indexed){
      newChord[i] = CharClassification.parse(c);
    }
    return switch(library){
      ChordSpecLibraryAndMember(chord: var chord, :var parentNames) => 
        ChordSpecLibraryAndMember(chord: chord, output: output, parentNames: [...parentNames,chord], address: address),
      ChordSpecLibrary(chord: var chord) => 
        ChordSpecLibraryAndMember(chord: chord, output: output, parentNames: [chord], address: address),
    };
  }

  ChordSpecLibrary copy({List<CharClassification>? chord, List<CharClassification>? output, String? address}) {
    return ChordSpecLibrary(
      chord: chord ?? this.chord,
      output: output ?? this.output,
      address: address ?? this.address,
    );
  }
}

/// A chord that is a member of a library
class ChordSpecLibraryMember extends ChordSpec {
  ChordSpecLibraryMember({required super.chord, required super.output, required this.parentNames, required super.address}) : super._();

  final List<List<CharClassification>> parentNames;
  late ChordHash libraryTag = ChordHash.fromChordStart(_chord);

  bool isInLibrary(ChordSpecLibrary library){
    return library.ownTag == libraryTag;
  }

  asMovedToLibrary(ChordSpecLibrary? library){
    if(library == null) return ChordSpecBase(chord: ChordHash.cleanChordStart(chord), output: output, address: address);
    var newChord = ChordHash.cleanChordStart(chord);
    for(var (i,c) in library.ownTag.asList.indexed){
      newChord[i] = CharClassification.parse(c);
    }
    return switch(library){
      ChordSpecLibraryMember(parentNames:var libParents, chord:var libName) => 
        ChordSpecLibraryMember(chord: newChord, output: output, parentNames: [...libParents,libName], address: address),
      ChordSpecLibrary(chord:var libName) => 
        ChordSpecLibraryMember(chord: newChord, output: output, parentNames: [libName], address: address),
    };
  }

  ChordSpecLibraryMember copy({
    List<CharClassification>? chord,
    List<CharClassification>? output,
    List<List<CharClassification>>? parentNames,
    String? address,
  }) {
    return ChordSpecLibraryMember(
      chord: chord ?? this.chord,
      output: output ?? this.output,
      parentNames: parentNames ?? this.parentNames,
      address: address ?? this.address,
    );
  }
}

/// A chord that is a member of a library and also a library in itself
class ChordSpecLibraryAndMember extends ChordSpecLibraryMember implements ChordSpecLibrary {
  late ChordHash ownTag = ChordHash.fromChord(_chord);

  ChordSpecLibraryAndMember({required super.chord, required super.output, required super.parentNames, required super.address});

  asMovedToLibrary(ChordSpecLibrary? library){
    var newChord = ChordHash.cleanChordStart(chord);
    if(library == null) {
      return ChordSpecLibrary(chord: newChord, output: output, address: address);
    }
    for(var (i,c) in library.ownTag.asList.indexed){
      newChord[i] = CharClassification.parse(c);
    }
    return switch(library){
      ChordSpecLibraryAndMember(chord: var chord, :var parentNames) => 
        ChordSpecLibraryAndMember(chord: chord, output: output, parentNames: [...parentNames,chord], address: address),
      ChordSpecLibrary(chord: var chord) => 
        ChordSpecLibraryAndMember(chord: chord, output: output, parentNames: [chord], address: address),
    };
  }

  ChordSpecLibraryAndMember copy({
    List<CharClassification>? chord,
    List<CharClassification>? output,
    List<List<CharClassification>>? parentNames,
    String? address,
  }) {
    return ChordSpecLibraryAndMember(
      chord: chord ?? this.chord,
      output: output ?? this.output,
      parentNames: parentNames ?? this.parentNames,
      address: address ?? this.address,
    );
  }
}

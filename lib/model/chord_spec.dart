import 'package:charachanger/model/layout.dart';
import 'package:equatable/equatable.dart';

import '../utils/hashing.dart';
import 'classification.dart';

/// Specifies the output of a chord. 
/// Subclasses of this class models the libary tree structure.
sealed class ChordSpec with EquatableMixin {
  List<CharClassification> _chord;
  List<CharClassification> output;
  String address;
  get props => [address, chord, output];

  late List<CharClassification> chord = ChordHash.cleanChordStart(_chord);

  ChordSpec._({required List<CharClassification> chord, required this.output, required this.address}) : _chord = chord;

  void convertChordToKeycodes(Layout layout) {
    chord = chord.convertAllToKeycodes(layout);
  }
  void convertChordToCharacters(Layout layout) {
    chord = chord.convertAllToCharacters(layout);
  }
  void convertOutputToKeycodes(Layout layout) {
    output = output.convertAllToKeycodes(layout);
  }
  void convertOutputToCharacters(Layout layout) {
    output = output.convertAllToCharacters(layout);
  }

  List<List<int>> toJson(ChordHash? parentHash) {
    var resultChord = ChordHash.prepend(parentHash, chord);
    return [
      [for (final c in resultChord) c.value ?? 0],
      [for (final e in output) e.value ?? 0]
    ];
  }

  ChordSpec copy({List<CharClassification>? chord, List<CharClassification>? output, String? address});
}

extension ChordConversions on List<CharClassification> {
  List<CharClassification> convertAllToCharacters(Layout layout) {
    return map((c) => switch (c) {
          Keycode k => switch (layout.characterFor(k)) {
              UnmappedCharacter() => k,
              Character c => c,
            },
          var other => other,
        }).toList();
  }

  List<CharClassification> convertAllToKeycodes(Layout layout) {
    return map((c) => switch (c) {
          Character c => switch (layout.keycodeFor(c)) {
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

  ChordSpecBase copy({List<CharClassification>? chord, List<CharClassification>? output, String? address}) {
    return ChordSpecBase(
      chord: chord ?? this.chord,
      output: output ?? this.output,
      address: address ?? this.address,
    );
  }
}

/// placeholder for the base library. Should never be moved or accessed, needs to be in the root of the library tree
class RootLibrary extends ChordSpecLibrary {
  RootLibrary() : super(chord: [], output: [], address: "root");
}

/// A chord that is a library
class ChordSpecLibrary extends ChordSpec {
  ChordSpecLibrary({required super.chord, required super.output, required super.address}) : super._();

  late ChordHash ownTag = ChordHash.fromChord(_chord);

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

  bool isInLibrary(ChordSpecLibrary library) {
    return library.ownTag == libraryTag;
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

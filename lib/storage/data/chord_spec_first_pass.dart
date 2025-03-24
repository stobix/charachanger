import 'package:charachanger/model/chord_spec.dart';
import 'package:charachanger/model/classification.dart';
import 'package:charachanger/utils/hashing.dart';
import 'package:equatable/equatable.dart';

sealed class ChordSpecFirstPass with EquatableMixin {
  List<CharClassification> chord;
  List<CharClassification> output;

  ChordSpecFirstPass({required this.chord, required this.output});

  ChordSpec finalize(String address);

  static ChordSpecFirstPass firstPass({required List<CharClassification> chord, required List<CharClassification> output}) {
    var isGroup = output.any((CharClassification e) => e.value == 558);
    var isGrouped = chord.first.value != 0;

    if (isGroup && isGrouped) {
      return ChordSpecLibraryAndMemberFirstPass(chord: chord, output: output, parentNames: []);
    }
    if (isGroup) {
      return ChordSpecLibraryFirstPass(chord: chord, output: output);
    }
    if (isGrouped) {
      return ChordSpecLibraryMemberFirstPass(chord: chord, output: output, parentNames: []);
    }

    return ChordSpecBaseFirstPass(chord: chord, output: output);
  }
}

class ChordSpecBaseFirstPass extends ChordSpecFirstPass {
  ChordSpecBaseFirstPass({required super.chord, required super.output}) : super();

  @override
  get props => [chord, output];

  @override
  ChordSpecBase finalize(String address) => ChordSpecBase(chord: chord, output: output, address: address);
}

class ChordSpecLibraryFirstPass extends ChordSpecFirstPass {
  ChordSpecLibraryFirstPass({required super.chord, required super.output}) : super();

  late ChordHash hashTag = ChordHash.fromChord(chord);

  @override
  get props => [chord, output];

  @override
  ChordSpecLibrary finalize(String address) => ChordSpecLibrary(chord: chord, output: output, address: address);
}

class ChordSpecLibraryMemberFirstPass extends ChordSpecFirstPass {
  List<List<CharClassification>> parentNames;

  ChordSpecLibraryMemberFirstPass({required super.chord, required super.output, required this.parentNames}) : super();

  late ChordHash groupTag = ChordHash.fromChordStart(chord);

  @override
  get props => [chord, output, parentNames];

  @override
  ChordSpecLibraryMember finalize(String address) => ChordSpecLibraryMember(chord: chord, output: output, parentNames: parentNames, address: address);
}

class ChordSpecLibraryAndMemberFirstPass extends ChordSpecLibraryMemberFirstPass implements ChordSpecLibraryFirstPass {
  ChordSpecLibraryAndMemberFirstPass({required super.chord, required super.output, required super.parentNames});

  late ChordHash hashTag = ChordHash.fromChord(chord);

  @override
  get props => [chord, output, parentNames];

  @override
  ChordSpecLibraryAndMember finalize(String address) => ChordSpecLibraryAndMember(chord: chord, output: output, parentNames: parentNames, address: address);
}

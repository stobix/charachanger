import 'package:charachanger/dynamic_libraries/chord_group.dart';
import 'package:charachanger/model/layout.dart';

import '../hashing.dart';
import '../model/classification.dart';

sealed class ChordSpec {
  List<CharClassification> _chord;
  List<CharClassification> output;

  late List<CharClassification> chord = ChordHash.cleanChordStart(_chord);

  factory ChordSpec({required List<CharClassification> chord, required List<CharClassification> output}){

    var isGroup = output.any((CharClassification e) => e.value == 558);
    if(isGroup)return ChordSpecGroup(chord: chord, output: output);

    var isGrouped = chord.first.value != 0;
    if(isGrouped) return ChordSpecGroupMember(chord: chord, output: output);
    // TODO subgroups
    return ChordSpecBase(chord: chord, output: output);
  }

  ChordSpec._({required List<CharClassification> chord, required this.output}): _chord = chord;

  void moveToGroup(DynamicLibrary group){

  }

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

}


extension ChordConversios on List<CharClassification>{
  convertAllToCharacters(Layout layout){
    return map((c)=>switch(c){
      Keycode k => switch(layout.characterFor(k)){
        UnmappedCharacter() => k,
        Character c => c,
      },
      var other => other,
    });
  }

convertAllToKeycodes(Layout layout) {
  return map((c)=>switch(c){
    Character c => switch(layout.keycodeFor(c)){
      InvalidKeycode() => c,
      Keycode k => k,
    },
    var other => other,
  });
  }
}

class ChordSpecGroup extends ChordSpec{

  ChordSpecGroup( {required super.chord, required super.output}):super._();

  late ChordHash hashTag = ChordHash.fromChord(_chord);

}
class ChordSpecGroupMember extends ChordSpec{

  ChordSpecGroupMember( {required super.chord, required super.output}):super._();

  late ChordHash groupTag = ChordHash.fromChordStart(_chord);
}

class ChordSpecGroupAndMember extends ChordSpecGroupMember implements ChordSpecGroup {

  late ChordHash hashTag = ChordHash.fromChord(_chord);

  ChordSpecGroupAndMember({required super.chord, required super.output});

}

class ChordSpecBase extends ChordSpec{

  ChordSpecBase( {required super.chord, required super.output}):super._();
}

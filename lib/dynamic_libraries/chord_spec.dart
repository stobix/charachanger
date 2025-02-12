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

  ChordSpec? movedToGroup(ChordHash? groupHash);

  List<List<int>> toJson(){
    return [
      [ for(final c in _chord)
        c.value ?? 0
      ],
      [ for(final e in output)
        e.value ?? 0
      ]
    ];
  }

}


extension ChordConversios on List<CharClassification>{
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

class ChordSpecGroup extends ChordSpec{

  ChordSpecGroup( {required super.chord, required super.output}):super._();

  late ChordHash hashTag = ChordHash.fromChord(_chord);

  movedToGroup(ChordHash? groupHash){
    return null;
  }

}
class ChordSpecGroupMember extends ChordSpec{

  ChordSpecGroupMember( {required super.chord, required super.output}):super._();

  late ChordHash groupTag = ChordHash.fromChordStart(_chord);

  movedToGroup(ChordHash? groupHash){
    if(groupHash == null) return ChordSpecBase(chord: ChordHash.cleanChordStart(chord), output: output);
    var newChord = ChordHash.cleanChordStart(chord);
    for(var (i,c) in groupHash.asList.indexed){
      newChord[i] = CharClassification.parse(c);
    }
    return ChordSpecGroupMember(chord: newChord, output: output);
  }
}

class ChordSpecGroupAndMember extends ChordSpecGroupMember implements ChordSpecGroup {

  late ChordHash hashTag = ChordHash.fromChord(_chord);

  ChordSpecGroupAndMember({required super.chord, required super.output});

  movedToGroup(ChordHash? groupHash){
    return null;
  }
}

class ChordSpecBase extends ChordSpec{

  ChordSpecBase( {required super.chord, required super.output}):super._();

  movedToGroup(ChordHash? groupHash){
    if(groupHash == null) return ChordSpecBase(chord: chord, output: output);
    var newChord = chord;
    for(var (i,c) in groupHash.asList.indexed){
      newChord[i] = CharClassification.parse(c);
    }
    return ChordSpecGroupMember(chord: chord, output: output);
  }
}

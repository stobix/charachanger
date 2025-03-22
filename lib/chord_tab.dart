import 'package:charachanger/dynamic_libraries/chord_spec.dart';
import 'package:charachanger/model/classification.dart';
import 'package:equatable/equatable.dart';

/// En tabb med chords
class ChordTab with EquatableMixin{
  get props => [tab, chordSpecs];
  List<CharClassification> tab;
  List<ChordSpec> chordSpecs;

  String get tabString => tab.map(
    (c) => switch(c){
      Character(char: var char) => char,
      _ => "?"
    }).join();

  ChordTab({required this.tab, required this.chordSpecs});
}

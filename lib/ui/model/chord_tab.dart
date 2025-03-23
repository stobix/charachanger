import 'package:charachanger/model/chord_spec.dart';
import 'package:charachanger/model/classification.dart';
import 'package:equatable/equatable.dart';
import 'package:charachanger/ui/model/tab_header.dart';

/// En tabb med chords
class ChordTab with EquatableMixin{
  get props => [tab, chordSpecs, tabHeader];
  List<CharClassification> tab;
  List<ChordSpec> chordSpecs;
  final TabHeader tabHeader;

  String get tabString => tab.map(
    (c) => switch(c){
      Character(char: var char) => char,
      _ => "?"
    }).join();

  ChordTab({required this.tab, required this.chordSpecs, required this.tabHeader});
}

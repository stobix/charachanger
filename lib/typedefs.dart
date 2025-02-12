import 'package:equatable/equatable.dart';

import 'dynamic_libraries/chord_spec.dart';
import 'model/classification.dart';
import 'model/layout.dart';

//typedef ChordSpec = ({List<Classification> chord, List<Classification> output});
//typedef ChordList = List<ChordSpec>;
//typedef ChordTab = ({List<Classification> tab, ChordList spec});
typedef Grouping = CharClassification Function(ChordSpec c, Layout layout);




/// En tabb med chords
class ChordTab with EquatableMixin{
  get props => [tab, chordSpecs];
  List<CharClassification> tab;
  List<ChordSpec> chordSpecs;

  ChordTab({required this.tab, required this.chordSpecs});
}

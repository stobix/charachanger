import 'package:charachanger/hashing.dart';

import 'dynamic_libraries/chord_spec.dart';
import 'model/classification.dart';
import 'model/layout.dart';
import 'package:collection/collection.dart';

//typedef ChordSpec = ({List<Classification> chord, List<Classification> output});
//typedef ChordList = List<ChordSpec>;
//typedef ChordTab = ({List<Classification> tab, ChordList spec});
typedef Grouping = CharClassification Function(ChordSpec c, Layout layout);




/// En tabb med chords
class ChordTab {
  List<CharClassification> tab;
  List<ChordSpec> chordSpecs;

  ChordTab({required this.tab, required this.chordSpecs});
}

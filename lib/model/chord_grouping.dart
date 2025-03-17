import 'package:charachanger/model/classification.dart';

import '../dynamic_libraries/chord_spec.dart';

class ChordGrouping {
  final List<ChordSpec> chordSpecs;
  final List<CharClassification> initials;

  ChordGrouping({required this.chordSpecs, required this.initials});

}
import 'package:charachanger/model/classification.dart';

import '../dynamic_libraries/chord_spec.dart';

/// A grouping of chords that share the same initial characters. Used to display
/// chords in the UI.
class ChordGrouping {
  final List<ChordSpec> chordSpecs;
  final List<CharClassification> initials;

  ChordGrouping({required this.chordSpecs, required this.initials});

}
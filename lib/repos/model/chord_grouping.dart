import 'package:charachanger/model/classification.dart';

import '../../model/chord_spec.dart';

/// A grouping of chords that share the same initial characters. Used to create tabs for displaying chords in the UI.
class ChordGrouping {
  final List<ChordSpec> chordSpecs;
  final List<CharClassification> initials;

  ChordGrouping({required this.chordSpecs, required this.initials});

}
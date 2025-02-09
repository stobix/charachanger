import '../dynamic_libraries/chord_spec.dart';
import 'classification.dart';
import 'layout.dart';

CharClassification byChords(ChordSpec c, Layout layout) =>
    switch(c.chord.firstWhere((c) => c is! ZERO)){
      Keycode k => layout.characterFor(k),
      var other => other,
    };

CharClassification byOutput(ChordSpec c, Layout layout) =>
    switch(c.output.firstWhere((c) => c is! ZERO)){
      Keycode k => layout.characterFor(k),
      var other => other,
    };


late var groupings = {
  "chords":byChords,
  "output":byOutput
};

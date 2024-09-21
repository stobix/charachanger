import '../typedefs.dart';
import 'classification.dart';
import 'layout.dart';

Classification byChords(ChordSpec c, Layout layout) =>
    switch(c.chord.firstWhere((c) => c is! ZERO)){
      Keycode k => layout.characterFor(k),
      var other => other,
    };

Classification byOutput(ChordSpec c, Layout layout) =>
    switch(c.output.firstWhere((c) => c is! ZERO)){
      Keycode k => layout.characterFor(k),
      var other => other,
    };

late var groupings = {
  "chords":byChords,
  "output":byOutput
};

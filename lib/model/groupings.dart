import '../dynamic_libraries/chord_spec.dart';
import 'classification.dart';
import 'layout.dart';
import '../grouping.dart';

final groupings = {
  "chords": Grouping((ChordSpec c, Layout layout) =>
      switch (c.chord.firstWhere((c) => c is! ZERO)) {
        Keycode k => layout.characterFor(k),
        var other => other,
      }),
  "output": Grouping((ChordSpec c, Layout layout) =>
      switch (c.output.firstWhere((c) => c is! ZERO)) {
        Keycode k => layout.characterFor(k),
        var other => other,
      }),
};

final byChords = groupings["chords"]!;
final byOutput = groupings["output"]!;

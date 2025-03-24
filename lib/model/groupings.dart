import 'chord_spec.dart';
import 'classification.dart';
import 'layout.dart';
import 'ordering.dart';

final groupings = {
  "chords": GroupByOrdering("cords",(ChordSpec c, Layout layout) =>
      switch (c.chord.firstWhere((c) => c is! ZERO)) {
        Keycode k => layout.characterFor(k),
        var other => other,
      }),
  "output": GroupByOrdering("output",(ChordSpec c, Layout layout) =>
      switch (c.output.firstWhere((c) => c is! ZERO)) {
        Keycode k => layout.characterFor(k),
        var other => other,
      }),
};

final byChords = groupings["chords"]!;
final byOutput = groupings["output"]!;

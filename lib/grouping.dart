import 'package:charachanger/dynamic_libraries/chord_group.dart';

import 'dynamic_libraries/chord_spec.dart';
import 'model/classification.dart';
import 'model/layout.dart';
import 'package:collection/collection.dart';

//typedef ChordSpec = ({List<Classification> chord, List<Classification> output});
//typedef ChordList = List<ChordSpec>;
//typedef ChordTab = ({List<Classification> tab, ChordList spec});

class Grouping {
  final CharClassification Function(ChordSpec c, Layout layout) specClassification;

  Grouping(this.specClassification);

  List<({CharClassification classification,List<ChordSpec> chords})> classifyLibrary(Library library, Layout layout) {
      var u = [...library.specs
          .groupListsBy((c) => specClassification(c, layout))
          .entries.sortedBy((e) => e.key)
          .map((e) => (classification: e.key, chords: e.value))
      ];
      return u;
  }
}






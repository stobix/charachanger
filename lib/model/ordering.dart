import 'package:charachanger/model/library.dart';

import 'chord_spec.dart';
import 'classification.dart';
import 'layout.dart';
import 'package:collection/collection.dart';

//typedef ChordSpec = ({List<Classification> chord, List<Classification> output});
//typedef ChordList = List<ChordSpec>;
//typedef ChordTab = ({List<Classification> tab, ChordList spec});

class GroupByOrdering {
  final CharClassification Function(ChordSpec c, Layout layout) specClassification;

  GroupByOrdering(this.specClassification);

  List<({CharClassification classification,List<ChordSpec> chords})> classifyLibrary(Library library, Layout layout) {
      var u = [...library.specs
          .groupListsBy((c) => specClassification(c, layout))
          .entries.sortedBy((e) => e.key)
          .map((e) => (classification: e.key, chords: e.value))
      ];
      return u;
  }
}






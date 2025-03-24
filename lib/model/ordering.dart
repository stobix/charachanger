import 'package:charachanger/model/library.dart';

import 'chord_spec.dart';
import 'classification.dart';
import 'layout.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

class GroupByOrdering with EquatableMixin {
  final String name;
  final CharClassification Function(ChordSpec c, Layout layout) specClassification;

  GroupByOrdering(this.name, this.specClassification);

  @override
  List<Object?> get props => [name, specClassification];

  List<({CharClassification classification,List<ChordSpec> chords})> classifyLibrary(Library library, Layout layout) {
      var u = [...library.specs
          .groupListsBy((c) => specClassification(c, layout))
          .entries.sortedBy((e) => e.key)
          .map((e) => (classification: e.key, chords: e.value))
      ];
      return u;
  }
}






import 'dart:async';
import 'package:charachanger/model/chord_spec.dart';
import 'package:charachanger/model/library.dart';
import 'package:charachanger/model/layout.dart';
import 'package:charachanger/model/ordering.dart';
import 'package:charachanger/ui/model/chord_tab.dart';
import 'package:charachanger/repos/model/chord_grouping.dart';
import 'package:charachanger/ui/model/tab_header.dart';
import 'package:rxdart/rxdart.dart';

import '../model/classification.dart';

class TabsRepo {
  final BehaviorSubject<List<ChordTab>> _tabsStream = BehaviorSubject();
  late Stream<List<ChordTab>> tabsStream = _tabsStream.stream;

  Future<void> updateTabs(
    Library library,
    GroupByOrdering grouping,
    Layout layout,
  ) async {
    var chordGroups = grouping.classifyLibrary(library, layout);

    var acc = <ChordGrouping>[];
    var currentSpecs = <ChordSpec>[];
    var currentChars = <CharClassification>[];

    for (var g in chordGroups) {
      if (currentSpecs.length > 10 || (g.chords.length > 10 && currentChars.isNotEmpty)) {
        acc.add(ChordGrouping(initials: currentChars, chordSpecs: currentSpecs));
        currentSpecs = g.chords;
        currentChars = <CharClassification>[g.classification];
      } else {
        currentChars.add(g.classification);
        currentSpecs += g.chords;
      }
    }
    if (currentChars.isNotEmpty) {
      acc.add(ChordGrouping(initials: currentChars, chordSpecs: currentSpecs));
    }

    _tabsStream.add(
      [
        for (var group in acc)
          ChordTab(
            tab: group.initials,
            chordSpecs: group.chordSpecs,
            tabHeader: TabHeader(layout: layout, cs: group.initials),
          )
      ],
    );
  }
}

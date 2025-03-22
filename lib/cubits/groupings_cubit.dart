import 'package:charachanger/chord_tab.dart';

import 'groupings_repo.dart';
import '../dynamic_libraries/chord_group.dart';
import '../hashing.dart';
import '../model/layout.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../dynamic_libraries/chord_spec.dart';
import '../model/classification.dart';
import '../grouping.dart';

part 'groupings_state.dart';

class GroupingsCubit extends Cubit<GroupingsState> {
  GroupingsCubit({required Layout layout, required Grouping grouping, required GroupingsRepo repo})
      : super(NoChords(layout: layout, grouping: grouping)) {

    repo.currentGroupingStream.listen((g){
        var currentTabs = [
          for( var group in g.chordGroupings  )
            ChordTab(tab: group.initials, chordSpecs: group.chordSpecs)
        ];
        print("tabs: ${currentTabs.length}");
        emit(switch(state){
          NoChords n => n.toEmptyGrouping().copy(chordTabs: currentTabs),
          HasGrouping g => g.copy(chordTabs: currentTabs),
        });
    });
    repo.selectedGroupStream.listen((library){
      emit(switch(state){
        NoChords n => n.toEmptyGrouping().copy(currentLibrary: library),
        HasGrouping g => g.copy(currentLibrary: library),
      });
      repo.createGroupings(library, state.grouping, state.layout);
    });
    repo.libraryNamesStream.listen((names){
      emit(switch(state){
        NoChords n => n.toEmptyGrouping().copy(libraryNames: names),
        HasGrouping g => g.copy(libraryNames: names),
      });
    });
  }

  verifyHasAll(List<ChordTab>? currentTabs){

  }


  Future<void> setLayout(Layout layout) async {
    emit(state.withLayout(layout));

  }
  Future<void> setGrouping(Grouping grouping) async {
    emit(state.withGrouping(grouping));
  }

}

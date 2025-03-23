import 'package:charachanger/ui/model/chord_tab.dart';

import '../repos/groupings_repo.dart';
import '../model/library.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../model/chord_spec.dart';

part 'groupings_state.dart';

class GroupingsCubit extends Cubit<GroupingsState> {
  GroupingsCubit({required GroupingsRepo repo})
      : super(NoChords()) {

    repo.currentGroupingStream.listen((currentTabs){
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
    });
    repo.libraryNamesStream.listen((names){
      emit(switch(state){
        NoChords n => n.toEmptyGrouping().copy(libraryNames: names),
        HasGrouping g => g.copy(libraryNames: names),
      });
    });
  }
}

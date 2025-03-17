import 'package:bloc/bloc.dart';
import 'package:charachanger/chord_tab.dart';
import 'package:charachanger/cubits/groupings_repo.dart';
import 'package:charachanger/typedefs.dart';
import 'package:charachanger/model/groupings.dart';

class TabState {
  final int selectedIndex;
  final List<ChordTab> tabs;

  TabState({required this.selectedIndex, required this.tabs});

  TabState copyWith({int? selectedIndex, List<ChordTab>? tabs}) {
    return TabState(
      selectedIndex: selectedIndex ?? this.selectedIndex,
      tabs: tabs ?? this.tabs,
    );
  }

  @override
  String toString() {
    return 'TabState(selectedIndex: $selectedIndex, tabs: $tabs)';
  }
}

class TabCubit extends Cubit<TabState> {
  final GroupingsRepo groupingsRepo;

  TabCubit({required this.groupingsRepo}) : super(TabState(selectedIndex: 0, tabs: [])) {
    groupingsRepo.currentGroupingStream.listen((groupingState) {
      final chordTabs = groupingState.chordGroupings.map((grouping) {
        return ChordTab(
          tab: grouping.initials,
          chordSpecs: grouping.chordSpecs,
        );
      }).toList();
      setTabs(chordTabs);
    });
  }

  void selectTab(int index) => emit(state.copyWith(selectedIndex: index));

  void setTabs(List<ChordTab> tabs) => emit(state.copyWith(tabs: tabs));
}
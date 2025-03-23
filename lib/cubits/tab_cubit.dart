import 'package:bloc/bloc.dart';
import '../repos/groupings_repo.dart';

class TabSelectionState {
  final int selectedIndex;

  TabSelectionState({required this.selectedIndex});

  TabSelectionState copyWith({int? selectedIndex}) {
    return TabSelectionState(
      selectedIndex: selectedIndex ?? this.selectedIndex,
    );
  }

  @override
  String toString() {
    return 'TabState(selectedIndex: $selectedIndex)';
  }
}

class TabSelectionCubit extends Cubit<TabSelectionState> {
  final GroupingsRepo groupingsRepo;

  TabSelectionCubit({required this.groupingsRepo}) : super(TabSelectionState(selectedIndex: 0)) {
    groupingsRepo.currentGroupingStream.listen((groupingState) {
      selectTab(0);
    });
  }

  void selectTab(int index) => emit(state.copyWith(selectedIndex: index));
}
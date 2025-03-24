import 'package:bloc/bloc.dart';
import '../repos/tabs_repo.dart';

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
  final TabsRepo tabsRepo;

  TabSelectionCubit({required this.tabsRepo}) : super(TabSelectionState(selectedIndex: 0)) {
    tabsRepo.tabsStream.listen((groupingState) {
      selectTab(0);
    });
  }

  void selectTab(int index) => emit(state.copyWith(selectedIndex: index));
}
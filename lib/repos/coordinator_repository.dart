import 'package:charachanger/repos/libraries_repo.dart';
import 'package:charachanger/repos/layout_repository.dart';
import 'package:charachanger/model/layout.dart';
import 'package:charachanger/repos/group_by_repository.dart';
import 'package:charachanger/repos/tabs_repo.dart';

import '../model/ordering.dart';
import '../model/library.dart';

class CoordinatorRepository {
  final LibrariesRepo groupingsRepo;
  final LayoutRepository layoutRepo;
  final GroupByRepository groupingRepo;
  final TabsRepo tabsRepo;

  Library? _selectedGroup;
  Layout? _currentLayout;
  GroupByOrdering? _selectedOrdering;

  CoordinatorRepository({
    required this.groupingsRepo,
    required this.layoutRepo,
    required this.groupingRepo,
    required this.tabsRepo,
  }) {
    // Listen to selectedGroupStream and update _selectedGroup
    groupingsRepo.selectedLibraryStream.listen((selectedGroup) {
      _selectedGroup = selectedGroup;
      _createGroupings();
    });

    // Listen to currentLayoutStream and update _currentLayout
    layoutRepo.currentLayoutStream.listen((currentLayout) {
      _currentLayout = currentLayout;
      _createGroupings();
    });

    // Listen to selectedOrderingStream and update _selectedOrdering
    groupingRepo.selectedOrderingStream.listen((selectedOrdering) {
      _selectedOrdering = selectedOrdering;
      _createGroupings();
    });
  }

  void _createGroupings() {
    print("selectedGroup: $_selectedGroup, currentLayout: $_currentLayout, selectedOrdering: $_selectedOrdering");
    if (_selectedGroup != null && _currentLayout != null && _selectedOrdering != null) {
      tabsRepo.updateTabs(
        _selectedGroup!,
        _selectedOrdering!,
        _currentLayout!,
      );
    }
  }
}

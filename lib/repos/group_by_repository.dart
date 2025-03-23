import 'dart:async';
import 'package:charachanger/model/ordering.dart';
import 'package:rxdart/rxdart.dart';

class GroupByRepository {
  GroupByRepository(this._selectedGrouping);

  GroupByOrdering _selectedGrouping;
  late var _selectedGroupingController = BehaviorSubject<GroupByOrdering>.seeded(_selectedGrouping);

  GroupByOrdering get selectedOrdering => _selectedGrouping;
  Stream<GroupByOrdering> get selectedOrderingStream => _selectedGroupingController.stream;

  void selectOrdering(GroupByOrdering ordering) {
    _selectedGrouping = ordering;
    _selectedGroupingController.add(ordering);
  }

  void dispose() {
    _selectedGroupingController.close();
  }
}

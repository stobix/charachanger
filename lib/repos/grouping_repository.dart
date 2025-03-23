import 'dart:async';
import 'package:charachanger/model/grouping.dart';

class GroupByRepository {
  GroupByRepository(this._selectedGrouping);

  GroupByOrdering _selectedGrouping;
  final _selectedGroupingController = StreamController<GroupByOrdering>.broadcast();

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

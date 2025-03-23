import 'package:bloc/bloc.dart';
import 'package:charachanger/model/ordering.dart';
import 'package:charachanger/repos/group_by_repository.dart';

class GroupByCubit extends Cubit<GroupByOrdering> {
  final GroupByRepository _repository;

  GroupByCubit(this._repository) : super(_repository.selectedOrdering) {
     _repository.selectedOrderingStream.listen((ordering) {
      emit(ordering);
    });
  }

}

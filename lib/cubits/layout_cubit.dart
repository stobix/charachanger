import 'package:bloc/bloc.dart';
import 'package:charachanger/model/layout.dart';
import 'package:charachanger/repos/layout_repository.dart';

class LayoutCubit extends Cubit<Layout> {
  final LayoutRepository layoutRepository;

  LayoutCubit({required this.layoutRepository}) : super(layoutRepository.currentLayout) {
    layoutRepository.currentLayoutStream.listen((layout) {
      emit(layout);
    });
  }

  void updateLayout(Layout layout) {
    layoutRepository.updateLayout(layout);
  }
}

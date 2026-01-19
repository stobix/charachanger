import 'package:charachanger/model/layout.dart';
import 'package:charachanger/repos/native_interop_repo.dart';
import 'package:rxdart/rxdart.dart';

class LayoutRepository {
  BehaviorSubject<Layout> _currentLayoutStream = BehaviorSubject();
  late Stream<Layout> currentLayoutStream = _currentLayoutStream.stream;
  late Layout _currentLayout;

  Layout get currentLayout => _currentLayout;

  set currentLayout(Layout layout) {
    _currentLayout = layout;
    _currentLayoutStream.add(layout);
  }

  LayoutRepository({required Layout initialLayout, required NativeInteropRepo interopRepo}) {
    _currentLayout = initialLayout;
    _currentLayoutStream.add(initialLayout);
    interopRepo.layoutChangeStream.listen((layoutChange) {
      print("Got change $layoutChange");
    }
    );
  }

  void updateLayout(Layout layout) {
    currentLayout = layout;
  }
}

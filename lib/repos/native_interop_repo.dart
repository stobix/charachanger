import 'package:flutter/services.dart';
import 'package:rxdart/rxdart.dart';
sealed class LayoutChangeEvent {
}
class LayoutChanged extends LayoutChangeEvent{
  dynamic someKindOfMap;
  @override
  String toString() => someKindOfMap.toString();

}

class NativeInteropRepo {
  static const layoutChannel = MethodChannel("charachanger/layoutEvents");

  final BehaviorSubject<LayoutChangeEvent> _layoutChangeStream = BehaviorSubject();
  late Stream<LayoutChangeEvent> layoutChangeStream = _layoutChangeStream.stream;

  Future<void> pollForLayoutChange() async {
    try {
      final result = await layoutChannel.invokeMapMethod<String, dynamic>('reportLayoutChange');
      _layoutChangeStream.add(LayoutChanged()..someKindOfMap = result);

    } on PlatformException catch (e) {
      print("Native ouch: ${e.message}");
    }
    on MissingPluginException catch (e){
      print ("Native call not supported yet.");
    }

  }

}
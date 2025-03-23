import 'package:charachanger/layouts/dvorak.dart';
import 'package:charachanger/layouts/qwerty.dart';

import '../utils/null_juggling.dart';
import 'package:equatable/equatable.dart';

import '../utils/better_try.dart';
import 'classification.dart';
import 'package:collection/collection.dart';

abstract class Layout with EquatableMixin {
  get props => [];
  const Layout();
  String get name;
  Character characterFor(Keycode k) => switch(k.value){
    null => UnmappedCharacter(value: null, char: ""),
    int value => tryRunning(
            () =>
            (
                addendum.firstWhereOrNull((a) => a.$1 == value)?.let((x) => Character(value: x.$2.codeUnitAt(0), char: x.$2))
                    ?? conversion260.elementAtOrNull(value-260)?.let((c) => Character(value: c.codeUnitAt(0), char: c))
                    ?? conversion301.elementAtOrNull(value-301)?.let((c) => Character(value: c.codeUnitAt(0), char: c))
            )  ?? UnmappedCharacter(value: value, char: "") ,
        orElse: () => UnmappedCharacter(value: value, char: "")),
  };

  Keycode keycodeFor(Character s) =>
      switch(addendum.firstWhereOrNull((a) => a.$2 == s.char)?.$1
          ?? conversion260.indexWhereOrNull((c) => c == s.char)?.let((i) => i+260)
          ?? conversion301.indexWhereOrNull((c) => c == s.char)?.let((i) => i+301)
      ){
        null => InvalidKeycode(invalidChar: s.char),
        int i => Keycode(value: i)
      };


  List<String?> get conversion260;
  List<String?> get conversion301;

  Set<(int, String)> get addendum => {};

}

const layouts = [
  AmericanQwerty(),
  Dvorak(),
  Swerty(),
  ];

extension ListOps<A> on List<A> {
  int? indexWhereOrNull(bool Function(A a) test) {
    final location = indexWhere(test);
    return switch(location){
      -1 => null,
    int real => real,
  };
  }
}
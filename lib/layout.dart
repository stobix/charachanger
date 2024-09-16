import 'package:equatable/equatable.dart';
import 'package:keychorder/null_juggling.dart';

import 'better_try.dart';
import 'classification.dart';
import 'package:collection/collection.dart';

abstract class Layout {
  const Layout();
  String get name;
  Character characterFor(Keycode k) => switch(k.value){
    int value => tryRunning(
            () =>
            (
                addendum.firstWhereOrNull((a) => a.$1 == value)?.let((x) => Character(value: x.$2.codeUnitAt(0), char: x.$2))
                    ?? conversion260.elementAtOrNull(value-260)?.let((c) => Character(value: c.codeUnitAt(0), char: c))
                    ?? conversion301.elementAtOrNull(value-301)?.let((c) => Character(value: c.codeUnitAt(0), char: c))
            )  ?? UnmappedCharacter(value: value, char: "") ,
        orElse: () => UnmappedCharacter(value: value, char: "")),
    null => UnmappedCharacter(value: null, char: ""),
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

const ccQwerty = MurcanQwerty();
const dvorak = Dvorak();
const swerty = Swerty();

const layouts = [
  ccQwerty,
  dvorak,
  swerty,
  ];

class MurcanQwerty extends Layout with EquatableMixin {
  const MurcanQwerty();

  get props => [];
  get name => "american qwerty";
  final conversion260 = const [
    "a","b","c","d","e","f","g","h","i","j","k","l","m","n","o","p","q","r","s","t","u","v","w","x","y","z",
    "1","2","3","4","5","6","7","8","9","0",
];

      final conversion301 = const [
        "-","=","[","]","\\",
        null,
        ";","'","`",",",".","/",
     ];


  final addendum = const {
  };

}

class Dvorak extends Layout {
  const Dvorak();
  get name => "dvorak";
  final conversion260 = const [
  "a","x","j","e",".","u","i","d","c","h","t","n","m","b","r","l","'","p","o","y","g","k",",","q","f",";",
  "1","2","3","4","5","6","7","8","9","0",
  ];
  final conversion301 = const [
    "[","]","/","=","\\",
    null,
    "s","-","`","w","v","z",
  ];
}

class Swerty extends MurcanQwerty {
  const Swerty();
  get name => "qwerty (se)";
  final conversion301 = const [
    "+",
    "`",
    "å",
    "¨",
    "'",
    null,
    "ö",
    "ä",
    "§",
    ",",
    ".",
    "-",
  ];

  @override
  final addendum = const {
    (356, "ö"),
  };
}

extension ListOps<A> on List<A> {
  int? indexWhereOrNull(bool Function(A a) test) {
    final location = indexWhere(test);
    return switch(location){
      -1 => null,
    int real => real,
  };
  }
}
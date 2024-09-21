import '../model/layout.dart';

class AmericanQwerty extends Layout {
  const AmericanQwerty();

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

class Swerty extends AmericanQwerty {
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

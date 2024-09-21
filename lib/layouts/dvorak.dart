import '../model/layout.dart';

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

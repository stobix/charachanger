import 'package:flutter_test/flutter_test.dart';
import 'package:keychorder/classification.dart';
import 'package:keychorder/main.dart';

main(){

  group("classification",(){
    test("ö is a character", (){
      expect(Classification.parse("ö".codeUnitAt(0)),isA<Character>());
    });
    test("ö is length 1", (){
      expect("åäö".codeUnits,[229,228,246]);
    });
  });
  group("keyCode identity",(){
    var a = List.generate(160,(i) => (i+32).toKeyCode.fromKeyCode);
    var b = List.generate(160,(i) => (i+32));
    for(int i=0; i<a.length;i++){
      test("${a[i]}(${a[i].asChar}) = ${b[i]} (${b[i].asChar})",(){
        expect(a[i],b[i]);
      });
    }
  });

  group("fromLayut identity",(){
    var a = List.generate(60,(i) => (i+32).asChar.toQwerty.toDvorak);
    var b = List.generate(60,(i) => (i+32).asChar);
    for(int i=0; i<a.length;i++){
      test("${a[i]} = ${b[i]} ",(){
        expect(a[i],b[i]);
      });
    }

  });
}

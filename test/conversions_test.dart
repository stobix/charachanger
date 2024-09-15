import 'package:flutter_test/flutter_test.dart';
import 'package:keychorder/classification.dart';
import 'package:keychorder/layout.dart';
import 'package:keychorder/main.dart';

main(){
  group("layout conversions", (){
    layouts.forEach((l){
      group(l.name,(){
      final keys = List.generate(256, (e) => e+257);
      keys.forEach((k) => test("$k identity", (){
        var code = Classification.parse(k) as Keycode;
        expect(l.keycodeFor(l.characterFor(code)).value,k);
      })
      );
    });
    });
  });
}

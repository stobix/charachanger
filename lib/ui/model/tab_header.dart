import 'package:flutter/material.dart';

import '../../model/classification.dart';
import '../../model/layout.dart';

class TabHeader extends StatelessWidget {
  const TabHeader({
    super.key,
    required this.layout,
    required this.cs,
  });

  final Layout layout;
  final List<CharClassification> cs;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, right: 8, bottom: 8),
      child: Chip(label:
      switch(cs){
        [var a, var b] =>
            Row(children: [formatTabHeaderLetter(a),Text("-"),formatTabHeaderLetter(b)]),
        [var a] =>
            Row(children: [formatTabHeaderLetter(a),]),
        [] => throw UnimplementedError(),
        [var a, ..., var b] =>
            Row(children: [formatTabHeaderLetter(a),Text("-"),formatTabHeaderLetter(b)]),
      }),
    );
  }

  Widget formatTabHeaderLetter(CharClassification c) =>
      switch(c){
        Character() => Text(c.char),
        InvalidKeycode(:var invalidChar) => Text(invalidChar, style: TextStyle(color: Colors.redAccent, backgroundColor: Colors.red.shade900)),
        Keycode k => Text(layout.characterFor(k).char),
        Ignored() => Text("${c.value}", style: const TextStyle(color: Colors.yellow)),
        Special() => Icon(c.icon),
        ZERO() => Container(),//const Text("0"),
        SomeChordMagic() => const Icon(Icons.upcoming_sharp),
        CharaChommand() => const Icon(Icons.abc),
        Mouse() => const Icon(Icons.mouse),
      };
}

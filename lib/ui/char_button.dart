import 'dart:async';

import 'package:flutter/material.dart';

import '../model/classification.dart';
import '../model/layout.dart';

class CharButton extends StatelessWidget {
  const CharButton({
    super.key,
    required this.layout,
    required this.c,
    required this.charToKey,
    required this.keyToChar,
  });

  final Layout layout;
  final CharClassification c;
  final FutureOr<void> Function(Character c) charToKey;
  final FutureOr<void> Function(Keycode k) keyToChar;

  @override
  Widget build(BuildContext context) => switch(c){
    Character c =>
        ActionChip(
          label: Text(c.char),
          labelStyle: const TextStyle(color: Colors.red),
          tooltip: "${c.value}",
          onPressed: () => charToKey(c),
        ),

    InvalidKeycode(:var invalidChar) =>
        Text(invalidChar, style: TextStyle(color: Colors.redAccent, backgroundColor: Colors.red.shade900)),
    Keycode k =>
        ActionChip(
          label: Text(layout.characterFor(k).char),
          labelStyle: const TextStyle(color: Colors.green),
          tooltip: "${k.value} ",
          onPressed: () => keyToChar(k),
        ),
    Ignored() => Text("${c.value}", style: const TextStyle(color: Colors.yellow)),
    Special s => Icon(s.icon),
    ZERO() => Container(height: 0,),//const Text("0"),
    SomeChordMagic() => const Icon(Icons.upcoming_sharp),
    CharaChommand() => const Icon(Icons.abc),
    Mouse() => const Icon(Icons.mouse),
  };
}

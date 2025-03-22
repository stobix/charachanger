import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import '../main.dart';

sealed class CharClassification with EquatableMixin implements Comparable<CharClassification> {
  get props => [value];
  @override
  int compareTo(CharClassification other) =>
  switch((this.value, other.value)){
    (null, null) => 0,
    (null, _) => -1,
    (_, null) => 1,
    (int a,int b) => a.compareTo(b),
  };

  // Need this this to always be a number for simplicity's sake, so negative numbers are "absent" instead of null being "absent".
  final int? value;

  CharClassification({required this.value});

  factory CharClassification.parse(int char) =>
      switch(char){
        0 => ZERO(),
        int char when char < 32 => Ignored(value: char),
        int char when char >= 32 && char < 256 => Character(value: char, char: char.asChar),
        129 || 141 || 143 || 144 || 525 || 526 || 527 => Ignored(value: char),
        int char when char > 256 && char < 511 => Keycode(value: char),
        int char when char < 524 => SomeChordMagic(value: char),
        536 => Special(value: char, icon: Icons.control_point_duplicate),
        513 => Special(value: char, icon: Icons.arrow_upward_rounded),
        517 => Special(value: char, icon: Icons.arrow_upward),
      // TODO More specials
      // TODO Mouse
        int() => Ignored(value: char),
      };
}
class ZERO extends CharClassification {
  ZERO():super(value: 0);
}
class Character extends CharClassification {
  final String char;
  Character({required this.char, required super.value});
  @override
  String toString() => "$runtimeType $value";
}
class UnmappedCharacter extends Character {
  UnmappedCharacter({required super.char, required super.value});

}
class Keycode extends CharClassification {
  Keycode({required super.value});
  String toString() => "$runtimeType $value";
}

class InvalidKeycode extends Keycode {
  String invalidChar;
  InvalidKeycode({required this.invalidChar}):super(value: -1);
}

class Ignored extends CharClassification {
  Ignored({required super.value});
  String toString() => "$runtimeType $value";
}
class SomeChordMagic extends CharClassification {
  SomeChordMagic({required super.value});
}
class CharaChommand extends CharClassification {
  CharaChommand({required super.value});
}
class Special extends CharClassification {
  final IconData? icon;
  Special( {this.icon,required super.value});
  String toString() => "$runtimeType $value";
}
class Mouse extends CharClassification {
  Mouse({required super.value});
}

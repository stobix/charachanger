import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:keychorder/main.dart';

sealed class Classification with EquatableMixin implements Comparable<Classification> {
  get props => [value];
  @override
  int compareTo(Classification other) =>
  switch((this.value, other.value)){
    (null, null) => 0,
    (null, _) => -1,
    (_, null) => 1,
    (int a,int b) => a.compareTo(b),
  };

  final int? value;

  Classification({required this.value});

  factory Classification.parse(int char) =>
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
class ZERO extends Classification {
  ZERO():super(value: 0);
}
class Character extends Classification {
  final String char;
  Character({required this.char, required super.value});
  @override
  String toString() => "$runtimeType $value";
}
class UnmappedCharacter extends Character {
  UnmappedCharacter({required super.char, required super.value});

}
class Keycode extends Classification {
  Keycode({required super.value});
  String toString() => "$runtimeType $value";
}

class InvalidKeycode extends Keycode {
  String invalidChar;
  InvalidKeycode({required this.invalidChar}):super(value: null);
}

class Ignored extends Classification {
  Ignored({required super.value});
  String toString() => "$runtimeType $value";
}
class SomeChordMagic extends Classification {
  SomeChordMagic({required super.value});
}
class CharaChommand extends Classification {
  CharaChommand({required super.value});
}
class Special extends Classification {
  final IconData? icon;
  Special( {this.icon,required super.value});
  String toString() => "$runtimeType $value";
}
class Mouse extends Classification {
  Mouse({required super.value});
}

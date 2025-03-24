import 'package:charachanger/model/chord_spec.dart';
import 'package:charachanger/model/classification.dart';
import 'package:equatable/equatable.dart';

sealed class Library with EquatableMixin {

  final List<ChordSpec> specs;

  Library({required this.specs});
}
class BaseLibrary extends Library{
  get props => [specs];

  BaseLibrary({required super.specs});
}

class DynamicLibrary extends Library {
  get props => [address, name, specs];
  final List<CharClassification> name;
  final String address;

  DynamicLibrary({required this.name, required this.address, required super.specs});

}

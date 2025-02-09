part of 'groupings_cubit.dart';

sealed class GroupingsState extends Equatable {
  get props => [layout, grouping];
  final Layout layout;
  final CharClassification Function(ChordSpec c, Layout layout) grouping;


  GroupingsState({required this.layout, required this.grouping, });

  GroupingsState withLayout(Layout layout);

  GroupingsState withGrouping(Grouping grouping);
}

class NoChords extends GroupingsState {
  NoChords({required super.layout, required super.grouping, });

  @override
  GroupingsState withLayout(Layout layout) => NoChords(layout: layout, grouping: grouping, );

  @override
  GroupingsState withGrouping(Grouping grouping) => NoChords(layout: layout, grouping: grouping, );

  HasGrouping toEmptyGrouping() => HasGrouping(chordTabs: [], grouping: grouping, layout: layout, currentGroup: BaseLibrary(specs: []), libraryNames: []);
}

class HasGrouping extends GroupingsState {
  get props => [layout,grouping,currentGroup, chordTabs, libraryNames];

  final List<ChordTab> chordTabs;

  final Library currentGroup;

  final List<({ChordHash? hash, List<CharClassification> name})> libraryNames;

  HasGrouping({required this.chordTabs, required super.grouping, required super.layout, required this.currentGroup, required this.libraryNames}){
    print("current: ${currentGroup}");
  }

  @override
  GroupingsState withLayout(Layout layout) =>
      HasGrouping(layout: layout, grouping: grouping, currentGroup: currentGroup, libraryNames: libraryNames, chordTabs: chordTabs);

  @override
  GroupingsState withGrouping(Grouping grouping) =>
      HasGrouping(layout: layout, grouping: grouping, currentGroup: currentGroup, libraryNames: libraryNames, chordTabs: chordTabs);

  HasGrouping copy({
    final List<ChordTab>? chordTabs,
    final Library? currentGroup,
    final List<({ChordHash? hash, List<CharClassification> name})>? libraryNames,
  }) =>
      HasGrouping(
          grouping: grouping,
          layout: layout,
          currentGroup: currentGroup ?? this.currentGroup,
          libraryNames: libraryNames ?? this.libraryNames,
          chordTabs: chordTabs ?? this.chordTabs,
  );

}

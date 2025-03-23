part of 'groupings_cubit.dart';

sealed class GroupingsState extends Equatable {
  get props => [layout, grouping];
  final Layout layout;
  final GroupByOrdering grouping;

  GroupingsState({required this.layout, required this.grouping, });

  GroupingsState withLayout(Layout layout);

  GroupingsState withGrouping(GroupByOrdering grouping);
}

class NoChords extends GroupingsState {
  NoChords({required super.layout, required super.grouping, });

  @override
  GroupingsState withLayout(Layout layout) => NoChords(layout: layout, grouping: grouping, );

  @override
  GroupingsState withGrouping(GroupByOrdering grouping) => NoChords(layout: layout, grouping: grouping);

  HasGrouping toEmptyGrouping() => 
  HasGrouping(
    chordTabs: [], 
    grouping: grouping, 
    layout: layout, 
    currentLibrary: BaseLibrary(specs: []), 
    libraryNames: []
  );
}

class HasGrouping extends GroupingsState {
  get props => [layout,grouping,currentLibrary, chordTabs, libraryNames];

  final List<ChordTab> chordTabs;

  final Library currentLibrary;

  final List<ChordSpecLibrary> libraryNames;

  HasGrouping({required this.chordTabs, required super.grouping, required super.layout, required this.currentLibrary, required this.libraryNames}){
    print("current: ${currentLibrary}");
  }

  @override
  GroupingsState withLayout(Layout layout) =>
      HasGrouping(layout: layout, grouping: grouping, currentLibrary: currentLibrary, libraryNames: libraryNames, chordTabs: chordTabs);

  @override
  GroupingsState withGrouping(GroupByOrdering grouping) =>
      HasGrouping(layout: layout, grouping: grouping, currentLibrary: currentLibrary, libraryNames: libraryNames, chordTabs: chordTabs);

  HasGrouping copy({
    final List<ChordTab>? chordTabs,
    final Library? currentLibrary,
    final List<ChordSpecLibrary>? libraryNames,
  }) =>
      HasGrouping(
          grouping: grouping,
          layout: layout,
          currentLibrary: currentLibrary ?? this.currentLibrary,
          libraryNames: libraryNames ?? this.libraryNames,
          chordTabs: chordTabs ?? this.chordTabs,
  );

}

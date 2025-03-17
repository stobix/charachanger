import 'package:charachanger/cubits/groupings_cubit.dart';
import 'package:charachanger/cubits/groupings_repo.dart';
import 'package:charachanger/dynamic_libraries/chord_spec.dart';
import 'package:charachanger/ui/char_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChordLibrariesBar extends StatelessWidget {
  final bool shouldCopy;
  const ChordLibrariesBar({
    super.key, required this.shouldCopy,
  });

  @override
  Widget build(BuildContext context) {
    return
      Flexible(
        flex: 1,
        child:
        BlocBuilder<GroupingsCubit,GroupingsState>(
            builder: (context, state) =>
            switch(state){
              NoChords() => Container(),
                HasGrouping(:var libraryNames) => Row(
                    children: [
                      ...libraryNames.map(
                        (group) => DragTarget<ChordSpec>(
                          onWillAcceptWithDetails: (details) {
                            return switch (details.data) {
                              // No subgroups for now.
                              ChordSpecGroup() => false,
                              ChordSpecGroupMember(:var groupTag) =>
                                groupTag != group.hash,
                              ChordSpecBase() => true
                            };
                          },
                          onAcceptWithDetails: (details) {
                            context
                                .read<GroupingsRepo>()
                                .setGroup(details.data, group.hash);
                          },
                          builder: (context, candidate, rejected) =>
                              ActionChip.elevated(
                            label: Row(children: [
                              for (var (j, c) in group.name.indexed)
                                CharButton(
                                  layout: state.layout,
                                  c: c,
                                  charToKey: (char) => context
                                      .read<GroupingsRepo>()
                                      .selectLibrary(group.hash),
                                  keyToChar: (key) => context
                                      .read<GroupingsRepo>()
                                      .selectLibrary(group.hash),
                                ),
                            ]),
                            onPressed: () => context
                                .read<GroupingsRepo>()
                                .selectLibrary(group.hash),
                          ),
                        ),
                      ),
                      DragTarget<ChordSpec>(
                        onWillAcceptWithDetails: (details) {
                          return switch (details.data) {
                            // No subgroups for now.
                            ChordSpecGroup() => false,
                            ChordSpecGroupMember() => true,
                            ChordSpecBase() => false
                          };
                        },
                        onAcceptWithDetails: (details) {
                          context
                              .read<GroupingsRepo>()
                              .setGroup(details.data, null);
                        },
                        builder: (context, candidate, rejected) =>
                            ActionChip.elevated(
                          label: Text("None"),
                          onPressed: () =>
                              context.read<GroupingsRepo>().selectLibrary(null),
                        ),
                      )
                    ],
              )
            }
        ),

      );
  }
}

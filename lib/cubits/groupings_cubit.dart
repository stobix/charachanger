import 'dart:io';

import 'package:charachanger/model/backup_file.dart';
import 'package:charachanger/model/layout.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../model/classification.dart';
import '../model/groupings.dart';
import '../typedefs.dart';
import 'package:collection/collection.dart';

part 'groupings_state.dart';

class GroupingsCubit extends Cubit<GroupingsState> {
  GroupingsCubit({required Layout layout, required Grouping grouping}) : super(
      NoGrouping(layout: layout, grouping: grouping)
  );

  Future<void> gotFile(File file) async {
    var contents = file.readAsStringSync();
    var parsed = BackupFile.fromStr(contents);
    emit(HasGrouping(
      layout: state.layout,
      grouping: state.grouping,
      file: parsed,
    ));

  }

  Future<void> setLayeut(Layout layout) async {
    emit(state.withLayout(layout));

  }
  Future<void> setGrouping(Grouping grouping) async {

    emit(state.withGrouping(grouping));
  }
}

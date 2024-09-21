import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../typedefs.dart';
import '../model/backup_file.dart';
import '../model/layout.dart';

class ButtonMenu extends StatelessWidget {
  final BackupFile? file;
  final void Function(List input) inputToKeycodes;
  final void Function(List input) inputToCharacters;
  final void Function(List input) outputToKeycodes;
  final void Function(List input) outputToCharacters;
  final void Function(BackupFile file) onFileSelected;

  final Grouping grouping;
  final Map<String,Grouping> groupings;

  final Layout selectedLayout;
  final List<Layout> layouts;
  final void Function(Layout layout) onLayoutChanged;

  final void Function(Grouping newGroup) onGroupingChanged;

  const ButtonMenu({
    super.key,
    required this.file,
    required this.inputToKeycodes,
    required this.inputToCharacters,
    required this.outputToKeycodes,
    required this.outputToCharacters,
    required this.onFileSelected,
    required this.grouping,
    required this.onGroupingChanged,
    required this.groupings, required this.selectedLayout, required this.layouts, required this.onLayoutChanged,
  });


  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
          ...?switch(file?.chordList){
            null => null,
            List input => conversionButtons(context, input)
          },
          IconButton(
            icon: const Icon(Icons.upload),
            onPressed: () async {
              var f = await FilePicker.platform.pickFiles();
              if(f != null){
                var contents = File(f.files.single.path!).readAsStringSync();
                var parsed = BackupFile.fromStr(contents);
                onFileSelected(parsed);
              }
            },
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: DropdownButton(
              icon: Icon(Icons.sort),
              value: grouping,
              items: [
                for(var g in groupings.entries)
                  DropdownMenuItem(
                    value: g.value,
                    enabled: true,
                    child: Text(g.key),
                  )
              ],
              onChanged: (g) {
                if(g!=null)
                  onGroupingChanged(g);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: DropdownButton(
              value: selectedLayout,
              icon: Icon(Icons.keyboard),
              items: [
                for(var layout in layouts)
                  DropdownMenuItem(
                    value: layout,
                    enabled: true,
                    child: Text(layout.name),
                  )
              ],
              onChanged: (l) {
                if(l!=null)
                  onLayoutChanged(l);
              },
            ),
          ),
          IconButton(
            tooltip: "save",
            icon: const Icon(Icons.save),
            onPressed: file == null ? null : () async {
              var path = await FilePicker.platform.saveFile();
              if(path != null){
                switch(file?.toJson()){
                  case null: break;
                  case var json:
                    var jsonStr = jsonEncode(json);
                    File(path).writeAsString(jsonStr);
                };
              }
            },
          ),
        ]
    );
  }

  List<Widget> conversionButtons(BuildContext context, List<dynamic> input) => [
    TextButton(
      child: const Text("chords to keycodes"),
      onPressed: ()=> inputToKeycodes(input),
    ),
    TextButton(
      child: const Text("chords to characters"),
      onPressed: ()=> inputToCharacters(input),
    ),
    TextButton(
      child: const Text("output to keycodes"),
      onPressed: ()=> outputToKeycodes(input),
    ),
    TextButton(
      child: const Text("output to characters"),
      onPressed: ()=> outputToCharacters(input),
    ),
  ];
}

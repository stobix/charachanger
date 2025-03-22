import 'package:charachanger/dynamic_libraries/chord_spec.dart';
import 'package:charachanger/model/layout.dart';
import 'package:charachanger/ui/char_button.dart';
import 'package:flutter/material.dart';

class ChordView extends StatefulWidget {
  const ChordView({
    super.key,
    required this.spec,
    required this.layout, 
    this.onEnter, 
    this.onExit,
  });

  final ChordSpec spec;
  final Layout layout;
  final void Function()? onEnter;
  final void Function()? onExit;

  @override
  State<ChordView> createState() => _ChordViewState();
}

class _ChordViewState extends State<ChordView> {
  bool hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onHover: (event) {
        if (!hovered) {
          widget.onEnter?.call();
          setState(() {
            hovered = true;
          });
        }
      },
      onExit: (event) => setState(() {
        hovered = false;
        widget.onExit?.call();
      }),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: IntrinsicWidth(
          child: Card(
            color: switch (widget.spec) {
              ChordSpecLibrary() => Colors.orange,
              ChordSpecLibraryMember() => Colors.deepPurple,
              ChordSpecBase() => null,
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    for (var (j, c) in widget.spec.chord.indexed)
                      CharButton(
                        layout: widget.layout,
                        c: c,
                        charToKey: (char) => widget.spec.chord[j] = widget.layout.keycodeFor(char),
                        keyToChar: (key) => widget.spec.chord[j] = widget.layout.characterFor(key),
                      ),
                  ],
                ),
                const Icon(Icons.arrow_right_alt),
                Row(
                  children: [
                    for (var (j, c) in widget.spec.output.indexed)
                      CharButton(
                        layout: widget.layout,
                        c: c,
                        charToKey: (char) => widget.spec.output[j] = widget.layout.keycodeFor(char),
                        keyToChar: (key) => widget.spec.output[j] = widget.layout.characterFor(key),
                      ),
                  ],
                ),
                if (hovered)
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () {},
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

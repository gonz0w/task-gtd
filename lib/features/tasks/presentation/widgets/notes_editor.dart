import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:markdown_quill/markdown_quill.dart';
import 'package:task_gtd/core/theme/colors.dart';
import 'package:task_gtd/core/theme/spacing.dart';

/// Rich-text notes editor using flutter_quill.
///
/// Loads task notes (stored as markdown) into a Quill Delta editor.
/// Converts Delta back to markdown on save via markdown_quill.
/// Displays as rendered read-only text when not focused; switches
/// to editor mode on tap/focus.
///
/// Auto-saves on content change with ~1 second debounce.
class NotesEditor extends StatefulWidget {
  const NotesEditor({
    required this.initialMarkdown,
    required this.onSave,
    super.key,
  });

  /// The initial markdown content to load into the editor.
  final String initialMarkdown;

  /// Called with the markdown string when content changes (debounced).
  final ValueChanged<String> onSave;

  @override
  State<NotesEditor> createState() => _NotesEditorState();
}

class _NotesEditorState extends State<NotesEditor> {
  late QuillController _controller;
  late FocusNode _editorFocusNode;
  late ScrollController _scrollController;
  Timer? _debounceTimer;
  bool _isEditing = false;

  // Converters
  static final _mdDocument = md.Document(encodeHtml: false);
  static final _mdToDelta =
      MarkdownToDelta(markdownDocument: _mdDocument);
  static final _deltaToMd = DeltaToMarkdown();

  @override
  void initState() {
    super.initState();
    _editorFocusNode = FocusNode();
    _scrollController = ScrollController();
    _initController();

    _editorFocusNode.addListener(_onFocusChanged);
  }

  void _initController() {
    if (widget.initialMarkdown.isNotEmpty) {
      final delta = _mdToDelta.convert(widget.initialMarkdown);
      _controller = QuillController(
        document: Document.fromDelta(delta),
        selection: const TextSelection.collapsed(offset: 0),
      );
    } else {
      _controller = QuillController.basic();
    }

    _controller.document.changes.listen((_) {
      _debounceSave();
    });
  }

  void _onFocusChanged() {
    setState(() {
      _isEditing = _editorFocusNode.hasFocus;
    });
  }

  void _debounceSave() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(seconds: 1), () {
      final markdownString =
          _deltaToMd.convert(_controller.document.toDelta());
      widget.onSave(markdownString);
    });
  }

  @override
  void didUpdateWidget(covariant NotesEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Only reinitialize if the markdown changed externally while not editing
    if (!_isEditing &&
        widget.initialMarkdown != oldWidget.initialMarkdown) {
      _controller.dispose();
      _initController();
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _editorFocusNode
      ..removeListener(_onFocusChanged)
      ..dispose();
    _scrollController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _enterEditMode() {
    setState(() {
      _isEditing = true;
    });
    _editorFocusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isEditing && widget.initialMarkdown.isEmpty) {
      // Show placeholder that enters edit mode on tap
      return GestureDetector(
        onTap: _enterEditMode,
        child: const Padding(
          padding: EdgeInsets.symmetric(vertical: Spacing.sm),
          child: Text(
            'Add notes...',
            style: TextStyle(
              color: AppColors.textHint,
              fontSize: 14,
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Toolbar (visible when editing) ────────────────────
        if (_isEditing)
          QuillSimpleToolbar(
            controller: _controller,
            config: const QuillSimpleToolbarConfig(
              multiRowsDisplay: false,
              // Hide formatting that doesn't roundtrip to markdown
              showStrikeThrough: false,
              showListCheck: false,
              showFontFamily: false,
              showFontSize: false,
              showAlignmentButtons: false,
              showColorButton: false,
              showBackgroundColorButton: false,
              showIndent: false,
              showSearchButton: false,
              showSubscript: false,
              showSuperscript: false,
              showDirection: false,
            ),
          ),

        // ── Editor ───────────────────────────────────────────
        GestureDetector(
          onTap: _isEditing ? null : _enterEditMode,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: 80,
              maxHeight: 300,
            ),
            child: QuillEditor(
              controller: _controller,
              focusNode: _editorFocusNode,
              scrollController: _scrollController,
              config: QuillEditorConfig(
                placeholder: 'Add notes...',
                padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
                scrollable: true,
                autoFocus: false,
                expands: false,
                customStyles: DefaultStyles(
                  paragraph: DefaultTextBlockStyle(
                    TextStyle(
                      fontSize: 14,
                      color: AppColors.isDark(context)
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                      height: 1.5,
                    ),
                    HorizontalSpacing.zero,
                    const VerticalSpacing(4, 4),
                    const VerticalSpacing(0, 0),
                    null,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

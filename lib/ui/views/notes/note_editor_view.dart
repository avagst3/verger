import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_quill/quill_delta.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:verger/core/note_text.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/repositories/note_repository.dart';
import 'package:verger/ui/theme/tokens.dart';
import 'package:verger/ui/views/common/empty_state.dart';
import 'package:verger/ui/views/common/page_header.dart';
import 'package:verger/ui/views/notes/note_format_toolbar.dart';
import 'package:verger/ui/widgets/cards/note_card.dart';
import 'package:verger/ui/widgets/dialogs/app_dialog.dart';

/// Full-page rich text editor, iPhone Notes style: the first line is the
/// title, every change is saved automatically, an empty note is discarded
/// when leaving.
class NoteEditorView extends StatefulWidget {
  final String noteId;

  const NoteEditorView({super.key, required this.noteId});

  @override
  State<NoteEditorView> createState() => _NoteEditorViewState();
}

class _NoteEditorViewState extends State<NoteEditorView> {
  late final NoteRepository _repository = context.read<NoteRepository>();
  final _focusNode = FocusNode();
  final _scrollController = ScrollController();

  QuillController? _controller;
  StreamSubscription<DocChange>? _changes;
  Timer? _debounce;
  Note? _note;
  bool _notFound = false;
  bool _dirty = false;
  bool _deleted = false;
  DateTime? _savedAt;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() => setState(() {}));
    _load();
  }

  Future<void> _load() async {
    final note = await _repository.watchNote(widget.noteId).first;
    if (!mounted) return;
    if (note == null) {
      setState(() => _notFound = true);
      return;
    }
    final controller = QuillController(
      document: _documentOf(note),
      selection: const TextSelection.collapsed(offset: 0),
    );
    _changes = controller.document.changes.listen((_) => _scheduleSave());
    setState(() {
      _note = note;
      _controller = controller;
      _savedAt = note.updatedAt;
    });
    // A brand-new note opens with the keyboard, ready to type the title.
    if (controller.document.toPlainText().trim().isEmpty) {
      _focusNode.requestFocus();
    }
  }

  /// Notes saved before rich text existed only have title + plain content.
  static Document _documentOf(Note note) {
    final body = note.body;
    if (body != null) {
      try {
        return Document.fromJson(jsonDecode(body) as List<dynamic>);
      } on FormatException {
        // Fall through to the plain text version.
      }
    }
    final delta = Delta()
      ..insert(note.title)
      ..insert('\n', {'header': 1});
    if (note.content.isNotEmpty) delta.insert('${note.content}\n');
    return Document.fromDelta(delta);
  }

  void _scheduleSave() {
    _dirty = true;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), _save);
  }

  Future<void> _save() async {
    final controller = _controller;
    if (!_dirty || _deleted || controller == null) return;
    _dirty = false;
    await _repository.saveNote(
      widget.noteId,
      body: jsonEncode(controller.document.toDelta().toJson()),
      plainText: controller.document.toPlainText(),
    );
    if (mounted) setState(() => _savedAt = DateTime.now());
  }

  Future<void> _delete() async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Supprimer la note ?',
      message: 'Cette action est définitive.',
      confirmLabel: 'Supprimer',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    _deleted = true;
    _debounce?.cancel();
    await _repository.deleteNote(widget.noteId);
    if (mounted) context.pop();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    final controller = _controller;
    if (controller != null && !_deleted) {
      if (splitNoteText(controller.document.toPlainText()).isEmpty) {
        // Nothing written: discard the note, like iPhone Notes.
        _repository.deleteNote(widget.noteId);
      } else {
        _save();
      }
    }
    _changes?.cancel();
    controller?.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final note = _note;
    return Scaffold(
      backgroundColor: note == null ? null : _paperColor(note),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: _notFound
              ? Column(
                  children: [
                    const PageHeader(title: 'Note', showBack: true),
                    const Expanded(
                      child: EmptyState(
                        icon: PhosphorIconsBold.question,
                        text: "Cette note n'existe plus",
                      ),
                    ),
                  ],
                )
              : controller == null
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _EditorTopBar(
                      savedAt: _savedAt,
                      editing: _focusNode.hasFocus,
                      onDone: () => _focusNode.unfocus(),
                      onDelete: _delete,
                    ),
                    Expanded(
                      child: QuillEditor(
                        controller: controller,
                        focusNode: _focusNode,
                        scrollController: _scrollController,
                        config: QuillEditorConfig(
                          placeholder: 'Titre de la note…',
                          padding: EdgeInsets.only(top: 8.h, bottom: 24.h),
                          expands: true,
                          customStyles: _noteStyles(),
                        ),
                      ),
                    ),
                    NoteFormatToolbar(controller: controller),
                  ],
                ),
        ),
      ),
    );
  }

  /// Light tint of the note's card color, so each note keeps its identity.
  Color _paperColor(Note note) => Color.alphaBlend(
    NoteCard.colorFor(note.id).withValues(alpha: 0.12),
    Theme.of(context).scaffoldBackgroundColor,
  );
}

DefaultStyles _noteStyles() {
  const ink = Color(0xFF0A150F);
  TextStyle mono(double size, {FontWeight weight = FontWeight.w400}) =>
      TextStyle(
        fontFamily: 'Roboto mono',
        fontSize: size,
        height: 1.5,
        color: ink,
        fontWeight: weight,
      );
  return DefaultStyles(
    h1: DefaultTextBlockStyle(
      TextStyles.h1.copyWith(fontSize: 24, height: 1.3),
      HorizontalSpacing.zero,
      const VerticalSpacing(8, 8),
      VerticalSpacing.zero,
      null,
    ),
    h2: DefaultTextBlockStyle(
      TextStyles.h2.copyWith(fontSize: 18, height: 1.3),
      HorizontalSpacing.zero,
      const VerticalSpacing(12, 4),
      VerticalSpacing.zero,
      null,
    ),
    paragraph: DefaultTextBlockStyle(
      mono(14),
      HorizontalSpacing.zero,
      const VerticalSpacing(2, 2),
      VerticalSpacing.zero,
      null,
    ),
    placeHolder: DefaultTextBlockStyle(
      TextStyles.h1.copyWith(
        fontSize: 24,
        height: 1.3,
        color: const Color(0xFF6A7B76),
      ),
      HorizontalSpacing.zero,
      const VerticalSpacing(8, 8),
      VerticalSpacing.zero,
      null,
    ),
  );
}

class _EditorTopBar extends StatelessWidget {
  final DateTime? savedAt;
  final bool editing;
  final VoidCallback onDone;
  final VoidCallback onDelete;

  const _EditorTopBar({
    required this.savedAt,
    required this.editing,
    required this.onDone,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final date = savedAt;
    return Padding(
      padding: EdgeInsets.only(top: 12.h, bottom: 4.h),
      child: Row(
        spacing: 12.w,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(context).maybePop(),
            child: Semantics(
              button: true,
              label: 'Retour aux notes',
              child: Row(
                spacing: 4,
                children: [
                  PhosphorIcon(PhosphorIconsBold.caretLeft, size: 24.r),
                  ExcludeSemantics(
                    child: Text(
                      'Notes',
                      style: TextStyles.button.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Text(
              date == null
                  ? ''
                  : DateFormat("d MMM yyyy 'à' HH:mm", 'fr_FR').format(date),
              textAlign: TextAlign.center,
              style: TextStyles.placeholder,
            ),
          ),
          HeaderAction.delete(label: 'Supprimer la note', onTap: onDelete),
          if (editing)
            Semantics(
              button: true,
              label: 'Terminer',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onDone,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    border: AppBorders.full,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: AppShadow.xs,
                  ),
                  child: ExcludeSemantics(
                    child: Text('OK', style: TextStyles.button),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

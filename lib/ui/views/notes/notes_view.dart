import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/repositories/note_repository.dart';
import 'package:verger/state/lists.dart';
import 'package:verger/ui/routes.dart';
import 'package:verger/ui/views/common/current_user.dart';
import 'package:verger/ui/views/common/empty_state.dart';
import 'package:verger/ui/views/common/page_header.dart';
import 'package:verger/ui/views/common/tab_page.dart';
import 'package:verger/ui/views/home/home_shell.dart';
import 'package:verger/ui/widgets/cards/note_card.dart';

class NotesView extends StatelessWidget {
  const NotesView({super.key});

  /// Like iPhone Notes: "+" opens a blank note right away.
  Future<void> _createNote(BuildContext context) async {
    final note = await context.read<NoteRepository>().createEmptyNote(
      context.currentUser.id,
    );
    if (context.mounted) await context.push(Routes.note(note.id));
  }

  @override
  Widget build(BuildContext context) {
    return TabPage(
      title: 'Mes notes',
      action: HeaderAction(
        icon: PhosphorIconsBold.plus,
        label: 'Nouvelle note',
        onTap: () => _createNote(context),
      ),
      searchPlaceholder: 'Rechercher une note...',
      onSearch: context.read<NotesCubit>().search,
      child: BlocBuilder<NotesCubit, ListState<Note>>(
        builder: (context, state) {
          final placeholder = listPlaceholder(
            state,
            emptyText:
                'Aucune note pour le moment.\nAppuyez sur + pour en écrire une.',
          );
          if (placeholder != null) return placeholder;
          return SingleChildScrollView(
            padding: EdgeInsets.only(bottom: kFloatingNavBarClearance.h),
            child: _MasonryColumns(notes: state.items),
          );
        },
      ),
    );
  }
}

/// Two-column staggered layout: notes alternate left / right, each column
/// keeps the natural height of its cards.
class _MasonryColumns extends StatelessWidget {
  final List<Note> notes;

  const _MasonryColumns({required this.notes});

  @override
  Widget build(BuildContext context) {
    Widget column(int start) => Expanded(
      child: Column(
        spacing: 8.h,
        children: [
          for (var i = start; i < notes.length; i += 2)
            NoteCard(
              title: notes[i].title,
              date: notes[i].updatedAt,
              content: notes[i].content,
              color: NoteCard.colorFor(notes[i].id),
              onTap: () => context.push(Routes.note(notes[i].id)),
            ),
        ],
      ),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8.w,
      children: [column(0), column(1)],
    );
  }
}

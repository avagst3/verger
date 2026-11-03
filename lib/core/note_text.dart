/// Title shown for a note whose first line is empty.
const kUntitledNote = 'Nouvelle note';

/// Splits a note's plain text like iPhone Notes: the first non-empty line is
/// the title, the rest is the content (used for search and previews).
({String title, String content, bool isEmpty}) splitNoteText(String plain) {
  final lines = plain.split('\n');
  final first = lines.indexWhere((l) => l.trim().isNotEmpty);
  if (first < 0) return (title: kUntitledNote, content: '', isEmpty: true);
  var title = lines[first].trim();
  if (title.length > 120) title = title.substring(0, 120);
  final content = lines.sublist(first + 1).join('\n').trim();
  return (title: title, content: content, isEmpty: false);
}

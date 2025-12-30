String getNextColumnLabel(List<String> existingColumns) {
  if (existingColumns.isEmpty) return 'A';

  existingColumns.sort((a, b) {
    if (a.length != b.length) return a.length.compareTo(b.length);
    return a.compareTo(b);
  });

  String last = existingColumns.last.toUpperCase();
  return _incrementString(last);
}

String _incrementString(String s) {
  List<int> chars = s.codeUnits.toList();
  int i = chars.length - 1;
  while (i >= 0) {
    if (chars[i] < 90) {
      chars[i]++;
      return String.fromCharCodes(chars);
    } else {
      chars[i] = 65;
      i--;
    }
  }
  return 'A${String.fromCharCodes(chars)}';
}

String getNextRowNumber(List<String> rowsInColumn) {
  int maxRow = 0;
  for (var row in rowsInColumn) {
    final number = int.tryParse(row);
    if (number != null && number > maxRow) {
      maxRow = number;
    }
  }
  return (maxRow + 1).toString();
}

String resolveRowConflict(String inputRow, List<String> existingRows) {
  if (!existingRows.contains(inputRow)) return inputRow;
  int suffixChar = 97;

  while (true) {
    String candidate = "$inputRow${String.fromCharCode(suffixChar)}";
    if (!existingRows.contains(candidate)) {
      return candidate;
    }
    suffixChar++;
    if (suffixChar > 122) break;
  }
  return inputRow;
}

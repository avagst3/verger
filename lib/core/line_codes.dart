/// Line codes follow spreadsheet columns: A…Z, AA…AZ, BA…ZZ, AAA…
library;

/// 0 → A, 25 → Z, 26 → AA, 701 → ZZ, 702 → AAA.
String lineCodeFromIndex(int index) {
  assert(index >= 0);
  var n = index + 1;
  final buffer = StringBuffer();
  while (n > 0) {
    n--;
    buffer.write(String.fromCharCode(0x41 + n % 26));
    n ~/= 26;
  }
  return buffer.toString().split('').reversed.join();
}

/// Inverse of [lineCodeFromIndex] (case insensitive).
int lineIndexFromCode(String code) {
  var n = 0;
  for (final unit in code.toUpperCase().codeUnits) {
    n = n * 26 + (unit - 0x41 + 1);
  }
  return n - 1;
}

/// The code that follows [code] (Z → AA).
String nextLineCode(String code) =>
    lineCodeFromIndex(lineIndexFromCode(code) + 1);

int compareLineCodes(String a, String b) =>
    lineIndexFromCode(a).compareTo(lineIndexFromCode(b));

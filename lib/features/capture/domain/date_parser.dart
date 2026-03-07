import 'package:chrono_dart/chrono_dart.dart' show Chrono;

/// Result of parsing a date from user-entered text.
///
/// Contains the parsed date, the cleaned title (with date text removed),
/// and the start/end indices of the date text for inline highlighting.
class DateParseResult {
  const DateParseResult({
    required this.parsedDate,
    required this.cleanedTitle,
    required this.startIndex,
    required this.endIndex,
    required this.dateText,
  });

  /// The parsed date/time value.
  final DateTime parsedDate;

  /// The original title with the date text removed and trimmed.
  final String cleanedTitle;

  /// Start index of the date text in the original string.
  final int startIndex;

  /// End index (exclusive) of the date text in the original string.
  final int endIndex;

  /// The raw date text that was matched (e.g., "tomorrow", "next Monday").
  final String dateText;
}

/// Wrapper around chrono_dart for natural language date extraction.
///
/// Parses user-entered text to find date references like:
/// - Relative dates: "tomorrow", "next Monday", "in 3 days", "friday"
/// - Absolute dates: "Jan 15", "March 3rd", "2026-04-01"
///
/// Returns null if no date is found in the text.
class DateParser {
  const DateParser._();

  /// Parses the given [text] and extracts the first date reference.
  ///
  /// Returns a [DateParseResult] with the parsed date, cleaned title,
  /// and position indices for highlighting — or null if no date is found.
  static DateParseResult? parse(String text) {
    if (text.trim().isEmpty) return null;

    final results = Chrono.parse(text);
    if (results.isEmpty) return null;

    final result = results.first;
    final parsedDate = result.date();

    final startIndex = result.index as int;
    final matchedText = result.text;
    final endIndex = startIndex + matchedText.length;

    // Build cleaned title by removing the date text and collapsing whitespace.
    final before = text.substring(0, startIndex);
    final after = text.substring(endIndex);
    final cleaned = '$before$after'.replaceAll(RegExp(r'\s{2,}'), ' ').trim();

    return DateParseResult(
      parsedDate: parsedDate,
      cleanedTitle: cleaned,
      startIndex: startIndex,
      endIndex: endIndex,
      dateText: matchedText,
    );
  }
}

/// Local index of one ordered snapshot. Never writes or queries Firestore.
class HistorySearch {
  final List<String?> _texts;

  HistorySearch(Iterable<Object?> messages)
      : _texts = [
          for (final value in messages)
            value is String ? value.toLowerCase() : null,
        ];

  List<int> matches(String query) {
    final needle = query.trim().toLowerCase();
    return [
      for (var i = 0; i < _texts.length; i++)
        if (needle.isEmpty || (_texts[i]?.contains(needle) ?? false)) i,
    ];
  }
}

DateTime? legacyMessageTime(Object? raw) {
  if (raw is! int || raw < -8640000000000000 || raw > 8640000000000000) {
    return null;
  }
  return DateTime.fromMillisecondsSinceEpoch(raw);
}

/// One in-flight write per composer. Retain the immutable payload on failure.
class MessageDelivery {
  bool _busy = false;
  bool get busy => _busy;
  Map<String, dynamic>? _retry;

  Future<bool> send({
    required String draft,
    required Map<String, dynamic> Function(String text) create,
    required Future<void> Function(Map<String, dynamic> message) persist,
    required void Function(Map<String, dynamic> message) notify,
  }) async {
    final text = draft.trim();
    if (_busy || text.isEmpty) return false;
    _busy = true;
    try {
      if (_retry?['message'] != text) {
        _retry = Map<String, dynamic>.unmodifiable(create(text));
      }
      final message = _retry!;
      await persist(message);
      _retry = null;
      // A relay failure must never turn an acknowledged write into a retry.
      try {
        notify(message);
      } catch (_) {
        // The Firestore stream still delivers the persisted document.
      }
      return true;
    } finally {
      _busy = false;
    }
  }
}

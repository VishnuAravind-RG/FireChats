import 'lib/history_search.dart';

void expectIndices(List<int> actual, List<int> expected) {
  if (actual.join(',') != expected.join(',')) {
    throw StateError('Expected $expected, got $actual');
  }
}

void main() {
  final messages = <Object?>['Meet at 5', null, 'Meeting [A]', 7, 'MEET at 5'];
  final index = HistorySearch(messages);
  final result = index.matches('  meet ');
  expectIndices(result, [0, 2, 4]);
  expectIndices(index.matches('[a]'), [2]);
  expectIndices(index.matches('  '), [0, 1, 2, 3, 4]);
  expectIndices(index.matches('null'), []);
  expectIndices(HistorySearch([]).matches('meet'), []);
  messages.add('meet again');
  expectIndices(index.matches('meet'), result);
  expectIndices(HistorySearch(messages).matches('meet'), [0, 2, 4, 5]);
  if (legacyMessageTime(0)?.millisecondsSinceEpoch != 0 ||
      legacyMessageTime('unknown') != null ||
      legacyMessageTime(8640000000000001) != null ||
      legacyMessageTime(-8640000000000001) != null) {
    throw StateError('Invalid legacy timestamp handling');
  }
  print('Matches $result | refreshed 4 | cleared 5');
}

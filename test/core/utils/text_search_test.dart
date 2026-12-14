import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/utils/text_search.dart';

void main() {
  test('ignores accents and case', () {
    expect(matchesSearch('Jalón al pecho', 'jalon'), isTrue);
    expect(matchesSearch('Curl de BÍCEPS', 'biceps'), isTrue);
  });

  test('every word must appear, in any order', () {
    expect(matchesSearch('Press de banca', 'banca press'), isTrue);
    expect(matchesSearch('Press de banca', 'press militar'), isFalse);
  });

  test('empty query matches everything', () {
    expect(matchesSearch('Sentadilla', '   '), isTrue);
  });
}

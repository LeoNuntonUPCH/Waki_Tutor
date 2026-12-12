import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasi_tutor_flutter/curriculum_pack.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('all declared packs are bundled and valid', () async {
    final p = CurriculumPack();
    for (final f in CurriculumPack.files) {
      p.add(f, await rootBundle.loadString(f));
    }
    expect(
      p.lessons.keys,
      containsAll([
        'g1.math.es.quantity.l02',
        'g1.math.qu.quantity.l02',
        'g4.math.es.quantity.l01',
        'g4.math.qu.quantity.l01',
        'g4.social.es.identity.l01',
        'g4.communication.qu.reading.l01',
        'g4.science.es.inquiry.l01',
        'g4.religion.qu.faithExperience.l01',
        'g4.english.en.oral.l01',
        'g4.spanishSecond.es.writing.l01',
      ]),
    );
    expect(CurriculumPack.slots.length, 864);
  });
  test('rejects bad packs without partially publishing them', () async {
    final f = CurriculumPack.pathFor(1, 'math');
    final row = (jsonDecode(await rootBundle.loadString(f)) as List).first;
    final qs = row['questions'] as List;
    for (final bad in [
      row,
      {...row, 'id': 'g6.math.es.quantity.l01'},
      {
        ...row,
        'id': 'g1.math.es.quantity.l01',
        'questions': qs.take(9).toList(),
      },
      {
        ...row,
        'id': 'g1.math.es.quantity.l01',
        'questions': [
          ...qs.skip(1),
          {...qs.first, 'correctIndex': 4},
        ],
      },
    ]) {
      final p = CurriculumPack();
      expect(() => p.add(f, jsonEncode([row, bad])), throwsA(anything));
      expect(p.lessons, isEmpty);
    }
  });
}

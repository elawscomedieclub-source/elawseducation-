import 'package:flutter_test/flutter_test.dart';
import 'package:proftogo/features/voice/narration_text.dart';

void main() {
  group('NarrationText - lecture claire', () {
    test('removes markdown and turns line breaks into natural pauses', () {
      expect(
        NarrationText.prepare('## Les fractions\n- Une moitié.\n- Un quart.'),
        'Les fractions. Une moitié. Un quart.',
      );
    });

    test('reads link labels and removes web addresses and repeated punctuation', () {
      expect(
        NarrationText.prepare('Voir [la leçon](https://exemple.com). Bonjour!!!'),
        'Voir la leçon. Bonjour!',
      );
    });

    test('removes HTML tags and numbered-list markers', () {
      expect(
        NarrationText.prepare('<p>Étapes</p>\n1. Observer.\n2) Comprendre.'),
        'Étapes. Observer. Comprendre.',
      );
    });

    test('keeps sentences together while splitting long narration', () {
      final text = List<String>.filled(100, 'Cette phrase explique une notion importante.')
          .join(' ');
      final chunks = NarrationText.split(text, maxCharacters: 300);
      expect(chunks.length, greaterThan(1));
      expect(chunks.every((chunk) => chunk.length <= 300), isTrue);
      expect(chunks.join(' '), text);
    });

    test('splits a single long word safely and handles empty input', () {
      final chunks = NarrationText.split(List<String>.filled(180, 'x').join(), maxCharacters: 80);
      expect(chunks.length, 3);
      expect(chunks.every((chunk) => chunk.length <= 80), isTrue);
      expect(NarrationText.split('   '), isEmpty);
    });
  });
}

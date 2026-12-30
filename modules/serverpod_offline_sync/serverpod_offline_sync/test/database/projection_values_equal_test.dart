import 'dart:typed_data';

import 'package:serverpod_offline_sync/src/database/merge_utils/unique_resolver.dart';
import 'package:test/test.dart';

void main() {
  group('Given binary projection values,', () {
    test('an unchanged database buffer equals itself.', () {
      final bytes = Uint8List(50000);
      expect(projectionValuesEqual(bytes, bytes), isTrue);
    });

    test('authored and stored values compare only the bytes in their views.', () {
      final authored = ByteData.sublistView(Uint8List.fromList([1, 0, 255, 2]), 1, 3);
      final stored = Uint8List.sublistView(Uint8List.fromList([0, 255, 3]), 0, 2);

      expect(projectionValuesEqual(authored, stored), isTrue);
      expect(projectionValuesEqual(stored, authored), isTrue);
      expect(projectionValuesEqual(authored, ByteData.sublistView(stored)), isTrue);
      expect(projectionValuesEqual(ByteData(0), Uint8List(0)), isTrue);
    });

    test('distinct buffers compare by length and content.', () {
      final bytes = Uint8List.fromList([1, 2, 3]);
      final copy = Uint8List.fromList(bytes);
      expect(projectionValuesEqual(bytes, copy), isTrue);
      expect(projectionValuesEqual(bytes, Uint8List.sublistView(bytes, 1)), isFalse);

      copy.last++;
      expect(projectionValuesEqual(bytes, copy), isFalse);
      expect(projectionValuesEqual(bytes, ByteData.sublistView(copy)), isFalse);
    });

    test('a stored UUID still matches its text representation.', () {
      expect(
        projectionValuesEqual(Uint8List(16), '00000000-0000-0000-0000-000000000000'),
        isTrue,
      );
    });
  });
}

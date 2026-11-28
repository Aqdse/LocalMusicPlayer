import 'package:flutter_test/flutter_test.dart';
import 'package:local_music_player/features/player/domain/playback_queue.dart';

void main() {
  group('PlaybackQueue', () {
    late PlaybackQueue queue;

    QueueTrack track(String name) {
      return QueueTrack(filePath: 'C:/Music/$name.mp3', displayName: name);
    }

    setUp(() {
      queue = PlaybackQueue();
    });

    test('добавляет композиции в конец очереди', () {
      queue.addAll([track('A'), track('B'), track('C')]);

      expect(queue.entries.map((e) => e.track.displayName).toList(), [
        'A',
        'B',
        'C',
      ]);
    });

    test('вставляет композиции следующими, сохраняя порядок', () {
      queue.addAll([track('B'), track('C'), track('D')]);

      queue.insertNext([track('E'), track('F')]);

      expect(queue.entries.map((e) => e.track.displayName).toList(), [
        'E',
        'F',
        'B',
        'C',
        'D',
      ]);
    });

    test('разрешает повторное добавление одного файла', () {
      queue.add(track('A'));
      queue.add(track('B'));
      queue.add(track('A'));

      expect(queue.length, 3);
      expect(queue.entries.map((e) => e.track.displayName).toList(), [
        'A',
        'B',
        'A',
      ]);

      expect(queue.entries[0].id, isNot(queue.entries[2].id));
    });

    test('извлекает первый элемент при начале воспроизведения', () {
      queue.addAll([track('A'), track('B'), track('C')]);

      final current = queue.takeNext();

      expect(current?.track.displayName, 'A');
      expect(queue.entries.map((e) => e.track.displayName).toList(), [
        'B',
        'C',
      ]);
    });

    test('возвращает null при извлечении из пустой очереди', () {
      expect(queue.takeNext(), isNull);
    });

    test('удаляет только выбранное вхождение', () {
      queue.add(track('A'));
      final selected = queue.add(track('B'));
      queue.add(track('C'));

      expect(queue.removeById(selected.id), isTrue);

      expect(queue.entries.map((e) => e.track.displayName).toList(), [
        'A',
        'C',
      ]);
    });

    test('перемещает композицию на новую позицию', () {
      queue.addAll([track('A'), track('B'), track('C')]);

      queue.move(0, 2);

      expect(queue.entries.map((e) => e.track.displayName).toList(), [
        'B',
        'C',
        'A',
      ]);
    });

    test('очищает очередь', () {
      queue.addAll([track('A'), track('B')]);

      queue.clear();

      expect(queue.isEmpty, isTrue);
    });
  });
}

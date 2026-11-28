/// Ссылка на музыкальный файл.
///
/// Пока Media Library и Track ID ещё не реализованы,
/// используем путь к файлу и его отображаемое имя.
class QueueTrack {
  final String filePath;
  final String displayName;

  const QueueTrack({required this.filePath, required this.displayName});
}

/// Отдельное вхождение композиции в очередь.
///
/// Один и тот же файл может присутствовать в очереди
/// несколько раз. Поэтому у каждого вхождения свой ID.
class QueueEntry {
  final int id;
  final QueueTrack track;

  const QueueEntry({required this.id, required this.track});
}

/// Управляет только списком ожидающих композиций.
///
/// Текущий воспроизводимый трек здесь не хранится.
/// Очередь не зависит от плейлистов и аудиобэкенда.
class PlaybackQueue {
  final List<QueueEntry> _entries = [];

  int _nextEntryId = 1;

  /// Неизменяемое представление текущей очереди.
  List<QueueEntry> get entries => List.unmodifiable(_entries);

  /// Первый ожидающий элемент без удаления из очереди.
  ///
  /// Позволяет проверить следующий трек перед началом
  /// его воспроизведения.
  QueueEntry? get nextEntry => _entries.isEmpty ? null : _entries.first;

  int get length => _entries.length;

  bool get isEmpty => _entries.isEmpty;

  bool get isNotEmpty => _entries.isNotEmpty;

  /// Добавляет одну композицию в конец очереди.
  QueueEntry add(QueueTrack track) {
    final entry = _createEntry(track);
    _entries.add(entry);
    return entry;
  }

  /// Добавляет несколько композиций в конец очереди.
  /// Исходный порядок сохраняется.
  List<QueueEntry> addAll(Iterable<QueueTrack> tracks) {
    final addedEntries = tracks.map(_createEntry).toList();
    _entries.addAll(addedEntries);

    return List.unmodifiable(addedEntries);
  }

  /// Добавляет композиции следующими после текущего трека.
  /// Они помещаются в начало очереди.
  /// Порядок добавленных композиций сохраняется.
  List<QueueEntry> insertNext(Iterable<QueueTrack> tracks) {
    final addedEntries = tracks.map(_createEntry).toList();
    _entries.insertAll(0, addedEntries);

    return List.unmodifiable(addedEntries);
  }

  /// Удаляет конкретное вхождение композиции по его ID.
  ///
  /// Возвращает true, если элемент найден и удалён.
  bool removeById(int entryId) {
    final index = _entries.indexWhere((entry) => entry.id == entryId);

    if (index == -1) return false;

    _entries.removeAt(index);
    return true;
  }

  /// Перемещает элемент на указанную конечную позицию.
  ///
  /// Например: move(0, 2) превращает A, B, C в B, C, A.
  void move(int fromIndex, int toIndex) {
    RangeError.checkValidIndex(fromIndex, _entries);
    RangeError.checkValidIndex(toIndex, _entries);

    if (fromIndex == toIndex) return;

    final entry = _entries.removeAt(fromIndex);
    _entries.insert(toIndex, entry);
  }

  /// Извлекает первый ожидающий элемент из очереди.
  ///
  /// Вызывается при начале воспроизведения композиции.
  /// Если очередь пуста, возвращает null.
  QueueEntry? takeNext() {
    if (_entries.isEmpty) return null;

    return _entries.removeAt(0);
  }

  /// Удаляет все ожидающие композиции.
  void clear() {
    _entries.clear();
  }

  QueueEntry _createEntry(QueueTrack track) {
    return QueueEntry(id: _nextEntryId++, track: track);
  }
}

# CUE, TrackAudioFileSegment и логические композиции — архитектурное решение

- **Проект:** Local Music Player (LMP)
- **Дата:** 09.12.2026
- **Статус:** Superseded for CUE v1 product/schema semantics by `SCHEMA_V6_FINAL_DECISIONS.md` (13.12.2026). This ADR remains historical context and architectural background; do not use its earlier sections as implementation gates.
- **Базовая контрольная точка:** `main` на `a4bac3a3e9df897f5c973b0b78a001ecf085c4c4` (`feat: complete media library foundation`)
- **Связанные документы:**
  - `docs/DECISIONS/TRACK_ID_AUDIO_FILE_MEDIA_LIBRARY_PLAN.md`
  - `docs/MODULES/LOCAL_DATABASE_SCHEMA.md`
  - `docs/MODULES/MEDIA_LIBRARY_SPECIFICATION.md`
  - `docs/DECISIONS/AUDIO_FILE_ATOMIC_REGISTRATION.md`
  - `docs/DECISIONS/MEDIA_LIBRARY_SCANNER_ORCHESTRATION.md`

---

## 1. Контекст и проблема

Текущая модель Local Database v5 связывает физический `AudioFile` с логическим `Track` через `audio_files.track_id`. Она подходит для обычного случая «один аудиофайл — одна композиция», но не может корректно представить один физический файл, содержащий несколько композиций, описанных внешним CUE-файлом или встроенным CUESHEET.

Пример: один FLAC-файл содержит непрерывную запись альбома, а CUE описывает границы отдельных композиций. Создание отдельного фиктивного `AudioFile` для каждой композиции неверно: физически файл один, и у него должны оставаться один Audio File ID, одно расположение, один набор физических характеристик и одна история обнаружения.

Необходимо отделить физический файл от воспроизводимого участка этого файла.

Это решение также должно учитывать будущие сценарии, в которых одна логическая композиция может быть представлена несколькими физическими версиями или несколькими сегментами, а один физический файл может содержать несколько логических композиций.

## 2. Цели

1. Сохранить различие между логической музыкальной записью (`Track`) и физическим файлом (`AudioFile`).
2. Поддержать обычные отдельные аудиофайлы без специального случая в Playback.
3. Поддержать несколько композиций внутри одного AudioFile.
4. Сохранить пользовательские Track ID, теги, плейлисты и пользовательские метаданные при изменениях CUE.
5. Сделать границы сегмента частью выбора воспроизводимого ресурса.
6. Подготовить целостную модель для Identity Resolver и Playback Core до начала их реализации.
7. Выполнить переход с Database Schema v5 на v6 без потери существующих пользовательских данных.

## 3. Не цели

Этот ADR сам по себе не реализует:

- CUE parser или чтение embedded CUESHEET;
- Scanner discovery и импорт внешних `.cue`;
- миграцию Database v5 → v6;
- Identity Resolver;
- UI для редактирования и разрешения конфликтов CUE;
- новый Playback Core или аудиодвижок;
- Android SAF и платформенные адаптеры.

Выбор конкретной Dart-библиотеки для разбора CUE, перечень поддерживаемых кодировок и платформенные детали должны решаться отдельно при реализации.

## 4. Термины

- **Track** — логическая музыкальная композиция, идентифицируемая Track ID.
- **AudioFile** — физический аудиофайл, идентифицируемый Audio File ID.
- **TrackAudioFileSegment** — связь логического Track с конкретным воспроизводимым участком физического AudioFile.
- **CUE sheet** — описание одной или нескольких дорожек и их временных индексов; источник может быть внешним файлом или встроенным CUESHEET.
- **INDEX 00** — индекс, обозначающий начало pregap для соответствующей дорожки, если он присутствует.
- **INDEX 01** — индекс начала основной программы дорожки.
- **CD frame** — единица времени CUE: 1/75 секунды.

## 5. Решение A — связь Track и AudioFile через сегмент

### A.1. Принятое направление

Вводится доменная сущность/связь `TrackAudioFileSegment`. Прямое отношение `AudioFile.track_id` больше не является достаточной моделью принадлежности композиции физическому файлу и должно быть заменено сегментной связью в целевой схеме.

Кардинальность:

- один `AudioFile` может содержать несколько `TrackAudioFileSegment`;
- один `Track` может быть связан с несколькими `TrackAudioFileSegment`, в том числе с сегментами разных AudioFile;
- каждая запись сегмента связывает ровно один Track и ровно один AudioFile.

Таким образом, один AudioFile может представлять несколько Track без создания фиктивных физических файлов. Один Track может иметь несколько физических вариантов/участков.

### A.2. Обычный аудиофайл

Обычный файл без CUE также представлен одним `TrackAudioFileSegment`.

Для такого сегмента обе границы (`start` и `end`) равны `NULL`. Эта пара значений означает **весь AudioFile**, а не неизвестную или повреждённую границу.

В целевой модели нельзя трактовать одиночный `NULL` как неявное разрешение произвольной частичной границы. Частичный сегмент должен иметь явно определённые границы. Конкретные SQL CHECK-ограничения и единицы хранения границ фиксируются при проектировании v6, сохраняя эту семантику.

### A.3. Идентификаторы и жизненный цикл

- Track ID идентифицирует логическую композицию, а не CUE-строку, номер дорожки, имя файла или временной диапазон.
- Audio File ID идентифицирует физический файл и не размножается из-за количества CUE tracks.
- Сегмент получает собственный идентификатор связи, независимый от Track ID и Audio File ID.
- Изменение CUE не должно автоматически создавать новые Track ID для уже известных композиций.
- При изменении CUE существующие Track ID сохраняются, когда соответствие старых и новых дорожек можно установить надёжно.
- Если соответствие неоднозначно, система не должна молча переносить пользовательские данные на другой Track или автоматически выполнять Merge.

Алгоритм сопоставления старых и новых CUE tracks — отдельная часть Identity Resolver и остаётся открытым до его проектирования.

## 6. Решение B — источники метаданных

### B.1. Приоритет

Для полей метаданных Track фиксируется следующий приоритет:

`user > cue > embedded`

То есть:

1. Пользовательское значение имеет наивысший приоритет.
2. Если пользовательского значения нет, используется значение из применимого CUE.
3. Если значения из CUE нет, используется встроенное значение аудиофайла.

Добавление источника `cue` требует расширить целевую модель происхождения Track metadata. В Schema v5 допустимые origin для ряда полей ограничены `user` и `embedded`; это ограничение не соответствует целевой модели и должно быть изменено в v6.

### B.2. Происхождение и аудит

Значение, полученное из CUE, должно оставаться отличимым от embedded metadata и пользовательского значения. Система должна сохранять достаточно сведений о происхождении, чтобы при обновлении или удалении CUE пересчитать эффективное значение, не затирая пользовательские данные.

Точная структура хранения происхождения (идентификатор CUE sheet, сегмента или иная ссылка) должна быть согласована в проекте Schema v6. Не следует записывать CUE-значения как `embedded` или копировать их в пользовательский слой.

### B.3. Внешний и встроенный CUE

Поддержка обоих источников предусматривается архитектурой:

- внешний файл CUE;
- встроенный CUESHEET, в частности FLAC CUESHEET.

Правило разрешения конфликта, если внешний CUE и embedded CUESHEET одновременно описывают один AudioFile и расходятся, **ещё не утверждено**. Нельзя выводить такой приоритет автоматически из общего приоритета метаданных `user > cue > embedded`: внешний и встроенный CUE оба являются CUE-источниками, и их взаимный приоритет требует отдельного решения.

## 7. Решение C — целостность Database

В целевой Schema v6 целостность отношений Track–AudioFile должна проверяться через `TrackAudioFileSegment`, а не через прямое поле `audio_files.track_id`.

Это затрагивает не только основную связь, но и все ограничения, которые сейчас доказывают, что конкретный AudioFile принадлежит конкретному Track. В частности, необходимо пересмотреть:

- составные FK и UNIQUE-ограничения, основанные на `audio_file_id + track_id`;
- FK из Track metadata, Track artists и Track albums, которые указывают на AudioFile как на источник данных Track;
- `track_audio_file_preferences` и выбор предпочтительной версии;
- DAO/repository операции регистрации, обновления и удаления связей;
- триггеры и ограничения, обеспечивающие непротиворечивость сегментов.

Целевой инвариант: ссылка на сегмент должна гарантировать, что указанные Track и AudioFile действительно связаны этой записью сегмента. Нельзя полагаться только на проверку в Dart-коде, если инвариант может быть нарушен SQL-операцией.

Конкретные определения FK, триггеров, индексов и правил удаления должны быть представлены в отдельном проекте Schema v6 и проверены SQLite-тестами. Этот ADR задаёт требование к целостности, но не утверждает непроверенный DDL.

## 8. Решение D — временная модель CUE

### D.1. Единицы времени

Временные отметки CUE интерпретируются в CD frames: **75 кадров в секунду**. Парсер и доменная модель не должны сначала округлять их до миллисекунд, теряя точность исходной разметки.

Преобразование в миллисекунды допускается на границе API/Playback, если это требует аудиодвижок. Исходное значение CUE должно оставаться доступным без потерь.

### D.2. INDEX 00 и INDEX 01

INDEX 00 и INDEX 01 — разные сведения и не должны схлопываться в одну отметку:

- INDEX 00 обозначает начало pregap, если он задан;
- INDEX 01 обозначает начало основной программы дорожки.

Если INDEX 00 отсутствует, нельзя синтезировать его как отдельное фактическое значение CUE. Если INDEX 00 присутствует, его нельзя безусловно подменять INDEX 01.

Целевая модель должна сохранять обе отметки, когда они есть, чтобы последующие решения о воспроизведении pregap, отображении длительности и переходах не требовали повторного чтения или догадок по исходному файлу.

### D.3. Границы и смежность

Границы сегмента должны быть представлены без потери точности CD frames. Для частичных сегментов целевая модель должна иметь однозначную конвенцию включения начала и конца, чтобы соседние дорожки не воспроизводили один и тот же участок дважды.

Предлагаемая для v6 конвенция интервалов — `[start, end)`: начало включено, конец не включён. Она упрощает стыковку соседних диапазонов. До окончательного утверждения v6 требуется тестами подтвердить преобразование CUE INDEX в такие интервалы.

Не следует принудительно требовать, чтобы все сегменты одного AudioFile были смежными: CUE может описывать pregap и промежутки. При этом пересекающиеся воспроизводимые интервалы должны выявляться как конфликт разметки, а не приводить к двойному воспроизведению без явного решения.

### D.4. Длительность

Длительность частичного сегмента определяется его границами, а не полной длительностью AudioFile. Для whole-file сегмента используется длительность AudioFile, если она известна.

Именно длительность сегмента, а не длительность всего контейнера, должна использоваться в дальнейшем при сравнении логических Track, оценке кандидатов Identity Resolver, отображении длительности и передаче выбранного ресурса в Playback.

## 9. Решение E — CUE и жизненный цикл Track

### E.1. Изменение CUE

Обновление CUE может изменить названия, номера, временные границы и состав сегментов. Это не является само по себе доказательством появления новых физических файлов или новых логических Track.

Система должна сопоставлять старые и новые описания и сохранять Track ID при надёжном совпадении. Неразрешённые соответствия должны оставаться неоднозначными и не должны приводить к автоматическому слиянию или переносу пользовательских данных.

### E.2. Удаление CUE

Удаление внешнего CUE или исчезновение embedded CUESHEET не должно каскадно удалять Track, пользовательские теги, пользовательские метаданные или элементы плейлистов.

Сегментные связи, которые больше не подтверждаются источником CUE, могут быть деактивированы/удалены по определённой политике синхронизации, но пользовательские сущности Track должны сохраняться. Если у Track больше нет доступного сегмента, Track становится недоступным для воспроизведения, а не автоматически удаляется.

Точная политика сохранения устаревших сегментов и отображения конфликта после удаления источника CUE остаётся открытой для реализации Media Library.

### E.3. Удаление AudioFile

Удаление или потеря физического AudioFile также не должна удалять Track и связанные с ним пользовательские данные. У Track могут оставаться другие сегменты/версии. Если сегментов не осталось, Track сохраняется как недоступная логическая запись в соответствии с общими правилами Media Library.

## 10. Playback, Preferences и Queue

Playback Core должен получать не просто AudioFile, а выбранный воспроизводимый сегмент: физический ресурс плюс границы участка. Playback Core остаётся независимым от Media Library, Database, CUE parser и UI; преобразование доменного выбора в платформенный ресурс выполняется выше границы Playback Core.

Предпочтение пользователя должно выбирать конкретный сегмент/вариант воспроизведения, а не только AudioFile, поскольку один AudioFile может содержать несколько Track. Текущая модель `track_audio_file_preferences`, хранящая пару Track–AudioFile, должна быть пересмотрена в v6.

Пользовательские Playlist items продолжают идентифицировать логический Track ID: CUE не должен превращать плейлист в список физических файлов. При подготовке очереди и воспроизведения для каждого Track должен быть разрешён конкретный сегмент. Внутренний playback/queue target должен сохранять эту сегментную ссылку, чтобы переходы и повторное воспроизведение не потеряли границы.

Детали момента разрешения сегмента (при добавлении в очередь или непосредственно перед воспроизведением), поведения при недоступности выбранного сегмента и обновления уже созданной очереди после изменения CUE требуют отдельной спецификации Playback/Queue.

## 11. Решение F — переход Schema v5 → v6

CUE требует изменения физической модели Database. Это не следует пытаться реализовать как набор необязательных полей в Schema v5.

Целевая миграция v5 → v6 должна как минимум:

1. Добавить таблицу/структуру сегментных связей Track–AudioFile.
2. Перенести каждую существующую связь `audio_files.track_id` в сегмент whole-file с обеими границами `NULL`.
3. Сохранить существующие Track ID и Audio File ID.
4. Перенести предпочтения Track–AudioFile на соответствующие whole-file segment references.
5. Пересмотреть все FK, UNIQUE, CHECK и триггеры, которые опираются на прямую пару Track–AudioFile.
6. Добавить происхождение метаданных `cue` и необходимые ссылки на источник CUE, не меняя существующие пользовательские значения.
7. Сохранить Sources, Locations, Source–AudioFile associations, scan state, Track redirects, tags, playlists, playlist positions, user metadata и preferences.
8. Выполнить перенос данных транзакционно либо через миграционный механизм Drift с эквивалентной гарантией целостности.
9. Проверить после миграции отсутствие потерянных/осиротевших связей и корректность whole-file сегментов.

Миграция должна быть детерминированной и повторяемо проверяемой на реальных v5 fixtures. Нельзя создавать новые Track ID только из-за перехода схемы. Нельзя автоматически запускать CUE parsing или Identity Resolver внутри миграции: миграция переносит уже известные отношения, а импорт и интерпретация CUE выполняются отдельным этапом после обновления схемы.

Этот раздел фиксирует объём требований к миграции, но не разрешает начинать её до утверждения ADR и отдельного проекта v6 DDL/Drift migration.

## 12. Решения по вопросам CUE v1

Открытые вопросы предыдущей редакции рассмотрены с учётом целевой модели LMP, текущей Schema v5, требований к надёжности Scanner и будущего Playback Core. Ниже зафиксированы инженерные решения для первой версии. Они не означают, что parser, миграция или Playback уже реализованы.

### 12.1. Внешний CUE и embedded CUESHEET

1. Поддерживаются оба источника: внешний CUE и embedded CUESHEET.
2. Если для набора AudioFile найден ровно один валидный внешний CUE, все его FILE-ссылки разрешаются однозначно и его разметка семантически корректна, он становится активной разметкой.
3. Embedded CUESHEET используется, если нет применимого внешнего CUE и нет сохранённой last-known-good внешней revision, продолжающей действовать после исчезновения исходника.
4. Если обнаружено несколько внешних CUE, претендующих на один и тот же набор AudioFile, и они дают разные сегменты/метаданные, автоматический выбор запрещён: layout получает состояние conflict/ambiguous.
5. Невалидная или не полностью разрешённая новая external revision не вытесняет last-known-good layout и не запускает embedded fallback. Embedded candidate может быть выбран только если у внешнего источника ещё нет применённой last-known-good revision и нет конфликта.
6. Приоритет значений метаданных остаётся `user > cue > embedded`. Это правило не определяет приоритет между двумя разными CUE sheets; конфликт CUE sheets решается правилами выше.

### 12.2. Multi-file CUE

1. CUE v1 поддерживает стандартные multi-file sheets: разные TRACK могут ссылаться на разные FILE и, следовательно, на разные физические AudioFile.
2. Каждый Track CUE v1 должен иметь один непрерывный воспроизводимый сегмент внутри одного AudioFile.
3. Одна логическая композиция, физически разделённая между несколькими AudioFile и требующая склейки нескольких участков, в v1 не поддерживается. Такие данные диагностируются как unsupported layout, а не превращаются в фиктивный AudioFile или несколько автоматически объединённых Track.
4. Обычная multi-file структура альбома не является unsupported: один альбомный CUE может создать Track segments для нескольких AudioFile.
5. Внутренние границы каждого сегмента остаются локальными относительно соответствующего AudioFile.

### 12.3. INDEX 00, INDEX 01, PREGAP, POSTGAP и промежутки

1. INDEX 00 и INDEX 01 сохраняются отдельно.
2. Для обычного индивидуального Play начало воспроизведения Track — INDEX 01.
3. INDEX 00 сохраняется как начало pregap и не включается автоматически в индивидуальное воспроизведение Track.
4. Явные PREGAP и POSTGAP сохраняются как сведения CUE, но v1 не синтезирует из них новые Track или фиктивные аудиоданные.
5. Неописанные промежутки между сегментами не присваиваются автоматически предыдущему или следующему Track.
6. Полное последовательное воспроизведение альбома с сохранением pregap/gap-поведения — отдельная будущая функция Playback/Album Sequence. Её нельзя имитировать изменением границ индивидуальных Track.

### 12.4. Некорректная разметка и пересечения

1. Если CUE нельзя синтаксически разобрать, весь sheet получает parse failure и не применяется.
2. Parser диагностирует ошибки отдельных Track (например, отсутствует INDEX 01, индекс убывает или выходит за известную длительность AudioFile), но новая revision активируется только целиком, если все обязательные FILE/INDEX-связи и воспроизводимые интервалы однозначны. Частичная структура не заменяет last-known-good. `active_with_errors` допускается только для несущественных неизвестных директив/metadata.
3. Пересекающиеся воспроизводимые интервалы для одного AudioFile считаются layout conflict. Ни один конфликтующий интервал не должен автоматически приводить к двойному воспроизведению.
4. Ошибка CUE, отдельного Track или embedded metadata является ошибкой обработки конкретного ресурса, но не ошибкой полноты Storage enumeration. Она не должна превращать полностью перечисленный Source в partial coverage и не должна разрешать массовую reconciliation как будто файл не найден.
5. Исходные данные и диагностика сохраняются настолько, насколько это необходимо для повторного импорта после исправления CUE.

### 12.5. Сохранение Track ID при изменении CUE

1. Track ID сохраняется только при надёжном взаимно-однозначном соответствии старого и нового Track.
2. В пределах того же `cue_sheet_id` сначала ищется уникальное взаимно-однозначное соответствие по тому же AudioFile ID и точному нормализованному INDEX 01 sample position.
3. Если такой пары нет, допускается уникальный одинаковый валидный ISRC в обеих revisions того же cue_sheet_id. ISRC нормализуется trim + uppercase и должен содержать 12 alphanumeric characters; он должен встречаться ровно один раз в каждой revision. Оба TRACK должны быть AUDIO, а их FILE references должны быть однозначно разрешены в соответствующих eligible Source associations. AudioFile IDs могут различаться: ISRC fallback предназначен в том числе для подтверждённой смены физического файла/re-encode. Если хотя бы одна сторона unresolved/ambiguous, ISRC malformed/duplicated или revision не validated, совпадение не применяется.
4. Track number, title, performer, duration, filename и fingerprint сами по себе не являются идентификаторами.
5. Любое many-to-one/one-to-many или неоднозначное соответствие не переносит Track ID/user data: создаётся новый Track, старый остаётся unavailable.

### 12.6. Замена и удаление CUE

1. Новая CUE revision полностью разбирается и валидируется до изменения активного layout; активация выполняется атомарно.
2. При невалидной, неполной или конфликтующей revision предыдущий last-known-good layout остаётся активным; новая revision сохраняется с diagnostics.
3. Исчезновение/удаление внешнего CUE из одной или всех Sources обновляет presence, но не деактивирует последнюю корректную active revision и не запускает embedded fallback.
4. Намеренное исключение Track из новой корректной revision деактивирует только его прежний segment: Track исчезает из текущего CUE album layout, но остаётся в общей Library как unavailable, если других active segments нет.
5. Track ID, последняя эффективная metadata snapshot, user metadata, tags и playlist items/positions сохраняются. Исторический CUE/embedded metadata provenance может ссылаться на inactive segment, чтобы unavailable Track оставался узнаваемым.
6. CUE-derived album membership из inactive segment не показывается в актуальном album track list; user-created album membership сохраняется.
7. Preference, Playback State и Queue сохраняют ссылку на inactive historical segment как unresolved/unavailable. Resolver может использовать безопасный fallback для текущего воспроизведения, но не переписывает сохранённое preference автоматически.
8. Удаление CUE не удаляет и не изменяет физический AudioFile. Track без active segments остаётся в Library как unavailable.

### 12.7. Кодировки и форматы

1. Первая версия должна поддерживать UTF-8 (с BOM и без BOM), UTF-16 LE/BE при наличии BOM и распространённые legacy encodings через явно выбранный/настроенный decoder.
2. Автоматическое определение legacy encoding допускается только как best-effort с диагностикой. Неоднозначный результат не должен незаметно превращаться в повреждённые названия.
3. Потеря символов при декодировании запрещена как тихое поведение: неизвестная/неподдерживаемая кодировка должна давать диагностируемую ошибку либо требовать выбора пользователем.
4. Матрица поддерживаемых значений FILE type и расширений ограничивается реально поддерживаемыми AudioFile formats LMP; parser не должен обещать декодирование формата, который не поддерживает Audio Backend.

### 12.8. Точность и неизвестная длительность

1. Исходные позиции хранятся целыми CD frames (75 кадров/секунду), без промежуточного округления в миллисекунды.
2. Воспроизводимые интервалы используют конвенцию `[start, end)`.
3. Whole-file сегмент — только пара `start = NULL, end = NULL`.
4. Частичный сегмент обязан иметь явный `start`. `end = NULL` разрешается только для последнего сегмента соответствующего AudioFile, если длительность файла действительно неизвестна.
5. Если длительность AudioFile известна, конечная граница последнего сегмента ограничивается этой длительностью. Время за пределами известной длительности считается ошибкой разметки.
6. Playback adapter преобразует frames в единицы конкретного backend на границе контракта; доменная модель и база сохраняют исходную точность.

### 12.9. Один Track — несколько сегментов

1. В CUE v1 один вариант Track представлен одним непрерывным сегментом.
2. Один Track может иметь альтернативные сегменты, относящиеся к разным AudioFile (например, разные физические версии одной подтверждённой записи).
3. Один Track не собирается в v1 из нескольких несмежных участков одного или разных AudioFile.
4. Модель сегментов не должна запрещать такое расширение навсегда, но composite/multi-part Track требует отдельного решения Playback и Identity Resolver.

### 12.10. Область действия решений

Эти решения закрывают формат и безопасное поведение CUE v1. Они не утверждают алгоритм акустической идентификации Track, не выбирают DSP-библиотеку и не разрешают автоматическое объединение Track. Эти задачи проектируются отдельно в Identity Resolver / Audio Analysis.

---

## 13. Требования к проверкам

Перед завершением Schema v6 и CUE v1 должны появиться тесты как минимум для следующих инвариантов:

- обычный AudioFile мигрирует в один whole-file segment с `NULL/NULL` границами;
- один AudioFile может иметь несколько Track segments;
- один Track может иметь несколько segment alternatives;
- segment не может ссылаться на несуществующий Track или AudioFile;
- metadata source `cue` не может затереть `user`;
- удаление/обновление CUE не удаляет Track, tags, playlist items и user metadata;
- INDEX 00 и INDEX 01 сохраняются раздельно и конвертируются без потери CD-frame precision;
- длительность сегмента не равна автоматически длительности AudioFile;
- Playback получает правильные границы выбранного сегмента;
- миграция v5 → v6 сохраняет идентификаторы, пользовательские данные, позиции плейлистов, preferences и redirects;
- неоднозначное изменение CUE не вызывает автоматический Track merge;
- конфликтующие/некорректные диапазоны не приводят к незаметному двойному воспроизведению.

## 14. Порядок реализации и архитектурный gate

Порядок работ:

1. Завершить текущую интеграционную основу Scanner: App Core wiring, startup recovery и требуемые Drift-backed проверки.
2. Утвердить этот CUE ADR и закрыть открытые вопросы, необходимые для v1.
3. Спроектировать Schema v6: таблицы, связи, FK, CHECK, индексы, триггеры и миграцию v5 → v6.
4. Обновить публичные Database contracts и Media Library specification под сегментную модель.
5. Реализовать CUE ingestion: внешние и embedded источники, синхронизацию и диагностику согласно утверждённой политике.
6. Реализовать Identity Resolver с учётом сегментной длительности и жизненного цикла CUE.
7. Обновить выбор предпочитаемого сегмента, Queue и передачу сегмента в Playback Core.

**Запрет до прохождения gate:** Identity Resolver не должен начинаться на предположении, что `audio_files.track_id` остаётся единственным способом связать Track с AudioFile. Сначала должны быть утверждены ADR и целевая сегментная модель, а Schema v6 и публичные контракты должны быть спроектированы так, чтобы Resolver работал с сегментами.

## 16. Связь CUE с Identity Resolver и Audio Analysis

CUE решает задачу структуры и границ воспроизводимых частей физического файла. CUE не доказывает, что два разных AudioFile содержат одну и ту же музыкальную запись.

Поэтому необходимо разделять два процесса:

1. **CUE ingestion** — извлекает структуру Track/segment из внешнего или встроенного CUE, проверяет временные границы и происхождение метаданных.
2. **Identity Resolver / Audio Analysis** — оценивает, относится ли новый AudioFile или его сегмент к уже существующему Track, к другой версии той же записи либо к отдельной записи.

При сравнении сегментов Resolver обязан использовать длительность и временные границы сегмента, а не длительность всего контейнера AudioFile. Для обычного whole-file segment используется длительность полного AudioFile.

Целевая архитектура `ARCHITECTURE-1.md` уже предусматривает последовательные проверки метаданных, длительности, характеристик и содержимого аудиосигнала, audio fingerprinting и фазовое вычитание. Эти методы не входят в CUE parser и не должны выполняться в критическом пути обычного воспроизведения.

Fingerprint не является первичным ключом или единственным основанием для Track merge. Алгоритм и версия fingerprint должны быть известны, а неоднозначность должна сохраняться.

Будущий Identity Resolver должен использовать каскад проверок: дешёвые признаки для отбора кандидатов, более дорогие fingerprint/audio comparisons только для неразрешённых случаев, затем решение с объяснимыми evidence и confidence. Пороговые значения и конкретные алгоритмы не фиксируются этим CUE ADR: их необходимо получить на собственном наборе тестовых аудиофайлов, включая разные кодеки, битрейты, gain, leading/trailing silence, re-encode, remaster, live/remix и частичные CUE segments.

Фазовое вычитание имеет смысл только после корректного временного выравнивания и согласования sample rate/channel layout/gain. Низкий остаточный сигнал может быть сильным признаком близкого waveform, но не универсальным доказательством музыкальной идентичности: lossy re-encoding, mastering, time stretch, EQ и разные исполнения меняют результат. Спектрограмма и спектральные признаки также являются evidence, а не самостоятельным вердиктом.

Audio Analysis, fingerprint generation и сравнение выполняются как отменяемые фоновые задачи через будущую оркестрацию Analysis Scheduler. Они не блокируют Scanner enumeration, UI или Playback audio thread. Ошибка или отключение анализа не мешает регистрации физического AudioFile и обычному воспроизведению.

## 15. История и статус решений

### Уже согласовано в предыдущем архитектурном обсуждении

- CUE является необходимой будущей возможностью LocalMusicPlayer.
- Для CUE не создаются фиктивные AudioFile; связь Track–AudioFile представляется через сегмент.
- `NULL/NULL` означает воспроизведение всего AudioFile.
- Приоритет метаданных: `user > cue > embedded`.
- Временная точность CUE — 75 CD frames в секунду.
- INDEX 00 pregap и INDEX 01 start различаются.
- Предусматриваются внешний CUE и embedded CUESHEET.
- При изменении CUE Track ID сохраняется, когда соответствие можно установить.
- Удаление CUE или AudioFile не удаляет Track и пользовательские данные.
- Playback, Preferences и Queue должны учитывать сегмент, а не только AudioFile.
- CUE ADR является обязательным архитектурным gate до Identity Resolver.
- Изменение схемы выполняется отдельным переходом v5 → v6; до утверждения модели миграцию не начинать.

### Что этот ADR ещё не утверждает

Продуктовые решения CUE v1, включая удаление исходника, намеренное исключение Track, атомарность revision и Track matching, закрыты разделом 17 и `SCHEMA_V6_FINAL_DECISIONS.md`. Технические DDL blockers и необходимые исправления перечислены в `SCHEMA_V6_REVIEW_REMEDIATION.md`. SQL-схема, миграция, parser, Scanner integration, Identity Resolver и Playback changes ещё не реализованы.


---

## 17. Обязательное согласование с Schema v6 — решения от 13.12.2026

**Этот раздел является обязательным дополнением к Draft и имеет приоритет над противоречащими ему положениями разделов 9, 12 и 15.** Единый authoritative документ: `docs/DECISIONS/SCHEMA_V6_FINAL_DECISIONS.md`.

### 17.1. Удаление внешнего CUE

Удаление или исчезновение внешнего CUE из одного либо всех Music Sources не деактивирует последнюю корректную подтверждённую revision и не удаляет её сегменты. Обновляется только presence исходного CUE. Последняя корректная разметка продолжает действовать после удаления исходника.

Удаление CUE не должно автоматически активировать embedded CUESHEET. Переход на альтернативный источник разметки требует отдельного явно подтверждённого события замены/разрешения источника.

### 17.2. Намеренное исключение композиции

Если новая корректная CUE revision намеренно не содержит ранее существовавшую композицию:
- прежний segment становится inactive/historical;
- Track перестаёт входить в актуальный CUE layout/альбом;
- Track остаётся в общей Library как unavailable, если у него нет другого активного segment;
- Track ID, пользовательские metadata, tags и playlist items/positions сохраняются;
- физический AudioFile не изменяется;
- при последующем однозначном возвращении композиции разрешено восстановить прежний Track ID и пользовательские данные;
- неоднозначное сопоставление не переносит пользовательские данные и не выполняет автоматический Merge.

Это решение учитывает намеренное изменение пользователя: старая композиция не остаётся частью актуального альбома только ради сохранения её данных.

### 17.3. Частично корректная revision

Parser может диагностировать отдельные TRACK entries, но активная revision заменяется только целиком после проверки всех обязательных FILE references, границ и отсутствия конфликтов. `active_with_errors` допустим только для несущественных неизвестных директив/metadata, не влияющих на layout. Частичная или неоднозначная структура не заменяет last-known-good.

### 17.4. Точность времени

Исходные внешние CUE positions сохраняются в CD frames; embedded FLAC CUESHEET positions — в samples. Для воспроизведения нормализованные границы хранятся в sample offsets AudioFile с интервалом `[start_sample, end_sample)`. EOF при известной длительности равен точному total sample count, без округления к CD frame. INDEX 00 и INDEX 01 сохраняются отдельно.

### 17.5. Статус документа

Технические решения CUE v1, необходимые для Schema v6, считаются разрешёнными этим дополнением и `SCHEMA_V6_FINAL_DECISIONS.md`. Конкретный SQL DDL, миграция и реализация parser всё ещё требуют тестирования и не считаются выполненными.



## 18. Source-specific FILE resolution — уточнение от 13.12.2026

FILE directive является частью immutable CUE revision, но её физическое разрешение зависит от конкретной Music Source association. Поэтому `cue_sheet_file_references` хранит только декларацию; результаты каждой FILE directive по каждой association хранятся в `source_cue_sheet_file_resolutions`. `cue_sheet_audio_files` представляет distinct membership для Source association + revision (external) или embedded AudioFile (embedded); `active_cue_sheet_audio_files` сохраняет выбранный membership_id, откуда Source association определяется без дублирования. TRACK entry не содержит глобальный AudioFile ID. Полная модель, FK, triggers и acceptance tests описаны в `SCHEMA_V6_SOURCE_RESOLUTION_MODEL.md`.

Неполная Single File Source не отменяет eligible Folder Source. Если две eligible associations разрешают одну revision в разные AudioFile IDs, это conflict; автоматический выбор запрещён. Это уточнение обязательно и имеет приоритет над прежними формулировками разделов 4 и 9, предполагающими один глобальный результат FILE resolution.


### 18.1. Embedded CUESHEET не использует Source FILE resolution

Embedded CUESHEET принадлежит одному физическому AudioFile и не имеет внешних FILE directives или отдельной Music Source association. Поэтому `cue_sheet_file_references` и `source_cue_sheet_file_resolutions` применяются только к external CUE. `cue_sheet_audio_files` создаёт embedded membership с `source_id = NULL`, а `active_cue_sheet_audio_files` ссылается на него через `membership_id`. Embedded `cue_sheet_tracks.file_reference_id` равен NULL; Database проверяет, что AudioFile совпадает с `cue_sheets.embedded_audio_file_id`. Нельзя создавать synthetic FILE directive или фиктивную Source association для embedded CUESHEET.


## 17.6. CUE FILE type compatibility boundary

For v1, accept only WAVE with .wav/.flac, AIFF with .aif/.aiff/.aifc, and MP3 with .mp3. BINARY/MOTOROLA raw disc-image types and all unlisted/unknown types are unsupported. APE remains playable as a standalone AudioFile but is excluded as a CUE FILE target until the WAVE-type convention is covered by real fixtures and playback tests. This is intentionally narrower than the ordinary AudioFileFilter: an extension being playable as a standalone file does not automatically make it a supported CUE FILE target. Unknown or mismatched type/extension preserves raw CUE diagnostics and the current last-good layout; it does not fall back to a newly-created whole-file Track.


## 17.7. External format references

- GNU ccd2cue manual, Appendix C.6 FILE: enumerates BINARY, MOTOROLA, AIFF, WAVE and MP3, and distinguishes raw data from audio types: https://www.gnu.org/software/ccd2cue/manual/ccd2cue.pdf
- Hydrogenaudio Knowledgebase, Cue sheet: documents the common WAVE convention for lossless formats such as FLAC/WavPack and notes that Opus support is less consistently accepted: https://wiki.hydrogenaudio.org/index.php?title=Cue_sheet
- CUETools documentation: confirms its lossless CUE workflow across WAV/FLAC/APE/WavPack and multiple CUE styles: https://wiki.hydrogenaudio.org/index.php?title=CUETools

The LMP v1 allow-list is deliberately narrower than the formats supported for ordinary standalone playback. Any expansion requires fixtures and runtime playback verification.


## 17.8. CUE text encoding boundary

External CUE v1 is decoded as strict UTF-8, BOM optional. Store exact original bytes and source_encoding (`utf8` or `utf8_bom`). Invalid UTF-8 is not guessed as ANSI/Windows locale; store source_encoding=unsupported with raw bytes and diagnostics, mark the revision unsupported, and keep the previous layout unchanged. Embedded CUESHEET raw representation is not text-decoded and has source_encoding NULL. This is an explicit LMP v1 compatibility boundary. Legacy code-page support is deferred until a deterministic cross-platform selection strategy is defined.



## 17.9. Exact INDEX-to-segment boundary contract

- cue_sheet_tracks.index01_value is required; index00_value is nullable; both use the revision's source_time_unit. index_positions_json retains every INDEX entry, including INDEX 00/01 and higher numbers.
- Segment start_sample equals INDEX 01 normalized to AudioFile samples. For external CUE: round_half_up(index01_frames * sample_rate / 75); embedded FLAC CUESHEET computes each absolute INDEX position as track_offset + index_point_offset (both are sample counts); track_offset is relative to the beginning of the FLAC stream and index_point_offset is relative to track_offset.
- For a non-final segment on an AudioFile, end_sample equals the next segment's INDEX 00 normalized to samples when present; otherwise it equals that next segment's INDEX 01 sample. The interval remains half-open [start_sample,end_sample).
- For the final segment on an AudioFile, external CUE uses exact total_samples when known, otherwise NULL. Embedded FLAC CUESHEET uses its explicit lead-out sample offset; if total_samples is known, lead-out must not exceed it. Samples after embedded lead-out remain unassigned. INDEX 00 pregap between previous end and current INDEX 01 remains unassigned; PREGAP/POSTGAP directives do not synthesize audio.
- SQL triggers validate start and end against these values before activation; no millisecond rounding is used in stored boundaries.


## 17.10. Embedded FLAC CUESHEET coordinate extraction

RFC 9639 defines each FLAC CUESHEET track offset as the first index point's sample offset relative to the beginning of the FLAC audio stream, while each index-point offset is relative to that track offset. LMP therefore computes each absolute INDEX sample position as track_offset + index_point_offset before storing index00_value/index01_value/index_positions_json. The mandatory FLAC lead-out track is not a playable Track; its sample offset is stored as cue_sheet_revisions.lead_out_value. The raw CUESHEET representation is retained exactly. See RFC 9639 §8.7.1 and §8.7.1.1: https://www.rfc-editor.org/rfc/rfc9639.html#section-8.7.1


## 17.11. Mixed-mode CUE boundary

LMP v1 activates only a fully validated CUE revision whose TRACK entries are all AUDIO. DATA/CDG/other non-AUDIO track modes make the whole revision unsupported for activation. The parser still preserves raw bytes and diagnostics. It must not skip data tracks and extend the preceding audio segment across their region; that would be incorrect boundary assignment. Existing last-good layout is preserved.


## 19. Авторитетность и статус после Schema v6 (13.12.2026)

Этот документ является историческим ADR и архитектурным обоснованием сегментной модели. Для реализации CUE v1 и Schema v6 он **не является самостоятельным источником продуктовых правил или gate**. Единственный authoritative source для продуктовой семантики — `SCHEMA_V6_FINAL_DECISIONS.md`; физическая модель, ограничения и миграционный acceptance gate определяются `DATABASE_SCHEMA_V6_DESIGN.md`, `SCHEMA_V6_TARGET_SCHEMA.sql`, `SCHEMA_V6_SQL_TRIGGERS.sql` и `SCHEMA_V6_REVIEW_REMEDIATION.md`.

Противоречащие ранние формулировки этого ADR superseded, в частности:
- удаление/исчезновение CUE сохраняет last-known-good layout;
- исходные внешние позиции хранятся в CD frames, embedded positions — в samples; воспроизводимые границы нормализуются в samples;
- UTF-8/BOM распознаётся автоматически; legacy encoding не угадывается. Для unsupported revision предусмотрен только явный выбор пользователем поддерживаемой кодировки с повторным decode из сохранённых raw bytes;
- отсутствие sample_rate не создаёт playable Track/whole-file fallback из CUE-заявленных AudioFiles; физический AudioFile и CUE diagnostics остаются видимыми, а CUE entries получают диагностируемое состояние pending/unsupported до успешной нормализации;
- Identity Resolver gate задаётся актуальной segment-aware Schema v6 model и публичными контрактами, а не утверждением старого Draft ADR.

Старые разделы 9.2, 12.7, 12.8 и 14 следует читать только как исторические предложения в части, где они расходятся с указанными authoritative документами.

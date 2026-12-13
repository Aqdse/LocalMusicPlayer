# Database Schema v6 — единый проект CUE, сегментов и Track Display Title

- **Проект:** Local Music Player (LMP)
- **Дата:** 13.12.2026
- **Статус:** review candidate после технического review; B1–B9 и Source-specific resolution model отражены в target DDL и проверках, но итоговое утверждение DDL и production runtime transition остаются отдельными gates
- **Текущая интегрированная ветка:** `main` (исходная разработка велась в `fix/scan-progress-running-only`)
- **Базовая схема:** SQLite / Drift Schema v5
- **Связанные решения:** `CUE_TRACK_AUDIO_FILE_SEGMENTS.md`, `TRACK_DISPLAY_TITLE_RESOLUTION.md`, `AUDIO_FILE_ATOMIC_REGISTRATION.md`, `LOCAL_DATABASE_SCHEMA.md`, `MEDIA_LIBRARY_SPECIFICATION.md`

## 1. Назначение

Документ объединяет в одном проекте изменения, которые должны войти в следующий переход Database v5 → v6:

1. Сегментная связь логического Track с физическим AudioFile для обычных файлов, внешнего CUE и embedded CUESHEET.
2. Хранение источников и ревизий CUE, включая разрешение конфликтов и атомарную замену разметки.
3. Перевод metadata provenance на сегментную ссылку и добавление origin `cue`.
4. Перевод пользовательского playback preference, persisted Playback State и Queue на выбранный сегмент.
5. Сохранение физического имени файла на `audio_file_locations.display_name` для согласованного Track Display Title Resolution.
6. Полная миграция существующих данных v5 без повторного определения Track identity и без запуска CUE parser.

Schema v6 — инфраструктурная модель данных. Она не реализует CUE parser, Identity Resolver, Playback Core или пользовательский интерфейс.

## 2. Базовые инварианты

Следующие решения сохраняются без изменений:

- `Track ID` идентифицирует логическую музыкальную запись.
- `Audio File ID` идентифицирует физический аудиофайл.
- `Location ID` идентифицирует конкретное расположение AudioFile.
- Перемещение файла само по себе не меняет AudioFile ID.
- Fingerprint, путь, имя, размер и длительность являются evidence, а не первичными идентификаторами.
- Неоднозначность не приводит к автоматическому Merge или переносу пользовательских данных.
- Физические дубликаты не удаляются автоматически.
- Playlist items и Track Tags продолжают ссылаться на логический Track.
- Ошибка CUE/Analysis не должна блокировать обычное воспроизведение доступных ресурсов.
- Local Database обеспечивает хранение, транзакции и ссылочную целостность; бизнес-решения остаются в Media Library / App Core.
- Drift-типы не выходят за публичные Database contracts.
- Playback Core не получает зависимости от Database, Drift, Media Library, CUE parser или UI.
- Текущие Flutter screens остаются заменяемыми тестовыми адаптерами.

## 3. Главная смена модели: Track — AudioFile через Segment

### 3.1. Удаление прямой принадлежности AudioFile → Track

В v5 поле `audio_files.track_id` задаёт прямую принадлежность физического файла одному Track. Эта модель не позволяет одному AudioFile представлять несколько логических композиций.

В v6:

- `audio_files.track_id` удаляется;
- прямой FK AudioFile → Track удаляется;
- UNIQUE/FK, построенные на паре `(audio_file_id, track_id)`, заменяются ссылками через сегмент;
- вводится `track_audio_file_segments`.

Один AudioFile может иметь несколько сегментов, принадлежащих разным Track. Один Track может иметь несколько альтернативных сегментов, относящихся к разным AudioFile.

### 3.2. TrackAudioFileSegment

Предлагаемые поля:

| Поле | Назначение |
|---|---|
| `segment_id` | UUID v4 сегментной связи |
| `track_id` | Логический Track |
| `audio_file_id` | Физический AudioFile |
| `cue_sheet_track_id` | Источник CUE track; NULL для whole-file segment |
| `start_sample` | Включительная нормализованная граница в samples AudioFile |
| `end_sample` | Исключительная нормализованная граница в samples AudioFile; NULL только при неизвестной длительности последнего сегмента |
| `is_active` | Активная или историческая сегментная связь; INTEGER 0/1 |
| `created_at` | UTC milliseconds |

Точные имена и SQL-типы закрепляются в DDL, но семантика обязательна:

- Whole-file segment: `cue_sheet_track_id = NULL`, `start_sample = NULL`, `end_sample = NULL`. Это означает весь AudioFile.
- CUE segment: `cue_sheet_track_id IS NOT NULL`, `start_sample IS NOT NULL`.
- Воспроизводимый интервал — `[start_sample, end_sample)`.
- Исходные внешние CUE positions сохраняются в CD frames; embedded CUESHEET positions — в samples. Они не заменяются нормализованными значениями.
- EOF при известной длительности равен точному total sample count AudioFile.
- `start_sample >= 0`; если `end_sample` задан, то `end_sample > start_sample`.
- `end_sample = NULL` допускается только для последнего сегмента, если точное количество samples физического файла неизвестно.
- Для одного AudioFile активный whole-file segment не может сосуществовать с CUE segments.
- В CUE v1 один Track представлен одним непрерывным сегментом внутри одного AudioFile. Composite Track из нескольких несмежных участков не поддерживается.
- Пересекающиеся воспроизводимые интервалы одного AudioFile запрещены; проверка должна выполняться в транзакции и защищаться Database-level механизмом (trigger/ограничение), а не только UI.

Для обычного файла создаётся один whole-file segment. Для CUE один AudioFile может получить несколько CUE segments.

### 3.3. Ссылочная целостность сегментов

Сегмент обязан ссылаться на существующие Track и AudioFile. Исторические сегменты сохраняются с `is_active = 0`; активные query contracts обязаны явно фильтровать `is_active = 1`.

Для CUE segment составной FK должен гарантировать, что `cue_sheet_track_id` действительно относится к тому же AudioFile, который указан в сегменте. Для активных сегментов Database должна запрещать пересекающиеся диапазоны и одновременное существование whole-file и CUE segments. Исторические (`is_active = 0`) сегменты не участвуют в проверке пересечений. Нельзя полагаться только на проверку Dart-кодом.

Необходимы:

- PK по `segment_id`;
- UNIQUE-пары для составных FK, например `(segment_id, track_id)` и `(cue_sheet_track_id, audio_file_id)`;
- FK к `tracks`, `audio_files` и `cue_sheet_tracks`;
- частичный UNIQUE-индекс по `audio_file_id WHERE is_active = 1 AND cue_sheet_track_id IS NULL`, запрещающий больше одного активного whole-file segment для одного AudioFile;
- триггеры/транзакционная проверка непересечения интервалов и несовместимости whole-file/CUE segments.

Сегменты сохраняются как исторические отношения Track–AudioFile. При замене CUE прежние сегменты переводятся в `is_active = 0`, новые создаются активными; это сохраняет историю сопоставления CUE revision → Track без удаления Track и пользовательских данных. Whole-file segment также имеет `is_active = 1`, пока для AudioFile не активирован CUE layout.

## 4. Хранение CUE source и revisions

Одной таблицы сегментов недостаточно. Нужно сохранять происхождение разметки, чтобы отличать внешний CUE от embedded CUESHEET, диагностировать конфликт и безопасно заменить подтверждённую разметку.

Предлагается следующий набор таблиц.

### 4.1. `cue_sheets`

Одна запись представляет физический источник CUE:

- `cue_sheet_id` — UUID v4;
- nullable `cue_sheets.album_id` — stable Album ID for this logical CUE source, created on first successful application and reused across revisions; automatic Album merge by title is not performed. Changing Album identity requires an explicit future source-replacement operation.
- `source_kind` — `external` или `embedded`;
- для external: исходный locator и Storage-normalized locator;
- для embedded: `audio_file_id`;
- `last_applied_revision_id` — последняя revision этого CUE source, layout которой успешно применялся. Это не глобальный выбор layout: source может быть superseded источником более высокого приоритета, а фактически выбранный layout определяется только `active_cue_sheet_audio_files`;
- `created_at`, `updated_at`.

Ограничения:

- для external обязателен locator; `normalized_locator` уникален среди external CUE sources;
- для embedded обязателен AudioFile ID; на один AudioFile допускается один логический embedded CUE source;
- external source не является AudioFile и не создаёт фиктивную запись в `audio_files`.

Перемещение внешнего CUE меняет его locator. Само совпадение имени или содержимого не разрешает автоматически считать новый путь тем же источником; это evidence для отдельного relink/identity сценария.

### 4.2. `source_cue_sheets`

Связь внешнего CUE source с одним или несколькими Music Sources хранит presence и итоговую eligibility конкретной association. Resolution каждой FILE directive хранится отдельно в `source_cue_sheet_file_resolutions`; одна глобальная привязка FILE directive к AudioFile не используется.

Поля association: `source_id`, `cue_sheet_id`, nullable `cue_relative_path`, `first_seen_at`, `last_seen_at`, `last_scan_id`, `presence_status`, `last_resolution_status`, `last_evaluated_revision_id`. Итоговые статусы и composite keys определены в `SCHEMA_V6_SOURCE_RESOLUTION_MODEL.md`.

Отсутствие CUE в одном Source не означает, что он исчез глобально. Для embedded CUESHEET отдельная Source association не нужна: его источник — AudioFile.

### 4.3. `cue_sheet_revisions`

Каждая попытка обработки нового содержимого создаёт ревизию:

- `revision_id`;
- `cue_sheet_id`;
- `content_hash`;
- `parser_version`;
- `status`: как минимум `validated`, `active`, `active_with_errors`, `conflict`, `invalid`, `unsupported`, `superseded`;
- `diagnostics_json`;
- `parsed_at`;
- `raw_content BLOB NOT NULL` — исходные bytes external CUE или точное extracted representation embedded CUESHEET;
- `source_time_unit` (`cd_frames` для external, `samples` для embedded);
- `album_metadata_json` — распарсенные album-level directives, с сохранением исходного содержимого в `raw_content`.

Неудачная или валидная, но не выбранная из-за приоритета новая ревизия не заменяет `last_applied_revision_id`. Pointer меняется только когда layout этого source действительно выбран и успешно применён. `active_cue_sheet_audio_files` — единственный источник истины о текущем глобально выбранном CUE layout.

Ревизия сохраняет сведения, необходимые для диагностики и повторной обработки. Сырые неизвестные REM/directive значения должны сохраняться в структурированном JSON, а не молча отбрасываться.

### 4.4. `cue_sheet_file_references`

Хранит только исходные FILE directives конкретной ревизии: `file_reference_id`, `revision_id`, `file_ordinal`, `declared_file_name`, `file_type`. Поле `audio_file_id` здесь запрещено: физическое разрешение зависит от Source association и хранится в `source_cue_sheet_file_resolutions`. Полные ключи, статусы и правила см. `SCHEMA_V6_SOURCE_RESOLUTION_MODEL.md`.

### 4.5. `cue_sheet_audio_files`

Хранит distinct AudioFile membership через membership_id. Для external CUE membership содержит source_id и относится к Source association + revision; для embedded CUESHEET source_id равен NULL, а AudioFile определяется из cue_sheets.embedded_audio_file_id. Повторные external FILE directives к одному AudioFile дают одну membership row. См. `SCHEMA_V6_SOURCE_RESOLUTION_MODEL.md`.

### 4.6. `active_cue_sheet_audio_files`

Материализованная карта активной разметки хранит `audio_file_id` (PK), `membership_id` (UNIQUE FK), `cue_sheet_id`, `revision_id`. Выбранная Source association определяется через membership_id → cue_sheet_audio_files.source_id и не дублируется. Для embedded CUESHEET source_id в membership равен NULL. Composite FK и triggers проверяют active pointer, association и полное покрытие membership. Полная спецификация — `SCHEMA_V6_SOURCE_RESOLUTION_MODEL.md`.

### 4.7. `cue_sheet_tracks`

Хранит parsed TRACK entries, включая `cue_sheet_track_id`, `revision_id`, `file_reference_id`, `track_number`, `track_type`, все INDEX entries в `index_positions_json`, PREGAP/POSTGAP, metadata и diagnostics. Глобальный `audio_file_id` не хранится: для external CUE он определяется через FILE resolution выбранной active Source association; для embedded CUESHEET FILE reference отсутствует, а AudioFile определяется через embedded source. Composite FK связывает ненулевой FILE reference только с той же revision.

### 4.8. Активная разметка и конфликт

Активация ревизии должна быть атомарной для всего набора AudioFile, на который она ссылается. PRIMARY KEY `audio_file_id` в `active_cue_sheet_audio_files` защищает от двух активных CUE layouts для одного AudioFile.

Правила:

1. Один валидный и полностью разрешённый внешний CUE имеет приоритет над embedded CUESHEET.
2. Embedded CUESHEET используется, если external CUE source отсутствует и нет сохранённого last-known-good external layout. Если external CUE присутствует, но invalid/incomplete/conflicting/unresolved, он блокирует автоматический embedded fallback для заявленных AudioFiles; неверная или неполная внешняя разметка не должна молча подменяться другой структурой.
3. Несколько валидных внешних CUE, претендующих на пересекающиеся AudioFile и дающих разные layouts/metadata, создают conflict. Нельзя автоматически выбрать один из них.
4. Невалидная новая ревизия не вытесняет последнюю подтверждённую.
5. При конфликте сохраняется последняя подтверждённая активная разметка как last-known-good; новая конфликтующая ревизия не активируется. При первом обнаружении конфликта не создаётся произвольный CUE layout.
6. Исчезновение CUE из одного или всех Sources обновляет только presence. Последняя корректная active revision и её layout сохраняются. Удаление исходного CUE не деактивирует layout и не запускает embedded fallback.
7. Ошибка CUE не меняет Storage enumeration coverage. При полном coverage Full Scan может reconciliate физические Source associations и CUE presence; parse errors остаются diagnostics и не блокируют `not_seen` reconciliation. При partial/failed/cancelled enumeration reconciliation не выполняется.

## 5. Временная семантика CUE

- Внешний CUE использует CD frames (75 в секунду); embedded FLAC CUESHEET использует sample offsets.
- Все INDEX entries сохраняются отдельно в исходных целых единицах; INDEX 00 и INDEX 01 не сводятся к одному значению.
- Нормализация внешнего CUE в samples выполняется по `round_half_up(frame * sample_rate / 75)`; исходное значение не теряется.
- Для внешнего CUE без известного sample rate layout не активируется.
- EOF при известном `total_samples` равен точному sample count, без округления к CD frame.
- Индивидуальное воспроизведение Track начинается с INDEX 01.
- INDEX 00 — начало pregap следующего Track; он не включается в индивидуальное воспроизведение этого Track.
- Для соседних Track одного AudioFile предыдущий сегмент заканчивается на INDEX 00 следующего Track, если он задан; иначе — на INDEX 01 следующего Track. Таким образом pregap не присваивается автоматически предыдущей или следующей композиции.
- Для последнего сегмента `end_sample = NULL` разрешён только при неизвестном `total_samples`; если `total_samples` известен, конец равен точному EOF.
- PREGAP и POSTGAP сохраняются как сведения CUE, но не создают синтетические Track или фиктивные аудиоданные.
- Неописанные промежутки не присваиваются автоматически соседним Track.
- Для одного CUE Track v1 допускается один непрерывный сегмент одного AudioFile.
- Multi-file CUE поддерживается: разные TRACK могут ссылаться на разные FILE/AudioFile. Составной Track, склеенный из нескольких файлов, пока не поддерживается.

## 6. Metadata provenance

### 6.1. Единый приоритет

Для эффективных Track metadata:

`user > cue > embedded`

Если значения более высокого приоритета нет, используется следующий доступный источник.

Это расширяет v5, где origin ограничен `user` и `embedded`.

### 6.2. Ссылка на источник значения

В v5 поля Track metadata, Track artists и Track albums используют `source_audio_file_id` и составной FK к `audio_files(audio_file_id, track_id)`.

В v6 эти ссылки заменяются на `source_segment_id` с составным FK к `track_audio_file_segments(segment_id, track_id)`.

Для соответствующих полей:

- `origin = user` → source segment NULL;
- `origin = embedded` → source segment обязателен;
- `origin = cue` → source segment обязателен и указывает на сегмент, происходящий из CUE track.

Это сохраняет доказуемую связь metadata с конкретной физической версией и логическим Track. CUE metadata остаются в CUE revision/track records; они не записываются как embedded и не подменяют пользовательские значения.

Для `track_metadata`, `track_artists` и `track_albums` нужно пересмотреть все CHECK и FK. CUE origin добавляется только к полям, для которых CUE действительно является допустимым источником; например, artwork не получает origin `cue` без отдельного решения.

### 6.3. Удаление/замена CUE

При применении новой корректной CUE revision:

1. Новая ревизия полностью разбирается и валидируется до изменения активного layout.
2. В одной транзакции старые сегменты переводятся в `is_active = 0`, новые сегменты создаются с `is_active = 1`, меняются active revision, metadata provenance и текущие album membership rows.
3. Пользовательские значения не перезаписываются.
4. Если Track однозначно сопоставлен, сохраняется прежний Track ID; если нет — создаётся новый Track без переноса пользовательских данных.
5. Если Track намеренно исключён из новой revision, он остаётся в Library как unavailable; его последняя эффективная metadata snapshot сохраняется с provenance на исторический segment, чтобы запись оставалась узнаваемой.
6. CUE-derived `track_albums` membership из исторического segment не показывается в актуальном составе альбома; user-created album membership остаётся.
7. Track, User Tags, Playlist items и позиции плейлистов сохраняются.

## 7. Preferences, Playback State и Queue

### 7.1. Preference

В v5 `track_audio_file_preferences` выбирает физический AudioFile. В v6 пользователь выбирает воспроизводимый вариант — Segment.

Таблица переименовывается в `track_segment_preferences` и хранит:

- `track_id`;
- `segment_id`;
- `selected_at`.

Составной FK `(segment_id, track_id)` гарантирует, что предпочтительный сегмент действительно относится к Track.

При деактивации сегмента preference остаётся привязанным к историческому segment и считается unresolved; оно не переносится наугад. Resolver может выбрать доступный fallback для текущего воспроизведения, но не переписывает сохранённое preference автоматически.

### 7.2. Persisted Playback State

`playback_state.current_audio_file_id` заменяется на `current_segment_id`; `current_track_id` сохраняется.

Составной FK гарантирует принадлежность сегмента Track. При деактивации текущего сегмента `current_segment_id` сохраняется как ссылка на исторический segment; Playback State сохраняет Track ID и position как unavailable/resumable. Playback не пытается запустить неактивный segment.

`position_ms` в v6 означает позицию относительно начала выбранного сегмента. Playback adapter преобразует её в физическую позицию AudioFile с учётом `start_sample`. Для whole-file segment начало равно нулю.

### 7.3. Persistent Queue

`playback_queue_items.preferred_audio_file_id` заменяется на nullable `preferred_segment_id`.

- `track_id` продолжает идентифицировать логический Track.
- Повторные Track в Queue разрешены.
- Независимые `queue_item_id` и позиции сохраняются.
- При деактивации сегмента Queue item сохраняется вместе с `preferred_segment_id`; если выбранный segment неактивен, resolver использует fallback только для текущей попытки воспроизведения и не переписывает сохранённую ссылку.
- Время выбора сегмента (при добавлении в Queue или непосредственно перед playback) остаётся частью отдельного Playback/Queue contract; Database только хранит согласованную ссылку.

Playback Core получает выбранный ресурс и границы сегмента через App Core DTO. Сам Playback Core не знает о таблицах, CUE source или Drift.

## 8. Location displayName и Track Display Title

### 8.1. Location

В `audio_file_locations` добавляется nullable `display_name`.

- Значение приходит только из `StorageFileEntry.displayName`.
- Имя относится к конкретному Location и сохраняется в истории вместе с ним.
- При повторном обнаружении текущего Location имя обновляется.
- При move новое имя записывается в новую Location; старое имя остаётся в исторической Location.
- Пустое имя нормализуется в NULL.
- Не извлекать имя из locator/URI.
- Не использовать `source_audio_files.relative_path` как универсальный источник.
- При миграции v5 исторические Location получают `display_name = NULL`: backfill из URI/пути запрещён. Новое имя появится при следующем успешном обнаружении через Storage.

### 8.2. Приоритет display title

С учётом CUE metadata priority единый порядок становится:

1. непустой user Track title;
2. непустой CUE Track title;
3. непустой embedded Track title;
4. имя файла без последнего расширения;
5. NULL; presentation layer показывает локализованное «Без названия».

Filename fallback — только производное отображение. Он не меняет Track metadata, AudioFile metadata, Track ID или AudioFile ID.

### 8.3. Preference для filename fallback

Поскольку preference в v6 указывает Segment, resolver сначала использует AudioFile предпочтительного сегмента. Если сохранённого имени у него нет, остальные сегменты рассматриваются детерминированно по AudioFile `createdAt ASC, audioFileId ASC`, затем `segmentId ASC`.

Resolver использует сохранённое имя текущего Location или последнее известное непустое имя исторического Location. Он не вызывает StorageAccess и не проверяет физическую доступность файлов.

Search и Title sort обязаны использовать тот же эффективный title до пагинации, на Database/query layer, без N+1 и без полной загрузки библиотеки в память.

## 9. Scanner и CUE ingestion — необходимые изменения контрактов

Schema v6 не должна цементировать нынешний временный порядок регистрации.

Сейчас Scanner для каждого AudioFile сразу вызывает TrackIdentityResolver и передаёт `trackId/createTrack` в AudioFileRegistrationRequest. Это соответствует v5 one-file/one-Track MVP, но не подходит для CUE.

Целевое разделение:

1. **Physical registration — первый проход:** создать/обновить AudioFile, Location (включая displayName), embedded AudioFile metadata и Source association/checkpoint. Эта операция не назначает Track. Все AudioFiles Source должны быть зарегистрированы независимо от порядка событий enumeration.
2. **CUE discovery — первый проход:** внешний `.cue` распознаётся отдельно от аудиофайлов и сохраняется как pending CUE resource; он не регистрируется как AudioFile. Не нужно удерживать содержимое CUE или всю библиотеку в памяти.
3. **CUE parsing — после физического прохода:** прочитать CUE через StorageFileReader, вычислить content hash и передать bytes/text pure Dart parser, который возвращает платформонезависимый snapshot.
4. **FILE resolution:** для folder Source относительные FILE references разрешаются относительно `StorageFileEntry.relativePath` самого CUE. Сопоставление выполняется с уже зарегистрированными Source–AudioFile associations и относительными путями в том же Source. Это делает результат независимым от порядка enumeration. Нельзя разбирать Windows locator или строить платформенный путь в Media Library. Абсолютные ссылки и ссылки, выходящие за пределы разрешённого Source, отклоняются с диагностикой.
5. **Embedded CUESHEET:** извлекается отдельным platform adapter contract; текущий `AudioMetadataReader` и `AudioTrackMetadata` такого результата не предоставляют.
6. **Layout reconciliation:** после проверки CUE/embedded candidates выбирается активная разметка; только затем Identity Resolver назначает Track сегментам.
7. **No CUE:** whole-file segment создаётся только если нет внешнего/embedded CUE candidate, нет last-known-good CUE layout и AudioFile ранее не был частью подтверждённого CUE layout. Invalid/conflicting/incomplete CUE не разрешает создавать новый whole-file fallback для заявленных AudioFiles и не деактивирует уже существующий last-known-good whole-file/CUE layout.
8. **Atomic apply:** новая разметка сначала полностью разбирается и валидируется; применение сегментов, metadata provenance, preferences и Queue/Playback references выполняется транзакционно.

Storage уже предоставляет generic enumeration, `StorageFileEntry.relativePath` и потоковый `StorageFileReader`. Scanner должен маршрутизировать `.cue` отдельно от AudioFileFilter, а не отбрасывать его как неподдерживаемый аудиоформат.

CUE parse/track errors являются ошибками обработки конкретного ресурса, а не ошибками полноты Storage enumeration. Они сохраняются в diagnostics/error counters, но сами по себе не блокируют reconciliation, если Storage enumeration завершилось с coverage `complete`. При полном coverage Full Scan reconciliates физические Source associations и presence `source_cue_sheets`; обнаруженный, но невалидный CUE остаётся `present`, а его last-known-good layout сохраняется. При partial/failed/cancelled enumeration никакие `not_seen` reconciliation не выполняются.

### 9.1. Целевые публичные контракты

Точные имена уточняются при реализации, но публичная граница должна содержать эквиваленты:

- физическая `AudioFileRegistrationRepository` без Track assignment; request получает `displayName` и `totalSamples`;
- Storage exact sibling lookup contract для Single File Source;
- `TrackAudioFileSegmentRepository` для атомарного создания/замены сегментных связей;
- `CueSheetRepository` для источников, revisions, FILE mappings, TRACK records и активного layout;
- `TrackSegmentPreferenceRepository` вместо preference по AudioFile;
- batch read contract для Track segments, AudioFiles, Location displayName и segment preferences;
- App Core resolver выбранного Track segment и display title;
- App Core playback resource DTO с AudioFile resource и segment boundaries.

Drift/SQLite types остаются внутри Local Database.

## 10. Изменения существующих таблиц

| Таблица v5 | Изменение v6 |
|---|---|
| `audio_files` | удалить `track_id`, прямой FK и UNIQUE(audio_file_id, track_id); добавить nullable `total_samples` |
| `audio_file_locations` | добавить nullable `display_name` |
| `track_metadata` | заменить все `*_source_audio_file_id` на `*_source_segment_id`; добавить origin `cue` для поддерживаемых полей |
| `track_artists` | заменить `source_audio_file_id` на `source_segment_id`; добавить origin `cue` |
| `track_albums` | заменить `source_audio_file_id` на `source_segment_id`; добавить origin `cue` |
| `albums` | добавить title provenance (`user/cue/legacy`) и nullable source CUE revision |
| `album_artists` | добавить origin и nullable source CUE revision; v5 rows мигрируют как protected `legacy` |
| `track_audio_file_preferences` | заменить на `track_segment_preferences` |
| `playback_state` | заменить `current_audio_file_id` на `current_segment_id` |
| `playback_queue_items` | заменить `preferred_audio_file_id` на `preferred_segment_id` |
| `audio_file_usage_stats` | оставить физической агрегированной статистикой AudioFile; не превращать её в Track history |
| `playlist_items`, `track_tags`, `track_redirects` | оставить на Track ID без изменений |
| `source_audio_files` | сохранить физическую Source–AudioFile association; Track assignment из неё не выводить |

Предлагаемые новые таблицы:

1. `track_audio_file_segments`;
2. `cue_sheets`;
3. `cue_sheet_revisions`;
4. `source_cue_sheets`;
5. `cue_sheet_file_references`;
6. `source_cue_sheet_file_resolutions`;
7. `cue_sheet_audio_files` (source-scoped distinct membership);
8. `cue_sheet_tracks`;
9. `active_cue_sheet_audio_files` (с membership_id; Source association выводится из membership).

Итого девять новых таблиц, включая `source_cue_sheet_file_resolutions`. `cue_sheet_audio_files` является distinct membership: source-scoped для external CUE и без Source association для embedded CUESHEET. `track_segment_preferences` заменяет существующую таблицу preferences. При исходных 25 таблицах предварительная цель — 34 таблицы. Финальный count подтверждается по фактическому Drift DDL и миграционному тесту.

## 11. Миграция v5 → v6

Миграция — только перенос уже известных отношений и добавление новых структур. Она **не** запускает CUE parsing, Scanner, Identity Resolver, fingerprinting или playback.

### 11.1. Создание whole-file segments

Для каждой строки v5 `audio_files`, где `track_id IS NOT NULL`, создаётся ровно один whole-file segment:

- прежний Track ID сохраняется;
- прежний AudioFile ID сохраняется;
- обе границы NULL;
- `cue_sheet_track_id = NULL`;
- новый `segment_id` — UUID v4, создаваемый Dart migration code, а не SQLite.

Для AudioFile с `track_id IS NULL` сегмент не создаётся.

Если один Track имел несколько AudioFiles, миграция создаёт для него несколько whole-file segment alternatives. Это сохраняет существующую семантику v5.

### 11.2. Перенос ссылок

До удаления v5 прямой связи нужно построить соответствие `(track_id, audio_file_id) → segment_id`.

Затем перенести:

- Track metadata source references → соответствующий `source_segment_id`;
- Track Artists / Track Albums source references → соответствующий `source_segment_id`;
- Track–AudioFile preference → `track_segment_preferences.segment_id`;
- Playback State current Track/AudioFile pair → current segment;
- Queue preferred Track/AudioFile pair → preferred segment.

Если исходная ссылка в v5 была NULL, она остаётся NULL. Несогласованная пара, невозможная при валидной v5 схеме, должна приводить к отказу миграции, а не к угадыванию.

### 11.3. Остальные данные

- Все Track IDs, AudioFile IDs, Source IDs, Location IDs и остальные существующие IDs сохраняются.
- Все Locations и история перемещений сохраняются.
- Все Source associations, ScanRuns и scan state сохраняются.
- User metadata, Tags, Playlist items, duplicate Playlist positions, Track redirects и Playback settings сохраняются.
- `audio_file_locations.display_name` для всех v5 строк устанавливается в NULL. Запрещено извлекать его из locator/URI или относительного пути.
- Новые CUE tables создаются пустыми. CUE parsing выполняется отдельным сканированием после миграции.

### 11.4. Транзакция и отказ

Миграция должна выполняться как один атомарный переход v5 → v6. При любой ошибке исходная v5 база остаётся пригодной для повторного открытия; частичная v6 схема не должна оставаться доступной приложению.

Изменение таблиц с составными FK требует полного пересмотра порядка создания/переноса/удаления таблиц и триггеров. Нельзя ограничиться добавлением новой таблицы и удалением `audio_files.track_id` без перестройки зависимых таблиц.

## 12. Миграционные и integrity tests

Полный populated v5 fixture реализован в `app/test/drift/app_database/migration_v5_fixture.dart` и используется в migration test. Состав fixture покрывает следующие изменяемые связи:

- один Track с несколькими AudioFiles;
- CUE revision с повторными FILE directives, несколькими unique AudioFiles и Source associations с разной eligibility, включая одинаковые и конфликтующие resolution mappings;
- CUE album metadata, album artists с legacy/user/CUE provenance;
- AudioFile без Track;
- несколько Locations одного AudioFile, включая одну current;
- metadata, указывающая на конкретный AudioFile;
- Track Artists и Track Albums с embedded provenance;
- пользовательские metadata без source AudioFile;
- preference на AudioFile;
- Playback State с Track/AudioFile и без AudioFile;
- Queue с повторяющимися Track, разными preferred AudioFiles и стабильными позициями;
- per-Source FILE resolution rows: resolved, missing, outside_source, ambiguous; source-scoped membership и active source mapping;
- Tags, Playlist items и позиции;
- Track redirects;
- Source associations, ScanRuns и checkpoint state;
- artwork assets и references.

Migration test проверяет успешный атомарный перенос populated v5 fixture и rollback при искусственной ошибке. Проверки после миграции включают:

1. Все прежние Track/AudioFile/Location IDs сохранены.
2. Каждая назначенная в v5 пара Track–AudioFile получила ровно один whole-file segment.
3. Неназначенные AudioFiles остались без сегментов.
4. Все metadata/preferences/Playback/Queue ссылки указывают на соответствующие segments.
5. Пользовательские данные, Playlist positions, duplicate queue entries, redirects и artwork не потеряны.
6. Нельзя создать segment с чужим Track/AudioFile/CUE track.
7. Нельзя создать пересекающиеся активные сегменты одного AudioFile.
8. Нельзя одновременно иметь whole-file и CUE segments одного AudioFile.
9. Для одного AudioFile нельзя активировать две конфликтующие CUE layouts; active mapping должен соответствовать last_applied_revision_id.
10. CUE replacement transaction rollback сохраняет предыдущую активную разметку.
11. CUE removal не удаляет Track, Tags, Playlist items и user metadata.
12. `PRAGMA foreign_key_check` возвращает пустой результат.
13. `PRAGMA integrity_check` возвращает `ok`.
14. Все UNIQUE, partial UNIQUE, CHECK и trigger invariants проверяются прямыми SQL попытками.
15. Существующие migration tests v1 → v5 продолжают проходить; populated v5 → v6 migration test проверяет сохранность данных, FK/integrity и rollback.

Снимки Drift v1–v5 остаются неизменными. После реализации создаётся новый `drift_schema_v6.json` и generated v6 schema test helper.

## 13. Зависимые изменения кода после утверждения схемы

Schema v6 нельзя реализовать отдельно от зависимых контрактов. Объём последующих изменений:

- `AppDatabase`: schemaVersion 6 и шаг from5To6.
- Drift schema, generated code и v6 schema snapshot.
- DAOs/repositories: убрать прямые Track assignments из AudioFiles; добавить segment/CUE repositories.
- AudioFile registration: физическая регистрация без Track ID, с Location displayName.
- Track metadata, artists, albums: segment provenance и cue origin.
- Media Library domain/API: Track содержит доступные segment alternatives; AudioFile остаётся физической сущностью.
- Scanner: отдельная обработка CUE и отложенное назначение Track до layout reconciliation.
- CUE parser: pure Dart parser и platform-neutral parsed snapshot.
- Windows/Android adapters: embedded CUESHEET extraction и доступ к внешним CUE через Storage.
- App Core: Track → preferred segment → AudioFile/Location → Storage access → playback resource.
- Playback/Queue: segment-aware selected resource, state и queue target; Playback Core остаётся независимым.
- Track Display Title resolver: user > cue > embedded > filename; batch reads, no live Storage checks.
- Search/Title sort: та же fallback policy до пагинации.
- Scanner diagnostics: CUE parse, unresolved FILE, unsupported track, conflict, activation/rollback и source reconciliation.

Текущая реализация `TrackPlaybackCoordinator` является v5 AudioFile-based flow и должна быть адаптирована к segment selection. Это не требует переписывать Playback Core или связывать его с Database.

## 14. Порядок работ

1. **Выполнено:** технический review основных DDL/invariants и фиксация продуктовых решений в `SCHEMA_V6_FINAL_DECISIONS.md`; target DDL остаётся review candidate до оставшегося acceptance/release gate.
2. **Выполнено:** синхронизация CUE ADR, Track Display Title ADR, Database schema и Media Library specification на уровне v6 product/schema semantics.
3. **Выполнено:** populated v5 migration fixture и тесты целевых SQL/SQLite ограничений.
4. **Выполнено как изолированная реализация:** v6 Drift target schema и migration utility v5 → v6; штатная AppDatabase migration wiring не выполнялась.
5. Обновление Database contracts и DAOs под сегментную модель.
6. Разделение физической AudioFile registration и Track/segment assignment.
7. CUE source discovery, parser, FILE resolution, embedded CUESHEET extraction и atomic layout reconciliation.
8. Segment-aware metadata provenance, preferences, Queue и Playback resource resolution.
9. Общий Track Display Title resolver, search и sort.
10. Полные migration, integration, performance и Windows runtime checks.

До завершения пунктов 1–4 нельзя начинать отдельную миграцию только ради `display_name` или менять физическую Schema v5.

## 15. Закрытие обязательных пунктов review

Все 13 архитектурных вопросов разрешены документом `SCHEMA_V6_FINAL_DECISIONS.md` и синхронизирующими ADR. Они больше не являются открытыми продуктовыми/архитектурными вопросами.

**Уже реализовано и покрыто тестами:**
- составные FK/UNIQUE/CHECK/triggers для согласованности active revision, active layout map и active segments;
- SQL acceptance suite (36 checks) и SQLite validation (19 checks), включая multi-file activation/rollback guards;
- populated v5 fixture и migration v5 → v6 success/rollback tests;
- синхронизация Drift source с target DDL и SQL/Dart trigger parity;
- target schema count: 34 tables, 45 indexes, 59 triggers.

**Остаётся до production/release transition:**
- завершить оставшийся содержательный review target DDL и согласовать его утверждение;
- проверить точные sample boundaries/EOF и CUE behavior в прикладном runtime;
- реализовать CUE parser/ingestion, FILE resolution runtime и segment-aware Media Library/Playback;
- отдельно спроектировать и протестировать штатную AppDatabase v5 → v6 open/upgrade integration, performance и rollback на Windows runtime.

Изолированная migration utility не считается production migration wiring. До отдельного решения `AppDatabase.schemaVersion` остаётся 5 и пользовательские базы не переводятся на v6.

## 16. Что не входит в Schema v6

- Алгоритм акустической идентификации Track и автоматический Merge.
- Fingerprinting как первичный идентификатор.
- Composite Track из нескольких несмежных сегментов.
- Альбомная последовательность воспроизведения с gap/pregap semantics.
- Новый audio engine или переписывание Playback Core.
- Android SAF implementation как часть самой миграции.
- Artwork cache policy и расширенная listening history.
- Любая привязка backend к текущим Flutter screens.

Schema v6 только создаёт корректную основу для этих будущих задач, не реализуя их автоматически.


## 14. Source-specific FILE resolution — обязательное уточнение

Применяется `docs/DECISIONS/SCHEMA_V6_SOURCE_RESOLUTION_MODEL.md`. Этот документ имеет приоритет над прежними формулировками разделов 4.2 и 4.4–4.8, если они предполагают глобальный `audio_file_id` в FILE directive или revision-global AudioFile membership. FILE declaration, per-Source resolution, distinct membership и active mapping являются разными уровнями данных. Неполная Source association не блокирует eligible association, если её overlapping resolved FILE evidence совпадает; любое расхождение AudioFile ID между associations, evaluated для одной revision, создаёт conflict.


## 15. CUE v1 parser support boundary

Для активации все TRACK entries должны быть playable AUDIO tracks. Data tracks/mixed-mode layouts, unsupported FILE formats и одна композиция, разбитая на несколько физических FILE resources, получают status unsupported/invalid; raw source и diagnostics сохраняются, но revision не активируется. Для явно заявленных такими CUE AudioFiles не создаётся whole-file или embedded fallback. Подробные правила — в `SCHEMA_V6_SOURCE_RESOLUTION_MODEL.md`.


### 15.1. CUE FILE type compatibility

The v1 parser accepts WAVE (.wav/.flac), AIFF (.aif/.aiff/.aifc), and MP3 (.mp3). BINARY/MOTOROLA are raw disc-image data and unsupported. This CUE-specific allow-list is narrower than AudioFileFilter's standalone playback allow-list; other supported standalone containers are not automatically valid CUE targets. APE is deferred as a CUE target until verified with real fixtures; it remains a supported standalone AudioFile. Type/extension mismatch makes the revision unsupported and leaves the existing layout unchanged.


### 15.2. Album metadata projection boundary

cue_sheet_revisions.album_metadata_json preserves the full parsed album-level metadata snapshot. In v1 only CUE album TITLE and PERFORMER are projected into canonical albums.title and album_artists. Other CUE album-level values remain in the revision snapshot and are not written into canonical Album columns without field-level provenance. Existing user/legacy release_year, release_date, album_type, edition, label and catalog_number values are not overwritten.


## Schema v6 review addendum — 13.12.2026

For v6 product semantics, `SCHEMA_V6_FINAL_DECISIONS.md` is authoritative and the earlier CUE ADR is historical/superseded where it conflicts. An unsupported external CUE retains raw bytes and can be retried only after explicit user selection of a supported decoder; no locale-dependent guessing. Supported initial explicit decoder IDs are `windows_1251`, `utf16le_bom`, and `utf16be_bom`, subject to parser fixtures. If sample_rate is unavailable, the physical AudioFile remains visible through Source diagnostics with `sample_rate_unavailable`; no false whole-file or playable CUE Track is created. SQLite additionally prevents direct deletion of active CUE mapping, active CUE segment, and Track with active CUE segment. The current target has 34 tables, 45 indexes and 59 triggers. SQL acceptance (36 checks), SQLite validation (19 checks), populated v5 fixture validation, Drift source/DDL synchronization and SQL/Dart trigger parity are covered by the current branch tests. A standalone populated v5→v6 migration utility and success/rollback tests now exist. This does not make v6 the production schema: AppDatabase still uses schemaVersion 5 and the utility is not wired into the normal database open/upgrade lifecycle. The target remains a review candidate pending the broader v6 contract/runtime review.

# Schema v6 — результаты технического review и обязательные исправления

- **Дата:** 13.12.2026
- **Текущая интегрированная ветка:** `main` (review work originated in `fix/scan-progress-running-only`)
- **Статус на 13.12.2026:** target DDL (34 tables, 45 indexes, 59 triggers), SQL acceptance (36 checks), SQLite validation (19 checks), populated v5 fixture, Drift source/DDL synchronization и SQL/Dart trigger parity реализованы и покрыты тестами. Отдельная migration utility v5 → v6 и success/rollback tests также реализованы. DDL остаётся review candidate; production AppDatabase всё ещё schemaVersion 5, migration utility не подключена к штатному open/upgrade flow.
- **Авторитетный продуктовый источник:** `SCHEMA_V6_FINAL_DECISIONS.md`
- **Целевой проект схемы:** `DATABASE_SCHEMA_V6_DESIGN.md`

## Краткий вывод

Предыдущая отметка о закрытии всех вопросов была преждевременной. Продуктовые сценарии согласованы, но проект v6 содержал противоречия и пропущенные инварианты. Исправления B1–B9 отражены в `SCHEMA_V6_TARGET_SCHEMA.sql` и `SCHEMA_V6_SQL_TRIGGERS.sql`; SQL acceptance, SQLite validation, populated v5 fixture и SQL/Dart trigger parity теперь покрыты тестами. Отдельная migration utility v5 → v6 и success/rollback tests реализованы. DDL остаётся review candidate до завершения оставшегося review/acceptance gate; production wiring миграции не выполнен. Ниже зафиксированы решения и история review.

## Блокирующие исправления проекта

### B1. Временная модель — исходные координаты и точная длительность

Проблема: проект одновременно говорит о внешних CD frames и embedded sample offsets, но `cue_sheet_tracks` содержит только поля `index00_frame/index01_frame/pregap_frames/postgap_frames`. Кроме того, в `audio_files` нет точного количества samples.

Решение:
- добавить nullable `audio_files.total_samples INTEGER CHECK(total_samples IS NULL OR total_samples >= 0)`;
- в `cue_sheet_revisions` хранить `source_time_unit` со значениями `cd_frames` или `samples`;
- заменить frame-only поля CUE Track на `index_positions_json` со всеми INDEX entries (номер и целое исходное значение), а PREGAP/POSTGAP хранить целыми значениями в той же source unit;
- сохранять нормализованные playback boundaries в `track_audio_file_segments.start_sample/end_sample`;
- для внешнего CUE конвертировать frame в sample по точной рациональной формуле с округлением к ближайшему sample, ties вверх: `round_half_up(frame * sample_rate / 75)`. Исходное значение не перезаписывать;
- если sample_rate отсутствует, external layout нельзя активировать. Если total_samples неизвестен, только последний segment может иметь `end_sample = NULL`.

### B2. Raw source revision отсутствует в DDL

Проблема: final decisions требуют сохранять исходные байты, но проект `cue_sheet_revisions` содержит только hash/parser version/diagnostics.

Решение: добавить `raw_content BLOB NOT NULL` и `content_hash`. Для external CUE хранить исходные байты без перекодировки; для embedded — точное извлечённое представление CUESHEET block. Hash вычислять по сохранённому raw_content. Это небольшие структурированные данные, поэтому v1 хранит их в Database, а не в отдельном файлохранилище.

### B3. Состав таблиц и table count

Проблема: revision-global membership не может описать различные результаты FILE resolution в разных Source associations. При этом FILE directives и distinct AudioFile membership остаются разными понятиями.

Решение: сохранить `cue_sheet_audio_files` как distinct AudioFile membership в контексте Source association + revision; добавить девятую новую таблицу `source_cue_sheet_file_resolutions`. Итого девять новых таблиц, включая `track_audio_file_segments`, и предварительно 34 таблицы вместо 25. Подробная модель — `SCHEMA_V6_SOURCE_RESOLUTION_MODEL.md`.

### B4. Active layout integrity

Проблема: active revision, per-Source resolution, distinct membership и active segments могут рассогласоваться.

Решение:
- `cue_sheet_revisions` получает UNIQUE `(cue_sheet_id, revision_id)`;
- `source_cue_sheets` получает UNIQUE `(source_id, cue_sheet_id)`, хранит Storage-provided `cue_relative_path` и `last_resolution_status + last_evaluated_revision_id` как summary последней попытки, не как active revision pointer;
- `cue_sheet_file_references` получает UNIQUE `(revision_id, file_reference_id)`;
- `source_cue_sheet_file_resolutions` имеет PK `(source_id, cue_sheet_id, revision_id, file_reference_id)`, хранит audio_file_id + location_id, composite FK к source_audio_files и audio_file_locations доказывают, что ресурс принадлежит этой Source; deferred FK связывает resolved AudioFile с membership. CHECK согласует status с обоими nullable fields;
- `cue_sheet_audio_files` имеет UUID membership_id PK и distinct membership: external rows имеют source_id, embedded rows имеют source_id NULL и подтверждаются embedded_audio_file_id;
- `active_cue_sheet_audio_files.audio_file_id` — PK; mapping содержит membership_id, cue_sheet_id и revision_id, а Source association определяется через membership row; embedded membership имеет source_id NULL, external membership требует конкретный source_id;
- mapping/trigger при активации проверяет eligible resolution rows именно для выбранной revision, совпадение active pointer и полное покрытие membership; последующие неудачные попытки не инвалидируют last-known-good mapping;
- trigger на segment проверяет external цепочку `cue_sheet_track → FILE directive → source-specific resolved AudioFile → active mapping`, либо embedded chain `cue_sheet_track → embedded cue_sheet → embedded AudioFile → active mapping`;
- `track_audio_file_segments.cue_sheet_track_id` имеет UNIQUE: один immutable CUE TRACK entry создаёт не более одного Segment row; новая CUE revision получает новые cue_sheet_track_id, а старые Segment rows остаются historical/inactive. Triggers запрещают пересечения sample intervals и сосуществование whole-file/CUE segments.

Активация: в одной транзакции записать immutable revision/FILE declarations, per-Source resolutions и membership; выполнить preflight конфликтов; деактивировать прежние CUE segments и whole-file segments для затронутых AudioFiles; удалить прежние active mapping rows; вставить новый полный active mapping; вставить полный набор новых inactive Segment rows; переключить last_applied_revision_id (trigger проверяет полный layout и coverage); активировать новые segments; обновить revision statuses и выполнить integrity assertions до commit. Порядок обязателен: новый inactive CUE segment требует mapping своей revision, а старый active mapping нельзя удалить, пока связанные segments активны. Любая ошибка — rollback, прежнее состояние восстанавливается. Порядок обязателен: active mapping нельзя удалить, пока связанные segments активны; active CUE segment нельзя удалить до деактивации. Любая ошибка — rollback, прежнее состояние восстанавливается. Для AudioFiles, полностью исключённых новой revision, active mapping удаляется. Любая ошибка — rollback, прежнее состояние восстанавливается. Полные схемы и тесты — `SCHEMA_V6_SOURCE_RESOLUTION_MODEL.md`.

### B5. Album-level CUE metadata не имеет модели provenance

Проблема: draft говорит, что album metadata хранится на revision, но не определяет её связь с `albums`; `album_artists` в v5 вообще не имеет origin/source fields. Значит CUE album TITLE/PERFORMER нельзя безопасно применить и затем обновить без риска затереть пользовательские данные.

Решение:
- `cue_sheets` получает nullable `album_id`, создаваемый при первом успешном применении и стабильный для следующих revisions этого CUE source; смена Album identity требует отдельного явного source-replacement operation;
- `cue_sheet_revisions` хранит полный parsed album-level metadata snapshot в `album_metadata_json` плюс raw_content;
- `albums.title` получает provenance `title_origin` и nullable `title_source_cue_revision_id`; user title имеет приоритет;
- `album_artists` получает `origin` и nullable `source_cue_revision_id`; CUE-origin rows обновляются атомарно при новой revision, user/legacy rows не перезаписываются;
- при миграции v5 существующие album artist rows получают защищённый legacy origin, поскольку v5 не хранит их происхождение;
- автоматическое объединение разных Album IDs по совпадению названия не выполняется.

### B6. Source-specific CUE eligibility and FILE resolution

Проблема: один внешний CUE source может присутствовать в нескольких Music Sources, но доступность всех FILE references зависит от конкретной association. Одно поле `audio_file_id` в `cue_sheet_file_references` не может представлять эти результаты и смешивает декларацию CUE с физическим разрешением.

Решение зафиксировано в `SCHEMA_V6_SOURCE_RESOLUTION_MODEL.md`:
- `cue_sheet_file_references` хранит только исходную FILE directive;
- новая таблица `source_cue_sheet_file_resolutions` хранит результат каждой directive для `source_id + cue_sheet_id + revision_id`, включая точный `location_id` в Source;
- `cue_sheet_audio_files` хранит distinct AudioFile membership в контексте Source association + revision;
- `active_cue_sheet_audio_files` ссылается на выбранную membership_id; Source association определяется через membership, а embedded membership имеет source_id NULL;
- TRACK entry не хранит глобальный `audio_file_id`; для external CUE Database trigger проверяет TRACK → FILE directive → per-Source resolution → active mapping → segment; для embedded CUESHEET FILE directive и Source association отсутствуют, AudioFile определяется из embedded cue_sheet;
- external layout активируется только из association, где все FILE resources однозначно разрешены и входят в Source; embedded layout активируется для единственного embedded AudioFile без Source association;
- неполная Single File association не отменяет eligible Folder Source;
- если две eligible associations разрешают хотя бы одну FILE directive в разные AudioFile IDs, возникает conflict, без автоматического выбора;
- если mappings совпадают, сохраняется прежняя eligible association, иначе выбирается детерминированно по `source_id`;
- отсутствие CUE в одной Source меняет только её presence; глобальная source identity и last-known-good layout сохраняются.

### B7. Scanner error count не должен блокировать физическую reconciliation

Проблема: final decisions говорят, что CUE parse errors не меняют Storage enumeration coverage, но draft утверждает, что эти ошибки увеличивают общий ScanRun error count и тем самым блокируют Full Scan reconciliation. Это противоречит уже принятой Scanner policy: per-file processing errors не блокируют reconciliation при полном enumeration coverage.

Решение:
- отделить `enumerationCoverageComplete` от processing errors;
- при полном Storage enumeration Full Scan может reconciliate `source_audio_files` и presence `source_cue_sheets`, даже если отдельный CUE не удалось разобрать;
- обнаруженный, но невалидный CUE остаётся `present`, его last-known-good layout не меняется;
- если enumeration неполно/failed/cancelled, никаких `not_seen` reconciliation;
- ScanRun сохраняет error diagnostics; completed-with-errors допустим при полном coverage. Ошибки обработки не должны превращаться в ошибку физического обнаружения.

### B8. Детерминированное сохранение Track ID между CUE revisions

Проблема: проект обещает сохранять Track ID при однозначном совпадении, но не определяет критерии, поэтому реализация может случайно использовать track number/title.

Решение для v1:
1. В пределах того же `cue_sheet_id` сопоставлять уникальную пару по тому же AudioFile ID и точному нормализованному INDEX 01 sample position.
2. Если такой пары нет, допускается одинаковый валидный ISRC только если он уникален в обеих revisions того же cue_sheet_id, обе записи AUDIO, и обе FILE mappings однозначно разрешены в eligible Source associations. Normalize ISRC как trim + uppercase, require 12 alphanumeric characters. AudioFile IDs могут различаться; unresolved/ambiguous/malformed/duplicate ISRC не используется.
3. Track number, title, performer и filename сами по себе не являются идентификаторами.
4. Любое many-to-one/one-to-many или неоднозначное соответствие не переносит Track ID/user data: создаётся новый Track, старый остаётся unavailable.
5. Все сопоставления выполняются до транзакции activation; затем применяется атомарно.

### B9. Удалённый из CUE Track должен оставаться узнаваемым

Проблема: решение оставить Track в общей Library как unavailable конфликтует с правилом очищать CUE-origin metadata, если после деактивации segment не осталось. Без title такой Track превратится в «Без названия».

Решение:
- при намеренном исключении Track из новой корректной revision сохранять последнюю эффективную metadata snapshot и provenance на исторический segment;
- для Track без active segments разрешить отображать last-known CUE/embedded metadata из последнего исторического segment; это presentation для unavailable record, не членство в активном альбоме;
- CUE-derived `track_albums` остаётся исторической связью, но текущая album track-list query включает только связи, provenance segment которых active; user-created album links продолжают действовать;
- при однозначном возвращении Track пересчитать effective metadata из нового active segment; user values всегда выше.

## Обязательные изменения кода после утверждения DDL

1. Удалить `trackId/createTrack` из v6 `AudioFileRegistrationRequest`; физическая регистрация не создаёт Track.
2. Разделить Scanner physical registration и последующее CUE/layout/Track assignment; сохранить независимые checkpoints.
3. Добавить `Storage` exact sibling lookup для adjacent CUE в Single File Source. Не перечислять родительскую папку.
4. Расширить AudioFile technical snapshot передачей `total_samples`.
5. Перевести все DAO/query/contracts с `audio_files.track_id` на segments: AudioFilesDao, Track metadata/artists/albums, preferences, playback state, queue, Track list/search/sort, Media Library resolver.
6. Добавить CUE discovery/parser/extractor/resolution/reconciliation после готовности migration/schema.
7. Обновить Windows playback adapter для `[start_sample,end_sample)` и проверить реальные границы на Windows. Playback Core не переписывать.

## Оставшийся acceptance gate до production approval и runtime wiring

- [x] Исправлен единый DDL draft по B1–B9.
- [x] Для всех десяти новых target tables и всех затронутых существующих table groups перечислены точные columns, PK, UNIQUE, CHECK, FK, indexes и triggers (10 новых таблиц; net increase — 9, поскольку одна v5 table заменена).
- [x] Подготовлены и расширены SQL acceptance/SQLite tests на чужие Track/AudioFile/CUE references, active revision mismatch, duplicate/overlap segments, whole-file vs CUE, incomplete multi-file activation, replacement rollback, same-Source A→B→A и cross-Source supersession.
- [x] Подготовлен и проверен полный v5 migration fixture: все 25 таблиц содержат данные, включая album metadata/artist rows, preferences, playback, queue, redirects, playlists, tags, locations и scan state.
- [x] Изолированная migration utility v5 → v6 атомарна; migration test проверяет `foreign_key_check`, `integrity_check`, `user_version`, восстановление `foreign_keys` и rollback при искусственной ошибке.
- [x] Обновлены Drift schema snapshot и generated/source schema synchronization tests; runtime AppDatabase намеренно остаётся на v5.

До прохождения оставшегося review gate target DDL не считается окончательно утверждённым для production. Изолированная migration utility уже реализована и протестирована на fixture; не подключать её к AppDatabase и не менять schemaVersion до отдельного утверждения runtime transition.


## Дополнительные результаты review 13.12.2026

- CUE ADR помечен superseded для v6 product/schema semantics; FINAL_DECISIONS — единственный authoritative product source. Старый ADR gate для Identity Resolver снят.
- Для unsupported external CUE определён явный user-driven decoder retry из сохранённых raw bytes; locale-dependent guessing запрещён. Конкретный decoder allow-list и fixtures обязательны до parser release.
- Неизвестный sample_rate не создаёт ложные whole-file Track или playable CUE Track. AudioFile остаётся видимым в Source diagnostics; revision получает reason code `sample_rate_unavailable` и может быть повторно обработана после успешной инспекции.
- Добавлены SQLite guards против прямого удаления active mapping, active CUE segment и Track с active CUE segment. Валидатор расширен проверками этих запретов и whole-file/CUE coexistence.
- SQL acceptance и SQLite validation теперь выполнены на актуальном trigger set; migration fixture создан и отдельно проверен как FK-valid. Эти проверки сами по себе не заменяли migration test; отдельный populated v5 → v6 migration test теперь добавлен и выполняет успешный и rollback сценарии.



## Дополнительный trigger audit и remediation — 13.12.2026

Повторный аудит trigger definitions, первоначально выполненный в `fix/scan-progress-running-only` до интеграции в `main`, выявил пропущенные инварианты:

- resolved FILE resolution защищала от смены status и audio_file_id, но не от переназначения составного ключа (source_id, cue_sheet_id, revision_id, file_reference_id);
- выбранная revision могла получить статус, отличный от active/active_with_errors, после установки last_applied_revision_id;
- активация допускала revision со статусом superseded;
- track_audio_file_segments.track_id не входил в immutable identity guard;
- pending (ещё не active) сегменты не проверялись на взаимное пересечение перед переключением active revision;
- Source-only ограничения для external CUE проверялись при INSERT, но не при UPDATE cue_sheet_id.

Исправления внесены в `SCHEMA_V6_SQL_TRIGGERS.sql`:
- добавлен immutable guard для ключа source_cue_sheets; UPDATE guard source_cue_sheet_file_resolutions не позволяет перенести unresolved association на embedded CUE;
- расширена immutable-проверка resolved FILE identity без запрета изменения location_id при перемещении того же AudioFile;
- защита статуса выбранной revision объединена с существующим status trigger, чтобы исключить зависимость от неопределённого порядка нескольких BEFORE triggers; superseded исключён из допустимых статусов активации; INSERT новых revisions со статусами active/active_with_errors/superseded запрещён;
- track_id включён в immutable segment identity;
- добавлена проверка пересечений полного pending segment set до переключения revision.

В `app/tool/schema_v6_sql_acceptance.dart` добавлены отрицательные сценарии для переназначения Source-CUE association и resolved FILE evidence, изменения Track identity сегмента, некорректного начального статуса revision и пересечения pending intervals. Fixture пересечений обновлён так, чтобы проверять именно новую активационную проверку.

**Статус после правок:** 59 trigger definitions. SQL acceptance и SQLite validation проходят; актуальные сценарии включают same-Source A→B→A и cross-Source supersession. SQLite validation — 19 checks. Отдельная migration utility и тесты успешного переноса/rollback реализованы; полный `flutter test` на commit `54d68f0` прошёл 827/827. Это подтверждает изолированный миграционный контур, но не production migration wiring и не утверждение target DDL.

## SQL acceptance suite — added 13.12.2026

A separate executable suite has been added at `app/tool/schema_v6_sql_acceptance.dart`. It runs against a fresh in-memory SQLite database loaded from the exact target DDL and trigger SQL. It does not open or modify the user's application database.

Initial scenarios included:
- resolved FILE evidence cannot be downgraded, remapped or deleted;
- immutable CUE revision raw snapshot, FILE declarations and TRACK declarations;
- active sample_rate/total_samples changes require revalidation;
- overlapping active intervals and segments beyond known EOF are rejected;
- multi-file activation is rejected both when a FILE reference is unresolved and when a resolved AudioFile membership lacks active mapping;
- failed layout activation due to incomplete pending segment coverage rolls back to the previous revision pointer, active mapping and active segment.

Run from `app`:
```powershell
dart run tool/schema_v6_sql_acceptance.dart
```

The suite has been executed on the current branch: all 36 checks passed. It does not replace remaining source-conflict/replacement-policy coverage or production runtime integration. A separate populated v5 → v6 migration utility and success/rollback tests now exist.

## Дополнительный аудит синхронизации и миграционного контура — 13.12.2026

### Dart trigger definitions

- `app/lib/core/database/schema_v6_triggers.dart` пересобран непосредственно из `SCHEMA_V6_SQL_TRIGGERS.sql`.
- Сверка на GitHub после обновления: SQL — 59 definitions, Dart — 59; определения совпадают после нормализации пробелов, дублирующихся имён и лишних Dart definitions нет.
- Добавлен `app/test/drift/app_database/schema_v6_triggers_sync_test.dart`. Тест проверяет количество, уникальность имён, точное соответствие SQL/Dart и наличие ранее пропущенных guards.
- **Локальный запуск нового Dart-теста ещё не подтверждён.** Не считать его пройденным до запуска на локальной ветке.

### Исходные данные и карта v5 → v6

- Проверены все 25 таблиц v5: fixture вставляет данные во все 25; отдельный тест проверяет, что каждая таблица непуста и `foreign_key_check`/`integrity_check` чистые.
- Целевой DDL содержит 34 таблицы. Девять новых таблиц пусты при миграции legacy v5; существующие пользовательские данные не должны порождать фиктивные CUE revisions.
- Для fixture ожидаются три whole-file segments: `(T-A, AF-A1)`, `(T-A, AF-A2)`, `(T-B, AF-B1)`. `AF-ORPHAN` остаётся физическим AudioFile без Segment; `T-C` и `T-OLD` остаются Tracks без Segment. Track IDs и redirect сохраняются.
- Единый временный mapping `(track_id, audio_file_id) -> segment_id` должен использоваться для переноса пяти metadata provenance fields, `track_artists`, `track_albums`, preferences, playback selection и queue preferred AudioFile. Любая ненулевая старая ссылка без mapping должна останавливать миграцию исключением.
- Legacy `audio_files.track_id` удаляется; `total_samples` и `audio_file_locations.display_name` остаются NULL. Старые Albums получают `title_origin='legacy'`; старые AlbumArtists — `origin='legacy'`; все CUE tables остаются пустыми.
- Эти ожидания проверяются в `app/test/drift/app_database/schema_v5_to_v6_migration_test.dart`: успешный перенос заполненной fixture и отдельный injected-failure rollback test.

### Transaction and foreign-key requirements

SQLite не позволяет менять `PRAGMA foreign_keys` внутри активной транзакции. Поэтому helper отключает FK enforcement до начала транзакции, выполняет весь перенос и integrity validation в одной транзакции, а затем восстанавливает FK в `finally`. Проверки `foreign_key_check`, `integrity_check`, `user_version` и количества target entities должны завершаться исключением при нарушении, а не зависеть от debug-only assert.

Ранее рассматривавшийся вариант с `Migrator.runMigrationSteps` был проектным вариантом интеграции Drift migration lifecycle. Текущая standalone utility использует собственную транзакционную функцию `migrateV5DatabaseToV6`; она не является штатным шагом `AppDatabase.migration`. `AppDatabase.schemaVersion` остаётся 5.
### Drift source schema ↔ approved target DDL

- Добавлен `app/test/drift/app_database/schema_v6_source_sync_test.dart`.
- Тест сравнивает каждое `CREATE TABLE` и `CREATE INDEX` между `app/lib/core/database/schema_v6.drift` и `docs/DECISIONS/SCHEMA_V6_TARGET_SCHEMA.sql`, включая полные определения, а не только имена.
- Повторная проверка текущего GitHub содержимого: 34/34 таблиц и 45/45 индексов совпадают точно после нормализации whitespace; лишних и отсутствующих деклараций нет.
- `drift_schema_v6.json` содержит 79 сущностей: 34 таблицы + 45 индексов. Этот snapshot уже создан, но `GeneratedHelper` и runtime `AppDatabase` пока остаются на v5.
- Полный `flutter test` на commit `54d68f0` прошёл 827/827, включая source-sync test. Runtime schemaVersion остаётся 5.
### v5 runtime source and migration implementation audit

- `app/lib/core/database/schema.drift` is the schema included by the current `AppDatabase` (`schemaVersion == 5`). Its header incorrectly said version 2; corrected to version 5.
- Added a guard to `schema_v6_source_sync_test.dart`: current runtime source must declare version 5 and contain 25 tables + 33 indexes. The same test also checks the v6 source against the approved target DDL.
- The existing populated v5 fixture already covers multiple AudioFiles for one Track, a Track without an AudioFile, an unassigned AudioFile, historical/current/shared Locations, all Source presence states, all five metadata provenance fields, embedded and user provenance, duplicate Playlist/Queue entries, nullable preferred AudioFile, redirects, and non-default playback state.
- Drift is pinned to 2.35.4. Its `TableMigration` API copies old rows into the target table, supports per-column SQL transformations, and removes old columns absent from the target definition. `newColumns` is specifically for columns absent in the old table. Therefore all dependent tables referencing `(audio_file_id, track_id)` must be migrated before removing `audio_files.track_id`.
- `Migrator.createAllTables()` creates missing target tables; `createAll()` additionally creates indexes and other schema entities. New v6 tables can be created before data conversion; indexes should be finalized after the table rebuilds.
- Transaction boundary: SQLite `PRAGMA foreign_keys` cannot be changed inside a transaction. The migration must disable FK enforcement before opening the transaction, execute all version steps + v5→v6 conversion + validation within one transaction, then re-enable FK enforcement in a `finally` path. `PRAGMA foreign_key_check` and `PRAGMA integrity_check` must throw on failure, not rely only on debug assertions.
- A standalone v5→v6 migration implementation is present in `app/lib/core/database/schema_v5_to_v6_migration.dart`; it accepts an open v5 `GeneratedDatabase` and an isolated `SchemaV6Database` target. It creates target entities, rebuilds dependent tables, maps legacy `(track_id, audio_file_id)` pairs to whole-file segments, migrates provenance/preferences/playback/queue references, installs 59 triggers and validates FK/integrity/counts.
- `app/test/drift/app_database/schema_v5_to_v6_migration_test.dart` verifies a populated fixture migrates atomically without data loss and that an injected failure rolls back schema/data/version while restoring `foreign_keys`.
- The utility is not called by `AppDatabase.migration`; `AppDatabase.schemaVersion` remains 5 and runtime v6 is not enabled. The full test suite on commit `54d68f0` passed 827/827, including this migration test and the schema synchronization tests.
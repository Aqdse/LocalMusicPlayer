# Schema v6 — окончательные архитектурные решения

- **Проект:** Local Music Player (LMP)
- **Дата:** 13.12.2026
- **Статус на 13.12.2026:** продуктовые и основные архитектурные решения согласованы; target DDL (34 tables, 45 indexes, 59 triggers) остаётся review candidate. SQL acceptance (36 checks), SQLite validation (19 checks), populated v5 fixture validation, Drift source synchronization и SQL/Dart trigger parity покрыты тестами текущей ветки. Отдельная migration utility v5 → v6 и success/rollback tests реализованы и входят в полный набор тестов. Production AppDatabase по-прежнему schemaVersion 5; utility не подключена к штатному open/upgrade flow.
- **Текущая интегрированная ветка:** `main` (документ и реализация перенесены из `fix/scan-progress-running-only`)
- **Основа:** Schema v5 и `DATABASE_SCHEMA_V6_DESIGN.md`

Этот документ фиксирует решения, закрывающие обязательные вопросы review Schema v6. При расхождении старых Draft-документов с этим документом приоритет имеет этот документ. Перед началом реализации зависимые ADR и спецификации должны быть синхронизированы с ним.

## 1. Модель Track — AudioFile

1. `Track` — логическая музыкальная композиция.
2. `AudioFile` — физический аудиофайл.
3. `TrackAudioFileSegment` — воспроизводимый участок конкретного AudioFile, связанный с одним Track.
4. Один AudioFile может содержать много Track segments; один Track может иметь несколько альтернативных сегментов.
5. В v6 прямое поле `audio_files.track_id` удаляется. Все зависимости Track–AudioFile, включая metadata provenance, preferences, playback state и queue, переводятся на segment identity.
6. Обычный AudioFile без применимой CUE-разметки получает один whole-file segment.
7. Composite Track, склеенный из нескольких несмежных участков, не входит в v1.

### 1.1. Идентификаторы и жизненный цикл

- Track ID не является номером CUE track, FILE reference, временным диапазоном или именем файла.
- Track ID сохраняется при изменении CUE, если старую и новую композицию можно сопоставить однозначно.
- Неоднозначное соответствие не приводит к автоматическому Merge, переносу пользовательских данных или переиспользованию Track ID.
- Сегменты, исключённые новой корректной CUE revision, становятся историческими/inactive. Сам Track и его пользовательские данные не удаляются.
- Если у Track не осталось активных сегментов, он остаётся в общей Library как недоступная логическая запись. Не использовать глобальный `record_status = archived` только из-за отсутствия активного сегмента: archived остаётся отдельным состоянием пользовательского/системного архивирования.
- Если Track имеет другой активный альтернативный сегмент, он остаётся доступным через этот вариант.

## 2. Точная временная модель

Внешний CUE и embedded FLAC CUESHEET имеют разные исходные единицы времени. Их нельзя сводить к единственному полю CD frames.

### 2.1. Исходные значения

- Внешний CUE: сохранять исходные целые CD frames (75 frames/second) для INDEX/PREGAP/POSTGAP.
- Embedded FLAC CUESHEET: сохранять исходные целые sample offsets.
- INDEX 00 и INDEX 01 сохраняются отдельно.
- Остальные INDEX также сохраняются как исходные индексные записи, а не отбрасываются.
- Исходные байты внешнего CUE и точное извлечённое представление embedded CUESHEET сохраняются в revision snapshot вместе с SHA-256 и parser version. Это позволяет повторно разобрать источник после удаления или изменения исходного файла.
- Неизвестные REM/directive/FLAGS сохраняются в raw/structured extension data; неподдерживаемые директивы диагностируются, а не теряются молча.

### 2.2. Нормализованные границы

Для воспроизведения и проверки диапазонов используются целые sample offsets AudioFile:

- `start_sample` — включительная граница;
- `end_sample` — исключительная граница;
- интервал сегмента — `[start_sample, end_sample)`;
- Final boundary for external CUE — exact AudioFile total_samples when known; otherwise NULL. For embedded FLAC CUESHEET, the explicit lead-out sample offset is the final logical boundary; if AudioFile total_samples is known, lead-out must not exceed it. Samples after embedded lead-out remain unassigned.
- для whole-file segment используется отдельная однозначная семантика (оба нормализованных значения NULL и отсутствие cue_track reference);
- частичный segment обязан иметь вычислимый start_sample; end_sample может быть NULL только при неизвестной длительности последнего сегмента.

Для внешнего CUE исходные CD frames сохраняются независимо от нормализованных sample offsets. Конвертация выполняется с учётом sample_rate AudioFile. Если sample rate/длительность неизвестны и границы нельзя надёжно нормализовать, revision остаётся pending/invalid для активации; нельзя угадывать и нельзя подменять CUE layout whole-file segment.

AudioFile technical snapshot должен хранить точную длительность в samples, когда её предоставляет extractor. `duration_ms` остаётся удобным отображаемым/поисковым значением, но не источником точной EOF-границы.

### 2.3. INDEX и pregap

- Индивидуальное воспроизведение композиции начинается с INDEX 01.
- INDEX 00 — начало pregap перед INDEX 01 и сохраняется отдельно.
- Для соседней композиции предыдущий воспроизводимый сегмент заканчивается на INDEX 00 следующей композиции, если он задан; иначе на INDEX 01 следующей композиции.
- PREGAP/POSTGAP сохраняются как сведения исходной разметки; они не создают синтетические аудиоданные или Track.
- Неописанные промежутки не присваиваются автоматически соседним композициям.
- Воспроизводимые интервалы одного AudioFile не должны пересекаться.

## 3. Источники CUE, revisions и активная разметка

### 3.1. Различать source, revision и активный layout

- CUE source — логическая идентичность внешнего CUE-файла или embedded CUESHEET.
- Revision — неизменяемый snapshot конкретного содержимого и результата его разбора.
- Active layout — глобально выбранное отображение AudioFile→CUE revision, хранящееся в `active_cue_sheet_audio_files`; `cue_sheets.last_applied_revision_id` — только последняя revision, успешно применённая данным CUE source, и не заменяет active mapping.
- Presence — факт обнаружения исходного CUE в конкретном Source.
- Эти состояния независимы: исчезновение исходного файла не означает, что active layout должен исчезнуть.

### 3.2. Удаление, повреждение и изменение CUE

1. **CUE исчез из одного Source:** обновляется presence только этой Source association. Если CUE обнаруживается в другом Source, его source identity и active layout сохраняются.
2. **CUE исчез из всех Sources:** фиксируется отсутствие исходника. Последняя корректная активная revision и её сегменты остаются действующими. Это не команда сбросить разметку.
3. **CUE удалён, но AudioFile остался:** сохраняется последняя подтверждённая разметка; альбом не превращается в один whole-file Track.
4. **Новая revision невалидна, неполна или конфликтует:** сохраняется last-known-good active layout; не создаётся произвольный whole-file fallback.
5. **Новая revision полностью корректна и однозначно разрешена:** она атомарно заменяет активный layout.
6. **Новая корректная revision намеренно исключает Track:** прежний segment становится inactive, Track больше не является частью текущей структуры CUE/альбома, но остаётся в общей Library как недоступная запись, если у него нет другого активного segment. Tags, user metadata, Track ID и playlist items/positions сохраняются.
7. Если исключённый Track снова появляется и сопоставление однозначно, разрешено восстановить прежний Track ID и пользовательские данные. Неоднозначное сопоставление требует отдельного решения и не переносит данные автоматически.
8. Удаление CUE не удаляет и не изменяет физический AudioFile.

### 3.3. Приоритет источников разметки

- Один валидный и полностью разрешённый внешний CUE имеет приоритет над embedded CUESHEET для тех AudioFiles, которые он описывает.
- Embedded CUESHEET используется, если external CUE source отсутствует и нет сохранённого last-known-good external layout. Если external CUE присутствует, но invalid/incomplete/conflicting/unresolved, он блокирует автоматический embedded fallback для заявленных AudioFiles. Это предотвращает молчаливую подмену явно обнаруженной, но пока неразрешённой внешней структуры.
- Несколько внешних CUE, претендующих на один AudioFile и задающих несовместимые layouts, образуют conflict. Сохраняется предыдущий last-known-good layout; при первом обнаружении конфликта произвольный layout не активируется.
- Если external CUE становится valid/eligible, он может заменить ранее выбранный embedded layout для AudioFiles, которые он описывает; embedded segments становятся historical/inactive, а embedded last_applied_revision_id сохраняется.
- Если external candidate invalid/incomplete/conflicting, уже выбранный embedded layout не меняется. Embedded CUESHEET никогда не вытесняет выбранный external layout.
- Другой external cue_sheet_id не может автоматически заменить уже выбранный external layout; это conflict до отдельного явного replacement/relink event.
- Удаление внешнего CUE source само по себе не активирует embedded fallback, поскольку последняя подтверждённая внешняя разметка сохраняется. Переход на другой источник возможен только при явном подтверждённом событии замены/разрешения источника, а не как побочный эффект отсутствия файла.

### 3.4. Атомарность и частичные ошибки

- Parser может вернуть diagnostics по отдельным TRACK entries, но активная revision заменяется только целиком после успешной проверки всех обязательных FILE references и воспроизводимых интервалов.
- Если хотя бы одна ошибка делает структуру неоднозначной или неполной, revision не заменяет last-known-good layout.
- Статус `active_with_errors` разрешён только для несущественных неизвестных директив/метаданных, которые не влияют на FILE resolution, track boundaries, ordering или отсутствие/дублирование композиций.
- Ошибка CUE не превращает полностью завершённое Storage enumeration в partial/failed coverage и не разрешает массовую reconciliation отсутствующих AudioFiles.
- Ошибка CUE увеличивает diagnostic/error counters обработки; physical enumeration coverage учитывается отдельно.

## 4. Реляционная модель CUE

Целевая модель содержит девять новых таблиц:

1. `track_audio_file_segments` — active и historical Track–AudioFile segments.
2. `cue_sheets` — logical CUE source.
3. `cue_sheet_revisions` — immutable source snapshots.
4. `source_cue_sheets` — per-Source presence and eligibility.
5. `cue_sheet_file_references` — исходные FILE directives без глобального AudioFile assignment.
6. `source_cue_sheet_file_resolutions` — результат разрешения каждой FILE directive в контексте конкретной Source association.
7. `cue_sheet_audio_files` — distinct AudioFile membership: Source-scoped для external CUE и без Source association для embedded CUESHEET.
8. `cue_sheet_tracks` — TRACK entries и source coordinates без глобального `audio_file_id`.
9. `active_cue_sheet_audio_files` — active layout mapping с membership_id; Source association выводится из membership (embedded membership имеет source_id NULL).

Итого девять новых таблиц. `track_segment_preferences` заменяет v5 preferences table. При исходных 25 таблицах предварительная цель — 34 таблицы. Подробные ключи, ограничения и resolution flow определены в `SCHEMA_V6_SOURCE_RESOLUTION_MODEL.md`; итоговый count подтверждается по Drift DDL и миграционному тесту.



## 12. Порядок реализации

1. Закрыть B1–B9 из `SCHEMA_V6_REVIEW_REMEDIATION.md` в едином DDL design и зависимых документах.
2. Подготовить v5 migration fixture и тестовые SQL invariants. **Выполнено:** populated fixture, SQL acceptance (36 checks), SQLite validation (19 checks), Drift source/DDL synchronization и SQL/Dart trigger parity покрыты тестами.
3. Реализовать и проверить отдельную migration utility v5 → v6. **Выполнено как изолированная реализация:** helper создаёт target schema, переносит данные и проверяет FK/integrity/table/index/trigger counts; integration tests проверяют успешную миграцию и rollback. Это ещё не production migration wiring.
4. Завершить оставшийся review точных PK/UNIQUE/CHECK/FK/index/trigger definitions и утвердить target DDL.
5. После утверждения схемы обновить Database contracts/DAOs и generated schema artifacts для runtime v6.
6. Разделить physical AudioFile registration и Track/segment assignment.
7. Реализовать CUE source discovery, parser, FILE resolution, embedded extraction и atomic reconciliation.
8. Обновить metadata provenance, preferences, queue, playback state и App Core resolver.
9. Реализовать Track Display Title resolver/search/sort.
10. Проверить production migration wiring, integration, performance и Windows playback/runtime.

Production-переход начинается только после прохождения оставшегося acceptance gate из `SCHEMA_V6_REVIEW_REMEDIATION.md` и отдельного решения о runtime wiring. Изолированная migration utility уже существует, но не подключена к AppDatabase. Не начинать CUE parser до утверждения segment schema, готовности необходимых contracts и физической регистрации без Track assignment.

## 13. Вне Schema v6

- Автоматический акустический Merge/Identity Resolver beyond conservative CUE matching.
- Fingerprint как первичный идентификатор.
- Composite Track из нескольких несмежных сегментов.
- Новый audio engine или переписывание Playback Core.
- Android SAF implementation.
- Listening history и Track-level aggregate play statistics.
- Привязка backend к текущим Flutter screens.


## 4.1. Source-specific FILE resolution

Один внешний CUE source может быть виден через несколько Music Sources. FILE declaration не содержит глобального `audio_file_id`: её resolution хранится отдельно для каждой `source_cue_sheets` association. Association сохраняет summary последней попытки (last_resolution_status + last_evaluated_revision_id), отдельно от active revision pointer. Incomplete association (например, Single File Source для multi-file CUE) не блокирует eligible association (например, Folder Source). Если любые две Source associations, evaluated для одной revision, разрешили общую FILE directive в разные AudioFile IDs, revision становится conflict и не активируется даже если одна association incomplete. Совпадающие partial mappings не блокируют eligible association; разные location_id при одинаковом AudioFile ID допустимы. Для active mapping используется ранее выбранная eligible association либо детерминированный выбор. Обязательная схема и SQL invariants — в `SCHEMA_V6_SOURCE_RESOLUTION_MODEL.md`.


## 4.2. Whole-file fallback при CUE

Whole-file segment создаётся только для AudioFile, который не описан применимым external/embedded CUE candidate и не имеет истории подтверждённого CUE layout. Невалидный, неполный или конфликтующий CUE не создаёт новый whole-file Track и не деактивирует существующий last-known-good layout. При замене корректной CUE revision намеренно исключённые Track/FILE теряют только прежние active segments и не превращаются в whole-file Track; логические Track и пользовательские данные сохраняются. Подробный transaction order — `SCHEMA_V6_SOURCE_RESOLUTION_MODEL.md`.


## 4.3. Ограничения CUE v1

Для активации CUE revision все TRACK entries должны быть AUDIO. Data/mixed-mode tracks, unsupported FILE formats и один Track, разбитый на несколько физических FILE resources, не активируются; исходные bytes и diagnostics сохраняются. Никакой whole-file/embedded fallback для AudioFiles, явно заявленных таким CUE candidate, не выполняется. Расширение mixed-mode support — отдельная будущая возможность.


## 4.4. Single File Source boundary при CUE

Для Single File Source Storage exact sibling lookup ищет только adjacent CUE с тем же basename и расширением .cue, но не запускает scan родительской папки и не ищет/не регистрирует другие FILE targets. FILE directive разрешается только к уже выбранному AudioFile; остальные references делают association incomplete. Это не расширяет Source автоматически. Folder Source может быть eligible, если все FILE targets уже зарегистрированы в ней.


## 4.5. Sample-rate prerequisite

CUE layout activation requires a known positive sample_rate for every mapped AudioFile. This is required both to normalize external CD frames and to convert embedded sample offsets for Playback. A change to an already-known sample_rate while active CUE segments exist requires layout revalidation.


## 4.6. Source mapping conflict detection

При нескольких Source associations одной external CUE revision сравниваются все доступные resolved FILE mappings. Incomplete association не блокирует eligible association, если её resolved AudioFile IDs совпадают; любое расхождение AudioFile ID по общей FILE directive является conflict даже при incomplete status. Разные location_id при одинаковом AudioFile ID допустимы.


## 4.7. Last-applied revision versus selected layout

`cue_sheets.last_applied_revision_id` хранит последнюю revision, успешно применённую данным CUE source. При supersession источником более высокого приоритета этот pointer остаётся как historical checkpoint. Фактически выбранный layout всегда определяется строками `active_cue_sheet_audio_files`. Валидная revision, которая не выбрана из-за приоритета или cross-source conflict, не обновляет last_applied_revision_id.


## 4.8. Track ID matching через ISRC

Fallback matching по ISRC допускается только в пределах одного cue_sheet_id, если валидный нормализованный ISRC (trim + uppercase, 12 alphanumeric characters) встречается ровно один раз в обеих validated revisions, обе записи имеют type AUDIO и обе FILE mappings однозначно разрешены. AudioFile IDs могут различаться. Malformed/duplicate ISRC, unresolved/ambiguous FILE mapping или невалидная revision не дают права переносить Track ID/user data.


## 4.9. CUE FILE type support in v1

CUE v1 accepts only audio FILE types with a verified mapping to the existing AudioFileFilter/playback pipeline:

| CUE FILE type | Allowed extensions |
|---|---|
| WAVE | .wav, .flac |
| AIFF | .aif, .aiff, .aifc |
| MP3 | .mp3 |

Matching is case-insensitive. BINARY and MOTOROLA are raw disc-image data types and are unsupported in v1. APE (.ape) is a standalone supported AudioFile but is not a CUE v1 target until dedicated fixtures and runtime validation prove the WAVE-type convention for the current decoder. Unknown FILE types, extension/type mismatches, and formats outside this matrix make the revision unsupported; they do not create a new whole-file fallback or replace the last-known-good layout. Other formats currently playable as ordinary AudioFiles (.m4a/.mp4/.ogg/.opus/.webm/.mkv/.mov) are not CUE FILE targets in v1 until explicit compatibility and runtime tests are added.


## 4.10. CUE text encoding in v1

External CUE v1 accepts strict UTF-8 with or without BOM. The exact raw bytes are always retained. The detected mode is stored as source_encoding=utf8 or utf8_bom. No locale-dependent ANSI guessing is performed; an invalid/unsupported encoding is stored as source_encoding=unsupported with raw bytes and diagnostics, and leaves the revision unsupported/current layout unchanged. Embedded CUESHEET is stored as raw structured/binary representation with source_encoding NULL.


## 4.11. Embedded FLAC CUESHEET coordinate normalization

For embedded FLAC CUESHEET, each track's offset is relative to the beginning of the FLAC stream and each index-point offset is relative to the track offset. Normalize absolute sample positions by adding the two. The mandatory lead-out track is excluded from playable cue_sheet_tracks and stored as cue_sheet_revisions.lead_out_value. The exact raw representation remains preserved.


## 4.12. Mixed-mode / non-AUDIO CUE tracks

CUE v1 activates only revisions where every playable TRACK entry is AUDIO. Revisions containing DATA, CDG or other non-AUDIO track modes are preserved with raw bytes and diagnostics but are unsupported for activation as a whole. We do not silently skip a data track because its boundary would affect the preceding audio segment. The previous last-good layout remains unchanged.


## 4.13. AudioFile identity changes under an unchanged FILE directive

The resolved AudioFile ID for a source/revision/FILE-reference tuple is immutable. Moving the same AudioFile may update location_id; replacing it with a different AudioFile ID is a conflict, not an automatic remap. The last-good layout remains selected until an explicit relink/resolution operation is implemented. No Track ID or user metadata is transferred merely because the path is the same.


## 4.14. Album-level CUE metadata application scope

The immutable revision snapshot preserves all parsed album-level CUE metadata in album_metadata_json. Schema v6 canonical Album projection applies only album TITLE to albums.title and album PERFORMER to album_artists. Other CUE album directives/REM values remain in the revision snapshot and diagnostics; they do not overwrite albums.release_year, release_date, album_type, edition, label or catalog_number until those fields have explicit provenance and user-override rules. This prevents accidental replacement of user/legacy Album data.


## 4.15. Явное восстановление legacy CUE encoding

Strict UTF-8 decode остаётся автоматическим режимом v1. Никакого locale-dependent ANSI guessing или автоматического выбора legacy encoding нет. Если revision получает `source_encoding='unsupported'`, исходные raw bytes и diagnostics сохраняются. Пользователь может явно выбрать поддерживаемую кодировку для этого CUE source (минимально: Windows-1251, UTF-16 LE BOM, UTF-16 BE BOM; расширение списка — только после decoder fixtures). Повторная обработка создаёт новую immutable revision с теми же raw bytes/content hash и выбранным decoder identity; исходная unsupported revision остаётся в истории. Повторный decode не изменяет исходный CUE файл и не активирует layout до полной проверки FILE mappings и boundaries. Decoder identity/version входит в parser/decoder versioning, чтобы content-addressed revision не смешивала разные интерпретации байтов.

## 4.16. Неизвестный sample_rate — видимость без ложного Track

AudioFile с неизвестным/некорректным sample_rate регистрируется как физический AudioFile и остаётся видимым в Source/file diagnostics с понятной причиной. CUE revision и исходные TRACK entries сохраняются как pending/invalid с diagnostic reason `sample_rate_unavailable`; никакой whole-file fallback и playable Track из CUE-заявленного AudioFile не создаются. В обычной playable Library такие композиции не показываются как готовые к воспроизведению. После успешной повторной инспекции AudioFile и получения положительного sample_rate Scanner может повторить нормализацию и активацию без повторного добавления физического файла. Ошибка одного такого файла не должна скрывать остальные доступные Track альбома/Source.

## 4.17. Активный layout защищён от прямого удаления

Активный CUE mapping нельзя удалить, пока существуют активные сегменты, ссылающиеся на его AudioFiles. Активный CUE segment нельзя удалить напрямую; он сначала деактивируется в транзакции layout reconciliation. Track с активным CUE segment нельзя удалить напрямую: удаление/исключение выполняется только через атомарную замену layout. Эти ограничения обязательны на уровне SQLite triggers; обычные whole-file Track не получают такого запрета. Trigger SQL и validator обязаны тестировать все три попытки прямого удаления.

# Schema v6 — Source-specific CUE FILE resolution

- **Дата:** 13.12.2026
- **Статус:** обязательное архитектурное дополнение к `DATABASE_SCHEMA_V6_DESIGN.md`
- **Приоритет:** этот документ уточняет B6 и имеет приоритет над прежним описанием FILE resolution в разделах 4.2, 4.4–4.8 основного design draft.

## 1. Проблема

Один внешний CUE source может быть обнаружен через несколько Music Sources. Полнота доступа к файлам, перечисленным директивами `FILE`, определяется отдельно для каждой Source association.

Например, Folder Source может содержать весь multi-file album, тогда как Single File Source, созданный для одного выбранного файла, не содержит остальные файлы альбома. Неполная association не должна отменять корректную разметку, полученную через полную association.

При этом нельзя хранить единственный `audio_file_id` непосредственно в `cue_sheet_file_references`: такое поле смешивает декларацию CUE с результатом разрешения в конкретной Source association и не позволяет доказать eligibility каждой association.

## 2. Разделение декларации и разрешения

### 2.1. `cue_sheet_file_references` — только исходные директивы

Таблица представляет FILE directives конкретной immutable revision и хранит:

- `file_reference_id`;
- `revision_id`;
- `file_ordinal`;
- `declared_file_name`;
- `file_type`.

Она **не хранит** `audio_file_id`, resolution status или Source ID. Один FILE directive может иметь разные результаты проверки доступности в разных Source associations.

Обязательные ключи: PK `file_reference_id`; UNIQUE `(revision_id, file_ordinal)`; UNIQUE `(revision_id, file_reference_id)`.

### 2.2. Новая таблица `source_cue_sheet_file_resolutions`

Это девятая новая таблица Schema v6. Она хранит результат разрешения каждой FILE directive для конкретной association:

| Поле | Назначение |
|---|---|
| `source_id` | Music Source, в контексте которого выполнялось разрешение |
| `cue_sheet_id` | внешний CUE source |
| `revision_id` | immutable revision |
| `file_reference_id` | конкретная FILE directive |
| `resolution_status` | `resolved`, `missing`, `outside_source`, `ambiguous`, `unsupported` или `failed` |
| `audio_file_id` | nullable; заполнен только при `resolved` |
| `location_id` | nullable; конкретная Location, через которую FILE разрешён в этом Source |
| `checked_at` | UTC milliseconds |
| `diagnostics_json` | структурированные сведения о результате |

Ключи и ограничения:

- PK `(source_id, cue_sheet_id, revision_id, file_reference_id)`;
- FK `(source_id, cue_sheet_id)` → `source_cue_sheets`;
- FK `(cue_sheet_id, revision_id)` → `cue_sheet_revisions`;
- FK `(revision_id, file_reference_id)` → `cue_sheet_file_references`;
- FK `audio_file_id` → `audio_files`;
- FK `(source_id, location_id)` → `source_audio_files(source_id, location_id)`;
- FK `(location_id, audio_file_id)` → `audio_file_locations(location_id, audio_file_id)`;
- deferred composite FK `(source_id, cue_sheet_id, revision_id, audio_file_id)` → `cue_sheet_audio_files(source_id, cue_sheet_id, revision_id, audio_file_id)` for resolved rows;
- CHECK: `resolution_status = 'resolved'` тогда и только тогда, когда `audio_file_id IS NOT NULL AND location_id IS NOT NULL`; для остальных статусов оба поля NULL.

Строки являются сохранённым resolution evidence для данной revision/association/directive. Новая revision создаёт новые строки. Неуспешный результат разрешено повторно разрешить при последующей попытке. Успешное сопоставление FILE directive с AudioFile ID неизменяемо и не удаляется. Если повторная проверка той же revision даёт другой AudioFile ID или временно не может найти ресурс, старая успешная связь не перезаписывается; association получает conflict/incomplete diagnostics, а last-known-good active mapping сохраняется. Если тот же AudioFile ID был подтверждённо перемещён и новая Location принадлежит той же Source association, разрешено обновить только location_id/checked_at: историческая Location остаётся в audio_file_locations, а logical AudioFile mapping не меняется. Это предотвращает потерю подтверждённого mapping из-за временной недоступности файла.

### 2.3. `cue_sheet_audio_files` — distinct membership для external и embedded

Таблица представляет distinct AudioFile membership в конкретной revision. Для external CUE membership дополнительно привязана к Source association; для embedded CUESHEET отдельная Source association не существует.

Поля: `membership_id` (UUID v4 PK), nullable `source_id`, `cue_sheet_id`, `revision_id`, `audio_file_id`.

- UNIQUE `(source_id, cue_sheet_id, revision_id, audio_file_id)` — parent key для deferred FK из resolved external FILE rows;
- partial UNIQUE `(cue_sheet_id, revision_id, audio_file_id) WHERE source_id IS NULL` — embedded membership;
- FK `(cue_sheet_id, revision_id)` → `cue_sheet_revisions`;
- FK `audio_file_id` → `audio_files`;
- для external: `source_id IS NOT NULL` и FK на `source_cue_sheets(source_id, cue_sheet_id)`;
- для embedded: `source_id IS NULL`; trigger требует `cue_sheets.source_kind = 'embedded'` и совпадение `audio_file_id = cue_sheets.embedded_audio_file_id`;
- trigger на external membership INSERT требует хотя бы одну resolved row в `source_cue_sheet_file_resolutions` для этой association/revision/audio_file.

Повторные external FILE directives к одному AudioFile дают одну membership row, но остаются отдельными строками в declaration/resolution tables. Deferred FK гарантирует, что каждая resolved FILE directive имеет membership row к концу транзакции. Для embedded CUESHEET создаётся одна membership row на AudioFile без synthetic FILE directive и без Source association.

### 2.4. `source_cue_sheets`

Одна строка по-прежнему представляет association `(source_id, cue_sheet_id)`; PK `(source_id, cue_sheet_id)`, FK на `music_sources` и `cue_sheets`. `last_scan_id` ссылается составным FK `(last_scan_id, source_id)` на `source_scan_runs(scan_id, source_id)`, чтобы scan другой Source нельзя было указать по ошибке. Её `last_resolution_status` и `last_evaluated_revision_id` описывают итог последней проверенной revision в контексте этой association:

- `eligible`: каждая обязательная FILE directive однозначно разрешена, membership построено;
- `incomplete`: есть missing/outside_source/unsupported/failed directive;
- `ambiguous`: хотя бы одна directive имеет неоднозначный результат;
- `conflict`: association конфликтует с другим eligible resolution;
- `unresolved`: разрешение ещё не выполнялось.

`cue_relative_path` хранит Storage-provided path CUE resource относительно Folder Source; для Single File Source он может быть NULL и применяется exact sibling lookup. `last_evaluated_revision_id` заполняется для любой завершённой попытки, включая incomplete/ambiguous/failed; composite FK связывает его с revision того же cue_sheet_id. Он не означает, что revision активна. Summary может описывать более новую неудачную попытку, тогда как active mapping продолжает ссылаться на старую успешную revision и её immutable resolution rows. Presence остаётся независимой от resolution: обнаруженный, но невалидный CUE остаётся `present`.

## 3. Выбор association для активного layout

### 3.1. Eligibility

Revision может быть активирована только из association со статусом `eligible`, в которой каждая обязательная FILE directive разрешена и все полученные AudioFiles входят в соответствующий Music Source.

- Полная Folder Source может быть eligible.
- Single File Source, содержащая только один из нескольких файлов CUE, будет incomplete.
- Incomplete association не отменяет другую eligible association.
- Отсутствие CUE или отдельного AudioFile в одной Source не доказывает глобальное удаление ресурса.

### 3.2. Согласованность всех Source associations

Для associations, evaluated для одной revision, сравниваются все пересекающиеся resolved FILE rows:

- если одна FILE directive разрешена в один AudioFile ID, а другая Source association разрешила ту же directive в другой AudioFile ID, revision получает conflict даже если одна из associations в целом incomplete;
- если partial/incomplete association разрешила часть FILE directives в те же AudioFile IDs, что и eligible association, она не блокирует активацию;
- разные location_id допустимы, если AudioFile ID одинаков;
- active mapping выбирает одну полную eligible association: сначала сохраняется ранее выбранная, если она остаётся eligible и mapping не изменился; иначе используется детерминированный выбор по source_id;
- если ни одна association не eligible, новая revision не активируется;
- запрещено выбирать mapping по имени, порядку enumeration или случайному порядку Source.

Это правило не выполняет автоматическое объединение AudioFiles. Разные AudioFile IDs остаются разными физическими объектами до отдельного решения Identity/Relink.

### 3.3. Откуда берётся physical resolution

FILE resolution выполняется через Storage и SourceManagement contracts:

1. Для Folder Source FILE path разрешается относительно `source_cue_sheets.cue_relative_path` и сопоставляется только с уже зарегистрированными Source–AudioFile associations.
2. Для Single File Source adjacent exact sibling lookup используется только для обнаружения CUE с тем же basename, что и выбранный AudioFile, с расширением .cue. Это не разрешение сканировать каталог.
3. FILE directive в Single File Source разрешается только если она соответствует уже выбранному AudioFile resource этой Source. Остальные FILE directives получают `outside_source`/`missing`; Storage не ищет и не регистрирует соседние аудиофайлы.
4. Storage выполняет platform-specific locator normalization и проверку доступа; Database не строит Windows/Android paths.
5. Успешный resolution сохраняет конкретный `location_id`; одного `audio_file_id` недостаточно, чтобы доказать принадлежность найденного файла этой Source.
6. Абсолютные ссылки, выход за границы Source и недоступные ресурсы не принимаются автоматически. Нельзя перечислять родительскую папку, автоматически добавлять sibling files или незаметно расширять Single File Source.

Одна и та же физическая цель, найденная через разные Sources, должна приводить к одному AudioFile ID только если Storage/Source registration уже установили эту идентичность. Совпадение имени само по себе недостаточно.

## 4. Last-applied revision, active layout mapping и segment integrity

`cue_sheets.last_applied_revision_id` — последняя revision этого CUE source, чья разметка успешно применялась. Она может перестать быть глобально выбранной, когда её AudioFile claims заменены источником более высокого приоритета. `active_cue_sheet_audio_files` — фактический глобальный selection map; отсутствие строк для source означает, что его revision не является текущим выбранным layout. При supersession другим source last_applied_revision_id сохраняется как исторический checkpoint, а revision status возвращается в validated. Новая валидная, но не выбранная из-за приоритета revision не обновляет last_applied_revision_id.

### 4.1. `active_cue_sheet_audio_files`

Таблица остаётся distinct mapping одного активного CUE layout на AudioFile:

- `audio_file_id` — PK;
- `membership_id` — UNIQUE FK к `cue_sheet_audio_files`;
- `cue_sheet_id`;
- `revision_id`.

Выбранная Source association не дублируется в active mapping: она однозначно определяется через membership_id → cue_sheet_audio_files.source_id. Для external CUE membership ссылается на eligible Source association и per-Source FILE resolutions. Для embedded CUESHEET membership.source_id равен NULL и ссылается на единственный embedded AudioFile. Composite FK доказывает membership и соответствие `cue_sheets.last_applied_revision_id`. При активации trigger требует для external layout, чтобы выбранная association имела `last_resolution_status = 'eligible'` и `last_evaluated_revision_id = NEW.last_applied_revision_id`, а source association имела `presence_status='present'`, а revision — статус `validated`, `active_with_errors` или ранее валидированный `superseded` (для повторного применения неизменённого snapshot); для embedded проверяется source/audiofile match и тот же допустимый revision status. Последующие неудачные попытки обработки новой revision обновляют last-evaluated summary, но не инвалидируют старые resolution rows и last-known-good active mapping.

Trigger при активации проверяет точное покрытие: набор AudioFiles в active mapping должен совпадать с distinct membership только выбранной eligible association. Для всех других associations, evaluated для той же revision, любое пересечение resolved FILE evidence сравнивается с выбранной mapping: различный AudioFile ID блокирует активацию даже при incomplete status; одинаковый AudioFile ID при разном location_id допустим. Для embedded revision mapping должен содержать ровно один AudioFile — embedded source file.

### 4.2. `cue_sheet_tracks`

`cue_sheet_tracks` хранит parsed TRACK entries и nullable `file_reference_id`, но не хранит глобальный `audio_file_id`. Для external CUE `file_reference_id` обязателен и физический AudioFile определяется через resolution row выбранной active association. `cue_sheet_file_references` и `cue_sheet_tracks` immutable после сохранения revision; исправление создаёт новую revision. Для embedded CUESHEET `file_reference_id` равен NULL; AudioFile определяется через embedded source и active membership.

Composite FK гарантирует, что ненулевой `(revision_id, file_reference_id)` принадлежит той же revision. Trigger проверяет, что external TRACK имеет FILE reference, а embedded TRACK не имеет фиктивного FILE reference.

### 4.3. `track_audio_file_segments`

Для CUE segment Database-level trigger обязан проверить цепочку:

1. `cue_sheet_track_id` относится к active revision;
2. для external CUE его `file_reference_id` разрешён в Source association, определённой через active mapping → membership, resolution row имеет `resolution_status = 'resolved'`, а `resolution.audio_file_id = segment.audio_file_id`;
3. для embedded CUESHEET `file_reference_id IS NULL`, `cue_sheets.source_kind = 'embedded'` и `cue_sheets.embedded_audio_file_id = segment.audio_file_id`;
4. AudioFile присутствует в active mapping для той же cue sheet/revision;
5. Track/segment и CUE track относятся к одной revision/layout.

Исторические segments остаются после исчезновения CUE source или Source association и не требуют текущего присутствия исходного CUE. Их provenance указывает на историческую revision/resolution; текущие активные segments проходят все перечисленные проверки.

### 4.4. Атомарная активация

Одна транзакция должна:

1. сохранить parsed revision и FILE declarations;
2. записать per-Source resolution rows и source-scoped membership; resolved evidence, уже использованное active layout, не перезаписывается;
3. определить eligible association по resolution rows конкретной revision; сравнить все resolved FILE mappings других Source associations этой revision: частичная association не блокирует активацию, если её найденные AudioFile IDs совпадают, но любое расхождение AudioFile ID является conflict; различия location_id допустимы;
4. до mutation проверить существующий active mapping каждого claimed AudioFile: same cue_sheet revision replacement разрешён; valid external может заменить embedded; embedded не вытесняет external; другая external cue_sheet вызывает conflict. После успешной проверки деактивировать только разрешённые прежние segments и удалить их active mapping rows внутри той же транзакции;
5. создать полный active mapping по membership_id;
6. создать новый полный набор segment rows как pending (`is_active = 0`);
7. переключить `cue_sheets.last_applied_revision_id`; BEFORE UPDATE trigger проверяет допустимый revision status, наличие хотя бы одного TRACK entry, что все TRACK entries имеют type AUDIO, полный mapping и ровно один pending segment для каждого TRACK entry revision;
8. перевести новый набор segments в `is_active = 1`; triggers проверяют boundaries, non-overlap и соответствие active mapping;
9. выполнить SQL integrity assertions и commit только при полном успехе.

Любая ошибка на любом этапе приводит к rollback. Старый last-known-good layout остаётся активным.

## 5. Исправленный состав таблиц

Девять новых таблиц:

1. `track_audio_file_segments`
2. `cue_sheets`
3. `cue_sheet_revisions`
4. `source_cue_sheets`
5. `cue_sheet_file_references`
6. `source_cue_sheet_file_resolutions` — новая
7. `cue_sheet_audio_files` — distinct membership (source-scoped external / no Source association embedded)
8. `cue_sheet_tracks`
9. `active_cue_sheet_audio_files`

`track_segment_preferences` заменяет существующую v5 таблицу preferences и не увеличивает число таблиц.

При 25 таблицах v5 целевая предварительная схема содержит **34 таблицы**. Это количество должно быть подтверждено фактическим Drift DDL и миграционным тестом.

## 6. Обязательные SQL/integration tests

- одна Folder Source eligible, одна Single File Source incomplete для той же revision;
- неполная association не деактивирует last-known-good layout;
- несколько eligible associations с одинаковыми mappings могут использовать один layout;
- любое расхождение AudioFile ID в пересекающихся resolved FILE rows разных Source associations приводит к conflict и не меняет active layout, даже если одна association incomplete;
- повторные FILE directives к одному AudioFile сохраняются отдельно, но дают одну membership row;
- одна FILE directive с missing/ambiguous result не допускает activation;
- active mapping с пропущенным или лишним AudioFile отклоняется;
- external activation отклоняется, если выбранная Source association не имеет eligible summary для именно этой revision или revision не validated/active_with_errors;
- resolved FILE resolution rows и immutable revision declarations нельзя изменить или удалить;
- resolved resolution без membership row и membership row без resolved FILE directive отклоняются;
- segment, чья cue track ссылается на FILE directive, разрешённую в другой AudioFile, отклоняется;
- ошибка во время multi-file activation откатывает pointer, mappings и segments целиком;
- исчезновение CUE из одной Source меняет только presence этой association.

## 7. Архитектурные границы

- Storage владеет locator normalization, exact sibling lookup и платформенным доступом.
- SourceManagement определяет границы/eligibility Music Source.
- Scanner координирует discovery и coverage, но не реализует SQL invariants.
- Media Library/CUE application service принимает решения о layout и Track identity.
- Local Database хранит resolution evidence и защищает referential/transactional integrity.
- Playback Core получает уже разрешённый App Core resource DTO и не знает о Source/CUE/Database.
- Ошибка diagnostics/logging не меняет результат activation.


## 8. Безопасное правило whole-file fallback

Whole-file segment — это initial default только для AudioFile, который не описан ни одним применимым CUE candidate и не имеет истории активного CUE layout. Если CUE обнаружен, но invalid/incomplete/conflicting, новый whole-file fallback не создаётся и текущий last-known-good layout не меняется: уже активный whole-file segment остаётся до успешной CUE activation, а уже активный CUE layout продолжает действовать. Если invalid CUE обнаружен до первого назначения Track, AudioFile остаётся зарегистрированным, но без Track segment до исправления CUE. Если новая корректная revision намеренно исключает Track или FILE, прежние segments становятся historical, logical Tracks сохраняются, а исключённый AudioFile не превращается автоматически в один whole-file Track. Это исключает ложное появление целого альбома как одной композиции и уважает намеренное изменение CUE.


## 9. CUE v1 parser support boundary

Для активации Schema v6 CUE revision все TRACK entries должны быть playable AUDIO tracks. Data tracks/mixed-mode layouts, unsupported FILE formats и одна композиция, разбитая на несколько физических FILE resources, получают status `unsupported` или `invalid`; raw source и diagnostics сохраняются, но revision не активируется. Не создаётся whole-file или embedded fallback для AudioFiles, явно заявленных таким external CUE candidate. Это ограничение лучше ошибочного воспроизведения data regions как музыки; расширение mixed-mode support — отдельная будущая возможность.


### Sample-rate prerequisite

An external CD-frame CUE needs positive sample_rate to convert frames to AudioFile sample offsets. Embedded CUESHEET already stores sample offsets, but Playback still needs sample_rate to convert offsets into seek/clip time. Therefore no CUE layout is activated until every mapped AudioFile has a known positive sample_rate. If an already-known sample_rate changes while CUE segments are active, the layout must be revalidated; it cannot be silently reinterpreted.


### 4.5. Source precedence and replacement

Приоритет layout source: valid/eligible external CUE > embedded CUESHEET.

- Если embedded layout выбран, а external CUE становится полностью valid и eligible, external layout может атомарно заменить embedded layout только для AudioFiles, которые external CUE claims. Старые embedded segments становятся inactive; их CUE revision и last_applied_revision_id сохраняются, revision status становится validated.
- Если external candidate invalid/incomplete/conflicting, уже выбранный embedded layout остаётся без изменений.
- Если external layout уже выбран, новая embedded revision не вытесняет его и не запускает fallback.
- Если AudioFile уже принадлежит active external layout другого cue_sheet_id, новая external CUE не заменяет его автоматически: это conflict, transaction rollback. Cross-external replacement требует будущего явного replacement/relink event.
- Если новая revision того же cue_sheet_id валидна, она может заменить ранее применённую revision; old segments становятся historical/inactive, last_applied_revision_id переключается в одной транзакции.
- Если новая revision исключает AudioFile/Track, старые segments деактивируются; whole-file fallback не создаётся.

Перед mutation App Core/Media Library orchestration проверяет все AudioFiles нового layout и их текущие active mappings. Если хотя бы один cross-external conflict, не меняется ни один AudioFile mapping.


### Revision reuse and rollback-to-prior-content

The same cue_sheet_id + SHA-256(raw bytes) + parser_version identifies one immutable revision; repeated scans reuse it rather than creating duplicate snapshots. If the external CUE content later reverts to a previously superseded snapshot, that already-validated revision may be applied again after current Source resolution and source-precedence checks pass. The last_applied_revision_id may therefore move back to an older immutable revision; revision IDs are identities, not chronological sequence numbers.


### 5.3. Physical AudioFile replacement at the same FILE reference

A resolved FILE mapping's AudioFile ID is immutable for that source/revision/file-reference tuple. A location change may update location_id only when it still belongs to the same AudioFile ID. If the same declared FILE reference later resolves to a different AudioFile ID (for example, the physical file was replaced rather than moved), v1 does not silently rewrite the mapping or transfer Track identity. The Source association becomes conflict, the previous last-good layout remains the selected layout, and diagnostics retain the conflicting candidate. An explicit resolution/relink workflow is required before switching the mapping; it is outside the initial Schema v6 activation path.

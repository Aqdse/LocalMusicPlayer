# Schema v6 — карта влияния на текущую реализацию

- **Дата:** 13.12.2026
- **Основа аудита:** фактические файлы ветки fix/scan-progress-running-only
- **Статус:** dependency map для будущего runtime перехода; target Drift schema и изолированная migration utility уже существуют, но остальные v6 contracts/DAOs/Media Library/Scanner/Playback integration не завершены и production AppDatabase остаётся на v5.

Нельзя удалять audio_files.track_id, пока все перечисленные read/write paths и generated artifacts не переведены на segments.

## 1. Local Database schema и migration

### Физическая схема

Файл app/lib/core/database/schema.drift:

- audio_files.track_id, UNIQUE(audio_file_id, track_id), FK к tracks и индекс audio_files_track_idx — удалить после переноса всех зависимостей на segments;
- track_metadata.*_source_audio_file_id и составные FK — заменить на *_source_segment_id и FK (segment_id, track_id);
- track_artists.source_audio_file_id и track_albums.source_audio_file_id — заменить на source_segment_id, разрешить origin cue;
- albums — добавить title provenance и ссылку на CUE revision;
- album_artists — добавить origin/source revision; старые v5 rows получают protected legacy;
- track_audio_file_preferences — заменить на track_segment_preferences;
- playback_state.current_audio_file_id — заменить на current_segment_id;
- playback_queue_items.preferred_audio_file_id — заменить на preferred_segment_id;
- audio_file_locations — добавить nullable display_name;
- audio_files — добавить nullable total_samples.

Новые CUE tables и Source-specific FILE resolution определены в SCHEMA_V6_SOURCE_RESOLUTION_MODEL.md. Общая модель и миграция — в DATABASE_SCHEMA_V6_DESIGN.md.

### Новые CUE tables и Source-specific resolution

Schema v6 добавляет девять таблиц:

- track_audio_file_segments;
- cue_sheets;
- cue_sheet_revisions;
- source_cue_sheets;
- cue_sheet_file_references;
- cue_sheet_audio_files;
- source_cue_sheet_file_resolutions;
- active_cue_sheet_audio_files;
- cue_sheet_tracks.

`source_cue_sheet_file_resolutions` хранит отдельный результат каждой FILE directive для конкретной Source association, включая точные audio_file_id + location_id. `cue_sheet_audio_files` — отдельная membership, а `active_cue_sheet_audio_files` фиксирует одну выбранную eligible association для активной revision. Несколько eligible Sources должны разрешать FILE directives в одинаковые AudioFile IDs; разные Location IDs допустимы. Incomplete association не блокирует другую eligible association. Подробные composite FK, deferred constraints и triggers находятся в `SCHEMA_V6_SQL_CONSTRAINTS.md` и `SCHEMA_V6_SQL_TRIGGERS.sql`.

### Drift bootstrap и migration

- app/lib/core/database/database.dart: сейчас `schemaVersion => 5`; штатный runtime upgrade пока не вызывает `migrateV5DatabaseToV6`. Перед подключением utility необходимо отдельно спроектировать production migration lifecycle и пересмотреть playback triggers под `current_segment_id`, не уничтожая logical Track/queue references при обычной недоступности файла. Изолированная helper уже находится в `schema_v5_to_v6_migration.dart` и проверяется success/rollback tests.
- app/lib/core/database/database.steps.dart: generated migration steps; регенерировать после изменения schema/migration.
- app/lib/core/database/database.g.dart: Drift generated code; регенерировать, не редактировать вручную.
- app/drift_schemas/app_database/drift_schema_v6.json: создать штатным Drift schema dump/verification workflow.

Миграция переносит только известные v5 relationships: каждая пара (track_id, audio_file_id) получает один whole-file segment; Track/AudioFile IDs и пользовательские данные сохраняются. Миграция не запускает CUE parser или Identity Resolver.

## 2. Database DAOs и contracts

### Удаление физической Track assignment

- daos/audio_files_dao.dart и contracts/audio_file_repository.dart: удалить создание/изменение trackId, setTrack, getForTrack и getUnassigned как модель прямой принадлежности; чтение AudioFile остаётся физическим.
- models/audio_file_record.dart и repositories/drift_audio_file_repository.dart: убрать trackId из AudioFile record/mapping.
- models/audio_file_registration_request.dart: удалить фактические поля trackId/createTrack. Сейчас они присутствуют в коде, несмотря на комментарий, что request не содержит Track ID.
- daos/audio_file_registration_dao.dart: удалить создание Track, присвоение audio_files.track_id и вызов _applyEmbeddedTrackMetadata. Registration сохраняет только AudioFile, Location, embedded AudioFile metadata, Source association и physical checkpoint.
- contracts/audio_file_registration_repository.dart и его Drift implementation остаются physical-registration API; Track/segment assignment получает отдельный контракт.

### Track metadata и relationships

- daos/track_metadata_dao.dart, contracts/track_metadata_repository.dart, models/track_metadata_record.dart, repositories/drift_track_metadata_repository.dart: заменить source AudioFile IDs на Segment IDs; добавить origin cue там, где он разрешён; user metadata остаётся без source segment.
- daos/tracks_dao.dart: все Track–AudioFile joins, особенно Source filter, перевести на active segments → AudioFiles → Source associations. Title search/sort должен использовать единый display-title expression до pagination.
- repositories/drift_track_repository.dart, models/track_artist_record.dart, models/track_album_record.dart: заменить source AudioFile provenance на source segment.
- albums_dao.dart и связанные album contracts/models: поддержать title provenance; album_artists provenance и атомарное обновление CUE-derived rows.
- audio_file_usage_stats_dao.dart: оставить статистику физического AudioFile; не превращать её в Track history.
- playlist_items, track_tags, track_redirects: сохраняют logical Track ID и не переходят на Segment ID.

### Preferences, Playback State и Queue

- track_audio_file_preferences_dao.dart, его contract/repository/model: заменить preference по AudioFile на TrackSegmentPreferenceRepository, указывающий segment_id + track_id.
- playback_state_dao.dart: сохранять current_segment_id вместе с current_track_id; position остаётся relative к началу сегмента.
- playback_queue_dao.dart: сохранять nullable preferred_segment_id; дубли Track и независимые queue item positions остаются.
- Исторические/inactive segment references не переписываются автоматически при fallback.

## 3. Media Library, Scanner и App Core

### Media Library

- features/media_library/domain/media_library.dart и media_library_models.dart: добавить публичные segment-aware models/contracts; MediaLibraryAudioFile.trackId и getAudioFilesForTrack больше не выражают связь Track–AudioFile. Metadata origin enum расширяется до user/cue/embedded.
- features/media_library/data/default_media_library.dart: строить Track/AudioFile views через segments; batch-load segment preferences, locations, technical metadata и displayName. Availability вычислять отдельно от record_status: отсутствие active segment означает unavailable; при наличии active segments Track unavailable только когда все связанные Source–AudioFile associations подтверждены not_seen после полного успешного reconciliation. При unknown/partial scan availability не понижается. Disabled Source не считается missing и не теряет present state. Storage permission/access проверяется на playback boundary и не смешивается с физической availability.
- Track artist/album DTO должны отдавать source Segment ID, не AudioFile ID.

### Scanner и registration pipeline

- features/media_library/scanner/default_media_library_scanner.dart: сейчас до регистрации каждого AudioFile вызывает TrackIdentityResolver и передаёт trackId/createTrack в registration request. В v6 физический pass сначала регистрирует все AudioFiles и Locations без Track assignment; CUE discovery/resolution/layout reconciliation и Track assignment выполняются после физического pass.
- features/media_library/data/default_track_identity_resolver.dart: текущая реализация только сохраняет существующий Track ID или создаёт новый. Она не реализует CUE matching и не должна применяться в физическом registration pass.
- Scanner сохраняет отдельные checkpoints: physical registration и CUE/layout processing. CUE parse errors не меняют Storage enumeration coverage.
- AudioFileTechnicalSnapshot и AudioFileProperties сейчас не содержат totalSamples; добавить nullable exact sample count.
- AudioTrackMetadata/AudioFileProcessor сейчас не предоставляют embedded CUESHEET snapshot; добавить отдельную platform-independent extraction result/contract. Не считать обычные ID3/embedded tags эквивалентом CUESHEET.

### Storage

- core/storage/storage_reader.dart предоставляет только enumeration. Для обнаружения adjacent CUE у Single File Source нужен отдельный exact sibling lookup contract; он не ищет и не регистрирует соседние FILE targets.
- Lookup используется только для adjacent CUE discovery, должен быть точечным, не перечислять родительскую папку и не расширять выбранный Source. FILE directives Single File Source разрешаются только к уже выбранному AudioFile.
- Windows adapter реализует lookup через Storage; Media Library не строит Windows paths и не нормализует locators самостоятельно.

### App Core и Playback adapter

- app/track_playback_coordinator.dart: сейчас выбирает AudioFile по preference и возвращает DTO без segment boundaries. В v6 выбирает Segment, проверяет доступность его AudioFile, применяет fallback только для текущего запуска и возвращает [start_sample,end_sample) в App Core playback DTO.
- app/app_dependencies.dart: composition root связывает новые Segment/CUE repositories и resolver; UI не получает прямой Database access.
- Playback Core остаётся независимым от Database/Media Library/CUE/Source. Windows playback adapter применяет segment clipping к выбранному физическому ресурсу; engine не переписывается без отдельного profiling/decision.

## 4. Обязательные группы тестов

1. Schema v5→v6 migration fixture с несколькими AudioFiles на Track, metadata provenance, preferences, playback state, queue duplicates, playlists/tags, redirects, Sources/Locations/checkpoints и artwork.
2. SQL invariants для чужих Track/AudioFile/Segment/CUE references, active revision mismatch, whole-file vs CUE, overlapping segments, incomplete multi-file activation, Source resolution conflicts (including partial/incomplete associations with conflicting resolved FILE evidence) и rollback.
3. DAO/Repository tests на physical registration без Track assignment и на segment relationships.
4. Media Library query tests: Source/Album/Artist filters, display title search/sort до pagination, inactive historical segments и unavailable Tracks.
5. Scanner tests: order-independent physical pass, CUE errors vs enumeration coverage, exact sibling lookup, source eligibility и reconciliation.
6. App Core/Playback tests: segment preference, fallback без переписывания preference, position mapping и Windows runtime boundary tests.
7. После генерации: Drift schema verification, PRAGMA foreign_key_check пустой, PRAGMA integrity_check = ok.

## 5. Что не меняется

- Track остаётся logical identity; AudioFile — physical identity; Segment — воспроизводимая связь.
- Playback Core не зависит от Database/Media Library/CUE.
- Storage владеет platform-specific locator/access operations.
- App Core остаётся composition/orchestration boundary.
- UI остаётся заменяемым адаптером.
- Существующие Full/Light/Incremental Scanner strategies и диагностические требования не удаляются.

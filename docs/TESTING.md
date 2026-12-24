# Руководство по тестированию

Документ описывает стандартные команды для проверки LocalMusicPlayer в процессе разработки.

## Окружение

Flutter-приложение находится в каталоге `app`.

Если не указано иное, все команды ниже выполняются из этого каталога.

## Автоматические тесты

### Полный набор тестов

```powershell
flutter test
```

Запускает весь набор автоматических тестов Flutter-приложения.

### Тесты Windows Storage

```powershell
flutter test test\core\storage\windows
```

Запускает тесты платформенной реализации Windows Storage.

## Статический анализ

### Windows Storage и его тесты

```powershell
dart analyze lib\core\storage\windows test\core\storage\windows
```

Проверяет Dart-реализацию Windows Storage и соответствующие тесты.

### Полный статический анализ приложения

```powershell
flutter analyze
```

Проверяет Flutter-приложение на замечания статического анализатора.

## Сборка Windows

```powershell
flutter build windows --debug
```

Собирает приложение для Windows в режиме debug.

Успешная сборка подтверждает компиляцию приложения для Windows, но не заменяет проверку фактической работы нативных файловых операций.

## Ручная проверка во время выполнения

Некоторые сценарии Windows Storage требуют запуска приложения в Windows и проверки реального состояния файловой системы.

Успешно проверены следующие сценарии:

- Перемещение файла между разными томами.
- Удаление файла через Корзину Windows с последующим восстановлением.
- Перемещение файла с путём, превышающим традиционное ограничение MAX_PATH.
- Перемещение и удаление файловой символической ссылки без воздействия на целевой файл.
- Отклонение операций Move и Delete для символической ссылки на каталог без воздействия на целевой каталог.

Проверка UNC-путей отложена и пока не выполнена.

Для длинных путей проверено перемещение файла. Перечисление каталогов и удаление файлов с длинными путями отдельно не проверялись.

Проверки символических ссылок не охватывают все возможные типы Windows reparse points.

Подробные результаты и ограничения проверок приведены в `VALIDATION_HISTORY.md`.

## Принципы проверки

- Запускать тесты после завершения логически законченного изменения.
- При изменении отдельного модуля использовать целевые тесты этого модуля.
- После завершения значительного этапа разработки запускать полный набор тестов.
- Выполнять статический анализ изменённой реализации и соответствующих тестов.
- При изменении нативного или платформенно-зависимого кода собирать целевую платформу.
- Различать результаты компиляции, автоматических тестов и ручных проверок во время выполнения.
- Не отмечать платформенный сценарий как проверенный, если он фактически не тестировался на соответствующей платформе.
- Явно документировать отложенные и непроверенные сценарии.

## Примечание о PowerShell

Команды в этом документе используют разделители путей Windows и предназначены для выполнения из каталога `app`.

## Smoke test готового Windows EXE

После успешной сборки Windows приложение можно запустить без повторной компиляции:

```powershell
cd C:\Projects\LocalMusicPlayer\app
.\build\windows\x64\runner\Debug\local_music_player.exe
```

Минимальная проверка:
- приложение открывает начальный экран;
- окно отображается без аварийного завершения;
- приложение закрывается через кнопку закрытия окна.

Эта проверка подтверждает только базовый запуск и завершение приложения. Она не заменяет проверку выбора Source, сканирования музыкальной папки, обработки аудиофайлов и воспроизведения.

## Последняя подтверждённая проверка — 14.12.2026, контрольная точка Scanner

По локальным результатам, предоставленным пользователем после получения актуальной ветки:
- Scanner tests — **15/15 успешно**.
- ScanWorkScheduler tests — **6/6 успешно**.
- Полный flutter test — **906/906 успешно**.
- flutter analyze — **0 ошибок, 0 предупреждений, 47 замечаний уровня info**.
- Три реальных Windows-прогона на одном Source (445 обнаружено, 440 принято, 5 отфильтровано): Full — **12 126 мс**, Light — **2 289 мс**, Incremental — **1 967 мс**. Эти первоначальные логи ещё не содержали Track counter.
- Отдельный более поздний Full scan: 445 обнаружено, 440 принято, 437 успешно зарегистрировано/обновлено, **437 уникальных Track ID**, 3 ошибки обработки, Full reconciliation завершён, **8 722 мс**.
- Во время Full scan пользователь одновременно воспроизводил музыку; воспроизведение оставалось плавным, без заметных прерываний.

Результаты runtime-запуска и ограничения описаны в VALIDATION_HISTORY.md. Runtime-проверка подтверждает совместную работу при стабильном воспроизведении, но не подтверждает отдельное фактическое событие defer во время loading/buffering; это поведение покрыто автоматическими тестами.

### Ближайшие проверки и развитие Scanner
1. Автоматические триггеры запуска Scanner и жизненный цикл запуска при старте/изменениях Source.
2. Периодическая Full reconciliation по расписанию.
3. Реальное обнаружение изменений файловой системы и инвалидизация incremental history.
4. Нагрузочная проверка на больших библиотеках: длительность, память, UI responsiveness и влияние на Playback.
5. Сложные сценарии: pause/resume/cancel, потеря доступа, неполное перечисление, ошибки наблюдений/регистрации, повторные запуски и восстановление после аварийного завершения.

Ручной выбор Full, Light и Incremental сохраняется в developer/test UI на период дальнейшей проверки.


## Filesystem change tracking — Issue #9

Целевые автоматические тесты:

```powershell
flutter test test\core\storage\storage_change_history_test.dart
flutter test test\features\media_library\scanner\default_media_library_scanner_test.dart
flutter test test\core\storage\windows
dart analyze lib\core\storage test\core\storage
```

Покрытие включает:
- начальную недействительность истории;
- восстановление baseline только после успешного Full при живом watcher;
- инвалидацию при событиях, ошибке watcher и завершении потока;
- повторное создание watcher без переноса старой валидности;
- инвалидацию при потере доступа к Source и отсутствие watcher на платформе;
- интеграционную последовательность Automatic Full → Incremental → filesystem change → Full.

Windows runtime-проверка ещё не выполнена. Для неё требуется отдельный прогон на Windows:
1. После перезапуска приложения первый Automatic scan должен выбрать Full.
2. После успешного Full следующий Automatic scan без изменений должен выбрать Incremental.
3. Создать, изменить, переименовать и удалить тестовый файл внутри Source; следующий Automatic scan должен выбрать Full.
4. Повторить проверку после перезапуска приложения: первый Automatic scan снова должен выбрать Full.
5. Отдельно проверить восстановление после временной недоступности Source.

Проверка реального overflow системного watcher не задаётся как ручной шаг: его надёжнее покрывать контролируемой ошибкой/завершением потока в тестах. Ни один из перечисленных runtime-сценариев не считается пройденным до фактического запуска на Windows и фиксации результата в `VALIDATION_HISTORY.md`.

## ScanLaunchCoordinator — автоматические триггеры

Новый unit suite:

```powershell
flutter test test/features/media_library/scanner/scan_launch_coordinator_test.dart
```

Покрытые сценарии:
- startup запускает только включённые Sources с доступом `available`;
- повторные события для одного Source не создают дубликаты;
- существующий paused ScanRun не заменяется новым автоматическим запуском;
- ручной запуск отменяет автоматический и ждёт его безопасного завершения;
- ошибка проверки одного Source не блокирует остальные Sources;
- отключение Source отменяет его активную сессию;
- Resume выполняется через per-Source coordinator и не конфликтует с automatic launch;
- Resume отклоняется, если для Source уже есть активная сессия;
- dispose отменяет сессии и дожидается выполняющихся операций запуска;
- ожидающий ручной takeover не может запустить новую сессию после начала dispose.

Всего: **10 unit-тестов**.

### Подтверждённая локальная проверка — 18.12.2026
Пользователь выполнил проверки на рабочей ветке, commit `f36668b2e6a4b617a035f9e42d2cf694623050ee`:
- Целевой suite ScanLaunchCoordinator — **10/10 успешно**.
- Полный `flutter test` — **916/916 успешно**.
- `flutter analyze` — **52 замечания уровня info, 0 warning, 0 error**. Команда завершилась с ненулевым кодом из-за info-замечаний; среди них есть стилевые lint-подсказки и deprecated import в widget test.
- `flutter build windows --debug` — **успешно**.

Автоматическая проверка кода завершена. Runtime-проверка триггеров ScanLaunchCoordinator в Windows-приложении остаётся обязательной и не должна подменяться результатом сборки.

## ScanLaunchCoordinator — подтверждённые Windows runtime smoke tests (18.12.2026)

Ручные сценарии, фактически выполненные пользователем на Windows Debug build:

- [x] Startup: enabled/available Source автоматически запускает ScanRun без нажатия Scan. Подтверждён Incremental ScanRun: 445 discovered, 440 accepted, 437 skipped unchanged, 3 processing error-events, 3 450 ms, completed. Enumeration complete; reconciliation пропущен с причиной NON_FULL_STRATEGY.
- [x] Добавление Source: новая папка Tests автоматически запускает первый scan.
- [x] Disable/enable Source: повторное включение запускает новый automatic scan.
- [x] Access restoration: недоступный Source после восстановления доступа автоматически запускает scan. Повторная проверка подтвердила, что исправление stale unavailable error очищает красное сообщение после восстановления.
- [x] Safe shutdown: закрыть приложение обычной кнопкой окна во время активного Full Scan, затем запустить снова. ScanRun отображается как paused; автоматического resume нет. Нажатие Continue возобновляет ScanRun, который завершился с 440 accepted files и 3 processing errors.
- [x] Ручной Resume после shutdown: подтверждён в рамках предыдущего сценария.

Автоматические проверки, выполненные пользователем на commit f36668b2e6a4b617a035f9e42d2cf694623050ee:
- flutter test test/features/media_library/scanner/scan_launch_coordinator_test.dart — **10/10**.
- flutter test — **916/916**.
- flutter analyze — **52 info, 0 warning, 0 error** (exit code 1 из-за info).
- flutter build windows --debug — успешно.

**Не заявлять как выполненное:** отдельный ручной runtime-тест takeover (ручной Scan во время automatic ScanRun) и независимый разбор диагностического лога прерванного Full Scan. Конфликт ручного/автоматического запуска и shutdown races покрыты unit-тестами.

Этот milestone считается завершённым; периодический Full, filesystem watcher, large-library benchmark и расширенные recovery cases остаются отдельными задачами.


## Android — первый запуск на физическом устройстве

Первый smoke test (19.12.2026):

- Устройство: Android 15 / API 35 / arm64.
- Команда: `flutter run -d 45640faf`.
- Ожидаемый результат: Debug APK собирается, устанавливается и запускается на телефоне.
- Выходной файл: `build/app/outputs/flutter-apk/app-debug.apk` (относительно каталога `app`).
- Пользователь подтвердил успешную сборку, установку, запуск с launcher icon и базовую проверку открытия/воспроизведения аудиофайла.
- Сообщённый размер Debug APK: около 221 MB; не использовать его как оценку Release размера.

**Известные ограничения, обнаруженные в первом запуске:** мобильная компоновка пока не реализована: длинные подписи переносятся по буквам, элементы управления выходят за границы экрана, в частности зафиксирован RenderFlex overflow до 160 px в `player_screen.dart`. Приложение не считается Android-ready. Этот smoke test не подтверждает Android SAF, полное сканирование музыкальной библиотеки, фоновое воспроизведение/сервис или производительность.

Для повторного запуска на подключённом устройстве:

```powershell
flutter devices
flutter run -d <device-id>
```

Запуск с иконки телефона происходит независимо от консоли; чтобы видеть Dart/Flutter runtime logs, запускайте приложение через `flutter run`.


## Periodic Full reconciliation — implementation (Issue #8)

Implemented on the work branch; local validation pending. An app-lifetime scheduler checks immediately after startup recovery and then hourly while the app is running. The existing strategy policy owns the configurable 30-day Full interval; hourly checks do not imply hourly Full scans. Missing/invalid baselines and failed previous Full attempts remain the startup automatic policy's responsibility. The periodic path launches only when the interval is due, for enabled available Sources, and does not replace active or paused runs. It defers during playback loading/buffering and retries on a later tick. Manual requests retain priority through the launch coordinator. Full completion and baseline updates remain governed by the existing atomic coverage/reconciliation contract. No OS background service is introduced.

Validation still required: run the scheduler and coordinator tests, full suite, analyze and Windows build locally. Runtime periodic scheduling and recovery have not yet been verified. Issue #8 remains open until validation is complete.

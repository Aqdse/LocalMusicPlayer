import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:local_music_player/core/storage/storage_exception.dart';
import 'package:local_music_player/core/storage/storage_file_operation_result.dart';
import 'package:local_music_player/core/storage/storage_resource_ref.dart';
import 'package:local_music_player/core/storage/windows/windows_storage_file_operations.dart';

const _channel = MethodChannel('local_music_player/storage_file_operations');

const _source = StorageFileRef(
  locator: r'C:\Music\track.mp3',
  normalizedLocator: r'C:\Music\track.mp3',
);

const _destination = StorageFolderRef(
  locator: r'C:\Archive',
  normalizedLocator: r'C:\Archive',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late WindowsStorageFileOperations operations;

  setUp(() {
    operations = WindowsStorageFileOperations(channel: _channel);
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
  });

  group('WindowsStorageFileOperations', () {
    group('moveFile', () {
      test(
        'sends source and destination paths to the native channel',
        () async {
          late MethodCall receivedCall;

          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(_channel, (call) async {
                receivedCall = call;

                return <String, Object?>{
                  'status': 'moved',
                  'sourceStatus': 'doesNotExist',
                  'destinationStatus': 'exists',
                  'destination': call.arguments['destination'],
                };
              });

          final result = await operations.moveFile(
            source: _source,
            destination: _destination,
          );

          final expectedDestination = p.normalize(
            p.absolute(p.join(_destination.locator, 'track.mp3')),
          );

          expect(receivedCall.method, 'moveFile');
          expect(receivedCall.arguments['source'], _source.locator);
          expect(receivedCall.arguments['destination'], expectedDestination);

          expect(result.status, StorageMoveStatus.moved);
          expect(result.sourceStatus, StorageExistenceStatus.doesNotExist);
          expect(result.destinationStatus, StorageExistenceStatus.exists);
          expect(result.destination?.locator, expectedDestination);
          expect(result.destination?.normalizedLocator, expectedDestination);
        },
      );

      test(
        'preserves notMoved result when destination already exists',
        () async {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(_channel, (call) async {
                return <String, Object?>{
                  'status': 'notMoved',
                  'sourceStatus': 'exists',
                  'destinationStatus': 'exists',
                  'destination': null,
                };
              });

          final result = await operations.moveFile(
            source: _source,
            destination: _destination,
          );

          expect(result.status, StorageMoveStatus.notMoved);
          expect(result.sourceStatus, StorageExistenceStatus.exists);
          expect(result.destinationStatus, StorageExistenceStatus.exists);
          expect(result.destination, isNull);
        },
      );

      test('preserves partial move result', () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(_channel, (call) async {
              return <String, Object?>{
                'status': 'partial',
                'sourceStatus': 'exists',
                'destinationStatus': 'exists',
                'destination': r'C:\Archive\track.mp3',
              };
            });

        final result = await operations.moveFile(
          source: _source,
          destination: _destination,
        );

        expect(result.status, StorageMoveStatus.partial);
        expect(result.sourceStatus, StorageExistenceStatus.exists);
        expect(result.destinationStatus, StorageExistenceStatus.exists);
        expect(result.destination?.locator, r'C:\Archive\track.mp3');
      });

      test(
        'rejects moved result with an unexpected destination path',
        () async {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(_channel, (call) async {
                return <String, Object?>{
                  'status': 'moved',
                  'sourceStatus': 'doesNotExist',
                  'destinationStatus': 'exists',
                  'destination': r'C:\Archive\other.mp3',
                };
              });

          await expectLater(
            operations.moveFile(source: _source, destination: _destination),
            throwsA(
              isA<StorageException>().having(
                (error) => error.code,
                'code',
                StorageErrorCode.unknown,
              ),
            ),
          );
        },
      );

      test('rejects notMoved result when destination does not exist', () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(_channel, (call) async {
              return <String, Object?>{
                'status': 'notMoved',
                'sourceStatus': 'exists',
                'destinationStatus': 'doesNotExist',
                'destination': null,
              };
            });

        await expectLater(
          operations.moveFile(source: _source, destination: _destination),
          throwsA(
            isA<StorageException>().having(
              (error) => error.code,
              'code',
              StorageErrorCode.unknown,
            ),
          ),
        );
      });

      test('rejects an unknown source existence status', () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(_channel, (call) async {
              return <String, Object?>{
                'status': 'notMoved',
                'sourceStatus': 'unexpected',
                'destinationStatus': 'exists',
                'destination': null,
              };
            });

        await expectLater(
          operations.moveFile(source: _source, destination: _destination),
          throwsA(
            isA<StorageException>().having(
              (error) => error.code,
              'code',
              StorageErrorCode.unknown,
            ),
          ),
        );
      });

      test('rejects an unknown destination existence status', () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(_channel, (call) async {
              return <String, Object?>{
                'status': 'notMoved',
                'sourceStatus': 'exists',
                'destinationStatus': 'unexpected',
                'destination': null,
              };
            });

        await expectLater(
          operations.moveFile(source: _source, destination: _destination),
          throwsA(
            isA<StorageException>().having(
              (error) => error.code,
              'code',
              StorageErrorCode.unknown,
            ),
          ),
        );
      });

      test('rejects an empty native move response', () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(_channel, (call) async {
              return null;
            });

        await expectLater(
          operations.moveFile(source: _source, destination: _destination),
          throwsA(
            isA<StorageException>().having(
              (error) => error.code,
              'code',
              StorageErrorCode.unknown,
            ),
          ),
        );
      });

      test('rejects a malformed native move response', () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(_channel, (call) async {
              return <String, Object?>{'destination': null};
            });

        await expectLater(
          operations.moveFile(source: _source, destination: _destination),
          throwsA(
            isA<StorageException>().having(
              (error) => error.code,
              'code',
              StorageErrorCode.unknown,
            ),
          ),
        );
      });
    });

    group('deleteFile', () {
      test('requests deletion through the Recycle Bin by default', () async {
        late MethodCall receivedCall;

        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(_channel, (call) async {
              receivedCall = call;

              return <String, Object?>{
                'status': 'deleted',
                'mode': 'recycleBin',
              };
            });

        final result = await operations.deleteFile(file: _source);

        expect(receivedCall.method, 'deleteFile');
        expect(receivedCall.arguments['file'], _source.locator);
        expect(receivedCall.arguments['mode'], 'recycleBin');

        expect(result.status, StorageDeleteStatus.deleted);
        expect(result.mode, StorageDeleteMode.recycleBin);
        expect(result.isDeleted, isTrue);
      });

      test('supports explicitly requested permanent deletion', () async {
        late MethodCall receivedCall;

        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(_channel, (call) async {
              receivedCall = call;

              return <String, Object?>{
                'status': 'deleted',
                'mode': 'permanent',
              };
            });

        final result = await operations.deleteFile(
          file: _source,
          mode: StorageDeleteMode.permanent,
        );

        expect(receivedCall.arguments['mode'], 'permanent');
        expect(result.status, StorageDeleteStatus.deleted);
        expect(result.mode, StorageDeleteMode.permanent);
      });

      test('preserves notDeleted result', () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(_channel, (call) async {
              return <String, Object?>{
                'status': 'notDeleted',
                'mode': 'recycleBin',
              };
            });

        final result = await operations.deleteFile(file: _source);

        expect(result.status, StorageDeleteStatus.notDeleted);
        expect(result.isDeleted, isFalse);
      });

      test('rejects a different delete mode in the native response', () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(_channel, (call) async {
              return <String, Object?>{
                'status': 'deleted',
                'mode': 'permanent',
              };
            });

        await expectLater(
          operations.deleteFile(file: _source),
          throwsA(
            isA<StorageException>().having(
              (error) => error.code,
              'code',
              StorageErrorCode.unknown,
            ),
          ),
        );
      });

      test('rejects an empty native delete response', () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(_channel, (call) async {
              return null;
            });

        await expectLater(
          operations.deleteFile(file: _source),
          throwsA(
            isA<StorageException>().having(
              (error) => error.code,
              'code',
              StorageErrorCode.unknown,
            ),
          ),
        );
      });
    });

    group('error handling', () {
      test('maps native permissionDenied error to StorageException', () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(_channel, (call) async {
              throw PlatformException(
                code: 'permissionDenied',
                message: 'Access denied.',
              );
            });

        await expectLater(
          operations.deleteFile(file: _source),
          throwsA(
            isA<StorageException>().having(
              (error) => error.code,
              'code',
              StorageErrorCode.permissionDenied,
            ),
          ),
        );
      });

      test('maps native notFound error to StorageException', () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(_channel, (call) async {
              throw PlatformException(
                code: 'notFound',
                message: 'File not found.',
              );
            });

        await expectLater(
          operations.deleteFile(file: _source),
          throwsA(
            isA<StorageException>().having(
              (error) => error.code,
              'code',
              StorageErrorCode.notFound,
            ),
          ),
        );
      });

      test('maps unknown native error to StorageErrorCode.unknown', () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(_channel, (call) async {
              throw PlatformException(
                code: 'unexpectedNativeError',
                message: 'Unexpected error.',
              );
            });

        await expectLater(
          operations.deleteFile(file: _source),
          throwsA(
            isA<StorageException>().having(
              (error) => error.code,
              'code',
              StorageErrorCode.unknown,
            ),
          ),
        );
      });

      test('rejects an invalid native move status', () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(_channel, (call) async {
              return <String, Object?>{
                'status': 'unexpected',
                'sourceStatus': 'exists',
                'destinationStatus': 'exists',
                'destination': null,
              };
            });

        await expectLater(
          operations.moveFile(source: _source, destination: _destination),
          throwsA(
            isA<StorageException>().having(
              (error) => error.code,
              'code',
              StorageErrorCode.unknown,
            ),
          ),
        );
      });
    });
  });
}

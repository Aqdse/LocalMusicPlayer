
#ifndef RUNNER_WINDOWS_STORAGE_FILE_OPERATIONS_CHANNEL_H_
#define RUNNER_WINDOWS_STORAGE_FILE_OPERATIONS_CHANNEL_H_

#include <flutter/flutter_engine.h>
#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>

#include <memory>

namespace windows_storage {

// Connects Dart StorageFileOperations to native Windows file operations.
class WindowsStorageFileOperationsChannel {
 public:
  explicit WindowsStorageFileOperationsChannel(flutter::FlutterEngine* engine);

  WindowsStorageFileOperationsChannel(
      const WindowsStorageFileOperationsChannel&) = delete;
  WindowsStorageFileOperationsChannel& operator=(
      const WindowsStorageFileOperationsChannel&) = delete;

  ~WindowsStorageFileOperationsChannel();

  // Stops accepting new requests and prevents replies from reaching a
  // Flutter engine that is shutting down.
  void Shutdown();

 private:
  class State;

  std::shared_ptr<State> state_;
  std::unique_ptr<
      flutter::MethodChannel<flutter::EncodableValue>> channel_;
};

}  // namespace windows_storage

#endif  // RUNNER_WINDOWS_STORAGE_FILE_OPERATIONS_CHANNEL_H_

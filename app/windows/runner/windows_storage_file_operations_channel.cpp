
#include "windows_storage_file_operations_channel.h"

#include "windows_storage_file_operations.h"

#include <windows.h>

#include <flutter/method_call.h>

#include <atomic>
#include <climits>
#include <deque>
#include <functional>
#include <memory>
#include <mutex>
#include <new>
#include <optional>
#include <string>
#include <utility>
#include <variant>

namespace windows_storage {
namespace {

using Encodable = flutter::EncodableValue;
using EncodableMap = flutter::EncodableMap;
using MethodResult = flutter::MethodResult<Encodable>;

constexpr char kChannelName[] =
    "local_music_player/storage_file_operations";

std::optional<std::string> GetString(
    const flutter::EncodableMap& arguments,
    const char* key) {
  const auto it = arguments.find(Encodable(key));

  if (it == arguments.end()) {
    return std::nullopt;
  }

  const auto* value = std::get_if<std::string>(&it->second);

  if (value == nullptr) {
    return std::nullopt;
  }

  return *value;
}

bool Utf8ToWide(const std::string& input, std::wstring* output) {
  if (output == nullptr || input.empty()) {
    return false;
  }

  if (input.size() > static_cast<size_t>(INT_MAX)) {
    return false;
  }

  const int input_size = static_cast<int>(input.size());

  const int required = ::MultiByteToWideChar(
      CP_UTF8,
      MB_ERR_INVALID_CHARS,
      input.data(),
      input_size,
      nullptr,
      0);

  if (required <= 0) {
    return false;
  }

  std::wstring converted(static_cast<size_t>(required), L'\0');

  const int written = ::MultiByteToWideChar(
      CP_UTF8,
      MB_ERR_INVALID_CHARS,
      input.data(),
      input_size,
      converted.data(),
      required);

  if (written != required) {
    return false;
  }

  *output = std::move(converted);
  return true;
}

const char* StorageErrorCode(DWORD error) {
  switch (error) {
    case ERROR_FILE_NOT_FOUND:
    case ERROR_PATH_NOT_FOUND:
      return "notFound";

    case ERROR_ALREADY_EXISTS:
    case ERROR_FILE_EXISTS:
      return "alreadyExists";

    case ERROR_ACCESS_DENIED:
    case ERROR_SHARING_VIOLATION:
    case ERROR_LOCK_VIOLATION:
      return "permissionDenied";

    case ERROR_NOT_SUPPORTED:
    case ERROR_CALL_NOT_IMPLEMENTED:
      return "unsupportedOperation";

    case ERROR_INVALID_PARAMETER:
    case ERROR_INVALID_NAME:
    case ERROR_DIRECTORY:
      return "invalidResource";

    case ERROR_CANCELLED:
      return "ioError";

    default:
      return "ioError";
  }
}

const char* ExistenceStatusName(FileState state) {
  switch (state) {
    case FileState::exists:
      return "exists";

    case FileState::does_not_exist:
      return "doesNotExist";

    case FileState::unknown:
    default:
      return "unknown";
  }
}

EncodableMap MakeMoveResponse(
    const char* status,
    FileState source_state,
    FileState destination_state,
    const std::optional<std::string>& destination) {
  EncodableMap response;

  response[Encodable("status")] = Encodable(status);

  response[Encodable("sourceStatus")] =
      Encodable(ExistenceStatusName(source_state));

  response[Encodable("destinationStatus")] =
      Encodable(ExistenceStatusName(destination_state));

  if (destination.has_value()) {
    response[Encodable("destination")] = Encodable(*destination);
  } else {
    response[Encodable("destination")] = Encodable();
  }

  return response;
}

EncodableMap MakeDeleteResponse(
    const char* status,
    const char* mode) {
  EncodableMap response;

  response[Encodable("status")] = Encodable(status);
  response[Encodable("mode")] = Encodable(mode);

  return response;
}

}  // namespace

class WindowsStorageFileOperationsChannel::State final
    : public std::enable_shared_from_this<
          WindowsStorageFileOperationsChannel::State> {
 public:
  explicit State(flutter::FlutterEngine* engine)
      : engine_(engine) {}

  ~State() {
    if (wake_event_ != nullptr) {
      ::CloseHandle(wake_event_);
    }

    if (startup_event_ != nullptr) {
      ::CloseHandle(startup_event_);
    }
  }

  bool Start() {
    wake_event_ = ::CreateEventW(nullptr, TRUE, FALSE, nullptr);

    if (wake_event_ == nullptr) {
      startup_error_ = ::GetLastError();
      return false;
    }

    startup_event_ = ::CreateEventW(nullptr, TRUE, FALSE, nullptr);

    if (startup_event_ == nullptr) {
      startup_error_ = ::GetLastError();
      return false;
    }

    auto* context =
        new (std::nothrow) std::shared_ptr<State>(shared_from_this());

    if (context == nullptr) {
      startup_error_ = ERROR_NOT_ENOUGH_MEMORY;
      return false;
    }

    HANDLE thread = ::CreateThread(
        nullptr,
        0,
        &State::ThreadEntry,
        context,
        0,
        nullptr);

    if (thread == nullptr) {
      startup_error_ = ::GetLastError();
      delete context;
      return false;
    }

    ::CloseHandle(thread);

    const DWORD wait_result =
        ::WaitForSingleObject(startup_event_, INFINITE);

    if (wait_result != WAIT_OBJECT_0) {
      startup_error_ = wait_result == WAIT_FAILED
          ? ::GetLastError()
          : ERROR_GEN_FAILURE;

      Shutdown();
      return false;
    }

    return worker_ready_;
  }

  DWORD startup_error() const {
    return startup_error_.load();
  }

  void Shutdown() {
    {
      std::lock_guard<std::mutex> lock(mutex_);

      shutting_down_ = true;
      worker_ready_ = false;
      engine_ = nullptr;
      tasks_.clear();
    }

    if (wake_event_ != nullptr) {
      ::SetEvent(wake_event_);
    }
  }

  void Handle(
      const flutter::MethodCall<Encodable>& call,
      std::unique_ptr<MethodResult> result) {
    if (!result) {
      return;
    }

    const auto* arguments =
        std::get_if<flutter::EncodableMap>(call.arguments());

    if (arguments == nullptr) {
      result->Error(
          "invalidResource",
          "Expected a map of arguments.");
      return;
    }

    auto shared_result =
        std::shared_ptr<MethodResult>(std::move(result));

    if (call.method_name() == "moveFile") {
      HandleMove(*arguments, std::move(shared_result));
      return;
    }

    if (call.method_name() == "deleteFile") {
      HandleDelete(*arguments, std::move(shared_result));
      return;
    }

    shared_result->NotImplemented();
  }

 private:
  using Task = std::function<void()>;
  using FailureHandler = std::function<void()>;

  struct QueuedTask {
    Task run;
    FailureHandler on_failure;
  };

  static DWORD WINAPI ThreadEntry(void* parameter) {
    std::unique_ptr<std::shared_ptr<State>> context(
        static_cast<std::shared_ptr<State>*>(parameter));

    std::shared_ptr<State> state = *context;
    state->WorkerMain();

    return 0;
  }

  void ReportAbandonedTasks(std::deque<QueuedTask> abandoned_tasks) {
    for (auto& task : abandoned_tasks) {
      try {
        if (task.on_failure) {
          task.on_failure();
        }
      } catch (...) {
        // Failure reporting for one task must not affect other tasks.
      }
    }
  }

  void WorkerMain() {
    const HRESULT com_result =
        ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

    if (FAILED(com_result)) {
      startup_error_ = ERROR_GEN_FAILURE;
      worker_ready_ = false;
      ::SetEvent(startup_event_);
      return;
    }

    {
      std::lock_guard<std::mutex> lock(mutex_);

      if (!shutting_down_) {
        worker_ready_ = true;
      }
    }

    ::SetEvent(startup_event_);

    bool running = true;
    bool unexpected_failure = false;

    while (running) {
      const DWORD wait_result = ::MsgWaitForMultipleObjectsEx(
          1,
          &wake_event_,
          INFINITE,
          QS_ALLINPUT,
          MWMO_INPUTAVAILABLE);

      if (wait_result == WAIT_OBJECT_0) {
        if (::ResetEvent(wake_event_) == FALSE) {
          unexpected_failure = true;
          running = false;
          continue;
        }

        for (;;) {
          QueuedTask queued_task;

          {
            std::lock_guard<std::mutex> lock(mutex_);

            if (shutting_down_) {
              tasks_.clear();
              running = false;
              break;
            }

            if (tasks_.empty()) {
              break;
            }

            queued_task = std::move(tasks_.front());
            tasks_.pop_front();
          }

          try {
            queued_task.run();
          } catch (...) {
            try {
              if (queued_task.on_failure) {
                queued_task.on_failure();
              }
            } catch (...) {
              // Keep the worker alive if failure reporting also fails.
            }
          }
        }
      } else if (wait_result == WAIT_OBJECT_0 + 1) {
        MSG message;

        while (::PeekMessageW(
            &message,
            nullptr,
            0,
            0,
            PM_REMOVE)) {
          ::TranslateMessage(&message);
          ::DispatchMessageW(&message);
        }
      } else {
        // WAIT_FAILED provides a Win32 error. Any other unexpected
        // result is treated as a generic worker failure.
        const DWORD wait_error = wait_result == WAIT_FAILED
            ? ::GetLastError()
            : ERROR_GEN_FAILURE;

        startup_error_ = wait_error;
        unexpected_failure = true;
        running = false;
      }
    }

    ::CoUninitialize();

    std::deque<QueuedTask> abandoned_tasks;

    {
      std::lock_guard<std::mutex> lock(mutex_);

      worker_ready_ = false;

      if (unexpected_failure && !shutting_down_) {
        abandoned_tasks.swap(tasks_);
      } else {
        tasks_.clear();
      }
    }

    ReportAbandonedTasks(std::move(abandoned_tasks));
  }

  bool Enqueue(QueuedTask task) {
    std::lock_guard<std::mutex> lock(mutex_);

    if (shutting_down_ || !worker_ready_ ||
        wake_event_ == nullptr) {
      return false;
    }

    tasks_.push_back(std::move(task));

    if (::SetEvent(wake_event_) == FALSE) {
      tasks_.pop_back();
      return false;
    }

    return true;
  }

  void PostReply(
      const std::shared_ptr<MethodResult>& result,
      Encodable response) {
    std::lock_guard<std::mutex> lock(mutex_);

    if (shutting_down_ || engine_ == nullptr) {
      return;
    }

    std::weak_ptr<State> weak_state = weak_from_this();

    engine_->PostPlatformThreadTask(
        [weak_state, result, response = std::move(response)]() mutable {
          const auto state = weak_state.lock();

          if (!state || state->shutting_down_) {
            return;
          }

          result->Success(response);
        });
  }

  void PostError(
      const std::shared_ptr<MethodResult>& result,
      DWORD error,
      const char* message) {
    std::lock_guard<std::mutex> lock(mutex_);

    if (shutting_down_ || engine_ == nullptr) {
      return;
    }

    std::weak_ptr<State> weak_state = weak_from_this();
    const std::string code = StorageErrorCode(error);

    engine_->PostPlatformThreadTask(
        [weak_state, result, code, message = std::string(message)]() {
          const auto state = weak_state.lock();

          if (!state || state->shutting_down_) {
            return;
          }

          result->Error(code, message);
        });
  }

  void PostUnexpectedFailure(
      const std::shared_ptr<MethodResult>& result) {
    PostError(
        result,
        ERROR_GEN_FAILURE,
        "Unexpected error during Windows file operation.");
  }

  void HandleMove(
      const flutter::EncodableMap& arguments,
      std::shared_ptr<MethodResult> result) {
    const auto source_value = GetString(arguments, "source");
    const auto destination_value =
        GetString(arguments, "destination");

    if (!source_value || !destination_value) {
      result->Error(
          "invalidResource",
          "Move requires source and destination strings.");
      return;
    }

    std::wstring source;
    std::wstring destination;

    if (!Utf8ToWide(*source_value, &source) ||
        !Utf8ToWide(*destination_value, &destination)) {
      result->Error(
          "invalidResource",
          "Move paths must be valid non-empty UTF-8 strings.");
      return;
    }

    const auto self = shared_from_this();

    QueuedTask queued_task;

    queued_task.run =
        [self,
         result,
         source = std::move(source),
         destination = std::move(destination),
         destination_value = *destination_value]() {
          const MoveResult native_result =
              windows_storage::MoveFile(source, destination);

          if (native_result.error_code == ERROR_ALREADY_EXISTS ||
              native_result.error_code == ERROR_FILE_EXISTS) {
            self->PostReply(
                result,
                Encodable(MakeMoveResponse(
                    "notMoved",
                    native_result.source_state,
                    native_result.destination_state,
                    std::nullopt)));
            return;
          }

          if (native_result.error_code == ERROR_SUCCESS &&
              native_result.source_state == FileState::does_not_exist &&
              native_result.destination_state == FileState::exists) {
            self->PostReply(
                result,
                Encodable(MakeMoveResponse(
                    "moved",
                    native_result.source_state,
                    native_result.destination_state,
                    destination_value)));
            return;
          }

          if (native_result.source_state == FileState::exists &&
                native_result.destination_state == FileState::exists &&
                native_result.error_code != ERROR_SUCCESS) {
              self->PostReply(result, Encodable(MakeMoveResponse(
                  "unknown", native_result.source_state,
                  native_result.destination_state, std::nullopt)));
              return;
            }

          if (native_result.error_code != ERROR_SUCCESS) {
            self->PostError(
                result,
                native_result.error_code,
                "Windows could not move the file.");
            return;
          }

          self->PostReply(
              result,
              Encodable(MakeMoveResponse(
                  "unknown",
                  native_result.source_state,
                  native_result.destination_state,
                  std::nullopt)));
        };

    queued_task.on_failure = [self, result]() {
      self->PostUnexpectedFailure(result);
    };

    if (!Enqueue(std::move(queued_task))) {
      result->Error(
          "ioError",
          "Windows file operation worker is unavailable.");
    }
  }

  void HandleDelete(
      const flutter::EncodableMap& arguments,
      std::shared_ptr<MethodResult> result) {
    const auto file_value = GetString(arguments, "file");
    const auto mode_value = GetString(arguments, "mode");

    if (!file_value || !mode_value) {
      result->Error(
          "invalidResource",
          "Delete requires file and mode strings.");
      return;
    }

    const bool recycle_bin = *mode_value == "recycleBin";

    if (!recycle_bin && *mode_value != "permanent") {
      result->Error(
          "invalidResource",
          "Delete mode must be recycleBin or permanent.");
      return;
    }

    std::wstring path;

    if (!Utf8ToWide(*file_value, &path)) {
      result->Error(
          "invalidResource",
          "Delete path must be a valid non-empty UTF-8 string.");
      return;
    }

    const auto self = shared_from_this();
    const std::string mode = *mode_value;

    QueuedTask queued_task;

    queued_task.run = [self, result, path = std::move(path),
                       recycle_bin, mode]() {
      const DeleteResult native_result =
          windows_storage::DeleteFile(path, recycle_bin);

      if (native_result.error_code == ERROR_SUCCESS &&
          native_result.file_state == FileState::does_not_exist) {
        self->PostReply(
            result,
            Encodable(MakeDeleteResponse(
                "deleted",
                mode.c_str())));
        return;
      }

      if (native_result.error_code != ERROR_SUCCESS) {
        self->PostError(
            result,
            native_result.error_code,
            "Windows could not complete the requested deletion.");
        return;
      }

      if (native_result.file_state == FileState::exists) {
        self->PostReply(
            result,
            Encodable(MakeDeleteResponse(
                "notDeleted",
                mode.c_str())));
        return;
      }

      self->PostReply(
          result,
          Encodable(MakeDeleteResponse(
              "unknown",
              mode.c_str())));
    };

    queued_task.on_failure = [self, result]() {
      self->PostUnexpectedFailure(result);
    };

    if (!Enqueue(std::move(queued_task))) {
      result->Error(
          "ioError",
          "Windows file operation worker is unavailable.");
    }
  }

  flutter::FlutterEngine* engine_ = nullptr;

  HANDLE wake_event_ = nullptr;
  HANDLE startup_event_ = nullptr;

  std::mutex mutex_;
  std::deque<QueuedTask> tasks_;

  std::atomic<bool> shutting_down_{false};
  std::atomic<bool> worker_ready_{false};
  std::atomic<DWORD> startup_error_{ERROR_SUCCESS};
};

WindowsStorageFileOperationsChannel::
    WindowsStorageFileOperationsChannel(flutter::FlutterEngine* engine) {
  if (engine == nullptr) {
    return;
  }

  state_ = std::make_shared<State>(engine);
  const bool worker_started = state_->Start();
  const DWORD startup_error = state_->startup_error();

  channel_ =
      std::make_unique<
          flutter::MethodChannel<flutter::EncodableValue>>(
          engine->messenger(),
          kChannelName,
          &flutter::StandardMethodCodec::GetInstance());

  const std::weak_ptr<State> weak_state = state_;

  channel_->SetMethodCallHandler(
      [weak_state, worker_started, startup_error](
          const flutter::MethodCall<flutter::EncodableValue>& call,
          std::unique_ptr<flutter::MethodResult<
              flutter::EncodableValue>> result) {
        const auto state = weak_state.lock();

        if (!state) {
          result->Error(
              "ioError",
              "Storage channel is unavailable.");
          return;
        }

        if (!worker_started) {
          const std::string message =
              startup_error == ERROR_SUCCESS
                  ? "Windows storage worker could not start."
                  : "Windows storage worker could not start. Win32 error: " +
                        std::to_string(startup_error);

          result->Error("ioError", message);
          return;
        }

        state->Handle(call, std::move(result));
      });
}

WindowsStorageFileOperationsChannel::
    ~WindowsStorageFileOperationsChannel() {
  Shutdown();
}

void WindowsStorageFileOperationsChannel::Shutdown() {
  if (channel_) {
    channel_->SetMethodCallHandler(nullptr);
    channel_.reset();
  }

  if (state_) {
    state_->Shutdown();
    state_.reset();
  }
}

}  // namespace windows_storage

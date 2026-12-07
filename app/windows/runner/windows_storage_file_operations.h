
#ifndef RUNNER_WINDOWS_STORAGE_FILE_OPERATIONS_H_
#define RUNNER_WINDOWS_STORAGE_FILE_OPERATIONS_H_

#include <windows.h>

#include <string>

namespace windows_storage {

enum class FileState {
  exists,
  does_not_exist,
  unknown,
};

// Result of a Windows file move operation.
struct MoveResult {
  DWORD error_code = ERROR_SUCCESS;
  FileState source_state = FileState::unknown;
  FileState destination_state = FileState::unknown;
};

// Result of a Windows file deletion operation.
struct DeleteResult {
  DWORD error_code = ERROR_SUCCESS;
  FileState file_state = FileState::unknown;
};

// Moves a file without overwriting an existing destination.
// Cross-volume moves are supported through the Windows copy/delete behavior.
// The caller must pass absolute filesystem paths.
MoveResult MoveFile(const std::wstring& source,
                    const std::wstring& destination);

// Deletes a file using the requested mode.
// recycle_bin=true requires the file to be moved to the Windows Recycle Bin.
// It must never fall back to permanent deletion.
DeleteResult DeleteFile(const std::wstring& path, bool recycle_bin);

}  // namespace windows_storage

#endif  // RUNNER_WINDOWS_STORAGE_FILE_OPERATIONS_H_

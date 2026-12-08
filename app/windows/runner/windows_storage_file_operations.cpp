
#include "windows_storage_file_operations.h"

#include <objbase.h>
#include <shobjidl.h>
#include <shlobj.h>
#include <wrl/client.h>

namespace windows_storage {
namespace {

using Microsoft::WRL::ComPtr;

FileState QueryFileState(const std::wstring& path,
                         DWORD* error_code,
                         DWORD* attributes = nullptr) {
  const DWORD value = ::GetFileAttributesW(path.c_str());

  if (value != INVALID_FILE_ATTRIBUTES) {
    if (attributes != nullptr) {
      *attributes = value;
    }
    if (error_code != nullptr) {
      *error_code = ERROR_SUCCESS;
    }
    return FileState::exists;
  }

  const DWORD error = ::GetLastError();

  if (error_code != nullptr) {
    *error_code = error;
  }

  if (error == ERROR_FILE_NOT_FOUND ||
      error == ERROR_PATH_NOT_FOUND) {
    return FileState::does_not_exist;
  }

  return FileState::unknown;
}

DWORD HResultToWin32(HRESULT result) {
  if (HRESULT_FACILITY(result) == FACILITY_WIN32) {
    return HRESULT_CODE(result);
  }

  return ERROR_GEN_FAILURE;
}

class ComApartment final {
 public:
  explicit ComApartment(HRESULT* result)
      : initialized_(false) {
    const HRESULT hr =
        ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

    if (result != nullptr) {
      *result = hr;
    }

    initialized_ = SUCCEEDED(hr);
  }

  ~ComApartment() {
    if (initialized_) {
      ::CoUninitialize();
    }
  }

  ComApartment(const ComApartment&) = delete;
  ComApartment& operator=(const ComApartment&) = delete;

 private:
  bool initialized_;
};

}  // namespace

MoveResult MoveFile(const std::wstring& source,
                    const std::wstring& destination) {
  MoveResult result;

  if (source.empty() || destination.empty()) {
    result.error_code = ERROR_INVALID_PARAMETER;
    return result;
  }

  DWORD source_error = ERROR_SUCCESS;
  DWORD source_attributes = INVALID_FILE_ATTRIBUTES;

  result.source_state =
      QueryFileState(source, &source_error, &source_attributes);

  DWORD destination_error = ERROR_SUCCESS;
  result.destination_state =
      QueryFileState(destination, &destination_error);

  if (result.source_state == FileState::does_not_exist) {
    result.error_code = ERROR_FILE_NOT_FOUND;
    return result;
  }

  if (result.source_state == FileState::unknown) {
    result.error_code = source_error;
    return result;
  }

  if ((source_attributes & FILE_ATTRIBUTE_DIRECTORY) != 0) {
    result.error_code = ERROR_DIRECTORY;
    return result;
  }

  if (result.destination_state == FileState::exists) {
    result.error_code = ERROR_ALREADY_EXISTS;
    return result;
  }

  if (result.destination_state == FileState::unknown) {
    result.error_code = destination_error;
    return result;
  }

  const BOOL moved = ::MoveFileExW(
      source.c_str(),
      destination.c_str(),
      MOVEFILE_COPY_ALLOWED);

  if (moved == FALSE) {
    result.error_code = ::GetLastError();
  }

  result.source_state = QueryFileState(source, &source_error);
  result.destination_state =
      QueryFileState(destination, &destination_error);

  if (moved != FALSE) {
    result.error_code = ERROR_SUCCESS;
  }

  return result;
}

DeleteResult DeleteFile(const std::wstring& path, bool recycle_bin) {
  DeleteResult result;

  if (path.empty()) {
    result.error_code = ERROR_INVALID_PARAMETER;
    return result;
  }

  DWORD initial_error = ERROR_SUCCESS;
  DWORD attributes = INVALID_FILE_ATTRIBUTES;

  result.file_state =
      QueryFileState(path, &initial_error, &attributes);

  if (result.file_state == FileState::does_not_exist) {
    result.error_code = ERROR_SUCCESS;
    return result;
  }

  if (result.file_state == FileState::unknown) {
    result.error_code = initial_error;
    return result;
  }

  if ((attributes & FILE_ATTRIBUTE_DIRECTORY) != 0) {
    result.error_code = ERROR_DIRECTORY;
    return result;
  }

  if (!recycle_bin) {
    if (::DeleteFileW(path.c_str()) == FALSE) {
      result.error_code = ::GetLastError();
    }

    DWORD final_error = ERROR_SUCCESS;
    result.file_state = QueryFileState(path, &final_error);

    if (result.file_state == FileState::does_not_exist) {
      result.error_code = ERROR_SUCCESS;
    } else if (result.file_state == FileState::unknown &&
               result.error_code == ERROR_SUCCESS) {
      result.error_code = final_error;
    } else if (result.file_state == FileState::exists &&
               result.error_code == ERROR_SUCCESS) {
      result.error_code = ERROR_GEN_FAILURE;
    }

    return result;
  }

  HRESULT com_result = E_FAIL;
  ComApartment apartment(&com_result);

  if (FAILED(com_result)) {
    result.error_code = HResultToWin32(com_result);
    return result;
  }

  ComPtr<IShellItem> shell_item;

  HRESULT hr = ::SHCreateItemFromParsingName(
      path.c_str(),
      nullptr,
      IID_PPV_ARGS(&shell_item));

  if (SUCCEEDED(hr)) {
    ComPtr<IFileOperation> operation;

    hr = ::CoCreateInstance(
        CLSID_FileOperation,
        nullptr,
        CLSCTX_INPROC_SERVER,
        IID_PPV_ARGS(&operation));

    if (SUCCEEDED(hr)) {
      const FILEOP_FLAGS flags =
        static_cast<FILEOP_FLAGS>(
            FOF_NO_UI | FOF_ALLOWUNDO | FOFX_RECYCLEONDELETE);

      hr = operation->SetOperationFlags(flags);

      if (SUCCEEDED(hr)) {
        hr = operation->DeleteItem(shell_item.Get(), nullptr);
      }

      if (SUCCEEDED(hr)) {
        hr = operation->PerformOperations();
      }

      if (SUCCEEDED(hr)) {
        BOOL aborted = FALSE;
        hr = operation->GetAnyOperationsAborted(&aborted);

        if (SUCCEEDED(hr) && aborted != FALSE) {
          hr = HRESULT_FROM_WIN32(ERROR_CANCELLED);
        }
      }
    }
  }

  if (FAILED(hr)) {
    result.error_code = HResultToWin32(hr);
  }

  DWORD final_error = ERROR_SUCCESS;
  result.file_state = QueryFileState(path, &final_error);

  if (SUCCEEDED(hr) &&
      result.file_state == FileState::does_not_exist) {
    result.error_code = ERROR_SUCCESS;
  } else if (SUCCEEDED(hr) &&
             result.file_state == FileState::exists) {
    result.error_code = ERROR_GEN_FAILURE;
  } else if (result.file_state == FileState::unknown &&
             result.error_code == ERROR_SUCCESS) {
    result.error_code = final_error;
  }

  return result;
}

}  // namespace windows_storage

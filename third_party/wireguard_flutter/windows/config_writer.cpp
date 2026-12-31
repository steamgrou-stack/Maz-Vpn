#include <windows.h>

#include <codecvt>
#include <stdexcept>
#include <string>

namespace wireguard_flutter
{

  std::wstring WriteConfigToTempFile(std::string config)
  {
    WCHAR temp_path[MAX_PATH];
    DWORD temp_path_len = GetTempPath(MAX_PATH, temp_path);
    if (temp_path_len > MAX_PATH || temp_path_len == 0)
    {
      throw std::runtime_error("could not get temporary dir: " + std::to_string(GetLastError()));
    }

    WCHAR temp_filename[MAX_PATH];
    UINT temp_filename_result = GetTempFileName(temp_path, L"wg_conf", 0, temp_filename);
    if (temp_filename_result == 0)
    {
      throw std::runtime_error("could not get temporary file name: " + std::to_string(GetLastError()));
    }

    std::wstring config_filename(temp_filename);
    if (!DeleteFileW(temp_filename))
    {
      const auto error = GetLastError();
      throw std::runtime_error("could not remove temporary placeholder: " + std::to_string(error));
    }
    if (config_filename.length() + 5 >= MAX_PATH)
    {
      throw std::runtime_error("temporary config file path is too long");
    }
    config_filename.append(L".conf");

    HANDLE temp_file = CreateFile(
        config_filename.c_str(), GENERIC_WRITE, 0, NULL, CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL, NULL);
    if (temp_file == INVALID_HANDLE_VALUE)
    {
      throw std::runtime_error("unable to create temporary file: " + std::to_string(GetLastError()));
    }

    DWORD bytes_written = 0;
    const BOOL write_succeeded =
        WriteFile(temp_file, config.c_str(), static_cast<DWORD>(config.length()), &bytes_written, NULL);
    const DWORD write_error = write_succeeded ? ERROR_SUCCESS : GetLastError();
    const BOOL close_succeeded = CloseHandle(temp_file);
    const DWORD close_error = close_succeeded ? ERROR_SUCCESS : GetLastError();

    if (!write_succeeded || bytes_written != config.length() || !close_succeeded)
    {
      const BOOL delete_succeeded = DeleteFileW(config_filename.c_str());
      const DWORD delete_error = delete_succeeded ? ERROR_SUCCESS : GetLastError();
      std::string cleanup_error;
      if (!delete_succeeded && delete_error != ERROR_FILE_NOT_FOUND)
      {
        cleanup_error = "; failed to remove temporary config: " + std::to_string(delete_error);
      }
      if (!write_succeeded)
      {
        throw std::runtime_error(
            "could not write temporary config file: " + std::to_string(write_error) + cleanup_error);
      }
      if (bytes_written != config.length())
      {
        throw std::runtime_error("incomplete write of temporary config file" + cleanup_error);
      }
      throw std::runtime_error(
          "unable to close temporary file: " + std::to_string(close_error) + cleanup_error);
    }
    return config_filename;
  }

}

#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>

#include "flutter_window.h"
#include "utils.h"

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  // Attach to console when present (e.g., 'flutter run') or create a
  // new console when running with a debugger.
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  // Initialize COM, so that it is available for use in the library and/or
  // plugins.
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  // Attach process to a Job Object so any spawned ffmpeg/qaac child processes
  // are automatically terminated by Windows if KinoMux exits or crashes.
  HANDLE child_cleanup_job = ::CreateJobObjectW(nullptr, nullptr);
  if (child_cleanup_job != nullptr) {
    JOBOBJECT_EXTENDED_LIMIT_INFORMATION job_info{};
    job_info.BasicLimitInformation.LimitFlags =
        JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE;
    if (::SetInformationJobObject(child_cleanup_job,
                                  JobObjectExtendedLimitInformation, &job_info,
                                  sizeof(job_info))) {
      ::AssignProcessToJobObject(child_cleanup_job, ::GetCurrentProcess());
    } else {
      ::CloseHandle(child_cleanup_job);
      child_cleanup_job = nullptr;
    }
  }

  flutter::DartProject project(L"data");

  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();

  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

  FlutterWindow window(project);
  Win32Window::Point origin(10, 10);
  Win32Window::Size size(1180, 740);
  if (!window.Create(L"KinoMux", origin, size)) {
    if (child_cleanup_job != nullptr) {
      ::CloseHandle(child_cleanup_job);
    }
    ::CoUninitialize();
    return EXIT_FAILURE;
  }
  window.SetQuitOnClose(true);

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  if (child_cleanup_job != nullptr) {
    ::CloseHandle(child_cleanup_job);
  }
  ::CoUninitialize();
  return EXIT_SUCCESS;
}

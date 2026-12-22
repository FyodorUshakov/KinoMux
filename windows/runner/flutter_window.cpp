#include "flutter_window.h"

#include <dwmapi.h>
#include <flutter/standard_method_codec.h>

#include <optional>
#include <string>

#include "flutter/generated_plugin_registrant.h"

#ifndef DWMWA_USE_IMMERSIVE_DARK_MODE
#define DWMWA_USE_IMMERSIVE_DARK_MODE 20
#endif

namespace {

constexpr const wchar_t kWindowBoundsRegKey[] =
    L"Software\\KinoMux\\WindowBounds";

bool ReadRegDword(HKEY key, const wchar_t* name, LONG* out) {
  DWORD data = 0;
  DWORD size = sizeof(data);
  if (::RegGetValueW(key, nullptr, name, RRF_RT_REG_DWORD, nullptr, &data,
                     &size) != ERROR_SUCCESS) {
    return false;
  }
  *out = static_cast<LONG>(data);
  return true;
}

void WriteRegDword(HKEY key, const wchar_t* name, LONG value) {
  const DWORD data = static_cast<DWORD>(value);
  ::RegSetValueExW(key, name, 0, REG_DWORD,
                   reinterpret_cast<const BYTE*>(&data), sizeof(data));
}

}  // namespace

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RestoreWindowBounds();
  taskbar_button_created_msg_ =
      ::RegisterWindowMessageW(L"TaskbarButtonCreated");

  RECT frame = GetClientArea();

  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  SetupWindowChannel();
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    if (restore_maximized_) {
      ::ShowWindow(this->GetHandle(), SW_SHOWMAXIMIZED);
    } else {
      this->Show();
    }
    this->NotifyMaximizeState();
  });

  flutter_controller_->ForceRedraw();
  return true;
}

void FlutterWindow::SetupWindowChannel() {
  window_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          flutter_controller_->engine()->messenger(), "kinomux/window",
          &flutter::StandardMethodCodec::GetInstance());

  window_channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) {
        HWND hwnd = GetHandle();
        if (!hwnd) {
          result->Success();
          return;
        }
        const std::string& method = call.method_name();
        if (method == "startDrag") {
          ReleaseCapture();
          SendMessage(hwnd, WM_NCLBUTTONDOWN, HTCAPTION, 0);
          result->Success();
        } else if (method == "minimize") {
          ShowWindow(hwnd, SW_MINIMIZE);
          result->Success();
        } else if (method == "toggleMaximize") {
          ShowWindow(hwnd, IsZoomed(hwnd) ? SW_RESTORE : SW_MAXIMIZE);
          NotifyMaximizeState();
          result->Success(flutter::EncodableValue(IsZoomed(hwnd) != FALSE));
        } else if (method == "isMaximized") {
          result->Success(flutter::EncodableValue(IsZoomed(hwnd) != FALSE));
        } else if (method == "close") {
          PostMessage(hwnd, WM_CLOSE, 0, 0);
          result->Success();
        } else if (method == "setDarkFrame") {
          if (const auto* dark = std::get_if<bool>(call.arguments())) {
            BOOL enable = *dark ? TRUE : FALSE;
            DwmSetWindowAttribute(hwnd, DWMWA_USE_IMMERSIVE_DARK_MODE, &enable,
                                  sizeof(enable));
          }
          result->Success();
        } else if (method == "setTaskbarProgress") {
          if (const auto* map =
                  std::get_if<flutter::EncodableMap>(call.arguments())) {
            std::string state = "none";
            double value = 0.0;
            const auto state_it = map->find(flutter::EncodableValue("state"));
            if (state_it != map->end()) {
              if (const auto* s = std::get_if<std::string>(&state_it->second)) {
                state = *s;
              }
            }
            const auto val_it = map->find(flutter::EncodableValue("value"));
            if (val_it != map->end()) {
              if (const auto* v = std::get_if<double>(&val_it->second)) {
                value = *v;
              }
            }
            ApplyTaskbarProgress(state, value);
          }
          result->Success();
        } else {
          result->NotImplemented();
        }
      });
}

void FlutterWindow::EnsureTaskbarList() {
  if (taskbar_list_ != nullptr) return;
  ITaskbarList3* list = nullptr;
  if (SUCCEEDED(::CoCreateInstance(CLSID_TaskbarList, nullptr,
                                   CLSCTX_INPROC_SERVER,
                                   IID_PPV_ARGS(&list))) &&
      list != nullptr) {
    if (SUCCEEDED(list->HrInit())) {
      taskbar_list_ = list;
    } else {
      list->Release();
    }
  }
}

void FlutterWindow::ApplyTaskbarProgress(const std::string& state,
                                         double value) {
  HWND hwnd = GetHandle();
  if (!hwnd) return;
  EnsureTaskbarList();
  if (!taskbar_list_) return;

  if (value < 0.0) value = 0.0;
  if (value > 1.0) value = 1.0;
  const ULONGLONG completed = static_cast<ULONGLONG>(value * 1000.0 + 0.5);

  if (state == "none") {
    taskbar_list_->SetProgressState(hwnd, TBPF_NOPROGRESS);
  } else if (state == "indeterminate") {
    taskbar_list_->SetProgressState(hwnd, TBPF_INDETERMINATE);
  } else if (state == "error") {
    taskbar_list_->SetProgressState(hwnd, TBPF_ERROR);
    taskbar_list_->SetProgressValue(hwnd, completed > 0 ? completed : 1000,
                                    1000);
  } else if (state == "paused") {
    taskbar_list_->SetProgressState(hwnd, TBPF_PAUSED);
    taskbar_list_->SetProgressValue(hwnd, completed, 1000);
  } else {
    taskbar_list_->SetProgressState(hwnd, TBPF_NORMAL);
    taskbar_list_->SetProgressValue(hwnd, completed, 1000);
  }
}

void FlutterWindow::RestoreWindowBounds() {
  HWND hwnd = GetHandle();
  if (!hwnd) return;

  HKEY key = nullptr;
  if (::RegOpenKeyExW(HKEY_CURRENT_USER, kWindowBoundsRegKey, 0, KEY_READ,
                      &key) != ERROR_SUCCESS) {
    return;
  }

  LONG left = 0;
  LONG top = 0;
  LONG right = 0;
  LONG bottom = 0;
  LONG maximized = 0;
  const bool ok = ReadRegDword(key, L"left", &left) &&
                  ReadRegDword(key, L"top", &top) &&
                  ReadRegDword(key, L"right", &right) &&
                  ReadRegDword(key, L"bottom", &bottom);
  ReadRegDword(key, L"maximized", &maximized);
  ::RegCloseKey(key);

  if (!ok) return;
  const LONG width = right - left;
  const LONG height = bottom - top;
  if (width < 640 || height < 420) return;

  RECT rc = {left, top, right, bottom};
  // Only restore if the saved rectangle intersects a currently attached display.
  if (::MonitorFromRect(&rc, MONITOR_DEFAULTTONULL) == nullptr) {
    return;
  }

  ::SetWindowPos(hwnd, nullptr, left, top, width, height,
                 SWP_NOZORDER | SWP_NOOWNERZORDER | SWP_NOACTIVATE);
  restore_maximized_ = (maximized != 0);
}

void FlutterWindow::SaveWindowBounds() {
  HWND hwnd = GetHandle();
  if (!hwnd) return;

  WINDOWPLACEMENT wp{};
  wp.length = sizeof(wp);
  if (!::GetWindowPlacement(hwnd, &wp)) return;

  const RECT& rc = wp.rcNormalPosition;
  if (rc.right - rc.left < 640 || rc.bottom - rc.top < 420) return;

  HKEY key = nullptr;
  if (::RegCreateKeyExW(HKEY_CURRENT_USER, kWindowBoundsRegKey, 0, nullptr, 0,
                        KEY_WRITE, nullptr, &key, nullptr) != ERROR_SUCCESS) {
    return;
  }

  WriteRegDword(key, L"left", rc.left);
  WriteRegDword(key, L"top", rc.top);
  WriteRegDword(key, L"right", rc.right);
  WriteRegDword(key, L"bottom", rc.bottom);
  WriteRegDword(key, L"maximized", IsZoomed(hwnd) ? 1 : 0);
  ::RegCloseKey(key);
}

void FlutterWindow::NotifyMaximizeState() {
  HWND hwnd = GetHandle();
  if (!hwnd || !window_channel_) return;
  bool maximized = IsZoomed(hwnd) != FALSE;
  if (maximized != last_maximized_) {
    last_maximized_ = maximized;
    window_channel_->InvokeMethod(
        "onMaximizeChanged",
        std::make_unique<flutter::EncodableValue>(maximized));
  }
}

void FlutterWindow::OnDestroy() {
  SaveWindowBounds();
  if (taskbar_list_ != nullptr) {
    taskbar_list_->Release();
    taskbar_list_ = nullptr;
  }
  window_channel_.reset();
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }
  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  if (message == WM_CLOSE) {
    SaveWindowBounds();
  }
  if (taskbar_button_created_msg_ != 0 &&
      message == taskbar_button_created_msg_) {
    if (taskbar_list_ != nullptr) {
      taskbar_list_->Release();
      taskbar_list_ = nullptr;
    }
    EnsureTaskbarList();
  }

  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
    case WM_SIZE:
      NotifyMaximizeState();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}

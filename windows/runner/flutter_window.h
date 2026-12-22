#ifndef RUNNER_FLUTTER_WINDOW_H_
#define RUNNER_FLUTTER_WINDOW_H_

#include <flutter/dart_project.h>
#include <flutter/encodable_value.h>
#include <flutter/flutter_view_controller.h>
#include <flutter/method_channel.h>
#include <shobjidl.h>

#include <memory>
#include <string>

#include "win32_window.h"

class FlutterWindow : public Win32Window {
 public:
  explicit FlutterWindow(const flutter::DartProject& project);
  virtual ~FlutterWindow();

 protected:
  bool OnCreate() override;
  void OnDestroy() override;
  LRESULT MessageHandler(HWND window, UINT const message, WPARAM const wparam,
                         LPARAM const lparam) noexcept override;

 private:
  void SetupWindowChannel();
  void NotifyMaximizeState();
  void EnsureTaskbarList();
  void ApplyTaskbarProgress(const std::string& state, double value);
  void RestoreWindowBounds();
  void SaveWindowBounds();

  flutter::DartProject project_;
  std::unique_ptr<flutter::FlutterViewController> flutter_controller_;
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>>
      window_channel_;
  ITaskbarList3* taskbar_list_ = nullptr;
  UINT taskbar_button_created_msg_ = 0;
  bool last_maximized_ = false;
  bool restore_maximized_ = false;
};

#endif  // RUNNER_FLUTTER_WINDOW_H_

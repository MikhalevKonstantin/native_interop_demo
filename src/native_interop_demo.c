#include "native_interop_demo.h"

// A very short-lived native function.
//
// For very short-lived functions, it is fine to call them on the main isolate.
// They will block the Dart execution while running the native function, so
// only do this for native functions which are guaranteed to be short-lived.
FFI_PLUGIN_EXPORT intptr_t sum(intptr_t a, intptr_t b) {
  return a + b;
}

// A longer-lived native function, which occupies the thread calling it.
//
// Do not call these kind of native functions in the main isolate. They will
// block Dart execution. This will cause dropped frames in Flutter applications.
// Instead, call these native functions on a separate isolate.
FFI_PLUGIN_EXPORT intptr_t sum_long_running(intptr_t a, intptr_t b) {
  // Simulate work.
#if _WIN32
  Sleep(5000);
#else
  usleep(5000 * 1000);
#endif
  return a + b;
}

// Newton's method, so the demo needs no libm on any platform.
static double demo_sqrt(double v) {
  if (v <= 0) return 0;
  double r = v;
  for (int i = 0; i < 40; i++) r = 0.5 * (r + v / r);
  return r;
}

FFI_PLUGIN_EXPORT double distance(Point a, Point b) {
  double dx = a.x - b.x;
  double dy = a.y - b.y;
  return demo_sqrt(dx * dx + dy * dy);
}

FFI_PLUGIN_EXPORT int32_t count_vowels(const char* text) {
  int32_t count = 0;
  for (const char* p = text; p && *p; p++) {
    switch (*p) {
      case 'a': case 'e': case 'i': case 'o': case 'u':
      case 'A': case 'E': case 'I': case 'O': case 'U':
        count++;
    }
  }
  return count;
}

FFI_PLUGIN_EXPORT int64_t add_one(int64_t value) { return value + 1; }

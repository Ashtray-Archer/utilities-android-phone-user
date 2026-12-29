#pragma once
#include <stdint.h>
enum {WINDOW_FORMAT_RGBA_8888 = 1};
typedef struct {
    int32_t width, height, stride, format;
    void *bits;
} ANativeWindow_Buffer;
typedef struct { ANativeWindow_Buffer backing; int posts; } ANativeWindow;
static inline int ANativeWindow_setBuffersGeometry(ANativeWindow *w, int a, int b, int f) {
    return w && !a && !b && f == WINDOW_FORMAT_RGBA_8888 ? 0 : -1;
}
static inline int ANativeWindow_lock(ANativeWindow *w, ANativeWindow_Buffer *b, void *dirty) {
    *b = w->backing;
    return dirty ? -1 : 0;
}
static inline int ANativeWindow_unlockAndPost(ANativeWindow *w) {
    ++w->posts;
    return 0;
}

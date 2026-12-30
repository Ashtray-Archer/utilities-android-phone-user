#pragma once
#include <stdint.h>
typedef struct { int unused; } ANativeWindow;
typedef struct { int32_t width, height, stride, format; void *bits; } ANativeWindow_Buffer;
enum { WINDOW_FORMAT_RGBA_8888 = 1 };
int ANativeWindow_setBuffersGeometry(ANativeWindow *, int32_t, int32_t, int32_t);
int ANativeWindow_lock(ANativeWindow *, ANativeWindow_Buffer *, void *);
int ANativeWindow_unlockAndPost(ANativeWindow *);

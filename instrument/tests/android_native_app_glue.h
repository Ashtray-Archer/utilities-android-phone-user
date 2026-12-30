#pragma once
#include <android/native_window.h>
#include <android/input.h>
enum { APP_CMD_INIT_WINDOW = 1, APP_CMD_TERM_WINDOW, APP_CMD_WINDOW_RESIZED,
    APP_CMD_WINDOW_REDRAW_NEEDED, APP_CMD_CONTENT_RECT_CHANGED, APP_CMD_GAINED_FOCUS,
    APP_CMD_LOST_FOCUS, APP_CMD_CONFIG_CHANGED, APP_CMD_LOW_MEMORY, APP_CMD_START,
    APP_CMD_RESUME, APP_CMD_SAVE_STATE, APP_CMD_PAUSE, APP_CMD_STOP, APP_CMD_DESTROY };
enum { LOOPER_ID_MAIN = 1, LOOPER_ID_USER = 3, ALOOPER_POLL_ERROR = -4, ALOOPER_POLL_TIMEOUT = -3 };
struct android_app {
    void *userData, *looper;
    ANativeWindow *window;
    void (*onAppCmd)(struct android_app *, int32_t);
    int32_t (*onInputEvent)(struct android_app *, AInputEvent *);
    int destroyRequested;
};
struct android_poll_source { void (*process)(struct android_app *, struct android_poll_source *); };
int ALooper_pollOnce(int, int *, int *, void **);

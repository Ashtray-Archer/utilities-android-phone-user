#include <android/looper.h>
#include <android/native_window.h>
enum { APP_CMD_INIT_WINDOW, APP_CMD_GAINED_FOCUS, APP_CMD_LOST_FOCUS, APP_CMD_PAUSE, LOOPER_ID_USER };
struct android_app {
    void *userData;
    void (*onAppCmd)(struct android_app *, int32_t);
    ANativeWindow *window;
    ALooper *looper;
    int destroyRequested;
};
struct android_poll_source {
    void (*process)(struct android_app *, struct android_poll_source *);
};

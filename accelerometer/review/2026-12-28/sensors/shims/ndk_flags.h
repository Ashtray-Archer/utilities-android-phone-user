#ifndef ANDROID_TEST_FLAGS
#define ANDROID_TEST_FLAGS
#include <sys/types.h>
#include <assert.h>
#include <stdio.h>
#include <stdint.h>
#include <stdarg.h>
#include <stdbool.h>
#include <stdlib.h>
#include <string.h>
enum { ANDROID_LOG_INFO=4, ANDROID_LOG_ERROR=6,ANDROID_LOG_WARN=5,
       WINDOW_FORMAT_RGBA_8888=1, ASENSOR_TYPE_ACCELEROMETER=1,
       APP_CMD_INIT_WINDOW=1, APP_CMD_GAINED_FOCUS=6,APP_CMD_LOST_FOCUS=7,
       APP_CMD_PAUSE=13, LOOPER_ID_USER=3, ALOOPER_PREPARE_ALLOW_NON_CALLBACKS=1, ALOOPER_POLL_ERROR=-4 };
enum { IMAGE_WIDTH=720, IMAGE_HEIGHT=1600 };
typedef struct {int width, height,stride,format; void *bits;} ANativeWindow_Buffer;
typedef int ASensorManager, ASensor, ASensorEventQueue, ALooper, ANativeWindow;
typedef struct {int type; int64_t timestamp; struct {float x,y,z;} acceleration;} ASensorEvent;
struct android_app {
    ANativeWindow *window;
    ALooper *looper;
    void *userData;
    int destroyRequested;
    void (*onAppCmd)(struct android_app *, int32_t);
};
struct android_poll_source {void (*process)(struct android_app *,struct android_poll_source *);};
static int enable_result, rate_result, queue_read_error, posted_frames, requested_period, disabled_count, sensor_absent;
static int sentinel;
static uint32_t screen[IMAGE_WIDTH*IMAGE_HEIGHT];
static ASensorEvent input[32];
static int received_index, available_events;
static inline int __android_log_print(int level,const char *tag,const char *message,...) {
    va_list arg; va_start(arg,message);
    fprintf(stderr,"log %d [%s] ",level,tag);
    vfprintf(stderr,message,arg);
    fputc('\n',stderr); va_end(arg); return 0;
}
static inline int ANativeWindow_setBuffersGeometry(ANativeWindow *window,int x,int y,int format) { (void)window; (void)x; (void)y; assert(format==WINDOW_FORMAT_RGBA_8888); return 0; }
static inline int ANativeWindow_lock(ANativeWindow *window,ANativeWindow_Buffer *buffer,void *dirty) {
    (void)window; (void)dirty; *buffer=(ANativeWindow_Buffer){IMAGE_WIDTH,IMAGE_HEIGHT,IMAGE_WIDTH,1,screen};return 0;
}
static inline int ANativeWindow_unlockAndPost(ANativeWindow *window){(void)window; ++posted_frames;return 0;}
static inline ASensorManager *ASensorManager_getInstanceForPackage(const char *name) {assert(strcmp(name,"com.ashtrayarcher.accelerometer")==0); return &sentinel;}
static inline ASensorManager *ASensorManager_getInstance(void) {return &sentinel;}
static inline ASensor *ASensorManager_getDefaultSensor(ASensorManager *manager, int type){assert(type==ASENSOR_TYPE_ACCELEROMETER && manager);return sensor_absent ? NULL : &sentinel;}
static inline ASensorEventQueue *ASensorManager_createEventQueue(ASensorManager *manager,ALooper *looper,int ident,void *callback,void *data){assert(manager && looper && ident>=0 && !callback && !data);return &sentinel;}
static inline int ASensorEventQueue_enableSensor(ASensorEventQueue *queue, const ASensor *sensor){assert(sensor&&queue);return enable_result;}
static inline int ASensor_getMinDelay(const ASensor *sensor){assert(sensor);return 10000;}
static inline int ASensorEventQueue_setEventRate(ASensorEventQueue *queue, const ASensor *sensor,int period_us){assert(sensor&&queue);requested_period=period_us;return rate_result;}
static inline int ASensorEventQueue_disableSensor(ASensorEventQueue *queue, const ASensor *sensor){assert(sensor&&queue);++disabled_count;return 0;}
static inline int ASensorManager_destroyEventQueue(ASensorManager *manager,ASensorEventQueue *queue){assert(manager&&queue);return 0;}
static inline ssize_t ASensorEventQueue_getEvents(ASensorEventQueue *queue, ASensorEvent *event, size_t count) {
    assert(queue && count==1);
    if(queue_read_error) return -1;
    if(received_index>=available_events) return 0;
    *event=input[received_index++];return 1;
}
static inline const char *ASensor_getName(const ASensor *sensor){assert(sensor);return "host mock";}
static inline const char *ASensor_getVendor(const ASensor *sensor){assert(sensor);return "host mock";}
static inline int ASensor_getType(const ASensor *sensor){assert(sensor);return 1;}
static inline float ASensor_getResolution(const ASensor *sensor){assert(sensor);return 0.01f;}
static inline int ALooper_pollOnce(int timeout,int *outFd,int *outEvents,void **outData){(void)timeout;(void)outFd;(void)outEvents;(void)outData;return (received_index<available_events)?1:ALOOPER_POLL_ERROR;}
static inline ALooper *ALooper_prepare(int flags){assert(flags==1);return &sentinel;}
#endif

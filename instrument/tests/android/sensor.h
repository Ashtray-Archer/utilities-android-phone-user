#pragma once
#include <stdint.h>
#include <sys/types.h>
typedef struct { int unused; } ASensorManager;
typedef struct { int unused; } ASensor;
typedef struct { int unused; } ASensorEventQueue;
enum { ASENSOR_TYPE_LIGHT = 5, ASENSOR_TYPE_MAGNETIC_FIELD = 2, ASENSOR_TYPE_GYROSCOPE = 4 };
typedef struct { int32_t type; int64_t timestamp; union { float data[16]; float light; }; } ASensorEvent;
ASensorManager *ASensorManager_getInstanceForPackage(const char *);
const ASensor *ASensorManager_getDefaultSensor(ASensorManager *, int);
ASensorEventQueue *ASensorManager_createEventQueue(ASensorManager *, void *, int, void *, void *);
int ASensorManager_destroyEventQueue(ASensorManager *, ASensorEventQueue *);
int ASensor_getMinDelay(const ASensor *);
int ASensorEventQueue_enableSensor(ASensorEventQueue *, const ASensor *);
int ASensorEventQueue_setEventRate(ASensorEventQueue *, const ASensor *, int32_t);
int ASensorEventQueue_registerSensor(ASensorEventQueue *, const ASensor *, int32_t, int64_t);
int ASensorEventQueue_disableSensor(ASensorEventQueue *, const ASensor *);
ssize_t ASensorEventQueue_getEvents(ASensorEventQueue *, ASensorEvent *, size_t);

#pragma once
#include <stdint.h>
typedef struct { int32_t type, action; } AInputEvent;
enum { AINPUT_EVENT_TYPE_MOTION = 2, AMOTION_EVENT_ACTION_UP = 1 };
static inline int32_t AInputEvent_getType(const AInputEvent *e) { return e->type; }
static inline int32_t AMotionEvent_getAction(const AInputEvent *e) { return e->action; }

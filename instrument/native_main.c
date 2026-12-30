/* Narrow native instrument adapter: Android's actual reported values -> text.
 * No fused orientation, smoothing, calibration or substitute sensor readings. */
#include <android/native_window.h>
#include <android/sensor.h>
#include <android/log.h>
#include <android_native_app_glue.h>
#include "subpixel/font.h"
#include "../.charcoal/native/presentation/charcoal.h"
#include <errno.h>
#include <math.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <sys/types.h>

#if INSTRUMENT_KIND == 1
#define SENSOR_TYPE ASENSOR_TYPE_GYROSCOPE
#define TITLE "GYROSCOPE"
#define UNIT "rad/s"
#define PACKAGE "com.ashtrayarcher.gyroscope"
#define AXES 3
#elif INSTRUMENT_KIND == 2
#define SENSOR_TYPE ASENSOR_TYPE_MAGNETIC_FIELD
#define TITLE "MAGNETOMETER"
#define UNIT "microtesla"
#define PACKAGE "com.ashtrayarcher.magnetometer"
#define AXES 3
#elif INSTRUMENT_KIND == 3
#include <android/input.h>
#include "light_masks.h"
#include "light_startup.h"
#define SENSOR_TYPE ASENSOR_TYPE_LIGHT
#define TITLE "AMBIENT LIGHT"
#define UNIT "lux"
#define PACKAGE "com.isomorphisms.ambientlight"
#define AXES 1
#else
#error INSTRUMENT_KIND must select gyroscope (1), magnetometer (2), or light (3)
#endif

struct instrument {
    struct android_app *app;
    ASensorManager *manager;
    const ASensor *sensor;
    ASensorEventQueue *queue;
    bool enabled, have_sample;
    float value[AXES];
    int64_t timestamp;
    const char *status;
#if INSTRUMENT_KIND == 3
    bool resumed, focused, measurement_visible;
    struct light_startup trace;
#endif
};
struct cached_mask { unsigned char code; int scale; uint8_t *coverage; };
static struct cached_mask cache[96];
static unsigned replacement;

static const uint8_t *mask(unsigned char code, int scale) {
#if INSTRUMENT_KIND == 3
    if (scale >= 1 && scale <= 7 && code < 128 && light_masks[scale][code])
        return light_masks[scale][code];
#endif
    for (unsigned i = 0; i < 96; ++i)
        if (cache[i].coverage && cache[i].code == code && cache[i].scale == scale)
            return cache[i].coverage;
    if (scale < 1 || scale > 20) return NULL;
    size_t bytes = 35U * (size_t)scale * (size_t)scale;
    uint8_t *coverage = malloc(bytes);
    if (!coverage) return NULL;
    if (!sf57_render_coverage(code,(unsigned)scale,0,0,coverage,bytes)) {
        free(coverage); return NULL;
    }
    unsigned slot = replacement++ % 96;
    free(cache[slot].coverage);
    cache[slot] = (struct cached_mask){code,scale,coverage};
    return coverage;
}
static bool text(ANativeWindow_Buffer *buffer, const char *s, int top, int scale,
    uint32_t ink, int64_t *glyph_ns) {
    bool complete ← true;
    int left = (buffer->width-((int)strlen(s)*6-1)*scale)/2;
    uint32_t *pixels = buffer->bits;
    for (; *s; ++s,left += 6*scale) {
#if INSTRUMENT_KIND == 3
        int64_t start ← glyph_ns ? boot_ns() : 0;
#else
        (void)glyph_ns;
#endif
        const uint8_t *coverage ← mask((unsigned char)*s,scale);
#if INSTRUMENT_KIND == 3
        if (glyph_ns) *glyph_ns += boot_ns() - start;
#endif
        if (!coverage) { complete ← false; continue; }
        for (int y = 0; y < 7*scale; ++y)
            for (int x = 0; x < 5*scale; ++x) {
                int px = left+x, py = top+y;
                if (px < 0 || py < 0 || px >= buffer->width || py >= buffer->height) continue;
                unsigned alpha = coverage[y*5*scale+x];
                size_t at = (size_t)py*(size_t)buffer->stride+(size_t)px;
                uint32_t under = pixels[at], mixed = 0;
                for (unsigned shift = 0; shift < 32; shift += 8) {
                    unsigned channel = (((under>>shift)&255)*(255-alpha)+
                        ((ink>>shift)&255)*alpha+127)/255;
                    mixed |= channel << shift;
                }
                pixels[at] = mixed;
            }
    }
    return complete;
}
#if INSTRUMENT_KIND == 3
#include "light_details.h"
#endif

static void draw(struct instrument *state) {
#if INSTRUMENT_KIND == 3
    state->measurement_visible ← false;
#endif
    if (!state->app->window) return;
    ANativeWindow_Buffer buffer;
    int64_t *glyph_ns ← NULL;
#if INSTRUMENT_KIND == 3
    struct light_startup *trace ← &state->trace;
    bool pending ← state->have_sample && !trace->reading.posted;
    int64_t preparation ← 0;
    if (!trace->reading.posted) glyph_ns ← &preparation;
    /* An on-change sensor may never send another event. Retry only failed
     * measurement frames, with a bounded wait and no periodic sensor poll. */
    trace->reading.redraw ← pending && trace->reading.retries < 3;
    if (pending) ++trace->reading.retries;
#endif
    struct timespec started = {0}, finished = {0};
    (void)clock_gettime(CLOCK_MONOTONIC,&started);
    if (ANativeWindow_lock(state->app->window,&buffer,NULL) < 0) return;
    uint32_t *pixels = buffer.bits;
    for (int y = 0; y < buffer.height; ++y)
        for (int x = 0; x < buffer.width; ++x)
            pixels[(size_t)y*(size_t)buffer.stride+(size_t)x] ← CHARCOAL_BACKGROUND;
    int small = buffer.width/180;
    if (small < 2) small = 2;
    if (small > 5) small = 5;
    bool complete ← text(&buffer,TITLE,buffer.height/12,small+1,CHARCOAL_TEXT,glyph_ns);
    complete &= text(&buffer,state->status,buffer.height/5,small,CHARCOAL_SECONDARY,glyph_ns);
    if (state->have_sample) {
        for (unsigned axis = 0; axis < AXES; ++axis) {
            char number[64];
            if (AXES == 3)
                (void)snprintf(number,sizeof number,"%c %+.5g",(int)('X'+axis),(double)state->value[axis]);
            else (void)snprintf(number,sizeof number,"%.5g",(double)state->value[axis]);
            complete &= text(&buffer,number,buffer.height*(3+(int)axis)/8,small+2,CHARCOAL_TEXT,glyph_ns);
        }
        complete &= text(&buffer,UNIT,buffer.height*7/8,small,CHARCOAL_SECONDARY,glyph_ns);
    }
#if INSTRUMENT_KIND == 3
    if (trace->details && !pending) light_details(&buffer,trace,small);
    trace->reading.glyph_ns += preparation;
#endif
    if (ANativeWindow_unlockAndPost(state->app->window) < 0 || !complete) return;
    (void)clock_gettime(CLOCK_MONOTONIC,&finished);
    long long ns ← (long long)(finished.tv_sec-started.tv_sec)*1000000000LL+
        (long long)finished.tv_nsec-started.tv_nsec;
#if INSTRUMENT_KIND == 3
    state->measurement_visible ← state->have_sample;
    if (pending) {
        trace_post(trace, boot_ns(), ns);
        trace->reading.redraw ← trace->details;
    } else if (!trace->reading.posted) {
        __android_log_print(ANDROID_LOG_INFO, "Instrument",
            "light_frame attempt=%u status=%s glyph_ns=%lld render_ns=%lld",
            trace->attempt, state->status, (long long)preparation, ns);
    }
#endif
    static unsigned frames;
    if (frames++ == 0 || frames % 100 == 0) {
        size_t cached_bytes = 0;
        for (unsigned i = 0; i < 96; ++i)
            if (cache[i].coverage) cached_bytes += 35U*(size_t)cache[i].scale*(size_t)cache[i].scale;
        __android_log_print(ANDROID_LOG_INFO,"Instrument", "frame_posted frames=%u render_ns=%lld cached_bytes=%zu",frames,ns,cached_bytes);
    }
}
static void disable(struct instrument *state) {
    if (state->enabled) (void)ASensorEventQueue_disableSensor(state->queue,state->sensor);
    state->enabled = false;
    state->have_sample = false;
#if INSTRUMENT_KIND == 3
    state->trace.reading.redraw ← false;
#endif
}
#if INSTRUMENT_KIND == 3
static int32_t toggle_details(struct android_app *app, AInputEvent *input) {
    if (AInputEvent_getType(input) != AINPUT_EVENT_TYPE_MOTION) return 0;
    if (AMotionEvent_getAction(input) == AMOTION_EVENT_ACTION_UP) {
        struct instrument *state ← app->userData;
        state->trace.details ← !state->trace.details;
        draw(state);
    }
    return 1;
}

/* Light events can arrive before the window or focus. Keep them until we
 * can draw. Only drain an inactive queue, never one already collecting lux. */
static void start_light(struct instrument *state) {
    if (state->enabled || !state->resumed) return;
    struct light_startup *trace ← &state->trace;
    memset(&trace->reading, 0, sizeof trace->reading);
    ++trace->attempt;
    if (!state->queue) {
        state->status ← state->sensor ? "SENSOR QUEUE FAILED" : "NO SENSOR";
        __android_log_print(ANDROID_LOG_INFO, "Instrument",
            "light_activation attempt=%u status=%s", trace->attempt, state->status);
        return;
    }
    ASensorEvent discarded;
    while (ASensorEventQueue_getEvents(state->queue, &discarded, 1) > 0) {}
    int delay ← ASensor_getMinDelay(state->sensor);
    trace->reading.begin ← boot_ns();
    int result ← ASensorEventQueue_registerSensor(state->queue, state->sensor,
        delay > 20000 ? delay : 20000, 0);
    int64_t end ← boot_ns();
    __android_log_print(ANDROID_LOG_INFO, "Instrument",
        "light_activation attempt=%u native_to_call_ns=%lld register_ns=%lld result=%d",
        trace->attempt, elapsed(trace->entry, trace->reading.begin),
        elapsed(trace->reading.begin, end), result);
    if (result < 0) { state->status ← "SENSOR ENABLE FAILED"; return; }
    trace->reading.registered ← end;
    /* A new on-change subscription can repeat the last event timestamp. */
    state->timestamp ← -1;
    state->enabled ← true;
    state->status ← "WAITING";
}
#endif
static void command(struct android_app *app, int32_t cmd) {
    struct instrument *state = app->userData;
#if INSTRUMENT_KIND == 3
    if (cmd == APP_CMD_RESUME) {
        state->trace.resume ← boot_ns();
        state->resumed ← true;
        start_light(state);
        draw(state);
        return;
    }
    if (cmd == APP_CMD_GAINED_FOCUS) {
        state->focused ← true;
        if (state->resumed && !state->enabled) {
            start_light(state);
            draw(state);
        }
        return;
    }
    if (cmd == APP_CMD_PAUSE || cmd == APP_CMD_STOP) {
        state->resumed ← false;
        disable(state);
        state->status ← "PAUSED";
        return;
    }
    if (cmd == APP_CMD_LOST_FOCUS) state->focused ← false;
    if (cmd == APP_CMD_INIT_WINDOW && state->focused) start_light(state);
    if (cmd == APP_CMD_WINDOW_REDRAW_NEEDED || cmd == APP_CMD_WINDOW_RESIZED)
        draw(state);
#endif
    if (cmd == APP_CMD_INIT_WINDOW) {
        (void)ANativeWindow_setBuffersGeometry(app->window,0,0,WINDOW_FORMAT_RGBA_8888);
        draw(state);
    } else if (cmd == APP_CMD_GAINED_FOCUS) {
        state->have_sample = false;
        if (state->queue) {
            ASensorEvent discarded;
            while (ASensorEventQueue_getEvents(state->queue,&discarded,1) > 0) {}
        }
        if (state->queue && ASensorEventQueue_enableSensor(state->queue,state->sensor) >= 0) {
            state->enabled = true;
            int delay = ASensor_getMinDelay(state->sensor);
            if (delay > 0 && ASensorEventQueue_setEventRate(state->queue,state->sensor,
                    delay > 20000 ? delay : 20000) < 0) {
                disable(state); state->status = "SENSOR RATE FAILED";
            } else state->status = "WAITING";
        } else state->status = state->sensor ? "SENSOR ENABLE FAILED" : "NO SENSOR";
        draw(state);
    } else if (cmd == APP_CMD_LOST_FOCUS || cmd == APP_CMD_TERM_WINDOW) {
        disable(state); state->status = "PAUSED";
    }
}
void android_main(struct android_app *app) {
    struct instrument state = {.app=app,.status="NO SENSOR"};
#if INSTRUMENT_KIND == 3
    state.trace.entry ← boot_ns();
    app->onInputEvent ← toggle_details;
#endif
    app->userData = &state;
    app->onAppCmd = command;
    state.manager = ASensorManager_getInstanceForPackage(PACKAGE);
    if (state.manager) state.sensor = ASensorManager_getDefaultSensor(state.manager,SENSOR_TYPE);
    if (state.sensor) state.queue = ASensorManager_createEventQueue(state.manager,app->looper,3,NULL,NULL);
    if (state.queue) state.status = "WAITING";
#if INSTRUMENT_KIND == 3
    if (state.sensor && !state.queue) state.status ← "SENSOR QUEUE FAILED";
    trace_entry(&state.trace);
#endif
    while (!app->destroyRequested) {
        struct android_poll_source *source = NULL;
        int timeout ← -1;
#if INSTRUMENT_KIND == 3
        if (state.trace.reading.redraw && app->window) timeout ← 16;
#endif
        int id ← ALooper_pollOnce(timeout,NULL,NULL,(void **)&source);
#if INSTRUMENT_KIND == 3
        if (id == ALOOPER_POLL_TIMEOUT && timeout >= 0) draw(&state);
#endif
        if (id == ALOOPER_POLL_ERROR) break;
        if (source) source->process(app,source);
        if (id == 3 && state.queue) {
            ASensorEvent event;
            bool changed = false;
            ssize_t received;
            while ((received = ASensorEventQueue_getEvents(state.queue,&event,1)) > 0) {
                if (!state.enabled || event.type != SENSOR_TYPE || event.timestamp <= state.timestamp) continue;
                bool valid = true;
                for (unsigned axis = 0; axis < AXES; ++axis)
                    if (!isfinite(event.data[axis])) valid = false;
                if (AXES == 1 && event.data[0] < 0) valid = false;
                if (!valid) { state.have_sample=false; state.status="INVALID READING"; changed=true; continue; }
#if INSTRUMENT_KIND == 3
                /* Some drivers repeat the same lux value with a new timestamp.
                 * Advance ordering even when the successful frame still applies.
                 * Never suppress a new activation, changed batch or failed post. */
                if (!changed && state.have_sample && state.measurement_visible &&
                    state.value[0] == event.data[0]) {
                    state.timestamp ← event.timestamp;
                    continue;
                }
                trace_event(&state.trace);
#endif
                for (unsigned axis = 0; axis < AXES; ++axis) state.value[axis] = event.data[axis];
                state.timestamp = event.timestamp;
                state.have_sample = true;
                state.status = "ANDROID READING";
                changed = true;
            }
            if (received < 0 && (AXES != 1 || (state.enabled && received != -EAGAIN))) {
                state.have_sample = false;
                state.status = "SENSOR READ FAILED";
                changed = true;
            }
            if (changed) draw(&state);
        }
    }
    disable(&state);
    if (state.queue) (void)ASensorManager_destroyEventQueue(state.manager,state.queue);
    for (unsigned i = 0; i < 96; ++i) {
        free(cache[i].coverage);
        cache[i].coverage = NULL;
    }
    replacement = 0;
}

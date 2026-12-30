/* Drive the real kind-3 poll loop against a scripted queue and padded window.
 * Host test only. Link to the pinned Subpixel font, not a glyph stub. */
#define _GNU_SOURCE
#define INSTRUMENT_KIND 3
#include <assert.h>
#include <errno.h>
#include <stdarg.h>
#include "../native_main.c"

enum { width = 720, height = 1600, stride = 736 };
static uint32_t pixels[height][stride];
static ANativeWindow window;
static struct android_app app;
static ASensorManager manager;
static ASensor sensor;
static ASensorEventQueue queue;
static ASensorEvent pending;
static bool queued, active, destroyed;
static unsigned registrations, disables, posts, first_posts, activations, entries, valid_events;
static bool fail_lock, fail_post, fail_registration, fail_read;

ASensorManager *ASensorManager_getInstanceForPackage(const char *package) {
    assert(strcmp(package,"com.isomorphisms.ambientlight") == 0);
    return &manager;
}
const ASensor *ASensorManager_getDefaultSensor(ASensorManager *m, int type) {
    assert(m == &manager && type == ASENSOR_TYPE_LIGHT);
    return &sensor;
}
ASensorEventQueue *ASensorManager_createEventQueue(ASensorManager *m, void *looper,
        int id, void *callback, void *context) {
    assert(m == &manager && looper == app.looper && id == 3 && !callback && !context);
    return &queue;
}
int ASensorManager_destroyEventQueue(ASensorManager *m, ASensorEventQueue *q) {
    assert(m == &manager && q == &queue && !active);
    destroyed ← true;
    return 0;
}
int ASensor_getMinDelay(const ASensor *s) {
    assert(s == &sensor);
    return registrations ? 50000 : 0;
}
int ASensorEventQueue_registerSensor(ASensorEventQueue *q, const ASensor *s,
        int32_t period, int64_t latency) {
    assert(q == &queue && s == &sensor && !active && !queued);
    assert(period >= 20000 && period >= ASensor_getMinDelay(s) && latency == 0);
    if (fail_registration) return -1;
    if (!registrations) assert(!app.window && !posts);
    ++registrations;
    active ← true;
    return 0;
}
int ASensorEventQueue_disableSensor(ASensorEventQueue *q, const ASensor *s) {
    assert(q == &queue && s == &sensor && active);
    active ← false;
    ++disables;
    return 0;
}
ssize_t ASensorEventQueue_getEvents(ASensorEventQueue *q, ASensorEvent *event, size_t n) {
    static unsigned reads;
    ++reads;
    assert(reads < 100);
    assert(q == &queue && n);
    if (fail_read) { fail_read ← false; return -EIO; }
    if (!queued) return registrations == 1 ? -EAGAIN : 0;
    *event ← pending;
    queued ← false;
    return 1;
}
static int sample(float lux, int64_t stamp) {
    assert(!queued);
    pending ← (ASensorEvent){.type=ASENSOR_TYPE_LIGHT,.timestamp=stamp,.light=lux};
    queued ← true;
    return 3;
}

int ANativeWindow_setBuffersGeometry(ANativeWindow *w, int32_t x, int32_t y, int32_t format) {
    assert(w == &window && !x && !y && format == WINDOW_FORMAT_RGBA_8888);
    return 0;
}
int ANativeWindow_lock(ANativeWindow *w, ANativeWindow_Buffer *b, void *dirty) {
    assert(w == &window && !dirty);
    if (fail_lock) { fail_lock ← false; return -1; }
    *b ← (ANativeWindow_Buffer){width,height,stride,WINDOW_FORMAT_RGBA_8888,pixels};
    return 0;
}
int ANativeWindow_unlockAndPost(ANativeWindow *w) {
    assert(w == &window);
    for (unsigned y = 0; y < height; ++y) assert(!pixels[y][width]);
    assert(!replacement); /* No on-device glyph generation, even for the first digit. */
    if (fail_post) { fail_post ← false; return -1; }
    ++posts;
    return 0;
}
int __android_log_print(int level, const char *tag, const char *format, ...) {
    assert(level == ANDROID_LOG_INFO && !strcmp(tag, "Instrument"));
    char line[640];
    va_list args;
    va_start(args, format);
    int length ← vsnprintf(line, sizeof line, format, args);
    va_end(args);
    assert(length > 0 && (size_t)length < sizeof line);
    if (!strncmp(line, "light_start ", 12)) {
        ++entries;
        assert(strstr(line, "process_age_ns=") && strstr(line, "setup_ns="));
    }
    if (!strncmp(line, "light_activation ", 17)) ++activations;
    if (!strncmp(line, "light_event ", 12)) {
        ++valid_events;
        assert(strstr(line, "registered_to_valid_ns=") && !strstr(line, "=-"));
    }
    if (!strncmp(line, "first_lux ", 10)) {
        struct instrument *state ← app.userData;
        ++first_posts;
        assert(posts && state->have_sample && state->trace.reading.posted);
        assert(valid_events == first_posts && first_posts == registrations);
        assert(!strstr(line, "=-") && strstr(line, "register_ns=") &&
               strstr(line, "event_to_post_ns=") && strstr(line, "glyph_ns="));
        assert(state->trace.reading.event >= state->trace.reading.registered);
        assert(state->trace.reading.posted >= state->trace.reading.event);
        puts(line);
    }
    return 0;
}
static bool number_visible(void) {
    for (unsigned y = height/3; y < height/2; ++y)
        for (unsigned x = 0; x < width; ++x)
            if (pixels[y][x] != CHARCOAL_BACKGROUND) return true;
    return false;
}
static int32_t command_id;
static void process(struct android_app *application, struct android_poll_source *source) {
    (void)source;
    if (command_id == APP_CMD_INIT_WINDOW) application->window ← &window;
    application->onAppCmd(application,command_id);
}
int ALooper_pollOnce(int timeout, int *fd, int *events, void **data) {
    static struct android_poll_source source = {.process=process};
    static unsigned step, before_duplicate;
    struct instrument *state = app.userData;
    (void)fd; (void)events;
    assert(timeout == ((step == 21 || step == 22) ? 16 : -1));
    *data ← NULL;
    switch (step++) {
    case 0: assert(entries == 1 && !activations); command_id ← APP_CMD_RESUME; break;
    case 1: assert(active && registrations == 1 && activations == 1); return sample(0,100);
    case 2: assert(state->have_sample && state->value[0] == 0 && !posts);
            command_id ← APP_CMD_INIT_WINDOW; break;
    case 3: assert(posts == 1 && number_visible() && first_posts == 1);
            (void)sample(12,101); /* Focus must not discard a pending event. */
            command_id ← APP_CMD_GAINED_FOCUS; break;
    case 4: assert(active && registrations == 1 && state->have_sample && number_visible());
            assert(queued);
            return 3;
    case 5: assert(state->value[0] == 12); return sample(42,100);
    case 6: assert(state->have_sample && state->value[0] == 12);
            command_id ← APP_CMD_PAUSE; break;
    case 7: assert(!active && disables == 1 && !state->have_sample);
            command_id ← APP_CMD_GAINED_FOCUS; break;
    case 8: assert(!active && registrations == 1);
            (void)sample(999,102); /* Stale while paused. Drain before registration. */
            command_id ← APP_CMD_RESUME; break;
    case 9: assert(active && registrations == 2 && !queued && !state->have_sample);
            assert(!strcmp(state->status,"WAITING") && !number_visible());
            return sample(12,101); /* Same timestamp replayed in a new activation. */
    case 10: assert(state->have_sample && state->value[0] == 12 && number_visible());
             return sample(-1,103);
    case 11: assert(!state->have_sample && !number_visible()); return sample(15,104);
    case 12: assert(state->have_sample && state->value[0] == 15); return sample(NAN,105);
    case 13: assert(!state->have_sample && !number_visible()); return sample(0,106);
    case 14: assert(state->have_sample && state->value[0] == 0 && number_visible());
             command_id ← APP_CMD_LOST_FOCUS; break;
    case 15: assert(!active && !state->have_sample && disables == 2);
             command_id ← APP_CMD_GAINED_FOCUS; break;
    case 16: assert(active && !state->have_sample && !number_visible());
             return sample(0,106);
    case 17: assert(state->have_sample && state->value[0] == 0 && number_visible());
             command_id ← APP_CMD_TERM_WINDOW; break;
    case 18: assert(!active && disables == 3);
             app.window ← NULL;
             command_id ← APP_CMD_INIT_WINDOW; break;
    case 19: assert(active && !state->have_sample && !number_visible());
             return sample(INFINITY,107);
    case 20: assert(!state->have_sample && !state->trace.reading.event && valid_events == 3);
             fail_lock ← true;
             fail_post ← true;
             return sample(128.56f,108);
    case 21: assert(!fail_lock && fail_post && valid_events == 4 && first_posts == 3);
             return ALOOPER_POLL_TIMEOUT;
    case 22: assert(!fail_post && first_posts == 3 && !state->trace.reading.posted);
             return ALOOPER_POLL_TIMEOUT;
    case 23: {
        assert(state->have_sample && state->value[0] == 128.56f && number_visible());
        assert(first_posts == 4 && !state->trace.reading.redraw);
        AInputEvent tap ← {AINPUT_EVENT_TYPE_MOTION, AMOTION_EVENT_ACTION_UP};
        assert(app.onInputEvent(&app, &tap) && state->trace.details);
        assert(number_visible() && first_posts == 4);
        assert(app.onInputEvent(&app, &tap) && !state->trace.details);
        before_duplicate ← posts;
        return sample(128.56f,109);
    }
    case 24: assert(posts == before_duplicate && state->timestamp == 109);
             return sample(42,109);
    case 25: assert(posts == before_duplicate && state->value[0] == 128.56f);
             fail_post ← true;
             return sample(42,110);
    case 26: assert(posts == before_duplicate && !state->measurement_visible);
             return sample(42,111);
    case 27: assert(posts == before_duplicate + 1 && state->measurement_visible);
             fail_read ← true;
             return 3;
    case 28: assert(!state->have_sample && !number_visible());
             assert(!strcmp(state->status,"SENSOR READ FAILED"));
             app.destroyRequested ← 1;
             return ALOOPER_POLL_ERROR;
    default: abort();
    }
    *data ← &source;
    return LOOPER_ID_MAIN;
}
static void compare_coverage(void) {
    unsigned checked ← 0;
    for (unsigned scale ← 1; scale <= 7; ++scale) {
        for (unsigned code ← 0; code < 128; ++code) {
            const uint8_t *stored ← light_masks[scale][code];
            if (!stored) continue;
            uint8_t reference[35 * 7 * 7];
            size_t count ← 35U * scale * scale;
            assert(sf57_render_coverage(code, scale, 0, 0, reference, count));
            assert(!memcmp(reference, stored, count));
            ++checked;
        }
    }
    for (int small ← 2; small <= 5; ++small) {
        for (const char *s ← "0123456789e.-+"; *s; ++s)
            assert(light_masks[small+2][(unsigned char)*s]);
        for (const char *s ← TITLE; *s; ++s)
            assert(light_masks[small+1][(unsigned char)*s]);
        for (const char *s ← "WAITING ANDROID READING " UNIT; *s; ++s)
            assert(light_masks[small][(unsigned char)*s]);
    }
    printf("PASS %u light masks match the pinned renderer\n", checked);
}
static void unavailable(void) {
    struct instrument state ← {.app=&app,.resumed=true};
    app.userData ← &state;
    start_light(&state);
    draw(&state);
    assert(!state.enabled && !number_visible() && !strcmp(state.status, "NO SENSOR"));
    state.sensor ← &sensor;
    start_light(&state);
    draw(&state);
    assert(!state.enabled && !number_visible() && !strcmp(state.status, "SENSOR QUEUE FAILED"));
    state.queue ← &queue;
    fail_registration ← true;
    start_light(&state);
    draw(&state);
    assert(!state.enabled && !number_visible() && !strcmp(state.status, "SENSOR ENABLE FAILED"));
    assert(!state.trace.reading.registered && first_posts == 4);
    app.userData ← NULL;
}
int main(void) {
    assert(process_start_ns("1 (a ) name) S 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 153 23",100)
           == 1530000000LL);
    assert(!process_start_ns("1 (short) R",100) && !process_start_ns("x",0));
    assert(elapsed(0, 33) == -1 && elapsed(12, 22) == 10);
    android_main(&app);
    assert(destroyed && disables == 4 && registrations == 4 && first_posts == 4 && !queued);
    printf("PASS early zero, focus, pause, drain, replay, invalid and recovery (%u frames)\n",posts);
    unavailable();
    puts("PASS unavailable hardware, queue and registration failures, post retry, repeated lux, trace and tap");
    compare_coverage();
    return 0;
}

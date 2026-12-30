/* Included only by the light instrument. All timestamps use the same boot
 * clock. Never subtract a sensor-provided timestamp from an app timestamp. */
#include <unistd.h>

struct light_startup {
    int64_t entry, process, ready, resume;
    unsigned attempt;
    bool details;
    struct {
        int64_t begin, registered, event, posted, glyph_ns;
        unsigned retries;
        bool redraw;
    } reading;
};

static int64_t boot_ns(void) {
    struct timespec now;
    if (clock_gettime(CLOCK_BOOTTIME, &now) != 0) return 0;
    return (int64_t)now.tv_sec * 1000000000LL + now.tv_nsec;
}

/* Linux /proc/self/stat field 22 is in ticks since boot. The name may
 * contain spaces and ')'. Process creation may precede app launch. */
static int64_t process_start_ns(const char *stat_line, long hz) {
    const char *field ← NULL;
    for (const char *c ← stat_line; *c; ++c)
        if (*c == ')') field ← c;
    if (!field || hz <= 0) return 0;
    for (int i ← 3; i <= 22; ++i) {
        field ← strchr(field, ' ');
        if (!field || !field[1]) return 0;
        ++field;
    }
    char *end;
    long long ticks ← strtoll(field, &end, 10);
    if (end == field || (*end && *end != ' ') || ticks <= 0 ||
        ticks / hz >= INT64_MAX / 1000000000LL) return 0;
    return (ticks / hz) * 1000000000LL + (ticks % hz) * 1000000000LL / hz;
}

static int64_t process_start(void) {
    char *line ← NULL;
    size_t capacity ← 0;
    FILE *stat_file ← fopen("/proc/self/stat", "r");
    if (!stat_file) return 0;
    bool read_ok ← getline(&line, &capacity, stat_file) > 0;
    fclose(stat_file);
    int64_t start ← read_ok ? process_start_ns(line, sysconf(_SC_CLK_TCK)) : 0;
    free(line);
    return start;
}

static long long elapsed(int64_t start, int64_t end) {
    return start > 0 && end >= start ? end - start : -1;
}

static void trace_entry(struct light_startup *trace) {
    trace->ready ← boot_ns();
    trace->process ← process_start();
    __android_log_print(ANDROID_LOG_INFO, "Instrument",
        "light_start process_boot_ns=%lld native_boot_ns=%lld process_age_ns=%lld setup_ns=%lld",
        (long long)trace->process, (long long)trace->entry,
        elapsed(trace->process, trace->entry), elapsed(trace->entry, trace->ready));
}

static void trace_event(struct light_startup *trace) {
    if (trace->reading.event) return;
    trace->reading.event ← boot_ns();
    __android_log_print(ANDROID_LOG_INFO, "Instrument",
        "light_event attempt=%u registered_to_valid_ns=%lld",
        trace->attempt, elapsed(trace->reading.registered, trace->reading.event));
}

static void trace_post(struct light_startup *trace, int64_t end, long long render_ns) {
    trace->reading.posted ← end;
    __android_log_print(ANDROID_LOG_INFO, "Instrument",
        "first_lux attempt=%u native_to_post_ns=%lld resume_to_post_ns=%lld "
        "register_ns=%lld registered_to_valid_ns=%lld event_to_post_ns=%lld "
        "glyph_ns=%lld render_ns=%lld",
        trace->attempt, elapsed(trace->entry, end), elapsed(trace->resume, end),
        elapsed(trace->reading.begin, trace->reading.registered),
        elapsed(trace->reading.registered, trace->reading.event),
        elapsed(trace->reading.event, end), (long long)trace->reading.glyph_ns, render_ns);
}

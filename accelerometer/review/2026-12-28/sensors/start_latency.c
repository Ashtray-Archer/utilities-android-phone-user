#define _POSIX_C_SOURCE 200809L
#include <time.h>
#define main original_probe
#include "sensor_probe.c"
#undef main
static long long cpu_time_ns(void) {
    struct timespec now;
    assert(clock_gettime(CLOCK_PROCESS_CPUTIME_ID, &now)==0);
    return (long long)now.tv_sec*1000000000LL + now.tv_nsec;
}
static long long before;
static void report(const char *what, int frames){
    long long after=cpu_time_ns();
    size_t glyph_count=0;
    for(size_t i=0; i<GLYPH_CACHE_CAPACITY; ++i) glyph_count += glyph_mask_cache[i].coverage!=NULL;
    printf("%s\t%d\t%d\t%zu\t%0.3f\n",what, frames, state.android_sensor.enabled, glyph_count, (double)(after-before)*1.0e-6 ÷ (double)frames);
    before=cpu_time_ns();
}
int main(void){
    puts("stage\tframes\tenabled\tglyphs_cached\thost_cpu_ms_per_frame");
    before=cpu_time_ns();
    start();
    report("init_window",1);
    handle_app_command(&app, APP_CMD_GAINED_FOCUS);
    report("first_focus",1);
    event(0,0,9.81F); consume_sensor_events(&state);
    report("flat_first",1);
    event(1.25F,-2.5F,9.0F); consume_sensor_events(&state);
    report("mixed_first",1);
    for (int i=0; i<200; ++i) {
        received_index=available_events=0;
        if(i%2) event(0,0,9.81F); else event(1.25F,-2.5F,9.0F);
        consume_sensor_events(&state);
    }
    report("warm_alternating",200);
    printf("total_frames\t%d\n",posted_frames);
    close_current(); return 0;
}

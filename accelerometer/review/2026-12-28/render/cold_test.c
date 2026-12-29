#include "native_main.c"
#include <assert.h>
#include <time.h>

bool android_accelerometer_is_available(const struct android_accelerometer *source) {
    return source->enabled;
}

static int count_masks(void) {
    int n = 0;
    for (size_t i=0; i<GLYPH_CACHE_CAPACITY; ++i)
        n += glyph_mask_cache[i].coverage != NULL;
    return n;
}

static void measure(struct accelerometer_state *state, const char *tag, const char *phase, int repeat) {
    int before = count_masks();
    clock_t start = clock();
    for (int i=0;i<repeat;++i) draw_screen(state);
    clock_t finish = clock();
    int after = count_masks();
    printf("%s\t%d\t%d\t%s\t%d\t%d\t%d\t%.3f\n",tag,state->app->window->backing.width,state->app->window->backing.height,phase,repeat,after-before,after,(double)(finish-start)*1000/CLOCKS_PER_SEC/repeat);
}

int main(int argc,char **argv) {
    assert(argc==4);
    setvbuf(stdout,NULL,_IOLBF,0);
    int width=atoi(argv[2]),height=atoi(argv[3]);
    assert(width>0 && width<4096 && height>0 && height<4096);
    int stride=width+11;
    uint32_t *pixels=calloc((size_t)stride*height,sizeof *pixels);
    assert(pixels);
    ANativeWindow window = {{width,height,stride,WINDOW_FORMAT_RGBA_8888,pixels},0};
    struct android_app app = {.window=&window};
    struct accelerometer_state state = {.app=&app};
    state.android_sensor.enabled=true;
    accelerometer_model_initialize(&state.model);
    clear_glyph_mask_cache();
    puts("source\twidth\theight\tstage\tframes\tnew_masks\ttotal_masks\thost_cpu_ms_per_frame");
    measure(&state,argv[1],"initial_no_sample",1);
    measure(&state,argv[1],"repeat_no_sample",10);
    accelerometer_model_accept(&state.model,(struct physical_acceleration){1.25F,-3.5F,9.81F});
    measure(&state,argv[1],"first_sample",1);
    measure(&state,argv[1],"repeat_first",30);
    accelerometer_model_accept(&state.model,(struct physical_acceleration){8.17F,-2.6F,6.5F});
    measure(&state,argv[1],"changed_digits",1);
    measure(&state,argv[1],"repeat_changed",30);
    assert(window.posts==73);
    clear_glyph_mask_cache();
    free(pixels);
    return 0;
}

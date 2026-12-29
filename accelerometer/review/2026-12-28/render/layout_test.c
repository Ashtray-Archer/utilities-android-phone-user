/* Host-only pixel probe. The original native_main.c renderer and codec run
 * unchanged. No real Android window, sensor, lifecycle, compositor, or ABI. */
#include "native_main.c"
#include <assert.h>
#include <time.h>
#ifndef CHARCOAL_BACKGROUND
#define CHARCOAL_BACKGROUND 0xff181818U
#define CHARCOAL_SECONDARY 0xffa8a8a8U
#define CHARCOAL_TEXT 0xffeeeeeeU
#endif

bool android_accelerometer_is_available(const struct android_accelerometer *source) {
    return source->enabled;
}

static void probe_layout(int width, int height, const char *label) {
    int stride = width + 11;
    int pixel_count = stride * height;
    uint32_t *pixels = calloc(pixel_count, sizeof *pixels);
    assert(pixels);
    ANativeWindow window = {{width,height,stride,WINDOW_FORMAT_RGBA_8888,pixels},0};
    struct android_app app = {.window=&window};
    struct accelerometer_state state = {.app=&app};
    accelerometer_model_initialize(&state.model);
    accelerometer_model_accept(&state.model, (struct physical_acceleration){1.25F,-3.5F,9.81F});
    state.android_sensor.enabled = true;
    clear_glyph_mask_cache();
    clock_t start_time = clock();
    draw_screen(&state);
    double initial_ms = 1000.0 * (double)(clock()-start_time) / CLOCKS_PER_SEC;
    assert(window.posts == 1);
    unsigned char *channel = malloc((size_t)width * height);
    assert(channel);
    int colored_bottom = 0;
    for (int y=0; y<height; ++y) {
        for (int x=0; x<width; ++x) {
            channel[y*width+x] = (unsigned char)pixels[y*stride+x];
            if (y == height - 1 && pixels[y*stride+x]!=CHARCOAL_BACKGROUND) ++colored_bottom;
        }
        for (int x=width; x<stride; ++x) assert(pixels[y*stride+x] == 0U);
    }
    char path[120];
    snprintf(path,sizeof path,"%s-%dx%d.pgm",label,width,height);
    FILE *out = fopen(path,"wb");
    assert(out);
    fprintf(out,"P5\n%d %d\n255\n",width,height);
    assert(fwrite(channel,1,(size_t)width*height,out) == (size_t)width*height);
    fclose(out);
    int scale = width / 180;
    if (scale<2) scale=2;
    if (scale>6) scale=6;
    int text = 2*(scale+1);
    if (text>width/60) text=width/60;
    if (text<2) text=2;
    int title = text-4;
    if (title<3) title=3;
    int top = 9*height/100;
    int overwritten[3]={0};
    int track_intersection[3]={0};
    int x_start=2*scale, x_end=width - 2*scale;
    int last_bar_limit=0;
    /* Independent title-only reference at the same (unchanged) layout. */
    clear_buffer(&window.backing,CHARCOAL_BACKGROUND);
    draw_text_centered(&window.backing,"there are",top,title,CHARCOAL_SECONDARY);
    draw_text_centered(&window.backing,"SPRINGS",top+15*title,title+1,CHARCOAL_TEXT);
    draw_text_centered(&window.backing,"inside",top+30*title,title,CHARCOAL_SECONDARY);
    draw_text_centered(&window.backing,"your phone",top+45*title,title,CHARCOAL_SECONDARY);
    for (int axis=0;axis<3;++axis) {
        int bar = 2*height/5 + axis*(height/5) + 9*text;
        last_bar_limit = bar + 6*scale;
        for (int y=bar+2*scale; y<bar+4*scale && y<height; ++y) {
            for (int x=x_start; x<x_end; ++x) {
                unsigned char before = (unsigned char)pixels[y*stride+x];
                if (before == (unsigned char)CHARCOAL_BACKGROUND) continue;
                ++track_intersection[axis];
                if (before != channel[y*width+x]) ++overwritten[axis];
            }
        }
    }
    int clipped = last_bar_limit>height ? last_bar_limit-height : 0;
    if (clipped>6*scale) clipped=6*scale;
    printf("%s %dx%d title_pixels_in_track=%d,%d,%d changed=%d,%d,%d bottom_non_bg=%d z_bar_rows_clipped=%d cold_host_cpu_ms=%.1f\n", label,width,height,track_intersection[0],track_intersection[1],track_intersection[2],overwritten[0],overwritten[1],overwritten[2],colored_bottom,clipped,initial_ms);
    free(channel);
    free(pixels);
}

int main(int argc, char **argv) {
    setvbuf(stdout,NULL,_IOLBF,0);
    assert(argc==2);
    const int sizes[][2]={{540,1200},{720,1280},{1280,720},{1200,540},{1080,2400},{2400,1080},{1600,720},{360,640}};
    for (unsigned index=0;index<sizeof sizes/sizeof sizes[0];++index) probe_layout(sizes[index][0],sizes[index][1],argv[1]);
    clear_glyph_mask_cache();
    return 0;
}

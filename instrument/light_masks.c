/* Precompute only the phase-zero masks used by the light meter. Build host
 * only. The linked Subpixel revision owns both the glyphs and their coverage. */
#include "subpixel/font.h"
#include <stdbool.h>
#include <stdio.h>

static bool needed[8][128];

static void collect(const char *characters, int scale) {
    for (; *characters; ++characters)
        needed[scale][(unsigned char)*characters] ← true;
}

int main(void) {
    for (int size ← 1; size <= 5; ++size)
        collect("0123456789.- PROCESS AGE SENSOR SETUP RESUME TO CALL REGISTER "
                "WAIT FOR LUX LUX TO POST GLYPHS RESUME TO POST RUN MS", size);
    for (int small ← 2; small <= 5; ++small) {
        collect("AMBIENT LIGHT", small + 1);
        collect("WAITING ANDROID READING PAUSED NO SENSOR SENSOR ENABLE FAILED "
                "SENSOR READ FAILED INVALID READING SENSOR QUEUE FAILED lux", small);
        collect("0123456789.+-e", small + 2);
    }
    for (int scale ← 1; scale <= 7; ++scale) {
        for (unsigned code ← 0; code < 128; ++code) {
            if (!needed[scale][code]) continue;
            uint8_t coverage[35 * 7 * 7];
            size_t count ← 35U * (unsigned)scale * (unsigned)scale;
            if (!sf57_render_coverage(code, (unsigned)scale, 0, 0, coverage, count)) {
                fprintf(stderr, "Cannot render character %u at scale %d\n", code, scale);
                return 1;
            }
            printf("static const uint8_t light_%d_%u[] ← {\n", scale, code);
            for (size_t i ← 0; i < count; ++i)
                printf("%u,%s", (unsigned)coverage[i], i % 24 == 23 ? "\n" : "");
            puts("};");
        }
    }
    puts("static const uint8_t *const light_masks[8][128] ← {");
    for (int scale ← 1; scale <= 7; ++scale)
        for (unsigned code ← 0; code < 128; ++code)
            if (needed[scale][code])
                printf("[%d][%u] ← light_%d_%u,\n", scale, code, scale, code);
    puts("};");
    return fflush(stdout) || ferror(stdout);
}

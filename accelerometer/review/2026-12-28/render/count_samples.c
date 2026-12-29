#include "subpixel/font.h"
#include "subpixel/path.h"
#include <stdio.h>
#include <assert.h>
#include <time.h>

static cp_path_report last_report;

cp_path_status __real_cp_path_rasterize(cp_coverage_plane *, const cp_path_segment *,
    size_t, const cp_path_options *,cp_path_workspace *,cp_path_report *);
cp_path_status __wrap_cp_path_rasterize(cp_coverage_plane *destination,
    const cp_path_segment *segments,size_t count, const cp_path_options *options,
    cp_path_workspace *work,cp_path_report *report) {
    cp_path_status status=__real_cp_path_rasterize(destination,segments,count,options,work,report);
    if (status==CP_PATH_OK) last_report=*report;
    return status;
}

int __real_sf57_render_coverage(uint32_t,unsigned,double,double,uint8_t *,size_t);
int __wrap_sf57_render_coverage(uint32_t glyph, unsigned scale,double phase_x,double phase_y,
    uint8_t *coverage,size_t capacity) {
    clock_t before=clock();
    int success=__real_sf57_render_coverage(glyph,scale,phase_x,phase_y,coverage,capacity);
    double cpu_ms = 1000.0*(clock()-before)/CLOCKS_PER_SEC;
    if (success) {
        fprintf(stderr,"%c\t%u\t%zu\t%zu\t%zu\t%u\t%.3f\n",(char)glyph,scale,
            last_report.sample_tests,last_report.reference_segments,
            last_report.patches,last_report.attempts,cpu_ms);
    } else {
        fprintf(stderr,"FAILED %c %u\n", (char)glyph,scale);
    }
    return success;
}

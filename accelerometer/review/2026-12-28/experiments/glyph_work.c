/* Count the rasterizer's own work report without changing either source tree. */
#include <stdio.h>
#include <time.h>
#include "subpixel/path.h"
#include "subpixel/font.h"
static cp_path_report observation;
extern cp_path_status __real_cp_path_rasterize(cp_coverage_plane *,const cp_path_segment *,size_t,const cp_path_options *,cp_path_workspace *,cp_path_report *);
extern int __real_sf57_render_coverage(uint32_t,unsigned,double,double,uint8_t *,size_t);
cp_path_status __wrap_cp_path_rasterize(cp_coverage_plane *p,const cp_path_segment *s,size_t n,const cp_path_options *opt,cp_path_workspace *w,cp_path_report *r) {
    cp_path_status result = __real_cp_path_rasterize(p,s,n,opt,w,r);
    if (result==CP_PATH_OK) observation = *r;
    return result;
}
int __wrap_sf57_render_coverage(uint32_t ch,unsigned scale,double x,double y,uint8_t *out,size_t length) {
    static unsigned call;
    observation = (cp_path_report){0};
    clock_t start = clock();
    int result = __real_sf57_render_coverage(ch,scale,x,y,out,length);
    double elapsed = (double)(clock()-start) * 1000.0 / CLOCKS_PER_SEC;
    if (!call) fprintf(stderr,"miss\tglyph\tscale\tok\ttests_charged\treference_segments\tpatches\tattempts\tms_cpu\n");
    fprintf(stderr,"%u\t%c\t%u\t%d\t%zu\t%zu\t%zu\t%u\t%.3f\n",++call,(int)ch,scale,result,
            observation.sample_tests,observation.reference_segments,observation.patches,observation.attempts,elapsed);
    return result;
}

/* Unmodified shared Subpixel API. Size the masks touched by the five
   current display scale buckets for buffers at least 360 px wide. */
#include "subpixel/font.h"
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
static uint8_t seen[21][128];
static uint8_t coverage[35*20*20];
static void marks(unsigned bucket, unsigned scale, const char *text) {
    for (; *text; ++text) {
        unsigned ch = (unsigned char)*text;
        if (ch==' ' || seen[scale][ch]) continue;
        size_t length = 35 * scale * scale;
        if (!sf57_render_coverage(ch, scale, 0, 0, coverage, length)) exit(2);
        size_t occupied = 0;
        for(size_t n=0;n<length;n++) occupied += coverage[n]!=0;
        if (!occupied) exit(3);
        if (fwrite(coverage,1,length,stdout)!=length) exit(4);
        fprintf(stderr,"%u\t%u\t%c\t%zu\t%zu\n",bucket,scale,(int)ch,length,occupied);
        seen[scale][ch]=1;
    }
}
int main(void) {
    fprintf(stderr,"width\tscale\tcharacter\tbytes\toccupied\n");
    for(unsigned b=2;b<=6;b++) {
        unsigned text=2*(b+1),title=text>7?text-4:3;
        unsigned width=180*b;
        marks(width,title,"there are inside your phone");
        marks(width,title+1,"SPRINGS");
        marks(width,text,"XYZ+-0123456789NO SENSOR");
        marks(width,text÷2,"1234567/");
        marks(width,text-b,"m/s");
        marks(width,text-b-1,"2");
    }
    return fflush(stdout)!=0;
}

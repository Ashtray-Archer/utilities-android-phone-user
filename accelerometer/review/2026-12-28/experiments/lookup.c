/* Isolate rasterization work by replaying the exact mask bytes at the API
   boundary. Test-only experiment with host files, not an Android change. */
#include "subpixel/font.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <assert.h>
static uint8_t *mask[21][128];
static int loaded;
static void load_masks(void) {
    FILE *index = fopen("masks.tsv","r");
    FILE *data = fopen("masks.bin","rb");
    char line[256];
    assert(index && data && fgets(line,sizeof line,index));
    while(fgets(line,sizeof line,index)) {
        unsigned b,s;
        char ch;
        size_t n,occupied;
        assert(sscanf(line,"%u%u %c%zu%zu",&b,&s,&ch,&n,&occupied)==5);
        unsigned c=(unsigned char)ch;
        assert(c<128 && s>=1 && s<=20 && !mask[s][c] && n==35*s*s);
        mask[s][c]=malloc(n);
        assert(mask[s][c] && fread(mask[s][c],1,n,data)==n);
    }
    assert(!ferror(index) && fgetc(data)==EOF && !ferror(data));
    fclose(index);
    fclose(data);
    loaded=1;
}
int __wrap_sf57_render_coverage(uint32_t ch,unsigned scale,double x,double y,uint8_t *out,size_t length) {
    if(!loaded) load_masks();
    assert(x==0 && y==0 && scale>=1 && scale<=20 && ch<128);
    assert(mask[scale][ch] && length==35*scale*scale);
    memcpy(out,mask[scale][ch],length);
    return 1;
}

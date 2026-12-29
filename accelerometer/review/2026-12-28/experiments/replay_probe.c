/* Feed the historical Float16 observations to the current production snapshot.
   Named synthetic cases use the same entry point. No sensor or device implied. */
#include "accelerometer_snapshot.h"
#include <stdio.h>
#include <stdlib.h>
static double norm(struct physical_acceleration p) {
    return hypot(hypot((double)p.x,p.y),p.z);
}
static int sample(const char *label, struct physical_acceleration a) {
    struct accelerometer_snapshot s;
    enum accelerometer_snapshot_status status = accelerometer_snapshot_make(a,&s);
    if (status != ACCELEROMETER_SNAPSHOT_OK && status != ACCELEROMETER_SNAPSHOT_SATURATED) return 1;
    char x[20],y[20],z[20];
    if (!sevenths_display_format_ascii(&s.screen_x,x,sizeof x) ||
        !sevenths_display_format_ascii(&s.screen_y,y,sizeof y) ||
        !sevenths_display_format_ascii(&s.screen_z,z,sizeof z)) return 2;
    struct physical_acceleration b = s.reconstructed;
    printf("%s\t%.8g\t%.8g\t%.8g\t%.8f\t%.8f\t%.8f\t%.8f\t%.8f\t%.8f\t%s\t%s\t%s\t%s\n",label,
           a.x,a.y,a.z,norm(a),b.x,b.y,b.z,norm(b),fabs(norm(a)-norm(b)),x,y,z,
           status == ACCELEROMETER_SNAPSHOT_OK ? "normal" : "saturated");
    return 0;
}
int main(void) {
    char line[256],label[64];
    if (!fgets(line,sizeof line,stdin)) return 1;
    puts("record\tx\ty\tz\tinput_norm\tdecoded_x\tdecoded_y\tdecoded_z\tdecoded_norm\tnorm_change\tshown_x\tshown_y\tshown_z\tstatus");
    int rows = 0;
    while (fgets(line,sizeof line,stdin)) {
        struct physical_acceleration a;
        if (sscanf(line,"%63[^,],%f,%f,%f",label,&a.x,&a.y,&a.z)!=4 || sample(label,a)) return 2;
        ++rows;
    }
    if (rows != 31) return 3;
    return sample("reported_display_as_input",(struct physical_acceleration){0.2F,7.9F,-0.1F}) ||
           sample("gravity",(struct physical_acceleration){0,0,9.81F}) ||
           sample("true_zero",(struct physical_acceleration){0,0,0}) ||
           sample("below_limit",(struct physical_acceleration){15.45F,15.45F,15.45F}) ||
           sample("above_limit",(struct physical_acceleration){20,20,20}) ||
           sample("opposite",(struct physical_acceleration){-20,-20,-20});
}

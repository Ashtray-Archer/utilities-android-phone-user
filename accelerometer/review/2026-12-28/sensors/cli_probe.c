#define _POSIX_C_SOURCE 200809L
#include "android_accelerometer.c"
#define main hardware_cli_main
#include "hardware_sensor.c"
#undef main
int main(int argc,char **argv){
    available_events=4;
    input[0]=(ASensorEvent){4,980000000,{11.0F,12.0F,13.0F}};
    input[1]=(ASensorEvent){1,1000000000,{0,0,9.81F}};
    input[2]=(ASensorEvent){1,1020000000,{20,20,20}};
    input[3]=(ASensorEvent){1,1040000000,{15.45F,15.45F,15.45F}};
    int status=hardware_cli_main(argc,argv);
    fprintf(stderr, "cli_exit=%d stdout_error=%d\n", status, ferror(stdout));
    return status;
}

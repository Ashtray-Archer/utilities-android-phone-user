#include "android_accelerometer.c"
#include "native_main.c"
#include "accelerometer_snapshot.h"
static struct accelerometer_state state;
static struct android_app app = {.window=&sentinel,.looper=&sentinel,.userData=&state};
static void record(const char *name) {
    struct physical_acceleration xyz;
    bool ok = accelerometer_model_reconstruct(&state.model,&xyz); assert(ok);
    struct sevenths_display_value display;
    char fields[3][16];
    float values[] = {xyz.x,xyz.y,xyz.z};
    for (int index=0; index<3; ++index) {
        assert(sevenths_display_quantize(values[index],&display));
        assert(sevenths_display_format_ascii(&display, fields[index],16));
    }
    printf("%-20s frame=%02d available=%d enabled=%d sample=%d model=(%s, %s, %s)\n",
           name, posted_frames, android_accelerometer_is_available(&state.android_sensor),
           state.android_sensor.enabled, state.model.have_android_sample,
           fields[0],fields[1],fields[2]);
    FILE *f=fopen(name,"wb"); assert(f);
    assert(fwrite(screen, sizeof(screen),1,f)==1);
    assert(fclose(f)==0);
}
static void event(float x,float y,float z) {
    assert(available_events<32);
    int idx=available_events++;
    input[idx]=(ASensorEvent){ASENSOR_TYPE_ACCELEROMETER, 1000000000L+20000000L*idx,{x,y,z}};
}
static void close_current(void){
    android_accelerometer_close(&state.android_sensor);
    clear_glyph_mask_cache();
}
static void start(void) {
    state=(struct accelerometer_state){.app=&app};
    accelerometer_model_initialize(&state.model);
    enum android_accelerometer_status status = android_accelerometer_open(&state.android_sensor,app.looper,LOOPER_ID_USER,"com.ashtrayarcher.accelerometer");
    assert(status==(sensor_absent?ANDROID_ACCELEROMETER_NO_SENSOR:ANDROID_ACCELEROMETER_OK));
    handle_app_command(&app,APP_CMD_INIT_WINDOW);
}
int main(void) {
    sensor_absent=1;
    start();record("absent.rgba");close_current();
    sensor_absent=0;
    start();record("startup.rgba");
    enable_result=-1;
    handle_app_command(&app,APP_CMD_GAINED_FOCUS); record("enable-fail.rgba");
    assert(!state.android_sensor.enabled && !state.model.have_android_sample);
    enable_result=0;
    rate_result=-1;
    handle_app_command(&app,APP_CMD_GAINED_FOCUS); record("rate-fail.rgba");
    assert(!state.android_sensor.enabled && !state.model.have_android_sample && disabled_count==1);
    rate_result=0;
    handle_app_command(&app,APP_CMD_GAINED_FOCUS); record("no-event.rgba");
    assert(state.android_sensor.enabled && !state.model.have_android_sample && requested_period==20000);
    event(0,0,0); consume_sensor_events(&state); record("actual-zero.rgba");
    assert(state.model.have_android_sample);
    event(0,0,9.81F);consume_sensor_events(&state); record("actual-flat.rgba");
    queue_read_error=1; consume_sensor_events(&state);record("read-fail.rgba");
    queue_read_error=0;
    handle_app_command(&app, APP_CMD_PAUSE);
    enable_result=-1;
    handle_app_command(&app, APP_CMD_GAINED_FOCUS);record("resume-fail.rgba");
    enable_result=0; handle_app_command(&app, APP_CMD_GAINED_FOCUS);
    event(9.81F,0,0);event(0,-9.81F,0);consume_sensor_events(&state);record("burst.rgba");
    struct accelerometer_snapshot snap;
    assert(accelerometer_snapshot_make((struct physical_acceleration){15.45F,15.45F,15.45F},&snap)==ACCELEROMETER_SNAPSHOT_OK);
    event(15.45F,15.45F,15.45F);consume_sensor_events(&state);record("within-range.rgba");
    assert(accelerometer_snapshot_make((struct physical_acceleration){20,20,20},&snap)==ACCELEROMETER_SNAPSHOT_SATURATED);
    event(20,20,20);consume_sensor_events(&state);record("saturated.rgba");
    event(0,0,9.81F);consume_sensor_events(&state);record("recovered.rgba");
    close_current();
    return 0;
}

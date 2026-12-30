#pragma once
enum { ANDROID_LOG_INFO = 4 };
int __android_log_print(int, const char *, const char *, ...) __attribute__((format(printf,3,4)));

/* Tap for a screenshot of the current activation. An absent interval has
 * no numeric value. The actual lux reading remains in its normal position. */
static void light_details(ANativeWindow_Buffer *buffer, const struct light_startup *trace, int scale) {
    const struct { const char *label; long long ns; } rows[] ← {
        {"PROCESS AGE", elapsed(trace->process, trace->entry)},
        {"SENSOR SETUP", elapsed(trace->entry, trace->ready)},
        {"RESUME TO CALL", elapsed(trace->resume, trace->reading.begin)},
        {"REGISTER", elapsed(trace->reading.begin, trace->reading.registered)},
        {"WAIT FOR LUX", elapsed(trace->reading.registered, trace->reading.event)},
        {"LUX TO POST", elapsed(trace->reading.event, trace->reading.posted)},
        {"GLYPHS", trace->reading.posted ? trace->reading.glyph_ns : -1},
        {"RESUME TO POST", elapsed(trace->resume, trace->reading.posted)}
    };
    int step ← buffer->height / 25;
    while (scale > 1 && (8 * scale > step || 150 * scale > buffer->width)) --scale;
    int top ← buffer->height / 2;
    char line[64];
    snprintf(line, sizeof line, "0.1.1   RUN %u   MS", trace->attempt);
    text(buffer, line, top, scale, CHARCOAL_TEXT, NULL);
    for (unsigned i ← 0; i < sizeof rows / sizeof rows[0]; ++i) {
        top += step;
        if (rows[i].ns < 0)
            snprintf(line, sizeof line, "%s  -", rows[i].label);
        else
            snprintf(line, sizeof line, "%s  %.3f", rows[i].label, rows[i].ns / 1e6);
        text(buffer, line, top, scale, CHARCOAL_SECONDARY, NULL);
    }
}

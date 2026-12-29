.class public Lacceptance/RecipeObserver;
.super Landroid/app/Instrumentation;
.field private automation:Landroid/app/UiAutomation;
.field private activity:Landroid/app/Activity;
.field private shopping_phase:Ljava/lang/String;
.field private rejected_capture:Landroid/graphics/Bitmap;
.field private static down_time:J

.method public constructor <init>()V
    .registers 1
    invoke-direct {p0}, Landroid/app/Instrumentation;-><init>()V
    return-void
.end method

.method private static fail(Ljava/lang/String;)V
    .registers 2
    new-instance v0, Ljava/lang/IllegalStateException;
    invoke-direct {v0, p0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V
    throw v0
.end method

.method public static read(Ljava/io/InputStream;)Ljava/lang/String;
    .registers 7
    new-instance v0, Ljava/io/ByteArrayOutputStream;
    invoke-direct {v0}, Ljava/io/ByteArrayOutputStream;-><init>()V
    const/16 v1, 4096
    new-array v1, v1, [B
  :again
    invoke-virtual {p0, v1}, Ljava/io/InputStream;->read([B)I
    move-result v2
    if-ltz v2, :done
    const/4 v3, 0
    invoke-virtual {v0, v1, v3, v2}, Ljava/io/ByteArrayOutputStream;->write([BII)V
    goto :again
  :done
    invoke-virtual {p0}, Ljava/io/InputStream;->close()V
    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B
    move-result-object v0
    new-instance v1, Ljava/lang/String;
    const-string v2, "UTF-8"
    invoke-direct {v1, v0, v2}, Ljava/lang/String;-><init>([BLjava/lang/String;)V
    return-object v1
.end method

.method private asset(Ljava/lang/String;)Ljava/lang/String;
    .registers 4
    invoke-virtual {p0}, Landroid/app/Instrumentation;->getContext()Landroid/content/Context;
    move-result-object v0
    invoke-virtual {v0}, Landroid/content/Context;->getAssets()Landroid/content/res/AssetManager;
    move-result-object v0
    invoke-virtual {v0, p1}, Landroid/content/res/AssetManager;->open(Ljava/lang/String;)Ljava/io/InputStream;
    move-result-object v0
    invoke-static {v0}, Lacceptance/RecipeObserver;->read(Ljava/io/InputStream;)Ljava/lang/String;
    move-result-object v0
    return-object v0
.end method

.method private shell(Ljava/lang/String;)Ljava/lang/String;
    .registers 5
    iget-object v0, p0, Lacceptance/RecipeObserver;->automation:Landroid/app/UiAutomation;
    invoke-virtual {v0, p1}, Landroid/app/UiAutomation;->executeShellCommand(Ljava/lang/String;)Landroid/os/ParcelFileDescriptor;
    move-result-object v0
    new-instance v1, Landroid/os/ParcelFileDescriptor$AutoCloseInputStream;
    invoke-direct {v1, v0}, Landroid/os/ParcelFileDescriptor$AutoCloseInputStream;-><init>(Landroid/os/ParcelFileDescriptor;)V
    invoke-static {v1}, Lacceptance/RecipeObserver;->read(Ljava/io/InputStream;)Ljava/lang/String;
    move-result-object v0
    return-object v0
.end method

.method public static hash(Ljava/lang/String;)Ljava/lang/String;
    .registers 4
    invoke-virtual {p0}, Ljava/lang/String;->hashCode()I
    move-result v0
    invoke-static {v0}, Ljava/lang/Integer;->toHexString(I)Ljava/lang/String;
    move-result-object v0
  :pad
    invoke-virtual {v0}, Ljava/lang/String;->length()I
    move-result v1
    const/16 v2, 8
    if-ge v1, v2, :done
    const-string v1, "0"
    invoke-virtual {v1, v0}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    goto :pad
  :done
    const-string v1, "hash="
    invoke-virtual {v1, v0}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    return-object v0
.end method

.method private clear()V
    .registers 2
    const-string v0, "logcat -c"
    invoke-direct {p0, v0}, Lacceptance/RecipeObserver;->shell(Ljava/lang/String;)Ljava/lang/String;
    return-void
.end method

.method private expect(Ljava/lang/String;)V
    .registers 12
    new-instance v0, Ljava/lang/StringBuilder;
    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
    const-string v1, "expected/"
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const-string v1, ".view"
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    invoke-direct {p0, v0}, Lacceptance/RecipeObserver;->asset(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    invoke-static {v0}, Lacceptance/RecipeObserver;->hash(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    invoke-static {}, Landroid/os/SystemClock;->uptimeMillis()J
    move-result-wide v2
    const-wide/32 v4, 60000
    add-long/2addr v2, v4
  :again
    const-string v1, "logcat -d -v raw -s GGRecipeView:I GGRecipeBounds:I"
    invoke-direct {p0, v1}, Lacceptance/RecipeObserver;->shell(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v1
    const-string v9, "expected projection missing"
    invoke-virtual {v1, v0}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v6
    if-eqz v6, :wait
    const-string v9, "native control bounds missing"
    const-string v6, "control=0 x="
    invoke-virtual {v1, v6}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v6
    if-eqz v6, :wait
    # Bounds are printed before the frame posts. Keep the existing settling
    # interval before sampling and retry if the display is still unready.
    const-wide/16 v4, 250
    invoke-static {v4, v5}, Landroid/os/SystemClock;->sleep(J)V
    invoke-direct {p0, p1}, Lacceptance/RecipeObserver;->capture_ready(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v9
    if-eqz v9, :passed
  :wait
    invoke-static {}, Landroid/os/SystemClock;->uptimeMillis()J
    move-result-wide v4
    cmp-long v6, v4, v2
    if-ltz v6, :sleep
    invoke-direct {p0}, Lacceptance/RecipeObserver;->save_rejected_capture()V
    const-string v0, "FAIL expected view "
    invoke-virtual {v0, p1}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    const-string v6, " ("
    invoke-virtual {v0, v6}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    invoke-virtual {v0, v9}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    const-string v6, ")"
    invoke-virtual {v0, v6}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    invoke-static {v0}, Lacceptance/RecipeObserver;->fail(Ljava/lang/String;)V
  :sleep
    const-wide/16 v4, 200
    invoke-static {v4, v5}, Landroid/os/SystemClock;->sleep(J)V
    goto :again
  :passed
    new-instance v7, Landroid/os/Bundle;
    invoke-direct {v7}, Landroid/os/Bundle;-><init>()V
    const-string v8, "phase"
    invoke-virtual {v7, v8, p1}, Landroid/os/Bundle;->putString(Ljava/lang/String;Ljava/lang/String;)V
    const-string v8, "matched_view"
    invoke-virtual {v7, v8, v0}, Landroid/os/Bundle;->putString(Ljava/lang/String;Ljava/lang/String;)V
    const/4 v8, 1
    invoke-virtual {p0, v8, v7}, Landroid/app/Instrumentation;->sendStatus(ILandroid/os/Bundle;)V
    return-void
.end method

.method private wait_picker()V
    .registers 8
    invoke-static {}, Landroid/os/SystemClock;->uptimeMillis()J
    move-result-wide v0
    const-wide/16 v2, 20000
    add-long/2addr v0, v2
  :again
    iget-object v4, p0, Lacceptance/RecipeObserver;->automation:Landroid/app/UiAutomation;
    invoke-virtual {v4}, Landroid/app/UiAutomation;->getRootInActiveWindow()Landroid/view/accessibility/AccessibilityNodeInfo;
    move-result-object v4
    if-eqz v4, :wait
    invoke-virtual {v4}, Landroid/view/accessibility/AccessibilityNodeInfo;->getPackageName()Ljava/lang/CharSequence;
    move-result-object v4
    if-eqz v4, :wait
    invoke-virtual {v4}, Ljava/lang/Object;->toString()Ljava/lang/String;
    move-result-object v4
    const-string v5, ".documentsui"
    invoke-virtual {v4, v5}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z
    move-result v5
    if-nez v5, :done
  :wait
    invoke-static {}, Landroid/os/SystemClock;->uptimeMillis()J
    move-result-wide v2
    cmp-long v4, v2, v0
    if-ltz v4, :sleep
    const-string v4, "FAIL system document picker did not open"
    invoke-static {v4}, Lacceptance/RecipeObserver;->fail(Ljava/lang/String;)V
  :sleep
    const-wide/16 v2, 200
    invoke-static {v2, v3}, Landroid/os/SystemClock;->sleep(J)V
    goto :again
  :done
    return-void
.end method

.method private focused_window()Z
    .registers 2
    iget-object v0, p0, Lacceptance/RecipeObserver;->activity:Landroid/app/Activity;
    invoke-virtual {v0}, Landroid/app/Activity;->hasWindowFocus()Z
    move-result v0
    return v0
.end method

# A native layout log precedes posting its Surface. Poll for the focused,
# composited app within the same deadline as the projection and bounds.
.method private capture_ready(Ljava/lang/String;)Ljava/lang/String;
    .registers 5
    invoke-direct {p0}, Lacceptance/RecipeObserver;->focused_window()Z
    move-result v0
    if-nez v0, :capture
    const-string v0, "app window lacks input focus"
    return-object v0
  :capture
    iget-object v0, p0, Lacceptance/RecipeObserver;->automation:Landroid/app/UiAutomation;
    invoke-virtual {v0}, Landroid/app/UiAutomation;->takeScreenshot()Landroid/graphics/Bitmap;
    move-result-object v0
    if-nez v0, :image
    const-string v0, "display capture returned no bitmap"
    return-object v0
  :image
    invoke-direct {p0}, Lacceptance/RecipeObserver;->focused_window()Z
    move-result v1
    if-nez v1, :colors
    invoke-direct {p0, v0}, Lacceptance/RecipeObserver;->remember_rejected_capture(Landroid/graphics/Bitmap;)V
    const-string v0, "app window lost input focus during capture"
    return-object v0
  :colors
    invoke-static {v0}, Lacceptance/RecipeObserver;->visible_canvas(Landroid/graphics/Bitmap;)Z
    move-result v1
    if-nez v1, :save
    invoke-direct {p0, v0}, Lacceptance/RecipeObserver;->remember_rejected_capture(Landroid/graphics/Bitmap;)V
    const-string v0, "native background and button pixels missing"
    return-object v0
  :save
    const/4 v1, 0
    invoke-direct {p0, v1}, Lacceptance/RecipeObserver;->remember_rejected_capture(Landroid/graphics/Bitmap;)V
    invoke-direct {p0, p1, v0}, Lacceptance/RecipeObserver;->write_screenshot(Ljava/lang/String;Landroid/graphics/Bitmap;)Z
    move-result v0
    if-nez v0, :done
    const-string v0, "visible screenshot PNG encoding failed"
    return-object v0
  :done
    const/4 v0, 0
    return-object v0
.end method

.method private remember_rejected_capture(Landroid/graphics/Bitmap;)V
    .registers 3
    iget-object v0, p0, Lacceptance/RecipeObserver;->rejected_capture:Landroid/graphics/Bitmap;
    if-eqz v0, :store
    invoke-virtual {v0}, Landroid/graphics/Bitmap;->recycle()V
  :store
    iput-object p1, p0, Lacceptance/RecipeObserver;->rejected_capture:Landroid/graphics/Bitmap;
    return-void
.end method

.method private save_rejected_capture()V
    .registers 4
    iget-object v0, p0, Lacceptance/RecipeObserver;->rejected_capture:Landroid/graphics/Bitmap;
    if-eqz v0, :done
    const/4 v1, 0
    iput-object v1, p0, Lacceptance/RecipeObserver;->rejected_capture:Landroid/graphics/Bitmap;
    const-string v1, "failure"
    invoke-direct {p0, v1, v0}, Lacceptance/RecipeObserver;->write_screenshot(Ljava/lang/String;Landroid/graphics/Bitmap;)Z
  :done
    return-void
.end method

.method private write_screenshot(Ljava/lang/String;Landroid/graphics/Bitmap;)Z
    .registers 7
    invoke-virtual {p0}, Landroid/app/Instrumentation;->getTargetContext()Landroid/content/Context;
    move-result-object v1
    invoke-virtual {v1}, Landroid/content/Context;->getCacheDir()Ljava/io/File;
    move-result-object v1
    const-string v2, "gg-"
    invoke-virtual {v2, p1}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v2
    const-string v3, ".png"
    invoke-virtual {v2, v3}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v2
    new-instance v3, Ljava/io/File;
    invoke-direct {v3, v1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V
    new-instance v1, Ljava/io/FileOutputStream;
    invoke-direct {v1, v3}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    sget-object v2, Landroid/graphics/Bitmap$CompressFormat;->PNG:Landroid/graphics/Bitmap$CompressFormat;
    const/16 v3, 100
    invoke-virtual {p2, v2, v3, v1}, Landroid/graphics/Bitmap;->compress(Landroid/graphics/Bitmap$CompressFormat;ILjava/io/OutputStream;)Z
    move-result v2
    invoke-virtual {v1}, Ljava/io/FileOutputStream;->close()V
    invoke-virtual {p2}, Landroid/graphics/Bitmap;->recycle()V
    return v2
.end method

# Captured API34 RGB values have lower precision than the painted RGB values:
# green (57,86,61) is (58,85,58). Permit at most four levels per channel while
# still requiring opaque pixels; black and dimmed/obscured screens cannot match.
.method private static close_color(II)Z
    .registers 8
    ushr-int/lit8 v0, p0, 24
    const/16 v1, 255
    if-ne v0, v1, :different
    const/4 v2, 0
  :channel
    ushr-int v0, p0, v2
    and-int/lit16 v0, v0, 255
    ushr-int v3, p1, v2
    and-int/lit16 v3, v3, 255
    sub-int/2addr v0, v3
    const/4 v4, 4
    if-gt v0, v4, :different
    const/4 v4, -4
    if-lt v0, v4, :different
    add-int/lit8 v2, v2, 8
    const/16 v4, 24
    if-lt v2, v4, :channel
    const/4 v0, 1
    return v0
  :different
    const/4 v0, 0
    return v0
.end method

# Independently observe the displayed pixels. A correct model hash and a valid
# PNG must not admit a blank Surface or an obscuring system dialog.
.method public static visible_canvas(Landroid/graphics/Bitmap;)Z
    .registers 10
    invoke-virtual {p0}, Landroid/graphics/Bitmap;->getWidth()I
    move-result v0
    invoke-virtual {p0}, Landroid/graphics/Bitmap;->getHeight()I
    move-result v1
    const/4 v5, 0
    const/4 v6, 0
    const/4 v3, 0
  :row
    if-ge v3, v1, :missing
    const/4 v2, 0
  :column
    if-ge v2, v0, :next
    invoke-virtual {p0, v2, v3}, Landroid/graphics/Bitmap;->getPixel(II)I
    move-result v4
    const v7, 0xff39563d
    invoke-static {v4, v7}, Lacceptance/RecipeObserver;->close_color(II)Z
    move-result v8
    if-eqz v8, :background
    const/4 v5, 1
  :background
    const v7, 0xff202521
    invoke-static {v4, v7}, Lacceptance/RecipeObserver;->close_color(II)Z
    move-result v8
    if-eqz v8, :observed
    const/4 v6, 1
  :observed
    and-int v8, v5, v6
    if-nez v8, :found
    add-int/lit8 v2, v2, 16
    goto :column
  :next
    add-int/lit8 v3, v3, 16
    goto :row
  :found
    const/4 v0, 1
    return v0
  :missing
    const/4 v0, 0
    return v0
.end method

.method private static inject(Landroid/app/UiAutomation;IFF)V
    .registers 12
    invoke-static {}, Landroid/os/SystemClock;->uptimeMillis()J
    move-result-wide v2
    if-nez p1, :retained
    sput-wide v2, Lacceptance/RecipeObserver;->down_time:J
  :retained
    sget-wide v0, Lacceptance/RecipeObserver;->down_time:J
    move v4, p1
    move v5, p2
    move v6, p3
    const/4 v7, 0
    invoke-static/range {v0 .. v7}, Landroid/view/MotionEvent;->obtain(JJIFFI)Landroid/view/MotionEvent;
    move-result-object v0
    const/16 v1, 0x1002
    invoke-virtual {v0, v1}, Landroid/view/MotionEvent;->setSource(I)V
    const/4 v1, 1
    invoke-virtual {p0, v0, v1}, Landroid/app/UiAutomation;->injectInputEvent(Landroid/view/InputEvent;Z)Z
    move-result v1
    invoke-virtual {v0}, Landroid/view/MotionEvent;->recycle()V
    if-nez v1, :done
    const-string v0, "FAIL native recipe touch injection"
    invoke-static {v0}, Lacceptance/RecipeObserver;->fail(Ljava/lang/String;)V
  :done
    return-void
.end method

.method private require_touch_focus()V
    .registers 2
    invoke-direct {p0}, Lacceptance/RecipeObserver;->focused_window()Z
    move-result v0
    if-nez v0, :done
    const-string v0, "FAIL native recipe touch target lacks input focus"
    invoke-static {v0}, Lacceptance/RecipeObserver;->fail(Ljava/lang/String;)V
  :done
    return-void
.end method

.method private tap(II)V
    .registers 12
    const/4 v8, 0
  :position
    new-instance v0, Ljava/lang/StringBuilder;
    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
    const-string v1, "row="
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    const-string v1, " control="
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    # The target row can be above the viewport after visiting a department.
    const-string v1, " x=([0-9]+) y=(-?[0-9]+)"
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;
    move-result-object v0
    const-string v1, "logcat -d -v raw -s GGRecipeBounds:I"
    invoke-direct {p0, v1}, Lacceptance/RecipeObserver;->shell(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, v1}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;
    move-result-object v0
    const/4 v1, -1
    const/4 v2, -1
  :again
    invoke-virtual {v0}, Ljava/util/regex/Matcher;->find()Z
    move-result v3
    if-eqz v3, :coordinates
    const/4 v3, 1
    invoke-virtual {v0, v3}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;
    move-result-object v1
    invoke-static {v1}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I
    move-result v1
    const/4 v3, 2
    invoke-virtual {v0, v3}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;
    move-result-object v2
    invoke-static {v2}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I
    move-result v2
    goto :again
  :coordinates
    if-gez v1, :visible
    const-string v0, "FAIL missing native recipe touch bounds"
    invoke-static {v0}, Lacceptance/RecipeObserver;->fail(Ljava/lang/String;)V
  :visible
    invoke-direct {p0, v2}, Lacceptance/RecipeObserver;->scroll_if_needed(I)Z
    move-result v3
    if-eqz v3, :offset
    add-int/lit8 v8, v8, 1
    const/16 v3, 12
    if-lt v8, v3, :position
    const-string v0, "FAIL native control did not scroll into the visible body"
    invoke-static {v0}, Lacceptance/RecipeObserver;->fail(Ljava/lang/String;)V
  :offset
    iget-object v0, p0, Lacceptance/RecipeObserver;->activity:Landroid/app/Activity;
    invoke-virtual {v0}, Landroid/app/Activity;->getWindow()Landroid/view/Window;
    move-result-object v0
    invoke-virtual {v0}, Landroid/view/Window;->getDecorView()Landroid/view/View;
    move-result-object v0
    const/4 v3, 2
    new-array v3, v3, [I
    invoke-virtual {v0, v3}, Landroid/view/View;->getLocationOnScreen([I)V
    const/4 v4, 0
    aget v0, v3, v4
    add-int/2addr v1, v0
    const/4 v4, 1
    aget v0, v3, v4
    add-int/2addr v2, v0
    int-to-float v1, v1
    int-to-float v2, v2
    invoke-direct {p0}, Lacceptance/RecipeObserver;->require_touch_focus()V
    invoke-direct {p0}, Lacceptance/RecipeObserver;->clear()V
    iget-object v0, p0, Lacceptance/RecipeObserver;->automation:Landroid/app/UiAutomation;
    const/4 v3, 0
    invoke-static {v0, v3, v1, v2}, Lacceptance/RecipeObserver;->inject(Landroid/app/UiAutomation;IFF)V
    const-wide/16 v4, 60
    invoke-static {v4, v5}, Landroid/os/SystemClock;->sleep(J)V
    const/4 v3, 1
    invoke-static {v0, v3, v1, v2}, Lacceptance/RecipeObserver;->inject(Landroid/app/UiAutomation;IFF)V
    return-void
.end method

.method private scroll_if_needed(I)Z
    .registers 13
    const-string v0, "viewport top=([0-9]+) bottom=([0-9]+)"
    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;
    move-result-object v0
    const-string v1, "logcat -d -v raw -s GGRecipeBounds:I"
    invoke-direct {p0, v1}, Lacceptance/RecipeObserver;->shell(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, v1}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;
    move-result-object v0
    const/4 v1, -1
    const/4 v2, -1
  :again
    invoke-virtual {v0}, Ljava/util/regex/Matcher;->find()Z
    move-result v3
    if-eqz v3, :bounds
    const/4 v3, 1
    invoke-virtual {v0, v3}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;
    move-result-object v1
    invoke-static {v1}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I
    move-result v1
    const/4 v3, 2
    invoke-virtual {v0, v3}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;
    move-result-object v2
    invoke-static {v2}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I
    move-result v2
    goto :again
  :bounds
    if-ltz v1, :missing
    add-int/lit8 v1, v1, 24
    add-int/lit8 v2, v2, -24
    if-lt p1, v1, :above
    if-gt p1, v2, :below
    const/4 v0, 0
    return v0
  :above
    move v3, v1
    move v4, v2
    goto :swipe
  :below
    move v3, v2
    move v4, v1
  :swipe
    iget-object v0, p0, Lacceptance/RecipeObserver;->activity:Landroid/app/Activity;
    invoke-virtual {v0}, Landroid/app/Activity;->getWindow()Landroid/view/Window;
    move-result-object v0
    invoke-virtual {v0}, Landroid/view/Window;->getDecorView()Landroid/view/View;
    move-result-object v0
    invoke-virtual {v0}, Landroid/view/View;->getWidth()I
    move-result v5
    div-int/lit8 v5, v5, 2
    const/4 v1, 2
    new-array v1, v1, [I
    invoke-virtual {v0, v1}, Landroid/view/View;->getLocationOnScreen([I)V
    const/4 v2, 0
    aget v0, v1, v2
    add-int/2addr v5, v0
    const/4 v2, 1
    aget v0, v1, v2
    add-int/2addr v3, v0
    add-int/2addr v4, v0
    int-to-float v5, v5
    int-to-float v3, v3
    int-to-float v4, v4
    invoke-direct {p0}, Lacceptance/RecipeObserver;->require_touch_focus()V
    iget-object v0, p0, Lacceptance/RecipeObserver;->automation:Landroid/app/UiAutomation;
    const/4 v1, 0
    invoke-static {v0, v1, v5, v3}, Lacceptance/RecipeObserver;->inject(Landroid/app/UiAutomation;IFF)V
    const-wide/16 v6, 60
    invoke-static {v6, v7}, Landroid/os/SystemClock;->sleep(J)V
    const/4 v1, 2
    invoke-static {v0, v1, v5, v4}, Lacceptance/RecipeObserver;->inject(Landroid/app/UiAutomation;IFF)V
    invoke-static {v6, v7}, Landroid/os/SystemClock;->sleep(J)V
    const/4 v1, 1
    invoke-static {v0, v1, v5, v4}, Lacceptance/RecipeObserver;->inject(Landroid/app/UiAutomation;IFF)V
    const-wide/16 v6, 400
    invoke-static {v6, v7}, Landroid/os/SystemClock;->sleep(J)V
    const/4 v0, 1
    return v0
  :missing
    const-string v0, "FAIL missing native recipe viewport bounds"
    invoke-static {v0}, Lacceptance/RecipeObserver;->fail(Ljava/lang/String;)V
    const/4 v0, 0
    return v0
.end method

.method private deliver()V
    .registers 9
    const-string v0, "fixture.recipe"
    invoke-direct {p0, v0}, Lacceptance/RecipeObserver;->asset(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    invoke-virtual {p0}, Landroid/app/Instrumentation;->getTargetContext()Landroid/content/Context;
    move-result-object v1
    invoke-virtual {v1}, Landroid/content/Context;->getCacheDir()Ljava/io/File;
    move-result-object v1
    new-instance v2, Ljava/io/File;
    const-string v3, "observer-input.recipe"
    invoke-direct {v2, v1, v3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V
    new-instance v1, Ljava/io/FileOutputStream;
    invoke-direct {v1, v2}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    const-string v3, "UTF-8"
    invoke-virtual {v0, v3}, Ljava/lang/String;->getBytes(Ljava/lang/String;)[B
    move-result-object v0
    invoke-virtual {v1, v0}, Ljava/io/FileOutputStream;->write([B)V
    invoke-virtual {v1}, Ljava/io/FileOutputStream;->close()V
    invoke-static {v2}, Landroid/net/Uri;->fromFile(Ljava/io/File;)Landroid/net/Uri;
    move-result-object v0
    new-instance v1, Landroid/content/Intent;
    invoke-direct {v1}, Landroid/content/Intent;-><init>()V
    invoke-virtual {v1, v0}, Landroid/content/Intent;->setData(Landroid/net/Uri;)Landroid/content/Intent;
    new-instance v0, Lacceptance/RecipeDeliver;
    iget-object v2, p0, Lacceptance/RecipeObserver;->activity:Landroid/app/Activity;
    invoke-direct {v0, v2, v1}, Lacceptance/RecipeDeliver;-><init>(Landroid/app/Activity;Landroid/content/Intent;)V
    invoke-virtual {p0, v0}, Landroid/app/Instrumentation;->runOnMainSync(Ljava/lang/Runnable;)V
    iget-object v0, p0, Lacceptance/RecipeObserver;->automation:Landroid/app/UiAutomation;
    const/4 v1, 1
    invoke-virtual {v0, v1}, Landroid/app/UiAutomation;->performGlobalAction(I)Z
    return-void
.end method

.method public onCreate(Landroid/os/Bundle;)V
    .registers 3
    invoke-super {p0, p1}, Landroid/app/Instrumentation;->onCreate(Landroid/os/Bundle;)V
    if-eqz p1, :start
    const-string v0, "shopping_phase"
    invoke-virtual {p1, v0}, Landroid/os/Bundle;->getString(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    iput-object v0, p0, Lacceptance/RecipeObserver;->shopping_phase:Ljava/lang/String;
  :start
    invoke-virtual {p0}, Landroid/app/Instrumentation;->start()V
    return-void
.end method

# Shared SDK-only observation helpers. They do not call recipe exports or
# mutate the app's opaque state; actions are real touches and IME messages.
.method public editor_launch()V
    .registers 4
    invoke-virtual {p0}, Landroid/app/Instrumentation;->getUiAutomation()Landroid/app/UiAutomation;
    move-result-object v0
    iput-object v0, p0, Lacceptance/RecipeObserver;->automation:Landroid/app/UiAutomation;
    invoke-direct {p0}, Lacceptance/RecipeObserver;->clear()V
    new-instance v0, Landroid/content/Intent;
    invoke-direct {v0}, Landroid/content/Intent;-><init>()V
    const-string v1, "org.isomorphisms.greengrocer"
    const-string v2, "org.isomorphisms.greengrocer.RecipeActivity"
    invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->setClassName(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;
    const/high16 v1, 0x10000000
    invoke-virtual {v0, v1}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;
    invoke-virtual {p0, v0}, Landroid/app/Instrumentation;->startActivitySync(Landroid/content/Intent;)Landroid/app/Activity;
    move-result-object v0
    iput-object v0, p0, Lacceptance/RecipeObserver;->activity:Landroid/app/Activity;
    return-void
.end method

.method public editor_tap(II)V
    .registers 3
    invoke-direct {p0, p1, p2}, Lacceptance/RecipeObserver;->tap(II)V
    return-void
.end method
.method public editor_expect(Ljava/lang/String;)V
    .registers 2
    invoke-direct {p0, p1}, Lacceptance/RecipeObserver;->expect(Ljava/lang/String;)V
    return-void
.end method
.method public editor_shell(Ljava/lang/String;)Ljava/lang/String;
    .registers 3
    invoke-direct {p0, p1}, Lacceptance/RecipeObserver;->shell(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    return-object v0
.end method

.method private expect_store(Ljava/lang/String;)V
    .locals 3
    invoke-static {}, Ljava/util/Calendar;->getInstance()Ljava/util/Calendar;
    move-result-object v0
    const/4 v1, 0x2
    invoke-virtual {v0, v1}, Ljava/util/Calendar;->get(I)I
    move-result v0
    add-int/lit8 v0, v0, 0x1
    new-instance v2, Ljava/lang/StringBuilder;
    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V
    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v2
    invoke-direct {p0, v2}, Lacceptance/RecipeObserver;->expect(Ljava/lang/String;)V
    return-void
.end method

.method private tap_and_expect(IILjava/lang/String;)V
    .registers 4
    invoke-direct {p0, p1, p2}, Lacceptance/RecipeObserver;->tap(II)V
    invoke-direct {p0, p3}, Lacceptance/RecipeObserver;->expect(Ljava/lang/String;)V
    return-void
.end method

.method private seed_shopping_list()V
    .registers 4
    const/4 v0, 0
    invoke-direct {p0, v0, v0}, Lacceptance/RecipeObserver;->tap(II)V
    const-string v0, "hardware-"
    invoke-direct {p0, v0}, Lacceptance/RecipeObserver;->expect_store(Ljava/lang/String;)V
    const/4 v0, 1
    const/4 v1, 0
    const-string v2, "shop-hardware-all"
    invoke-direct {p0, v0, v1, v2}, Lacceptance/RecipeObserver;->tap_and_expect(IILjava/lang/String;)V
    const/4 v0, 3
    const-string v2, "shop-hardware-one"
    invoke-direct {p0, v0, v1, v2}, Lacceptance/RecipeObserver;->tap_and_expect(IILjava/lang/String;)V
    const/4 v0, 0
    const-string v2, "shop-stores-after-hardware"
    invoke-direct {p0, v0, v1, v2}, Lacceptance/RecipeObserver;->tap_and_expect(IILjava/lang/String;)V
    const/4 v0, 1
    invoke-direct {p0, v0, v1}, Lacceptance/RecipeObserver;->tap(II)V
    const-string v0, "indian-"
    invoke-direct {p0, v0}, Lacceptance/RecipeObserver;->expect_store(Ljava/lang/String;)V
    const/4 v0, 1
    const-string v2, "shop-indian-all"
    invoke-direct {p0, v0, v1, v2}, Lacceptance/RecipeObserver;->tap_and_expect(IILjava/lang/String;)V
    const/4 v0, 3
    const-string v2, "shop-indian-one"
    invoke-direct {p0, v0, v1, v2}, Lacceptance/RecipeObserver;->tap_and_expect(IILjava/lang/String;)V
    const-string v2, "shop-indian-two"
    invoke-direct {p0, v0, v1, v2}, Lacceptance/RecipeObserver;->tap_and_expect(IILjava/lang/String;)V
    const/4 v0, 2
    const-string v2, "shop-departments"
    invoke-direct {p0, v0, v1, v2}, Lacceptance/RecipeObserver;->tap_and_expect(IILjava/lang/String;)V
    const/4 v0, 7
    const-string v2, "shop-produce"
    invoke-direct {p0, v0, v1, v2}, Lacceptance/RecipeObserver;->tap_and_expect(IILjava/lang/String;)V
    const/4 v0, 0
    const/4 v1, 1
    const-string v2, "shop-mixed"
    invoke-direct {p0, v0, v1, v2}, Lacceptance/RecipeObserver;->tap_and_expect(IILjava/lang/String;)V
    return-void
.end method

.method private observe_shopping(Ljava/lang/String;)V
    .registers 5
    const-string v0, "seed"
    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v0
    if-eqz v0, :edit
    invoke-direct {p0}, Lacceptance/RecipeObserver;->seed_shopping_list()V
    return-void
  :edit
    const-string v0, "failed"
    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v0
    if-eqz v0, :retry
    const/4 v0, 2
    const/4 v1, 0
    const-string v2, "shop-mixed"
    invoke-direct {p0, v0, v1, v2}, Lacceptance/RecipeObserver;->tap_and_expect(IILjava/lang/String;)V
    const/4 v0, 4
    const/4 v1, 1
    const-string v2, "shop-failed-save"
    invoke-direct {p0, v0, v1, v2}, Lacceptance/RecipeObserver;->tap_and_expect(IILjava/lang/String;)V
    return-void
  :retry
    const-string v0, "edit"
    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v0
    if-eqz v0, :reopen
    const/4 v0, 2
    const/4 v1, 0
    const-string v2, "shop-mixed"
    invoke-direct {p0, v0, v1, v2}, Lacceptance/RecipeObserver;->tap_and_expect(IILjava/lang/String;)V
    const/4 v0, 4
    const/4 v1, 1
    const-string v2, "shop-rice-less"
    invoke-direct {p0, v0, v1, v2}, Lacceptance/RecipeObserver;->tap_and_expect(IILjava/lang/String;)V
    const/4 v0, 2
    const-string v2, "shop-rice-only"
    invoke-direct {p0, v0, v1, v2}, Lacceptance/RecipeObserver;->tap_and_expect(IILjava/lang/String;)V
    return-void
  :reopen
    const-string v0, "reopen"
    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v0
    if-eqz v0, :invalid
    const/4 v0, 2
    const/4 v1, 0
    const-string v2, "shop-reopened"
    invoke-direct {p0, v0, v1, v2}, Lacceptance/RecipeObserver;->tap_and_expect(IILjava/lang/String;)V
    return-void
  :invalid
    const-string v0, "FAIL unknown shopping observation phase"
    invoke-static {v0}, Lacceptance/RecipeObserver;->fail(Ljava/lang/String;)V
    return-void
.end method

.method public onStart()V
    .registers 9
  :start
    invoke-virtual {p0}, Lacceptance/RecipeObserver;->editor_launch()V
    const-string v0, "stores-home"
    invoke-direct {p0, v0}, Lacceptance/RecipeObserver;->expect(Ljava/lang/String;)V
    iget-object v0, p0, Lacceptance/RecipeObserver;->shopping_phase:Ljava/lang/String;
    if-eqz v0, :recipes
    invoke-direct {p0, v0}, Lacceptance/RecipeObserver;->observe_shopping(Ljava/lang/String;)V
    const-string v2, "PASS installed two-store shopping touch phase "
    invoke-virtual {v2, v0}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v2
    goto/16 :passed
  :recipes
    const/4 v0, 0
    invoke-direct {p0, v0, v0}, Lacceptance/RecipeObserver;->tap(II)V
    const-string v0, "hardware-"
    invoke-direct {p0, v0}, Lacceptance/RecipeObserver;->expect_store(Ljava/lang/String;)V
    const/4 v0, 0
    invoke-direct {p0, v0, v0}, Lacceptance/RecipeObserver;->tap(II)V
    const-string v0, "stores-home"
    invoke-direct {p0, v0}, Lacceptance/RecipeObserver;->expect(Ljava/lang/String;)V
    const/4 v0, 1
    const/4 v1, 0
    invoke-direct {p0, v0, v1}, Lacceptance/RecipeObserver;->tap(II)V
    const-string v0, "indian-"
    invoke-direct {p0, v0}, Lacceptance/RecipeObserver;->expect_store(Ljava/lang/String;)V
    const/4 v0, 0
    invoke-direct {p0, v0, v0}, Lacceptance/RecipeObserver;->tap(II)V
    const-string v0, "stores-home"
    invoke-direct {p0, v0}, Lacceptance/RecipeObserver;->expect(Ljava/lang/String;)V
    const/4 v0, 2
    const/4 v1, 1
    invoke-direct {p0, v0, v1}, Lacceptance/RecipeObserver;->tap(II)V
    const-string v0, "empty"
    invoke-direct {p0, v0}, Lacceptance/RecipeObserver;->expect(Ljava/lang/String;)V
    const/4 v0, 0
    invoke-direct {p0, v0, v0}, Lacceptance/RecipeObserver;->tap(II)V
    invoke-direct {p0}, Lacceptance/RecipeObserver;->wait_picker()V
    invoke-direct {p0}, Lacceptance/RecipeObserver;->deliver()V
    const-string v0, "imported"
    invoke-direct {p0, v0}, Lacceptance/RecipeObserver;->expect(Ljava/lang/String;)V
    const/4 v0, 1
    const/4 v1, 0
    invoke-direct {p0, v0, v1}, Lacceptance/RecipeObserver;->tap(II)V
    const-string v0, "selected"
    invoke-direct {p0, v0}, Lacceptance/RecipeObserver;->expect(Ljava/lang/String;)V
    const/4 v0, 2
    const/4 v1, 1
    invoke-direct {p0, v0, v1}, Lacceptance/RecipeObserver;->tap(II)V
    const-string v0, "ingredients"
    invoke-direct {p0, v0}, Lacceptance/RecipeObserver;->expect(Ljava/lang/String;)V
    const/4 v0, 0
    const/4 v1, 1
    invoke-direct {p0, v0, v1}, Lacceptance/RecipeObserver;->tap(II)V
    const-string v0, "scaled"
    invoke-direct {p0, v0}, Lacceptance/RecipeObserver;->expect(Ljava/lang/String;)V
    const/4 v0, 1
    invoke-direct {p0, v0, v0}, Lacceptance/RecipeObserver;->tap(II)V
    const-string v0, "pantry"
    invoke-direct {p0, v0}, Lacceptance/RecipeObserver;->expect(Ljava/lang/String;)V
    const/4 v0, 3
    const/4 v1, 1
    invoke-direct {p0, v0, v1}, Lacceptance/RecipeObserver;->tap(II)V
    const-string v0, "review"
    invoke-direct {p0, v0}, Lacceptance/RecipeObserver;->expect(Ljava/lang/String;)V
    const/4 v0, 1
    const/4 v1, 0
    invoke-direct {p0, v0, v1}, Lacceptance/RecipeObserver;->tap(II)V
    const-string v0, "refused"
    invoke-direct {p0, v0}, Lacceptance/RecipeObserver;->expect(Ljava/lang/String;)V
    invoke-direct {p0}, Lacceptance/RecipeObserver;->clear()V
    const/4 v0, 4
    invoke-virtual {p0, v0}, Landroid/app/Instrumentation;->sendKeyDownUpSync(I)V
    const-string v0, "back"
    invoke-direct {p0, v0}, Lacceptance/RecipeObserver;->expect(Ljava/lang/String;)V
    const/4 v0, 2
    const/4 v1, 0
    invoke-direct {p0, v0, v1}, Lacceptance/RecipeObserver;->tap(II)V
    const-string v0, "recipes"
    invoke-direct {p0, v0}, Lacceptance/RecipeObserver;->expect(Ljava/lang/String;)V
    const/4 v0, 1
    invoke-direct {p0, v0, v0}, Lacceptance/RecipeObserver;->tap(II)V
    const-string v0, "details"
    invoke-direct {p0, v0}, Lacceptance/RecipeObserver;->expect(Ljava/lang/String;)V
    const/4 v0, 0
    invoke-direct {p0, v0, v0}, Lacceptance/RecipeObserver;->tap(II)V
    const-string v0, "saved"
    invoke-direct {p0, v0}, Lacceptance/RecipeObserver;->expect(Ljava/lang/String;)V
    const-string v2, "PASS installed native recipe import callback, selection, servings, pantry, review refusal, back and save\n"
  :passed
    new-instance v0, Landroid/os/Bundle;
    invoke-direct {v0}, Landroid/os/Bundle;-><init>()V
    const-string v1, "stream"
    invoke-virtual {v0, v1, v2}, Landroid/os/Bundle;->putString(Ljava/lang/String;Ljava/lang/String;)V
    const-string v1, "target_pid"
    invoke-static {}, Landroid/os/Process;->myPid()I
    move-result v2
    invoke-virtual {v0, v1, v2}, Landroid/os/Bundle;->putInt(Ljava/lang/String;I)V
    const/4 v1, -1
    invoke-virtual {p0, v1, v0}, Landroid/app/Instrumentation;->finish(ILandroid/os/Bundle;)V
  :end
    return-void
    .catch Ljava/lang/Throwable; {:start .. :end} :failed
  :failed
    move-exception v0
    const-string v1, "GGRecipeObserver"
    const-string v2, "Installed native recipe observation failed"
    invoke-static {v1, v2, v0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I
    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;
    move-result-object v2
    new-instance v0, Landroid/os/Bundle;
    invoke-direct {v0}, Landroid/os/Bundle;-><init>()V
    const-string v1, "stream"
    invoke-virtual {v0, v1, v2}, Landroid/os/Bundle;->putString(Ljava/lang/String;Ljava/lang/String;)V
    const/4 v1, 0
    invoke-virtual {p0, v1, v0}, Landroid/app/Instrumentation;->finish(ILandroid/os/Bundle;)V
    return-void
.end method

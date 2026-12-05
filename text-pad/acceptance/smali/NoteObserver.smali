.class public final Lorg/isomorphisms/txtpad/observer/NoteObserver;
.super Landroid/app/Instrumentation;
.implements Ljava/lang/Runnable;

.field private static final fixture:Ljava/lang/String; = "First line.\nλ → ℝ𐐷 é\n"
.field private activity:Landroid/app/Activity;
.field private write:Z
.field private enterText:Z
.field private edited:Z
.field private note:Ljava/lang/String;
.field private launchToEditor:J
.field private inputToFile:J

.method public constructor <init>()V
    .locals 0
    invoke-direct {p0}, Landroid/app/Instrumentation;-><init>()V
    return-void
.end method

.method public onCreate(Landroid/os/Bundle;)V
    .locals 2
    invoke-super {p0, p1}, Landroid/app/Instrumentation;->onCreate(Landroid/os/Bundle;)V
    const-string v0, "mode"
    const-string v1, "write"
    invoke-virtual {p1, v0, v1}, Landroid/os/Bundle;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v0
    iput-boolean v0, p0, Lorg/isomorphisms/txtpad/observer/NoteObserver;->write:Z
    invoke-virtual {p0}, Lorg/isomorphisms/txtpad/observer/NoteObserver;->start()V
    return-void
.end method

.method private outcome(Ljava/lang/String;I)V
    .locals 4
    new-instance v0, Landroid/os/Bundle;
    invoke-direct {v0}, Landroid/os/Bundle;-><init>()V
    const-string v1, "stream"
    invoke-virtual {v0, v1, p1}, Landroid/os/Bundle;->putString(Ljava/lang/String;Ljava/lang/String;)V
    iget-wide v2, p0, Lorg/isomorphisms/txtpad/observer/NoteObserver;->launchToEditor:J
    const-string v1, "launch_to_enabled_editor_poll_ms"
    invoke-virtual {v0, v1, v2, v3}, Landroid/os/Bundle;->putLong(Ljava/lang/String;J)V
    iget-wide v2, p0, Lorg/isomorphisms/txtpad/observer/NoteObserver;->inputToFile:J
    const-string v1, "input_and_save_to_exact_file_poll_ms"
    invoke-virtual {v0, v1, v2, v3}, Landroid/os/Bundle;->putLong(Ljava/lang/String;J)V
    invoke-virtual {p0, p2, v0}, Lorg/isomorphisms/txtpad/observer/NoteObserver;->finish(ILandroid/os/Bundle;)V
    return-void
.end method

.method public onStart()V
    .locals 9
    const-wide/16 v7, -0x1
    iput-wide v7, p0, Lorg/isomorphisms/txtpad/observer/NoteObserver;->launchToEditor:J
    iput-wide v7, p0, Lorg/isomorphisms/txtpad/observer/NoteObserver;->inputToFile:J
    new-instance v0, Landroid/content/Intent;
    const-string v1, "android.intent.action.MAIN"
    invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
    const-string v1, "android.intent.category.LAUNCHER"
    invoke-virtual {v0, v1}, Landroid/content/Intent;->addCategory(Ljava/lang/String;)Landroid/content/Intent;
    const-string v1, "org.isomorphisms.txtpad"
    const-string v2, "org.isomorphisms.txtpad.NoteActivity"
    invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->setClassName(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;
    const v1, 0x10000000
    invoke-virtual {v0, v1}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J
    move-result-wide v7
    invoke-virtual {p0, v0}, Lorg/isomorphisms/txtpad/observer/NoteObserver;->startActivitySync(Landroid/content/Intent;)Landroid/app/Activity;
    move-result-object v0
    iput-object v0, p0, Lorg/isomorphisms/txtpad/observer/NoteObserver;->activity:Landroid/app/Activity;

    const/16 v1, 0x96
    :wait_editor
    invoke-virtual {p0, p0}, Lorg/isomorphisms/txtpad/observer/NoteObserver;->runOnMainSync(Ljava/lang/Runnable;)V
    iget-object v2, p0, Lorg/isomorphisms/txtpad/observer/NoteObserver;->note:Ljava/lang/String;
    if-nez v2, :editor_ready
    const-wide/16 v3, 0x64
    invoke-static {v3, v4}, Landroid/os/SystemClock;->sleep(J)V
    add-int/lit8 v1, v1, -0x1
    if-gtz v1, :wait_editor
    const-string v0, "FAIL editor never became editable"
    goto :fail

    :editor_ready
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J
    move-result-wide v3
    sub-long/2addr v3, v7
    iput-wide v3, p0, Lorg/isomorphisms/txtpad/observer/NoteObserver;->launchToEditor:J
    iget-boolean v3, p0, Lorg/isomorphisms/txtpad/observer/NoteObserver;->write:Z
    if-nez v3, :write_note
    sget-object v3, Lorg/isomorphisms/txtpad/observer/NoteObserver;->fixture:Ljava/lang/String;
    invoke-virtual {v3, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v3
    if-nez v3, :reopened
    const-string v0, "FAIL visible note differed after process restart"
    goto :fail
    :reopened
    const-string v0, "PASS visible Unicode note restored after process restart"
    goto :pass

    :write_note
    # Distinguish evidence of a new Save from an old identical test file.
    invoke-virtual {v0}, Landroid/app/Activity;->getFilesDir()Ljava/io/File;
    move-result-object v0
    new-instance v2, Ljava/io/File;
    const-string v3, "note.txt"
    invoke-direct {v2, v0, v3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V
    invoke-virtual {v2}, Ljava/io/File;->exists()Z
    move-result v0
    if-eqz v0, :blank_store
    const-string v0, "FAIL write observer requires fresh test app data"
    goto :fail

    :blank_store
    const/4 v0, 0x1
    iput-boolean v0, p0, Lorg/isomorphisms/txtpad/observer/NoteObserver;->enterText:Z
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J
    move-result-wide v7
    invoke-virtual {p0, p0}, Lorg/isomorphisms/txtpad/observer/NoteObserver;->runOnMainSync(Ljava/lang/Runnable;)V
    iget-boolean v0, p0, Lorg/isomorphisms/txtpad/observer/NoteObserver;->edited:Z
    if-nez v0, :input_accepted
    const-string v0, "FAIL editor input connection or Save refused"
    goto :fail

    :input_accepted
    sget-object v3, Lorg/isomorphisms/txtpad/observer/NoteObserver;->fixture:Ljava/lang/String;
    sget-object v4, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;
    invoke-virtual {v3, v4}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B
    move-result-object v3
    const/16 v1, 0x96
    :wait_saved
    invoke-virtual {v2}, Ljava/io/File;->isFile()Z
    move-result v0
    if-nez v0, :check_bytes
    const-wide/16 v4, 0x64
    invoke-static {v4, v5}, Landroid/os/SystemClock;->sleep(J)V
    add-int/lit8 v1, v1, -0x1
    if-gtz v1, :wait_saved
    const-string v0, "FAIL Save did not publish the note"
    goto :fail
    :check_bytes
    invoke-virtual {v2}, Ljava/io/File;->toPath()Ljava/nio/file/Path;
    move-result-object v2
    invoke-static {v2}, Ljava/nio/file/Files;->readAllBytes(Ljava/nio/file/Path;)[B
    move-result-object v2
    invoke-static {v2, v3}, Ljava/util/Arrays;->equals([B[B)Z
    move-result v0
    if-nez v0, :saved
    const-string v0, "FAIL saved note bytes differ from expected UTF-8"
    goto :fail
    :saved
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J
    move-result-wide v3
    sub-long/2addr v3, v7
    iput-wide v3, p0, Lorg/isomorphisms/txtpad/observer/NoteObserver;->inputToFile:J
    const-string v0, "PASS IME input committed; Save published exact UTF-8 bytes"

    :pass
    const/4 v1, -0x1
    invoke-direct {p0, v0, v1}, Lorg/isomorphisms/txtpad/observer/NoteObserver;->outcome(Ljava/lang/String;I)V
    return-void
    :fail
    const/4 v1, 0x0
    invoke-direct {p0, v0, v1}, Lorg/isomorphisms/txtpad/observer/NoteObserver;->outcome(Ljava/lang/String;I)V
    return-void
.end method

.method public run()V
    .locals 7
    iget-object v0, p0, Lorg/isomorphisms/txtpad/observer/NoteObserver;->activity:Landroid/app/Activity;
    invoke-virtual {v0}, Landroid/app/Activity;->getResources()Landroid/content/res/Resources;
    move-result-object v1
    const-string v2, "note"
    const-string v3, "id"
    const-string v4, "org.isomorphisms.txtpad"
    invoke-virtual {v1, v2, v3, v4}, Landroid/content/res/Resources;->getIdentifier(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I
    move-result v2
    invoke-virtual {v0, v2}, Landroid/app/Activity;->findViewById(I)Landroid/view/View;
    move-result-object v2
    check-cast v2, Landroid/widget/EditText;
    if-eqz v2, :done
    invoke-virtual {v2}, Landroid/widget/EditText;->isEnabled()Z
    move-result v5
    if-eqz v5, :done
    iget-boolean v5, p0, Lorg/isomorphisms/txtpad/observer/NoteObserver;->enterText:Z
    if-nez v5, :commit
    invoke-virtual {v2}, Landroid/widget/EditText;->getText()Landroid/text/Editable;
    move-result-object v2
    invoke-virtual {v2}, Ljava/lang/Object;->toString()Ljava/lang/String;
    move-result-object v2
    iput-object v2, p0, Lorg/isomorphisms/txtpad/observer/NoteObserver;->note:Ljava/lang/String;
    return-void

    :commit
    new-instance v5, Landroid/view/inputmethod/EditorInfo;
    invoke-direct {v5}, Landroid/view/inputmethod/EditorInfo;-><init>()V
    invoke-virtual {v2, v5}, Landroid/widget/EditText;->onCreateInputConnection(Landroid/view/inputmethod/EditorInfo;)Landroid/view/inputmethod/InputConnection;
    move-result-object v5
    if-eqz v5, :done
    sget-object v2, Lorg/isomorphisms/txtpad/observer/NoteObserver;->fixture:Ljava/lang/String;
    const/4 v6, 0x1
    invoke-interface {v5, v2, v6}, Landroid/view/inputmethod/InputConnection;->commitText(Ljava/lang/CharSequence;I)Z
    move-result v6
    if-eqz v6, :done
    const-string v2, "save_note"
    invoke-virtual {v1, v2, v3, v4}, Landroid/content/res/Resources;->getIdentifier(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I
    move-result v1
    invoke-virtual {v0, v1}, Landroid/app/Activity;->findViewById(I)Landroid/view/View;
    move-result-object v1
    invoke-virtual {v1}, Landroid/view/View;->performClick()Z
    move-result v1
    iput-boolean v1, p0, Lorg/isomorphisms/txtpad/observer/NoteObserver;->edited:Z
    :done
    return-void
.end method

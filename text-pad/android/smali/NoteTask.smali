.class final Lorg/isomorphisms/txtpad/NoteTask;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

# Each task performs one I/O operation on the shared serial executor and then
# posts itself back to the UI to deliver the result.
.field private static final executor:Ljava/util/concurrent/ExecutorService;
.field private final activity:Lorg/isomorphisms/txtpad/NoteActivity;
.field private final operation:I
.field private final input:Ljava/lang/String;
.field private final destination:Landroid/net/Uri;
.field private ready:Z
.field private loadedText:Ljava/lang/String;
.field private message:Ljava/lang/String;
.field private savedText:Ljava/lang/String;

.method static constructor <clinit>()V
    .locals 1
    invoke-static {}, Ljava/util/concurrent/Executors;->newSingleThreadExecutor()Ljava/util/concurrent/ExecutorService;
    move-result-object v0
    sput-object v0, Lorg/isomorphisms/txtpad/NoteTask;->executor:Ljava/util/concurrent/ExecutorService;
    return-void
.end method

.method private constructor <init>(Lorg/isomorphisms/txtpad/NoteActivity;ILjava/lang/String;Landroid/net/Uri;)V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lorg/isomorphisms/txtpad/NoteTask;->activity:Lorg/isomorphisms/txtpad/NoteActivity;
    iput p2, p0, Lorg/isomorphisms/txtpad/NoteTask;->operation:I
    iput-object p3, p0, Lorg/isomorphisms/txtpad/NoteTask;->input:Ljava/lang/String;
    iput-object p4, p0, Lorg/isomorphisms/txtpad/NoteTask;->destination:Landroid/net/Uri;
    return-void
.end method

.method static load(Lorg/isomorphisms/txtpad/NoteActivity;)V
    .locals 3
    new-instance v0, Lorg/isomorphisms/txtpad/NoteTask;
    const/4 v1, 0x0
    const/4 v2, 0x0
    invoke-direct {v0, p0, v1, v2, v2}, Lorg/isomorphisms/txtpad/NoteTask;-><init>(Lorg/isomorphisms/txtpad/NoteActivity;ILjava/lang/String;Landroid/net/Uri;)V
    sget-object v1, Lorg/isomorphisms/txtpad/NoteTask;->executor:Ljava/util/concurrent/ExecutorService;
    invoke-interface {v1, v0}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V
    return-void
.end method

.method static save(Lorg/isomorphisms/txtpad/NoteActivity;Ljava/lang/String;)V
    .locals 3
    new-instance v0, Lorg/isomorphisms/txtpad/NoteTask;
    const/4 v1, 0x1
    const/4 v2, 0x0
    invoke-direct {v0, p0, v1, p1, v2}, Lorg/isomorphisms/txtpad/NoteTask;-><init>(Lorg/isomorphisms/txtpad/NoteActivity;ILjava/lang/String;Landroid/net/Uri;)V
    sget-object v1, Lorg/isomorphisms/txtpad/NoteTask;->executor:Ljava/util/concurrent/ExecutorService;
    invoke-interface {v1, v0}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V
    return-void
.end method

.method static export(Lorg/isomorphisms/txtpad/NoteActivity;Landroid/net/Uri;)V
    .locals 3
    new-instance v0, Lorg/isomorphisms/txtpad/NoteTask;
    const/4 v1, 0x2
    const/4 v2, 0x0
    invoke-direct {v0, p0, v1, v2, p1}, Lorg/isomorphisms/txtpad/NoteTask;-><init>(Lorg/isomorphisms/txtpad/NoteActivity;ILjava/lang/String;Landroid/net/Uri;)V
    sget-object v1, Lorg/isomorphisms/txtpad/NoteTask;->executor:Ljava/util/concurrent/ExecutorService;
    invoke-interface {v1, v0}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V
    return-void
.end method

.method public run()V
    .locals 5
    iget-object v0, p0, Lorg/isomorphisms/txtpad/NoteTask;->activity:Lorg/isomorphisms/txtpad/NoteActivity;
    iget-boolean v1, p0, Lorg/isomorphisms/txtpad/NoteTask;->ready:Z
    if-eqz v1, :perform_io

    invoke-virtual {v0}, Lorg/isomorphisms/txtpad/NoteActivity;->isDestroyed()Z
    move-result v1
    if-nez v1, :done
    iget-object v1, p0, Lorg/isomorphisms/txtpad/NoteTask;->message:Ljava/lang/String;
    if-nez v1, :has_message
    iget-object v1, p0, Lorg/isomorphisms/txtpad/NoteTask;->loadedText:Ljava/lang/String;
    invoke-virtual {v0, v1}, Lorg/isomorphisms/txtpad/NoteActivity;->loaded(Ljava/lang/String;)V
    return-void
    :has_message
    iget-object v2, p0, Lorg/isomorphisms/txtpad/NoteTask;->savedText:Ljava/lang/String;
    invoke-virtual {v0, v1, v2}, Lorg/isomorphisms/txtpad/NoteActivity;->completed(Ljava/lang/String;Ljava/lang/String;)V
    :done
    return-void

    :perform_io
    invoke-virtual {v0}, Lorg/isomorphisms/txtpad/NoteActivity;->getFilesDir()Ljava/io/File;
    move-result-object v1
    new-instance v2, Lorg/isomorphisms/txtpad/NoteStore;
    invoke-direct {v2, v1}, Lorg/isomorphisms/txtpad/NoteStore;-><init>(Ljava/io/File;)V
    iget v1, p0, Lorg/isomorphisms/txtpad/NoteTask;->operation:I
    if-nez v1, :write
    :try_load
    invoke-virtual {v2}, Lorg/isomorphisms/txtpad/NoteStore;->read()Ljava/lang/String;
    move-result-object v3
    iput-object v3, p0, Lorg/isomorphisms/txtpad/NoteTask;->loadedText:Ljava/lang/String;
    :end_load
    .catch Ljava/io/FileNotFoundException; {:try_load .. :end_load} :empty_note
    .catch Ljava/io/IOException; {:try_load .. :end_load} :load_failed
    goto :return_to_ui

    :write
    const/4 v3, 0x1
    if-ne v1, v3, :export
    iget-object v4, p0, Lorg/isomorphisms/txtpad/NoteTask;->input:Ljava/lang/String;
    :try_save
    invoke-virtual {v2, v4}, Lorg/isomorphisms/txtpad/NoteStore;->save(Ljava/lang/String;)V
    :end_save
    .catch Ljava/io/IOException; {:try_save .. :end_save} :save_failed
    iput-object v4, p0, Lorg/isomorphisms/txtpad/NoteTask;->savedText:Ljava/lang/String;
    const-string v1, "Saved"
    goto :set_message

    :export
    invoke-virtual {v0}, Lorg/isomorphisms/txtpad/NoteActivity;->getContentResolver()Landroid/content/ContentResolver;
    move-result-object v3
    iget-object v4, p0, Lorg/isomorphisms/txtpad/NoteTask;->destination:Landroid/net/Uri;
    :try_export
    invoke-virtual {v2, v3, v4}, Lorg/isomorphisms/txtpad/NoteStore;->export(Landroid/content/ContentResolver;Landroid/net/Uri;)V
    :end_export
    .catch Ljava/io/IOException; {:try_export .. :end_export} :export_failed
    .catch Ljava/lang/SecurityException; {:try_export .. :end_export} :export_failed
    .catch Ljava/lang/IllegalArgumentException; {:try_export .. :end_export} :export_failed
    const-string v1, "Copy exported"
    goto :set_message

    :empty_note
    move-exception v1
    goto :return_to_ui
    :load_failed
    move-exception v1
    const-string v1, "Txtpad could not read the saved note."
    goto :set_message
    :save_failed
    move-exception v1
    const-string v1, "Could not confirm the save. Your edits are still here."
    goto :set_message
    :export_failed
    move-exception v1
    const-string v1, "Could not export the copy. Your saved note is still here."

    :set_message
    iput-object v1, p0, Lorg/isomorphisms/txtpad/NoteTask;->message:Ljava/lang/String;
    :return_to_ui
    const/4 v1, 0x1
    iput-boolean v1, p0, Lorg/isomorphisms/txtpad/NoteTask;->ready:Z
    invoke-virtual {v0, p0}, Lorg/isomorphisms/txtpad/NoteActivity;->runOnUiThread(Ljava/lang/Runnable;)V
    return-void
.end method

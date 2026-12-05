.class final Lorg/isomorphisms/txtpad/NoteStore;
.super Ljava/lang/Object;

.field private final file:Landroid/util/AtomicFile;

.method constructor <init>(Ljava/io/File;)V
    .locals 2
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    new-instance v0, Ljava/io/File;
    const-string v1, "note.txt"
    invoke-direct {v0, p1, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V
    new-instance v1, Landroid/util/AtomicFile;
    invoke-direct {v1, v0}, Landroid/util/AtomicFile;-><init>(Ljava/io/File;)V
    iput-object v1, p0, Lorg/isomorphisms/txtpad/NoteStore;->file:Landroid/util/AtomicFile;
    return-void
.end method

.method read()Ljava/lang/String;
    .locals 3
    iget-object v0, p0, Lorg/isomorphisms/txtpad/NoteStore;->file:Landroid/util/AtomicFile;
    invoke-virtual {v0}, Landroid/util/AtomicFile;->readFully()[B
    move-result-object v0
    invoke-static {v0}, Ljava/nio/ByteBuffer;->wrap([B)Ljava/nio/ByteBuffer;
    move-result-object v0
    sget-object v1, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;
    invoke-virtual {v1}, Ljava/nio/charset/Charset;->newDecoder()Ljava/nio/charset/CharsetDecoder;
    move-result-object v1
    invoke-virtual {v1, v0}, Ljava/nio/charset/CharsetDecoder;->decode(Ljava/nio/ByteBuffer;)Ljava/nio/CharBuffer;
    move-result-object v2
    invoke-virtual {v2}, Ljava/nio/CharBuffer;->toString()Ljava/lang/String;
    move-result-object v2
    return-object v2
.end method

.method save(Ljava/lang/String;)V
    .locals 5
    sget-object v0, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;
    invoke-virtual {v0}, Ljava/nio/charset/Charset;->newEncoder()Ljava/nio/charset/CharsetEncoder;
    move-result-object v0
    invoke-static {p1}, Ljava/nio/CharBuffer;->wrap(Ljava/lang/CharSequence;)Ljava/nio/CharBuffer;
    move-result-object v1
    invoke-virtual {v0, v1}, Ljava/nio/charset/CharsetEncoder;->encode(Ljava/nio/CharBuffer;)Ljava/nio/ByteBuffer;
    move-result-object v0
    invoke-virtual {v0}, Ljava/nio/ByteBuffer;->remaining()I
    move-result v1
    new-array v1, v1, [B
    invoke-virtual {v0, v1}, Ljava/nio/ByteBuffer;->get([B)Ljava/nio/ByteBuffer;
    iget-object v0, p0, Lorg/isomorphisms/txtpad/NoteStore;->file:Landroid/util/AtomicFile;
    invoke-virtual {v0}, Landroid/util/AtomicFile;->startWrite()Ljava/io/FileOutputStream;
    move-result-object v2
    :try_write
    invoke-virtual {v2, v1}, Ljava/io/FileOutputStream;->write([B)V
    invoke-virtual {v2}, Ljava/io/FileOutputStream;->getFD()Ljava/io/FileDescriptor;
    move-result-object v3
    invoke-virtual {v3}, Ljava/io/FileDescriptor;->sync()V
    :end_write
    .catch Ljava/io/IOException; {:try_write .. :end_write} :write_failed
    invoke-virtual {v0, v2}, Landroid/util/AtomicFile;->finishWrite(Ljava/io/FileOutputStream;)V
    # AtomicFile logs some publication failures. Confirm the published bytes.
    invoke-virtual {v0}, Landroid/util/AtomicFile;->readFully()[B
    move-result-object v3
    invoke-static {v1, v3}, Ljava/util/Arrays;->equals([B[B)Z
    move-result v4
    if-nez v4, :saved
    new-instance v2, Ljava/io/IOException;
    const-string v3, "Saved bytes could not be verified"
    invoke-direct {v2, v3}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V
    throw v2
    :saved
    return-void
    :write_failed
    move-exception v3
    invoke-virtual {v0, v2}, Landroid/util/AtomicFile;->failWrite(Ljava/io/FileOutputStream;)V
    throw v3
.end method

.method export(Landroid/content/ContentResolver;Landroid/net/Uri;)V
    .locals 4
    iget-object v0, p0, Lorg/isomorphisms/txtpad/NoteStore;->file:Landroid/util/AtomicFile;
    invoke-virtual {v0}, Landroid/util/AtomicFile;->readFully()[B
    move-result-object v0
    const-string v1, "wt"
    invoke-virtual {p1, p2, v1}, Landroid/content/ContentResolver;->openOutputStream(Landroid/net/Uri;Ljava/lang/String;)Ljava/io/OutputStream;
    move-result-object v1
    if-nez v1, :stream_open
    new-instance v1, Ljava/io/IOException;
    const-string v2, "Document provider did not open a stream"
    invoke-direct {v1, v2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V
    throw v1
    :stream_open
    :export_write
    invoke-virtual {v1, v0}, Ljava/io/OutputStream;->write([B)V
    :export_written
    .catch Ljava/io/IOException; {:export_write .. :export_written} :export_failed
    invoke-virtual {v1}, Ljava/io/OutputStream;->close()V
    return-void
    :export_failed
    move-exception v2
    :export_close
    invoke-virtual {v1}, Ljava/io/OutputStream;->close()V
    :export_closed
    .catch Ljava/io/IOException; {:export_close .. :export_closed} :close_failed
    throw v2
    :close_failed
    move-exception v3
    invoke-virtual {v2, v3}, Ljava/io/IOException;->addSuppressed(Ljava/lang/Throwable;)V
    throw v2
.end method

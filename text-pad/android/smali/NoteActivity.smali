.class public final Lorg/isomorphisms/txtpad/NoteActivity;
.super Landroid/app/Activity;
.implements Landroid/view/View$OnClickListener;

.field private editor:Landroid/widget/EditText;
.field private saveButton:Landroid/view/View;
.field private exportButton:Landroid/view/View;
.field private loaded:Z
.field private savedText:Ljava/lang/String;

.method public constructor <init>()V
    .locals 0
    invoke-direct {p0}, Landroid/app/Activity;-><init>()V
    return-void
.end method

.method private id(Ljava/lang/String;Ljava/lang/String;)I
    .locals 2
    invoke-virtual {p0}, Lorg/isomorphisms/txtpad/NoteActivity;->getResources()Landroid/content/res/Resources;
    move-result-object v0
    invoke-virtual {p0}, Lorg/isomorphisms/txtpad/NoteActivity;->getPackageName()Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0, p1, p2, v1}, Landroid/content/res/Resources;->getIdentifier(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I
    move-result v0
    return v0
.end method

.method private view(Ljava/lang/String;)Landroid/view/View;
    .locals 1
    const-string v0, "id"
    invoke-direct {p0, p1, v0}, Lorg/isomorphisms/txtpad/NoteActivity;->id(Ljava/lang/String;Ljava/lang/String;)I
    move-result v0
    invoke-virtual {p0, v0}, Lorg/isomorphisms/txtpad/NoteActivity;->findViewById(I)Landroid/view/View;
    move-result-object v0
    return-object v0
.end method

.method protected onCreate(Landroid/os/Bundle;)V
    .locals 3
    invoke-super {p0, p1}, Landroid/app/Activity;->onCreate(Landroid/os/Bundle;)V
    const-string v0, "note"
    const-string v1, "layout"
    invoke-direct {p0, v0, v1}, Lorg/isomorphisms/txtpad/NoteActivity;->id(Ljava/lang/String;Ljava/lang/String;)I
    move-result v1
    invoke-virtual {p0, v1}, Lorg/isomorphisms/txtpad/NoteActivity;->setContentView(I)V
    invoke-direct {p0, v0}, Lorg/isomorphisms/txtpad/NoteActivity;->view(Ljava/lang/String;)Landroid/view/View;
    move-result-object v0
    check-cast v0, Landroid/widget/EditText;
    iput-object v0, p0, Lorg/isomorphisms/txtpad/NoteActivity;->editor:Landroid/widget/EditText;
    const/4 v1, 0x0
    invoke-virtual {v0, v1}, Landroid/widget/EditText;->setEnabled(Z)V

    const-string v0, "save_note"
    invoke-direct {p0, v0}, Lorg/isomorphisms/txtpad/NoteActivity;->view(Ljava/lang/String;)Landroid/view/View;
    move-result-object v0
    iput-object v0, p0, Lorg/isomorphisms/txtpad/NoteActivity;->saveButton:Landroid/view/View;
    invoke-virtual {v0, p0}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V
    const-string v0, "export_note"
    invoke-direct {p0, v0}, Lorg/isomorphisms/txtpad/NoteActivity;->view(Ljava/lang/String;)Landroid/view/View;
    move-result-object v0
    iput-object v0, p0, Lorg/isomorphisms/txtpad/NoteActivity;->exportButton:Landroid/view/View;
    invoke-virtual {v0, p0}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V
    const/4 v0, 0x1
    invoke-direct {p0, v0}, Lorg/isomorphisms/txtpad/NoteActivity;->busy(Z)V
    invoke-static {p0}, Lorg/isomorphisms/txtpad/NoteTask;->load(Lorg/isomorphisms/txtpad/NoteActivity;)V
    return-void
.end method

.method private busy(Z)V
    .locals 2
    iget-boolean v0, p0, Lorg/isomorphisms/txtpad/NoteActivity;->loaded:Z
    if-eqz p1, :may_enable
    const/4 v0, 0x0
    :may_enable
    iget-object v1, p0, Lorg/isomorphisms/txtpad/NoteActivity;->saveButton:Landroid/view/View;
    invoke-virtual {v1, v0}, Landroid/view/View;->setEnabled(Z)V
    iget-object v1, p0, Lorg/isomorphisms/txtpad/NoteActivity;->savedText:Ljava/lang/String;
    if-nez v1, :saved_note
    const/4 v0, 0x0
    :saved_note
    iget-object v1, p0, Lorg/isomorphisms/txtpad/NoteActivity;->exportButton:Landroid/view/View;
    invoke-virtual {v1, v0}, Landroid/view/View;->setEnabled(Z)V
    return-void
.end method

.method loaded(Ljava/lang/String;)V
    .locals 3
    const/4 v0, 0x1
    iput-boolean v0, p0, Lorg/isomorphisms/txtpad/NoteActivity;->loaded:Z
    iget-object v1, p0, Lorg/isomorphisms/txtpad/NoteActivity;->editor:Landroid/widget/EditText;
    if-eqz p1, :editable
    iput-object p1, p0, Lorg/isomorphisms/txtpad/NoteActivity;->savedText:Ljava/lang/String;
    invoke-virtual {v1, p1}, Landroid/widget/EditText;->setText(Ljava/lang/CharSequence;)V
    :editable
    invoke-virtual {v1, v0}, Landroid/widget/EditText;->setEnabled(Z)V
    invoke-virtual {v1}, Landroid/widget/EditText;->requestFocus()Z
    const-string v2, "input_method"
    invoke-virtual {p0, v2}, Lorg/isomorphisms/txtpad/NoteActivity;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v2
    check-cast v2, Landroid/view/inputmethod/InputMethodManager;
    if-eqz v2, :keyboard_requested
    invoke-virtual {v2, v1, v0}, Landroid/view/inputmethod/InputMethodManager;->showSoftInput(Landroid/view/View;I)Z
    :keyboard_requested
    const/4 v0, 0x0
    invoke-direct {p0, v0}, Lorg/isomorphisms/txtpad/NoteActivity;->busy(Z)V
    return-void
.end method

.method completed(Ljava/lang/String;Ljava/lang/String;)V
    .locals 2
    if-eqz p2, :buttons
    iput-object p2, p0, Lorg/isomorphisms/txtpad/NoteActivity;->savedText:Ljava/lang/String;
    :buttons
    const/4 v0, 0x0
    invoke-direct {p0, v0}, Lorg/isomorphisms/txtpad/NoteActivity;->busy(Z)V
    invoke-static {p0, p1, v0}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;
    move-result-object v1
    invoke-virtual {v1}, Landroid/widget/Toast;->show()V
    return-void
.end method

.method public onClick(Landroid/view/View;)V
    .locals 3
    iget-object v0, p0, Lorg/isomorphisms/txtpad/NoteActivity;->editor:Landroid/widget/EditText;
    invoke-virtual {v0}, Landroid/widget/EditText;->getText()Landroid/text/Editable;
    move-result-object v0
    invoke-virtual {v0}, Ljava/lang/Object;->toString()Ljava/lang/String;
    move-result-object v0
    iget-object v1, p0, Lorg/isomorphisms/txtpad/NoteActivity;->saveButton:Landroid/view/View;
    if-ne p1, v1, :export
    const/4 v1, 0x1
    invoke-direct {p0, v1}, Lorg/isomorphisms/txtpad/NoteActivity;->busy(Z)V
    invoke-static {p0, v0}, Lorg/isomorphisms/txtpad/NoteTask;->save(Lorg/isomorphisms/txtpad/NoteActivity;Ljava/lang/String;)V
    return-void

    :export
    iget-object v1, p0, Lorg/isomorphisms/txtpad/NoteActivity;->savedText:Ljava/lang/String;
    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-nez v1, :saved_for_export
    const-string v0, "Save your changes before exporting."
    const/4 v1, 0x0
    invoke-virtual {p0, v0, v1}, Lorg/isomorphisms/txtpad/NoteActivity;->completed(Ljava/lang/String;Ljava/lang/String;)V
    return-void
    :saved_for_export
    const/4 v0, 0x1
    invoke-direct {p0, v0}, Lorg/isomorphisms/txtpad/NoteActivity;->busy(Z)V
    new-instance v0, Landroid/content/Intent;
    const-string v1, "android.intent.action.CREATE_DOCUMENT"
    invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
    const-string v1, "android.intent.category.OPENABLE"
    invoke-virtual {v0, v1}, Landroid/content/Intent;->addCategory(Ljava/lang/String;)Landroid/content/Intent;
    const-string v1, "text/plain"
    invoke-virtual {v0, v1}, Landroid/content/Intent;->setType(Ljava/lang/String;)Landroid/content/Intent;
    const-string v1, "android.intent.extra.TITLE"
    const-string v2, "note.txt"
    invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;
    const/4 v1, 0x1
    :picker
    invoke-virtual {p0, v0, v1}, Lorg/isomorphisms/txtpad/NoteActivity;->startActivityForResult(Landroid/content/Intent;I)V
    :picker_opened
    .catch Landroid/content/ActivityNotFoundException; {:picker .. :picker_opened} :picker_missing
    return-void
    :picker_missing
    move-exception v0
    const-string v0, "No document picker is available."
    const/4 v1, 0x0
    invoke-virtual {p0, v0, v1}, Lorg/isomorphisms/txtpad/NoteActivity;->completed(Ljava/lang/String;Ljava/lang/String;)V
    return-void
.end method

.method protected onActivityResult(IILandroid/content/Intent;)V
    .locals 2
    invoke-super {p0, p1, p2, p3}, Landroid/app/Activity;->onActivityResult(IILandroid/content/Intent;)V
    const/4 v0, 0x1
    if-ne p1, v0, :done
    const/4 v1, -0x1
    if-ne p2, v1, :cancelled
    if-eqz p3, :cancelled
    invoke-virtual {p3}, Landroid/content/Intent;->getData()Landroid/net/Uri;
    move-result-object v1
    if-eqz v1, :cancelled
    invoke-direct {p0, v0}, Lorg/isomorphisms/txtpad/NoteActivity;->busy(Z)V
    invoke-static {p0, v1}, Lorg/isomorphisms/txtpad/NoteTask;->export(Lorg/isomorphisms/txtpad/NoteActivity;Landroid/net/Uri;)V
    return-void
    :cancelled
    const/4 v0, 0x0
    invoke-direct {p0, v0}, Lorg/isomorphisms/txtpad/NoteActivity;->busy(Z)V
    :done
    return-void
.end method

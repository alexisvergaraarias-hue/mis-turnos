.class public Lcom/alex/misturnos/Bk;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

# copia automatica: files/copia.json (copia de Android) y un documento elegido por el usuario (Drive)
.field public act:Lcom/alex/misturnos/MainActivity;
.field public mode:I
.field public s:Ljava/lang/String;

.method public constructor <init>(Lcom/alex/misturnos/MainActivity;ILjava/lang/String;)V
    .registers 4
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/alex/misturnos/Bk;->act:Lcom/alex/misturnos/MainActivity;
    iput p2, p0, Lcom/alex/misturnos/Bk;->mode:I
    iput-object p3, p0, Lcom/alex/misturnos/Bk;->s:Ljava/lang/String;
    return-void
.end method

.method public static js(Lcom/alex/misturnos/MainActivity;Ljava/lang/String;)V
    .registers 4
    new-instance v0, Lcom/alex/misturnos/Bk;
    const/4 v1, 0x2
    invoke-direct {v0, p0, v1, p1}, Lcom/alex/misturnos/Bk;-><init>(Lcom/alex/misturnos/MainActivity;ILjava/lang/String;)V
    invoke-virtual {p0, v0}, Lcom/alex/misturnos/MainActivity;->runOnUiThread(Ljava/lang/Runnable;)V
    return-void
.end method

.method public static uri(Landroid/content/Context;)Ljava/lang/String;
    .registers 4
    const-string v0, "bk"
    const/4 v1, 0x0
    invoke-virtual {p0, v0, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;
    move-result-object v0
    const-string v1, "u"
    const-string v2, ""
    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    return-object v0
.end method

.method public static setUri(Landroid/content/Context;Ljava/lang/String;)V
    .registers 4
    const-string v0, "bk"
    const/4 v1, 0x0
    invoke-virtual {p0, v0, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;
    move-result-object v0
    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;
    move-result-object v0
    const-string v1, "u"
    invoke-interface {v0, v1, p1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;
    move-result-object v0
    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->commit()Z
    return-void
.end method

.method public static bytes(Landroid/content/Context;)[B
    .registers 5
    new-instance v0, Ljava/io/File;
    invoke-virtual {p0}, Landroid/content/Context;->getFilesDir()Ljava/io/File;
    move-result-object v1
    const-string v2, "copia.json"
    invoke-direct {v0, v1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V
    invoke-virtual {v0}, Ljava/io/File;->length()J
    move-result-wide v1
    long-to-int v1, v1
    new-array v1, v1, [B
    new-instance v2, Ljava/io/DataInputStream;
    new-instance v3, Ljava/io/FileInputStream;
    invoke-direct {v3, v0}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V
    invoke-direct {v2, v3}, Ljava/io/DataInputStream;-><init>(Ljava/io/InputStream;)V
    invoke-virtual {v2, v1}, Ljava/io/DataInputStream;->readFully([B)V
    invoke-virtual {v2}, Ljava/io/DataInputStream;->close()V
    return-object v1
.end method

# se escribe en un temporal y se renombra, para no dejar nunca una copia a medias
.method public static write(Landroid/content/Context;Ljava/lang/String;)Z
    .registers 7
    :try_start
    invoke-virtual {p0}, Landroid/content/Context;->getFilesDir()Ljava/io/File;
    move-result-object v0
    new-instance v1, Ljava/io/File;
    const-string v2, "copia.tmp"
    invoke-direct {v1, v0, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V
    new-instance v2, Ljava/io/File;
    const-string v3, "copia.json"
    invoke-direct {v2, v0, v3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V
    new-instance v3, Ljava/io/FileOutputStream;
    invoke-direct {v3, v1}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    const-string v4, "UTF-8"
    invoke-virtual {p1, v4}, Ljava/lang/String;->getBytes(Ljava/lang/String;)[B
    move-result-object v4
    invoke-virtual {v3, v4}, Ljava/io/FileOutputStream;->write([B)V
    invoke-virtual {v3}, Ljava/io/FileOutputStream;->close()V
    invoke-virtual {v1, v2}, Ljava/io/File;->renameTo(Ljava/io/File;)Z
    move-result v0
    return v0
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :e
    :e
    move-exception v0
    const/4 v0, 0x0
    return v0
.end method

.method public static picked(Lcom/alex/misturnos/MainActivity;ILandroid/content/Intent;)V
    .registers 6
    const/4 v0, -0x1
    if-ne p1, v0, :no
    if-eqz p2, :no
    :try_start
    invoke-virtual {p2}, Landroid/content/Intent;->getData()Landroid/net/Uri;
    move-result-object v0
    if-eqz v0, :no
    invoke-virtual {p0}, Lcom/alex/misturnos/MainActivity;->getContentResolver()Landroid/content/ContentResolver;
    move-result-object v1
    const/4 v2, 0x3
    invoke-virtual {v1, v0, v2}, Landroid/content/ContentResolver;->takePersistableUriPermission(Landroid/net/Uri;I)V
    invoke-virtual {v0}, Landroid/net/Uri;->toString()Ljava/lang/String;
    move-result-object v0
    invoke-static {p0, v0}, Lcom/alex/misturnos/Bk;->setUri(Landroid/content/Context;Ljava/lang/String;)V
    const-string v0, "window.__bkp&&window.__bkp(1)"
    invoke-static {p0, v0}, Lcom/alex/misturnos/Bk;->js(Lcom/alex/misturnos/MainActivity;Ljava/lang/String;)V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :e
    return-void
    :e
    move-exception v0
    const-string v0, "window.__bkp&&window.__bkp(-1)"
    invoke-static {p0, v0}, Lcom/alex/misturnos/Bk;->js(Lcom/alex/misturnos/MainActivity;Ljava/lang/String;)V
    return-void
    :no
    const-string v0, "window.__bkp&&window.__bkp(0)"
    invoke-static {p0, v0}, Lcom/alex/misturnos/Bk;->js(Lcom/alex/misturnos/MainActivity;Ljava/lang/String;)V
    return-void
.end method

.method public static put(Lcom/alex/misturnos/MainActivity;)V
    .registers 6
    invoke-static {p0}, Lcom/alex/misturnos/Bk;->bytes(Landroid/content/Context;)[B
    move-result-object v0
    invoke-static {p0}, Lcom/alex/misturnos/Bk;->uri(Landroid/content/Context;)Ljava/lang/String;
    move-result-object v1
    invoke-static {v1}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;
    move-result-object v1
    invoke-virtual {p0}, Lcom/alex/misturnos/MainActivity;->getContentResolver()Landroid/content/ContentResolver;
    move-result-object v2
    const-string v3, "wt"
    invoke-virtual {v2, v1, v3}, Landroid/content/ContentResolver;->openOutputStream(Landroid/net/Uri;Ljava/lang/String;)Ljava/io/OutputStream;
    move-result-object v3
    invoke-virtual {v3, v0}, Ljava/io/OutputStream;->write([B)V
    invoke-virtual {v3}, Ljava/io/OutputStream;->close()V
    return-void
.end method

.method public run()V
    .registers 6
    iget-object v0, p0, Lcom/alex/misturnos/Bk;->act:Lcom/alex/misturnos/MainActivity;
    iget v1, p0, Lcom/alex/misturnos/Bk;->mode:I
    if-eqz v1, :pick
    const/4 v2, 0x2
    if-eq v1, v2, :js
    :try_put
    invoke-static {v0}, Lcom/alex/misturnos/Bk;->put(Lcom/alex/misturnos/MainActivity;)V
    :try_put_end
    .catch Ljava/lang/Throwable; {:try_put .. :try_put_end} :eput
    const-string v1, "window.__bkw&&window.__bkw(1)"
    invoke-static {v0, v1}, Lcom/alex/misturnos/Bk;->js(Lcom/alex/misturnos/MainActivity;Ljava/lang/String;)V
    return-void
    :eput
    move-exception v1
    const-string v1, "window.__bkw&&window.__bkw(0)"
    invoke-static {v0, v1}, Lcom/alex/misturnos/Bk;->js(Lcom/alex/misturnos/MainActivity;Ljava/lang/String;)V
    return-void
    :js
    :try_js
    iget-object v1, v0, Lcom/alex/misturnos/MainActivity;->web:Landroid/webkit/WebView;
    iget-object v2, p0, Lcom/alex/misturnos/Bk;->s:Ljava/lang/String;
    const/4 v3, 0x0
    invoke-virtual {v1, v2, v3}, Landroid/webkit/WebView;->evaluateJavascript(Ljava/lang/String;Landroid/webkit/ValueCallback;)V
    :try_js_end
    .catch Ljava/lang/Throwable; {:try_js .. :try_js_end} :end
    :end
    return-void
    :pick
    :try_pick
    new-instance v1, Landroid/content/Intent;
    const-string v2, "android.intent.action.CREATE_DOCUMENT"
    invoke-direct {v1, v2}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
    const-string v2, "android.intent.category.OPENABLE"
    invoke-virtual {v1, v2}, Landroid/content/Intent;->addCategory(Ljava/lang/String;)Landroid/content/Intent;
    const-string v2, "application/json"
    invoke-virtual {v1, v2}, Landroid/content/Intent;->setType(Ljava/lang/String;)Landroid/content/Intent;
    const-string v2, "android.intent.extra.TITLE"
    iget-object v3, p0, Lcom/alex/misturnos/Bk;->s:Ljava/lang/String;
    invoke-virtual {v1, v2, v3}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;
    const/16 v2, 0x43
    invoke-virtual {v1, v2}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;
    const/16 v2, 0xb
    invoke-virtual {v0, v1, v2}, Lcom/alex/misturnos/MainActivity;->startActivityForResult(Landroid/content/Intent;I)V
    :try_pick_end
    .catch Ljava/lang/Throwable; {:try_pick .. :try_pick_end} :epick
    return-void
    :epick
    move-exception v1
    const-string v1, "window.__bkp&&window.__bkp(-1)"
    invoke-static {v0, v1}, Lcom/alex/misturnos/Bk;->js(Lcom/alex/misturnos/MainActivity;Ljava/lang/String;)V
    return-void
.end method

.class public Lcom/alex/misturnos/Bridge;
.super Ljava/lang/Object;

.field public act:Lcom/alex/misturnos/MainActivity;

.method public constructor <init>(Lcom/alex/misturnos/MainActivity;)V
    .registers 2
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/alex/misturnos/Bridge;->act:Lcom/alex/misturnos/MainActivity;
    return-void
.end method

.method public save(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Z
    .registers 10
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    :try_start
    new-instance v0, Landroid/content/ContentValues;
    invoke-direct {v0}, Landroid/content/ContentValues;-><init>()V
    const-string v1, "_display_name"
    invoke-virtual {v0, v1, p1}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V
    const-string v1, "mime_type"
    invoke-virtual {v0, v1, p3}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V
    iget-object v1, p0, Lcom/alex/misturnos/Bridge;->act:Lcom/alex/misturnos/MainActivity;
    invoke-virtual {v1}, Lcom/alex/misturnos/MainActivity;->getContentResolver()Landroid/content/ContentResolver;
    move-result-object v1
    sget-object v2, Landroid/provider/MediaStore$Downloads;->EXTERNAL_CONTENT_URI:Landroid/net/Uri;
    invoke-virtual {v1, v2, v0}, Landroid/content/ContentResolver;->insert(Landroid/net/Uri;Landroid/content/ContentValues;)Landroid/net/Uri;
    move-result-object v2
    invoke-virtual {v1, v2}, Landroid/content/ContentResolver;->openOutputStream(Landroid/net/Uri;)Ljava/io/OutputStream;
    move-result-object v3
    const-string v4, "UTF-8"
    invoke-virtual {p2, v4}, Ljava/lang/String;->getBytes(Ljava/lang/String;)[B
    move-result-object v4
    invoke-virtual {v3, v4}, Ljava/io/OutputStream;->write([B)V
    invoke-virtual {v3}, Ljava/io/OutputStream;->close()V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :e
    const/4 v0, 0x1
    return v0
    :e
    const/4 v0, 0x0
    return v0
.end method

.method public bar(Ljava/lang/String;Ljava/lang/String;I)V
    .registers 6
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    new-instance v0, Lcom/alex/misturnos/Bar;
    invoke-direct {v0}, Lcom/alex/misturnos/Bar;-><init>()V
    iget-object v1, p0, Lcom/alex/misturnos/Bridge;->act:Lcom/alex/misturnos/MainActivity;
    iput-object v1, v0, Lcom/alex/misturnos/Bar;->act:Lcom/alex/misturnos/MainActivity;
    iput-object p1, v0, Lcom/alex/misturnos/Bar;->top:Ljava/lang/String;
    iput-object p2, v0, Lcom/alex/misturnos/Bar;->bot:Ljava/lang/String;
    iput p3, v0, Lcom/alex/misturnos/Bar;->flags:I
    invoke-virtual {v1, v0}, Lcom/alex/misturnos/MainActivity;->runOnUiThread(Ljava/lang/Runnable;)V
    return-void
.end method

.method public schedule(Ljava/lang/String;)V
    .registers 4
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    :try_start
    iget-object v0, p0, Lcom/alex/misturnos/Bridge;->act:Lcom/alex/misturnos/MainActivity;
    invoke-virtual {v0}, Lcom/alex/misturnos/MainActivity;->getApplicationContext()Landroid/content/Context;
    move-result-object v0
    invoke-static {v0, p1}, Lcom/alex/misturnos/Alarms;->schedule(Landroid/content/Context;Ljava/lang/String;)V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :e
    :e
    return-void
.end method

.method public saveAs(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .registers 7
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    :try_start
    iget-object v0, p0, Lcom/alex/misturnos/Bridge;->act:Lcom/alex/misturnos/MainActivity;
    const/4 v1, 0x0
    invoke-static {p2, v1}, Landroid/util/Base64;->decode(Ljava/lang/String;I)[B
    move-result-object v1
    iput-object v1, v0, Lcom/alex/misturnos/MainActivity;->pend:[B
    new-instance v1, Lcom/alex/misturnos/Saver;
    invoke-direct {v1}, Lcom/alex/misturnos/Saver;-><init>()V
    iput-object v0, v1, Lcom/alex/misturnos/Saver;->act:Lcom/alex/misturnos/MainActivity;
    iput-object p1, v1, Lcom/alex/misturnos/Saver;->name:Ljava/lang/String;
    iput-object p3, v1, Lcom/alex/misturnos/Saver;->mime:Ljava/lang/String;
    invoke-virtual {v0, v1}, Lcom/alex/misturnos/MainActivity;->runOnUiThread(Ljava/lang/Runnable;)V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :e
    :e
    return-void
.end method

.method public pending()Ljava/lang/String;
    .registers 3
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    iget-object v0, p0, Lcom/alex/misturnos/Bridge;->act:Lcom/alex/misturnos/MainActivity;
    invoke-static {v0}, Lcom/alex/misturnos/Nat;->takePend(Landroid/content/Context;)Ljava/lang/String;
    move-result-object v0
    return-object v0
.end method

.method public autoSave(Ljava/lang/String;Ljava/lang/String;)Z
    .registers 5
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    iget-object v0, p0, Lcom/alex/misturnos/Bridge;->act:Lcom/alex/misturnos/MainActivity;
    invoke-static {v0, p1, p2}, Lcom/alex/misturnos/Nat;->autoSave(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)Z
    move-result v0
    return v0
.end method

.method public http(Ljava/lang/String;)Ljava/lang/String;
    .registers 3
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    invoke-static {p1}, Lcom/alex/misturnos/Nat;->http(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    return-object v0
.end method

.method public listen()V
    .registers 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    iget-object v0, p0, Lcom/alex/misturnos/Bridge;->act:Lcom/alex/misturnos/MainActivity;
    invoke-virtual {v0}, Lcom/alex/misturnos/MainActivity;->listen()V
    return-void
.end method

.method public update(Ljava/lang/String;)V
    .registers 3
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    iget-object v0, p0, Lcom/alex/misturnos/Bridge;->act:Lcom/alex/misturnos/MainActivity;
    invoke-static {v0, p1}, Lcom/alex/misturnos/Nat;->update(Lcom/alex/misturnos/MainActivity;Ljava/lang/String;)V
    return-void
.end method

.method public calPerm()Z
    .registers 5
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    :try_start
    iget-object v0, p0, Lcom/alex/misturnos/Bridge;->act:Lcom/alex/misturnos/MainActivity;
    const-string v1, "android.permission.WRITE_CALENDAR"
    invoke-virtual {v0, v1}, Lcom/alex/misturnos/MainActivity;->checkSelfPermission(Ljava/lang/String;)I
    move-result v1
    if-nez v1, :req
    const-string v1, "android.permission.READ_CALENDAR"
    invoke-virtual {v0, v1}, Lcom/alex/misturnos/MainActivity;->checkSelfPermission(Ljava/lang/String;)I
    move-result v1
    if-nez v1, :req
    const/4 v0, 0x1
    return v0
    :req
    new-instance v2, Lcom/alex/misturnos/CalPermR;
    invoke-direct {v2}, Lcom/alex/misturnos/CalPermR;-><init>()V
    iput-object v0, v2, Lcom/alex/misturnos/CalPermR;->act:Lcom/alex/misturnos/MainActivity;
    invoke-virtual {v0, v2}, Lcom/alex/misturnos/MainActivity;->runOnUiThread(Ljava/lang/Runnable;)V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :e
    :e
    const/4 v0, 0x0
    return v0
.end method

.method public calList()Ljava/lang/String;
    .registers 13
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    :try_start
    new-instance v0, Lorg/json/JSONArray;
    invoke-direct {v0}, Lorg/json/JSONArray;-><init>()V
    iget-object v6, p0, Lcom/alex/misturnos/Bridge;->act:Lcom/alex/misturnos/MainActivity;
    invoke-virtual {v6}, Lcom/alex/misturnos/MainActivity;->getContentResolver()Landroid/content/ContentResolver;
    move-result-object v6
    sget-object v7, Landroid/provider/CalendarContract$Calendars;->CONTENT_URI:Landroid/net/Uri;
    const/4 v8, 0x3
    new-array v8, v8, [Ljava/lang/String;
    const/4 v4, 0x0
    const-string v5, "_id"
    aput-object v5, v8, v4
    const/4 v4, 0x1
    const-string v5, "calendar_displayName"
    aput-object v5, v8, v4
    const/4 v4, 0x2
    const-string v5, "account_name"
    aput-object v5, v8, v4
    const-string v9, "calendar_access_level>=500"
    const/4 v10, 0x0
    const/4 v11, 0x0
    invoke-virtual/range {v6 .. v11}, Landroid/content/ContentResolver;->query(Landroid/net/Uri;[Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;Ljava/lang/String;)Landroid/database/Cursor;
    move-result-object v1
    if-eqz v1, :done
    :loop
    invoke-interface {v1}, Landroid/database/Cursor;->moveToNext()Z
    move-result v2
    if-eqz v2, :close
    new-instance v3, Lorg/json/JSONObject;
    invoke-direct {v3}, Lorg/json/JSONObject;-><init>()V
    const/4 v5, 0x0
    invoke-interface {v1, v5}, Landroid/database/Cursor;->getLong(I)J
    move-result-wide v6
    invoke-static {v6, v7}, Ljava/lang/String;->valueOf(J)Ljava/lang/String;
    move-result-object v6
    const-string v4, "id"
    invoke-virtual {v3, v4, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const/4 v5, 0x1
    invoke-interface {v1, v5}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;
    move-result-object v6
    const-string v4, "name"
    invoke-virtual {v3, v4, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const/4 v5, 0x2
    invoke-interface {v1, v5}, Landroid/database/Cursor;->getString(I)Ljava/lang/String;
    move-result-object v6
    const-string v4, "account"
    invoke-virtual {v3, v4, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    invoke-virtual {v0, v3}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;
    goto :loop
    :close
    invoke-interface {v1}, Landroid/database/Cursor;->close()V
    :done
    invoke-virtual {v0}, Lorg/json/JSONArray;->toString()Ljava/lang/String;
    move-result-object v0
    return-object v0
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :e
    :e
    move-exception v0
    new-instance v1, Ljava/lang/StringBuilder;
    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
    const-string v2, "ERR:"
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Ljava/lang/Throwable;->toString()Ljava/lang/String;
    move-result-object v2
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    return-object v0
.end method

.method public calPut(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .registers 14
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    :try_start
    new-instance v0, Landroid/content/ContentValues;
    invoke-direct {v0}, Landroid/content/ContentValues;-><init>()V
    invoke-static {p1}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J
    move-result-wide v2
    invoke-static {v2, v3}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;
    move-result-object v2
    const-string v1, "calendar_id"
    invoke-virtual {v0, v1, v2}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V
    const-string v1, "title"
    invoke-virtual {v0, v1, p2}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V
    const-string v1, "description"
    invoke-virtual {v0, v1, p3}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V
    invoke-static {p4}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J
    move-result-wide v2
    invoke-static {v2, v3}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;
    move-result-object v2
    const-string v1, "dtstart"
    invoke-virtual {v0, v1, v2}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V
    invoke-static {p5}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J
    move-result-wide v2
    invoke-static {v2, v3}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;
    move-result-object v2
    const-string v1, "dtend"
    invoke-virtual {v0, v1, v2}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Long;)V
    const-string v1, "1"
    invoke-virtual {v1, p6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v4
    invoke-static {v4}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;
    move-result-object v2
    const-string v1, "allDay"
    invoke-virtual {v0, v1, v2}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Integer;)V
    if-eqz v4, :loc
    const-string v2, "UTC"
    goto :tz
    :loc
    invoke-static {}, Ljava/util/TimeZone;->getDefault()Ljava/util/TimeZone;
    move-result-object v2
    invoke-virtual {v2}, Ljava/util/TimeZone;->getID()Ljava/lang/String;
    move-result-object v2
    :tz
    const-string v1, "eventTimezone"
    invoke-virtual {v0, v1, v2}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V
    iget-object v1, p0, Lcom/alex/misturnos/Bridge;->act:Lcom/alex/misturnos/MainActivity;
    invoke-virtual {v1}, Lcom/alex/misturnos/MainActivity;->getContentResolver()Landroid/content/ContentResolver;
    move-result-object v1
    sget-object v2, Landroid/provider/CalendarContract$Events;->CONTENT_URI:Landroid/net/Uri;
    invoke-virtual {v1, v2, v0}, Landroid/content/ContentResolver;->insert(Landroid/net/Uri;Landroid/content/ContentValues;)Landroid/net/Uri;
    move-result-object v2
    if-eqz v2, :fail
    invoke-virtual {v2}, Landroid/net/Uri;->getLastPathSegment()Ljava/lang/String;
    move-result-object v0
    if-eqz v0, :fail
    return-object v0
    :fail
    const-string v0, "ERR:el calendario no ha devuelto el evento"
    return-object v0
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :e
    :e
    move-exception v0
    new-instance v1, Ljava/lang/StringBuilder;
    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
    const-string v2, "ERR:"
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Ljava/lang/Throwable;->toString()Ljava/lang/String;
    move-result-object v2
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    return-object v0
.end method

.method public calDel(Ljava/lang/String;)I
    .registers 7
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    :try_start
    invoke-static {p1}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J
    move-result-wide v0
    sget-object v2, Landroid/provider/CalendarContract$Events;->CONTENT_URI:Landroid/net/Uri;
    invoke-static {v2, v0, v1}, Landroid/content/ContentUris;->withAppendedId(Landroid/net/Uri;J)Landroid/net/Uri;
    move-result-object v2
    iget-object v3, p0, Lcom/alex/misturnos/Bridge;->act:Lcom/alex/misturnos/MainActivity;
    invoke-virtual {v3}, Lcom/alex/misturnos/MainActivity;->getContentResolver()Landroid/content/ContentResolver;
    move-result-object v3
    const/4 v0, 0x0
    const/4 v4, 0x0
    invoke-virtual {v3, v2, v0, v4}, Landroid/content/ContentResolver;->delete(Landroid/net/Uri;Ljava/lang/String;[Ljava/lang/String;)I
    move-result v0
    return v0
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :e
    :e
    const/4 v0, -0x1
    return v0
.end method

.method public widget(Ljava/lang/String;)Z
    .registers 6
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    :try_start
    iget-object v0, p0, Lcom/alex/misturnos/Bridge;->act:Lcom/alex/misturnos/MainActivity;
    const-string v1, "wt"
    const/4 v2, 0x0
    invoke-virtual {v0, v1, v2}, Lcom/alex/misturnos/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;
    move-result-object v1
    invoke-interface {v1}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;
    move-result-object v1
    const-string v2, "j"
    invoke-interface {v1, v2, p1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;
    move-result-object v1
    const-string v2, "o"
    const/4 v3, 0x0
    invoke-interface {v1, v2, v3}, Landroid/content/SharedPreferences$Editor;->putInt(Ljava/lang/String;I)Landroid/content/SharedPreferences$Editor;
    move-result-object v1
    invoke-interface {v1}, Landroid/content/SharedPreferences$Editor;->commit()Z
    invoke-static {v0}, Lcom/alex/misturnos/WidT;->render(Landroid/content/Context;)V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :e
    const/4 v0, 0x1
    return v0
    :e
    const/4 v0, 0x0
    return v0
.end method

.method public ringSched(Ljava/lang/String;)V
    .registers 5
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    :try_start
    iget-object v0, p0, Lcom/alex/misturnos/Bridge;->act:Lcom/alex/misturnos/MainActivity;
    const-string v1, "rg"
    const/4 v2, 0x0
    invoke-virtual {v0, v1, v2}, Lcom/alex/misturnos/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;
    move-result-object v1
    invoke-interface {v1}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;
    move-result-object v1
    const-string v2, "j"
    invoke-interface {v1, v2, p1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;
    move-result-object v1
    invoke-interface {v1}, Landroid/content/SharedPreferences$Editor;->commit()Z
    invoke-static {v0}, Lcom/alex/misturnos/RingRx;->run(Landroid/content/Context;)V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :e
    :e
    return-void
.end method

.method public dndOk()Z
    .registers 3
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    :try_start
    iget-object v0, p0, Lcom/alex/misturnos/Bridge;->act:Lcom/alex/misturnos/MainActivity;
    const-string v1, "notification"
    invoke-virtual {v0, v1}, Lcom/alex/misturnos/MainActivity;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v0
    check-cast v0, Landroid/app/NotificationManager;
    invoke-virtual {v0}, Landroid/app/NotificationManager;->isNotificationPolicyAccessGranted()Z
    move-result v0
    return v0
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :e
    :e
    const/4 v0, 0x0
    return v0
.end method

.method public dndAsk()V
    .registers 4
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    :try_start
    new-instance v0, Landroid/content/Intent;
    const-string v1, "android.settings.NOTIFICATION_POLICY_ACCESS_SETTINGS"
    invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
    iget-object v1, p0, Lcom/alex/misturnos/Bridge;->act:Lcom/alex/misturnos/MainActivity;
    invoke-virtual {v1, v0}, Lcom/alex/misturnos/MainActivity;->startActivity(Landroid/content/Intent;)V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :e
    :e
    return-void
.end method

.method public night()Z
    .registers 3
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    iget-object v0, p0, Lcom/alex/misturnos/Bridge;->act:Lcom/alex/misturnos/MainActivity;
    invoke-virtual {v0}, Lcom/alex/misturnos/MainActivity;->getResources()Landroid/content/res/Resources;
    move-result-object v0
    invoke-virtual {v0}, Landroid/content/res/Resources;->getConfiguration()Landroid/content/res/Configuration;
    move-result-object v0
    iget v0, v0, Landroid/content/res/Configuration;->uiMode:I
    and-int/lit8 v0, v0, 0x30
    const/16 v1, 0x20
    if-ne v0, v1, :no
    const/4 v0, 0x1
    return v0
    :no
    const/4 v0, 0x0
    return v0
.end method

.method public calAll()Ljava/lang/String;
    .registers 6
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    iget-object v0, p0, Lcom/alex/misturnos/Bridge;->act:Lcom/alex/misturnos/MainActivity;
    sget-object v1, Landroid/provider/CalendarContract$Calendars;->CONTENT_URI:Landroid/net/Uri;
    const-string v2, "_id,calendar_displayName,account_name,account_type,calendar_access_level,sync_events"
    const-string v3, "calendar_access_level>=100"
    const-string v4, "calendar_displayName"
    invoke-static {v0, v1, v2, v3, v4}, Lcom/alex/misturnos/Cal;->q(Landroid/content/Context;Landroid/net/Uri;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    return-object v0
.end method

.method public calEv(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .registers 11
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    :try_start
    const-string v0, "[0-9,]+"
    invoke-virtual {p1, v0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z
    move-result v0
    if-eqz v0, :none
    sget-object v0, Landroid/provider/CalendarContract$Instances;->CONTENT_URI:Landroid/net/Uri;
    invoke-virtual {v0}, Landroid/net/Uri;->buildUpon()Landroid/net/Uri$Builder;
    move-result-object v0
    invoke-static {p2}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J
    move-result-wide v1
    invoke-static {v0, v1, v2}, Landroid/content/ContentUris;->appendId(Landroid/net/Uri$Builder;J)Landroid/net/Uri$Builder;
    invoke-static {p3}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J
    move-result-wide v1
    invoke-static {v0, v1, v2}, Landroid/content/ContentUris;->appendId(Landroid/net/Uri$Builder;J)Landroid/net/Uri$Builder;
    invoke-virtual {v0}, Landroid/net/Uri$Builder;->build()Landroid/net/Uri;
    move-result-object v1
    const-string v2, "calendar_id IN ("
    invoke-virtual {v2, p1}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v2
    const-string v3, ") AND (eventStatus IS NULL OR eventStatus<>2)"
    invoke-virtual {v2, v3}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v3
    iget-object v0, p0, Lcom/alex/misturnos/Bridge;->act:Lcom/alex/misturnos/MainActivity;
    const-string v2, "event_id,calendar_id,title,begin,end,allDay"
    const-string v4, "begin ASC"
    invoke-static {v0, v1, v2, v3, v4}, Lcom/alex/misturnos/Cal;->q(Landroid/content/Context;Landroid/net/Uri;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    return-object v0
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :e
    :e
    move-exception v0
    const-string v0, "ERR:"
    return-object v0
    :none
    const-string v0, "[]"
    return-object v0
.end method

.method public calSync(Ljava/lang/String;Ljava/lang/String;)V
    .registers 7
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    :try_start
    new-instance v0, Landroid/accounts/Account;
    invoke-direct {v0, p1, p2}, Landroid/accounts/Account;-><init>(Ljava/lang/String;Ljava/lang/String;)V
    new-instance v1, Landroid/os/Bundle;
    invoke-direct {v1}, Landroid/os/Bundle;-><init>()V
    const/4 v2, 0x1
    const-string v3, "force"
    invoke-virtual {v1, v3, v2}, Landroid/os/Bundle;->putBoolean(Ljava/lang/String;Z)V
    const-string v3, "expedited"
    invoke-virtual {v1, v3, v2}, Landroid/os/Bundle;->putBoolean(Ljava/lang/String;Z)V
    const-string v2, "com.android.calendar"
    invoke-static {v0, v2, v1}, Landroid/content/ContentResolver;->requestSync(Landroid/accounts/Account;Ljava/lang/String;Landroid/os/Bundle;)V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :e
    :e
    return-void
.end method

.method public bkSave(Ljava/lang/String;)Z
    .registers 3
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    iget-object v0, p0, Lcom/alex/misturnos/Bridge;->act:Lcom/alex/misturnos/MainActivity;
    invoke-static {v0, p1}, Lcom/alex/misturnos/Bk;->write(Landroid/content/Context;Ljava/lang/String;)Z
    move-result v0
    return v0
.end method

.method public bkRead()Ljava/lang/String;
    .registers 4
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    :try_start
    iget-object v0, p0, Lcom/alex/misturnos/Bridge;->act:Lcom/alex/misturnos/MainActivity;
    invoke-static {v0}, Lcom/alex/misturnos/Bk;->bytes(Landroid/content/Context;)[B
    move-result-object v0
    new-instance v1, Ljava/lang/String;
    const-string v2, "UTF-8"
    invoke-direct {v1, v0, v2}, Ljava/lang/String;-><init>([BLjava/lang/String;)V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :e
    return-object v1
    :e
    move-exception v0
    const-string v0, ""
    return-object v0
.end method

.method public bkPick(Ljava/lang/String;)V
    .registers 5
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    iget-object v0, p0, Lcom/alex/misturnos/Bridge;->act:Lcom/alex/misturnos/MainActivity;
    new-instance v1, Lcom/alex/misturnos/Bk;
    const/4 v2, 0x0
    invoke-direct {v1, v0, v2, p1}, Lcom/alex/misturnos/Bk;-><init>(Lcom/alex/misturnos/MainActivity;ILjava/lang/String;)V
    invoke-virtual {v0, v1}, Lcom/alex/misturnos/MainActivity;->runOnUiThread(Ljava/lang/Runnable;)V
    return-void
.end method

.method public bkPut()V
    .registers 5
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    iget-object v0, p0, Lcom/alex/misturnos/Bridge;->act:Lcom/alex/misturnos/MainActivity;
    new-instance v1, Lcom/alex/misturnos/Bk;
    const/4 v2, 0x1
    const-string v3, ""
    invoke-direct {v1, v0, v2, v3}, Lcom/alex/misturnos/Bk;-><init>(Lcom/alex/misturnos/MainActivity;ILjava/lang/String;)V
    new-instance v2, Ljava/lang/Thread;
    invoke-direct {v2, v1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V
    invoke-virtual {v2}, Ljava/lang/Thread;->start()V
    return-void
.end method

.method public bkUri()Ljava/lang/String;
    .registers 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    iget-object v0, p0, Lcom/alex/misturnos/Bridge;->act:Lcom/alex/misturnos/MainActivity;
    invoke-static {v0}, Lcom/alex/misturnos/Bk;->uri(Landroid/content/Context;)Ljava/lang/String;
    move-result-object v0
    return-object v0
.end method

.method public bkOff()V
    .registers 3
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    iget-object v0, p0, Lcom/alex/misturnos/Bridge;->act:Lcom/alex/misturnos/MainActivity;
    const-string v1, ""
    invoke-static {v0, v1}, Lcom/alex/misturnos/Bk;->setUri(Landroid/content/Context;Ljava/lang/String;)V
    return-void
.end method

.method public devId()Ljava/lang/String;
    .registers 3
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    iget-object v0, p0, Lcom/alex/misturnos/Bridge;->act:Lcom/alex/misturnos/MainActivity;
    invoke-virtual {v0}, Lcom/alex/misturnos/MainActivity;->getContentResolver()Landroid/content/ContentResolver;
    move-result-object v0
    const-string v1, "android_id"
    invoke-static {v0, v1}, Landroid/provider/Settings$Secure;->getString(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    if-nez v0, :ok
    const-string v0, ""
    :ok
    return-object v0
.end method

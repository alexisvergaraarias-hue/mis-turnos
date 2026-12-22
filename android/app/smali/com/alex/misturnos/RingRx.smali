.class public Lcom/alex/misturnos/RingRx;
.super Landroid/content/BroadcastReceiver;

.method public constructor <init>()V
    .registers 1
    invoke-direct {p0}, Landroid/content/BroadcastReceiver;-><init>()V
    return-void
.end method

.method public onReceive(Landroid/content/Context;Landroid/content/Intent;)V
    .registers 3
    invoke-static {p1}, Lcom/alex/misturnos/RingRx;->run(Landroid/content/Context;)V
    return-void
.end method

# m: 0 silencio, 1 vibrar, 2 sonido
.method public static apply(Landroid/content/Context;I)V
    .registers 6
    :try_start
    const-string v0, "audio"
    invoke-virtual {p0, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v0
    check-cast v0, Landroid/media/AudioManager;
    const-string v1, "notification"
    invoke-virtual {p0, v1}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v1
    check-cast v1, Landroid/app/NotificationManager;
    invoke-virtual {v1}, Landroid/app/NotificationManager;->isNotificationPolicyAccessGranted()Z
    move-result v2
    if-nez p1, :notsil
    if-nez v2, :notsil
    const/4 p1, 0x1
    :notsil
    if-eqz v2, :setr
    const/4 v3, 0x2
    if-ne p1, v3, :setr
    # al volver a sonido, quitar No molestar si estaba puesto
    const/4 v3, 0x1
    invoke-virtual {v1, v3}, Landroid/app/NotificationManager;->setInterruptionFilter(I)V
    :setr
    invoke-virtual {v0, p1}, Landroid/media/AudioManager;->setRingerMode(I)V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :e
    :e
    return-void
.end method

.method public static run(Landroid/content/Context;)V
    .registers 20
    move-object/from16 v6, p0
    :try_start
    const-string v0, "rg"
    const/4 v1, 0x0
    invoke-virtual {v6, v0, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;
    move-result-object v2
    const-string v0, "j"
    const-string v1, "[]"
    invoke-interface {v2, v0, v1}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    new-instance v3, Lorg/json/JSONArray;
    invoke-direct {v3, v0}, Lorg/json/JSONArray;-><init>(Ljava/lang/String;)V
    const-string v0, "d"
    const-wide/16 v4, 0x0
    invoke-interface {v2, v0, v4, v5}, Landroid/content/SharedPreferences;->getLong(Ljava/lang/String;J)J
    move-result-wide v4
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J
    move-result-wide v8
    const-wide/32 v0, 0xea60
    add-long/2addr v8, v0
    # v10/v11 = ultimo aplicado, v12/v13 = siguiente (0 = ninguno)
    move-wide v10, v4
    const-wide/16 v12, 0x0
    const/4 v14, 0x0
    :loop
    invoke-virtual {v3}, Lorg/json/JSONArray;->length()I
    move-result v15
    if-ge v14, v15, :done
    invoke-virtual {v3, v14}, Lorg/json/JSONArray;->getJSONObject(I)Lorg/json/JSONObject;
    move-result-object v15
    const-string v0, "t"
    invoke-virtual {v15, v0}, Lorg/json/JSONObject;->getLong(Ljava/lang/String;)J
    move-result-wide v16
    cmp-long v0, v16, v8
    if-gtz v0, :future
    cmp-long v0, v16, v4
    if-lez v0, :next
    const-string v0, "m"
    invoke-virtual {v15, v0}, Lorg/json/JSONObject;->getInt(Ljava/lang/String;)I
    move-result v0
    invoke-static {v6, v0}, Lcom/alex/misturnos/RingRx;->apply(Landroid/content/Context;I)V
    move-wide/from16 v10, v16
    goto :next
    :future
    const-wide/16 v0, 0x0
    cmp-long v0, v12, v0
    if-nez v0, :next
    move-wide/from16 v12, v16
    :next
    add-int/lit8 v14, v14, 0x1
    goto :loop
    :done
    invoke-interface {v2}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;
    move-result-object v0
    const-string v1, "d"
    invoke-interface {v0, v1, v10, v11}, Landroid/content/SharedPreferences$Editor;->putLong(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;
    move-result-object v0
    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->commit()Z
    # alarma
    new-instance v0, Landroid/content/Intent;
    const-class v1, Lcom/alex/misturnos/RingRx;
    invoke-direct {v0, v6, v1}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V
    const/16 v1, 0x52
    const/high16 v15, 0xc000000
    invoke-static {v6, v1, v0, v15}, Landroid/app/PendingIntent;->getBroadcast(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;
    move-result-object v15
    const-string v0, "alarm"
    invoke-virtual {v6, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v14
    check-cast v14, Landroid/app/AlarmManager;
    invoke-virtual {v14, v15}, Landroid/app/AlarmManager;->cancel(Landroid/app/PendingIntent;)V
    const-wide/16 v0, 0x0
    cmp-long v0, v12, v0
    if-eqz v0, :end
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :end
    :try_start2
    const/4 v0, 0x0
    invoke-virtual {v14, v0, v12, v13, v15}, Landroid/app/AlarmManager;->setExactAndAllowWhileIdle(IJLandroid/app/PendingIntent;)V
    :try_end2
    .catch Ljava/lang/Throwable; {:try_start2 .. :try_end2} :fb
    goto :end
    :fb
    :try_start3
    const/4 v0, 0x0
    invoke-virtual {v14, v0, v12, v13, v15}, Landroid/app/AlarmManager;->setAndAllowWhileIdle(IJLandroid/app/PendingIntent;)V
    :try_end3
    .catch Ljava/lang/Throwable; {:try_start3 .. :try_end3} :end
    :end
    return-void
.end method

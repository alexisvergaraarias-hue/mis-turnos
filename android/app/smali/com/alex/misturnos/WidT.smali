.class public Lcom/alex/misturnos/WidT;
.super Landroid/appwidget/AppWidgetProvider;

.method public constructor <init>()V
    .registers 1
    invoke-direct {p0}, Landroid/appwidget/AppWidgetProvider;-><init>()V
    return-void
.end method

.method public onUpdate(Landroid/content/Context;Landroid/appwidget/AppWidgetManager;[I)V
    .registers 4
    invoke-static {p1}, Lcom/alex/misturnos/WidT;->render(Landroid/content/Context;)V
    return-void
.end method

.method public onReceive(Landroid/content/Context;Landroid/content/Intent;)V
    .registers 8
    :try_start
    invoke-virtual {p2}, Landroid/content/Intent;->getAction()Ljava/lang/String;
    move-result-object v0
    if-eqz v0, :sup
    const/4 v4, 0x0
    const-string v1, "com.alex.misturnos.WPREV"
    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v2
    if-eqz v2, :chknext
    const/4 v4, -0x1
    goto :move
    :chknext
    const-string v1, "com.alex.misturnos.WNEXT"
    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v2
    if-eqz v2, :sup
    const/4 v4, 0x1
    :move
    const-string v1, "wt"
    const/4 v2, 0x0
    invoke-virtual {p1, v1, v2}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;
    move-result-object v1
    const-string v2, "o"
    const/4 v3, 0x0
    invoke-interface {v1, v2, v3}, Landroid/content/SharedPreferences;->getInt(Ljava/lang/String;I)I
    move-result v3
    add-int/2addr v3, v4
    invoke-interface {v1}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;
    move-result-object v1
    invoke-interface {v1, v2, v3}, Landroid/content/SharedPreferences$Editor;->putInt(Ljava/lang/String;I)Landroid/content/SharedPreferences$Editor;
    move-result-object v1
    invoke-interface {v1}, Landroid/content/SharedPreferences$Editor;->commit()Z
    invoke-static {p1}, Lcom/alex/misturnos/WidT;->render(Landroid/content/Context;)V
    return-void
    :sup
    invoke-super {p0, p1, p2}, Landroid/appwidget/AppWidgetProvider;->onReceive(Landroid/content/Context;Landroid/content/Intent;)V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :e
    :e
    return-void
.end method

.method static id(Landroid/content/Context;Ljava/lang/String;)I
    .registers 5
    invoke-virtual {p0}, Landroid/content/Context;->getResources()Landroid/content/res/Resources;
    move-result-object v0
    invoke-virtual {p0}, Landroid/content/Context;->getPackageName()Ljava/lang/String;
    move-result-object v1
    const-string v2, "id"
    invoke-virtual {v0, p1, v2, v1}, Landroid/content/res/Resources;->getIdentifier(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I
    move-result v0
    return v0
.end method

.method static nid(Landroid/content/Context;Ljava/lang/String;I)I
    .registers 5
    new-instance v0, Ljava/lang/StringBuilder;
    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    invoke-static {p0, v0}, Lcom/alex/misturnos/WidT;->id(Landroid/content/Context;Ljava/lang/String;)I
    move-result v0
    return v0
.end method

.method static html(Ljava/lang/String;)Ljava/lang/CharSequence;
    .registers 3
    const/4 v0, 0x0
    invoke-static {p0, v0}, Landroid/text/Html;->fromHtml(Ljava/lang/String;I)Landroid/text/Spanned;
    move-result-object v0
    return-object v0
.end method

.method static bcast(Landroid/content/Context;Ljava/lang/String;I)Landroid/app/PendingIntent;
    .registers 6
    new-instance v0, Landroid/content/Intent;
    const-class v1, Lcom/alex/misturnos/WidT;
    invoke-direct {v0, p0, v1}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V
    invoke-virtual {v0, p1}, Landroid/content/Intent;->setAction(Ljava/lang/String;)Landroid/content/Intent;
    const/high16 v1, 0xc000000
    invoke-static {p0, p2, v0, v1}, Landroid/app/PendingIntent;->getBroadcast(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;
    move-result-object v0
    return-object v0
.end method

.method public static render(Landroid/content/Context;)V
    .registers 16
    :try_start
    invoke-virtual {p0}, Landroid/content/Context;->getPackageName()Ljava/lang/String;
    move-result-object v0
    invoke-virtual {p0}, Landroid/content/Context;->getResources()Landroid/content/res/Resources;
    move-result-object v1
    const-string v2, "widt"
    const-string v3, "layout"
    invoke-virtual {v1, v2, v3, v0}, Landroid/content/res/Resources;->getIdentifier(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I
    move-result v2
    new-instance v3, Landroid/widget/RemoteViews;
    invoke-direct {v3, v0, v2}, Landroid/widget/RemoteViews;-><init>(Ljava/lang/String;I)V
    const-string v4, "wt"
    const/4 v5, 0x0
    invoke-virtual {p0, v4, v5}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;
    move-result-object v0
    const-string v5, "j"
    const-string v6, "{}"
    invoke-interface {v0, v5, v6}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v4
    new-instance v5, Lorg/json/JSONObject;
    invoke-direct {v5, v4}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V
    const-string v4, "hb"
    const v6, -0xc2b9b0
    invoke-virtual {v5, v4, v6}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I
    move-result v6
    const-string v4, "hf"
    const/4 v7, -0x1
    invoke-virtual {v5, v4, v7}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I
    move-result v7
    const-string v4, "ln"
    const v8, -0xd4ceca
    invoke-virtual {v5, v4, v8}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I
    move-result v8
    const-string v4, "t_head"
    invoke-static {p0, v4}, Lcom/alex/misturnos/WidT;->id(Landroid/content/Context;Ljava/lang/String;)I
    move-result v4
    const-string v2, "setBackgroundColor"
    invoke-virtual {v3, v4, v2, v6}, Landroid/widget/RemoteViews;->setInt(ILjava/lang/String;I)V
    const-string v4, "t_grid"
    invoke-static {p0, v4}, Lcom/alex/misturnos/WidT;->id(Landroid/content/Context;Ljava/lang/String;)I
    move-result v4
    invoke-virtual {v3, v4, v2, v8}, Landroid/widget/RemoteViews;->setInt(ILjava/lang/String;I)V
    const-string v4, "t_sub"
    invoke-static {p0, v4}, Lcom/alex/misturnos/WidT;->id(Landroid/content/Context;Ljava/lang/String;)I
    move-result v4
    invoke-virtual {v3, v4, v7}, Landroid/widget/RemoteViews;->setTextColor(II)V
    const-string v4, "t_prev"
    invoke-static {p0, v4}, Lcom/alex/misturnos/WidT;->id(Landroid/content/Context;Ljava/lang/String;)I
    move-result v4
    invoke-virtual {v3, v4, v7}, Landroid/widget/RemoteViews;->setTextColor(II)V
    const-string v9, "com.alex.misturnos.WPREV"
    const/16 v10, 0x29
    invoke-static {p0, v9, v10}, Lcom/alex/misturnos/WidT;->bcast(Landroid/content/Context;Ljava/lang/String;I)Landroid/app/PendingIntent;
    move-result-object v9
    invoke-virtual {v3, v4, v9}, Landroid/widget/RemoteViews;->setOnClickPendingIntent(ILandroid/app/PendingIntent;)V
    const-string v4, "t_next"
    invoke-static {p0, v4}, Lcom/alex/misturnos/WidT;->id(Landroid/content/Context;Ljava/lang/String;)I
    move-result v4
    invoke-virtual {v3, v4, v7}, Landroid/widget/RemoteViews;->setTextColor(II)V
    const-string v9, "com.alex.misturnos.WNEXT"
    const/16 v10, 0x2a
    invoke-static {p0, v9, v10}, Lcom/alex/misturnos/WidT;->bcast(Landroid/content/Context;Ljava/lang/String;I)Landroid/app/PendingIntent;
    move-result-object v9
    invoke-virtual {v3, v4, v9}, Landroid/widget/RemoteViews;->setOnClickPendingIntent(ILandroid/app/PendingIntent;)V
    const/4 v11, 0x0
    :wdloop
    const/4 v12, 0x7
    if-ge v11, v12, :wddone
    const-string v4, "wd"
    invoke-static {p0, v4, v11}, Lcom/alex/misturnos/WidT;->nid(Landroid/content/Context;Ljava/lang/String;I)I
    move-result v4
    invoke-virtual {v3, v4, v7}, Landroid/widget/RemoteViews;->setTextColor(II)V
    add-int/lit8 v11, v11, 0x1
    goto :wdloop
    :wddone
    const-string v4, "m"
    invoke-virtual {v5, v4}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;
    move-result-object v1
    if-eqz v1, :finish
    invoke-virtual {v1}, Lorg/json/JSONArray;->length()I
    move-result v9
    if-eqz v9, :finish
    const-string v4, "s"
    const/4 v10, 0x0
    invoke-virtual {v5, v4, v10}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I
    move-result v10
    const-string v4, "o"
    const/4 v11, 0x0
    invoke-interface {v0, v4, v11}, Landroid/content/SharedPreferences;->getInt(Ljava/lang/String;I)I
    move-result v11
    add-int v13, v10, v11
    if-gez v13, :notneg
    const/4 v13, 0x0
    :notneg
    if-lt v13, v9, :clampok
    add-int/lit8 v13, v9, -0x1
    :clampok
    sub-int v11, v13, v10
    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;
    move-result-object v12
    invoke-interface {v12, v4, v11}, Landroid/content/SharedPreferences$Editor;->putInt(Ljava/lang/String;I)Landroid/content/SharedPreferences$Editor;
    move-result-object v12
    invoke-interface {v12}, Landroid/content/SharedPreferences$Editor;->apply()V
    move-object v12, v1
    invoke-virtual {v12, v13}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;
    move-result-object v14
    if-eqz v14, :finish
    const-string v4, "t_title"
    invoke-static {p0, v4}, Lcom/alex/misturnos/WidT;->id(Landroid/content/Context;Ljava/lang/String;)I
    move-result v4
    const-string v9, "t"
    invoke-virtual {v14, v9}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v9
    invoke-static {v9}, Lcom/alex/misturnos/WidT;->html(Ljava/lang/String;)Ljava/lang/CharSequence;
    move-result-object v9
    invoke-virtual {v3, v4, v9}, Landroid/widget/RemoteViews;->setTextViewText(ILjava/lang/CharSequence;)V
    const-string v4, "t_sub"
    invoke-static {p0, v4}, Lcom/alex/misturnos/WidT;->id(Landroid/content/Context;Ljava/lang/String;)I
    move-result v4
    const-string v9, "u"
    invoke-virtual {v14, v9}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v9
    invoke-virtual {v3, v4, v9}, Landroid/widget/RemoteViews;->setTextViewText(ILjava/lang/CharSequence;)V
    const-string v4, "r"
    const/4 v10, 0x6
    invoke-virtual {v14, v4, v10}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I
    move-result v10
    const/4 v11, 0x0
    :rloop
    const/4 v12, 0x6
    if-ge v11, v12, :rdone
    const-string v4, "r"
    invoke-static {p0, v4, v11}, Lcom/alex/misturnos/WidT;->nid(Landroid/content/Context;Ljava/lang/String;I)I
    move-result v4
    const/4 v12, 0x0
    if-lt v11, v10, :vis
    const/16 v12, 0x8
    :vis
    invoke-virtual {v3, v4, v12}, Landroid/widget/RemoteViews;->setViewVisibility(II)V
    add-int/lit8 v11, v11, 0x1
    goto :rloop
    :rdone
    const-string v4, "c"
    invoke-virtual {v14, v4}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;
    move-result-object v10
    const/4 v11, 0x0
    :loop
    const/16 v12, 0x2a
    if-ge v11, v12, :finish
    const-string v4, "c"
    invoke-static {p0, v4, v11}, Lcom/alex/misturnos/WidT;->nid(Landroid/content/Context;Ljava/lang/String;I)I
    move-result v12
    if-eqz v12, :next
    const/4 v13, 0x0
    if-eqz v10, :empty
    invoke-virtual {v10, v11}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;
    move-result-object v13
    :empty
    if-nez v13, :fill
    const-string v9, ""
    invoke-virtual {v3, v12, v9}, Landroid/widget/RemoteViews;->setTextViewText(ILjava/lang/CharSequence;)V
    goto :next
    :fill
    const-string v4, "t"
    invoke-virtual {v13, v4}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v9
    invoke-static {v9}, Lcom/alex/misturnos/WidT;->html(Ljava/lang/String;)Ljava/lang/CharSequence;
    move-result-object v9
    invoke-virtual {v3, v12, v9}, Landroid/widget/RemoteViews;->setTextViewText(ILjava/lang/CharSequence;)V
    const-string v4, "b"
    const/4 v9, -0x1
    invoke-virtual {v13, v4, v9}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I
    move-result v9
    invoke-virtual {v3, v12, v2, v9}, Landroid/widget/RemoteViews;->setInt(ILjava/lang/String;I)V
    const-string v4, "f"
    const v9, -0xebe7e5
    invoke-virtual {v13, v4, v9}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I
    move-result v9
    invoke-virtual {v3, v12, v9}, Landroid/widget/RemoteViews;->setTextColor(II)V
    :next
    add-int/lit8 v11, v11, 0x1
    goto :loop
    :finish
    new-instance v9, Landroid/content/Intent;
    const-class v10, Lcom/alex/misturnos/MainActivity;
    invoke-direct {v9, p0, v10}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V
    const/high16 v10, 0x14000000
    invoke-virtual {v9, v10}, Landroid/content/Intent;->setFlags(I)Landroid/content/Intent;
    const/16 v10, 0x28
    const/high16 v11, 0xc000000
    invoke-static {p0, v10, v9, v11}, Landroid/app/PendingIntent;->getActivity(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;
    move-result-object v9
    const-string v4, "t_grid"
    invoke-static {p0, v4}, Lcom/alex/misturnos/WidT;->id(Landroid/content/Context;Ljava/lang/String;)I
    move-result v4
    invoke-virtual {v3, v4, v9}, Landroid/widget/RemoteViews;->setOnClickPendingIntent(ILandroid/app/PendingIntent;)V
    const-string v4, "t_title"
    invoke-static {p0, v4}, Lcom/alex/misturnos/WidT;->id(Landroid/content/Context;Ljava/lang/String;)I
    move-result v4
    invoke-virtual {v3, v4, v9}, Landroid/widget/RemoteViews;->setOnClickPendingIntent(ILandroid/app/PendingIntent;)V
    invoke-static {p0}, Landroid/appwidget/AppWidgetManager;->getInstance(Landroid/content/Context;)Landroid/appwidget/AppWidgetManager;
    move-result-object v9
    new-instance v10, Landroid/content/ComponentName;
    const-class v11, Lcom/alex/misturnos/WidT;
    invoke-direct {v10, p0, v11}, Landroid/content/ComponentName;-><init>(Landroid/content/Context;Ljava/lang/Class;)V
    invoke-virtual {v9, v10, v3}, Landroid/appwidget/AppWidgetManager;->updateAppWidget(Landroid/content/ComponentName;Landroid/widget/RemoteViews;)V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :e
    :e
    return-void
.end method

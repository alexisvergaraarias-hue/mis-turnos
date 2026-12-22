.class public Lcom/alex/misturnos/CalPermR;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.field public act:Lcom/alex/misturnos/MainActivity;

.method public constructor <init>()V
    .registers 1
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    return-void
.end method

.method public run()V
    .registers 6
    :try_start
    const/4 v0, 0x2
    new-array v0, v0, [Ljava/lang/String;
    const/4 v1, 0x0
    const-string v2, "android.permission.READ_CALENDAR"
    aput-object v2, v0, v1
    const/4 v1, 0x1
    const-string v2, "android.permission.WRITE_CALENDAR"
    aput-object v2, v0, v1
    iget-object v3, p0, Lcom/alex/misturnos/CalPermR;->act:Lcom/alex/misturnos/MainActivity;
    const/16 v4, 0x4d
    invoke-virtual {v3, v0, v4}, Lcom/alex/misturnos/MainActivity;->requestPermissions([Ljava/lang/String;I)V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :e
    :e
    return-void
.end method

.class public Lcom/alex/misturnos/BackCb;
.super Ljava/lang/Object;
.implements Landroid/webkit/ValueCallback;

.field public act:Lcom/alex/misturnos/MainActivity;

.method public constructor <init>(Lcom/alex/misturnos/MainActivity;)V
    .registers 2
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/alex/misturnos/BackCb;->act:Lcom/alex/misturnos/MainActivity;
    return-void
.end method

.method public onReceiveValue(Ljava/lang/Object;)V
    .registers 4
    const-string v0, "1"
    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v0
    if-nez v0, :ret
    iget-object v0, p0, Lcom/alex/misturnos/BackCb;->act:Lcom/alex/misturnos/MainActivity;
    const/4 v1, 0x1
    invoke-virtual {v0, v1}, Lcom/alex/misturnos/MainActivity;->moveTaskToBack(Z)Z
    :ret
    return-void
.end method

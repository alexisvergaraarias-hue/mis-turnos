.class public Lcom/alex/misturnos/Bar;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.field public act:Lcom/alex/misturnos/MainActivity;
.field public top:Ljava/lang/String;
.field public bot:Ljava/lang/String;
.field public flags:I

.method public constructor <init>()V
    .registers 1
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    return-void
.end method

.method public run()V
    .registers 5
    :try_start
    iget-object v0, p0, Lcom/alex/misturnos/Bar;->act:Lcom/alex/misturnos/MainActivity;
    invoke-virtual {v0}, Lcom/alex/misturnos/MainActivity;->getWindow()Landroid/view/Window;
    move-result-object v0
    iget-object v1, p0, Lcom/alex/misturnos/Bar;->top:Ljava/lang/String;
    invoke-static {v1}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I
    move-result v1
    invoke-virtual {v0, v1}, Landroid/view/Window;->setStatusBarColor(I)V
    iget-object v1, p0, Lcom/alex/misturnos/Bar;->bot:Ljava/lang/String;
    invoke-static {v1}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I
    move-result v1
    invoke-virtual {v0, v1}, Landroid/view/Window;->setNavigationBarColor(I)V
    invoke-virtual {v0}, Landroid/view/Window;->getDecorView()Landroid/view/View;
    move-result-object v1
    iget v2, p0, Lcom/alex/misturnos/Bar;->flags:I
    invoke-virtual {v1, v2}, Landroid/view/View;->setSystemUiVisibility(I)V
    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :c
    :c
    return-void
.end method

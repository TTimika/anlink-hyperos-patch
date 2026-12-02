.class public Link/anl/wrappers/ClipboardManager;
.super Ljava/lang/Object;
.source "ClipboardManager.java"


# instance fields
.field private addPrimaryClipChangedListenerMethod:Ljava/lang/reflect/Method;

.field private getPrimaryClipMethod:Ljava/lang/reflect/Method;

.field private final manager:Landroid/os/IInterface;

.field private setPrimaryClipMethod:Ljava/lang/reflect/Method;


# direct methods
.method public constructor <init>(Landroid/os/IInterface;)V
    .registers 2

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Link/anl/wrappers/ClipboardManager;->manager:Landroid/os/IInterface;

    return-void
.end method

.method private getAddPrimaryClipChangedListenerMethod()Ljava/lang/reflect/Method;
    .registers 9
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/NoSuchMethodException;
        }
    .end annotation

    iget-object v0, p0, Link/anl/wrappers/ClipboardManager;->addPrimaryClipChangedListenerMethod:Ljava/lang/reflect/Method;

    if-nez v0, :cond_done

    iget-object v0, p0, Link/anl/wrappers/ClipboardManager;->manager:Landroid/os/IInterface;

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v0

    const-string v1, "addPrimaryClipChangedListener"

    # --- try 5-param: (listener, String, String, int, int)  Android 14+ ---
    :try_start_5
    const/4 v2, 0x5

    new-array v3, v2, [Ljava/lang/Class;

    const/4 v2, 0x0

    const-class v4, Landroid/content/IOnPrimaryClipChangedListener;

    aput-object v4, v3, v2

    const/4 v2, 0x1

    const-class v4, Ljava/lang/String;

    aput-object v4, v3, v2

    const/4 v2, 0x2

    aput-object v4, v3, v2

    const/4 v2, 0x3

    sget-object v4, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;

    aput-object v4, v3, v2

    const/4 v2, 0x4

    aput-object v4, v3, v2

    invoke-virtual {v0, v1, v3}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v5

    iput-object v5, p0, Link/anl/wrappers/ClipboardManager;->addPrimaryClipChangedListenerMethod:Ljava/lang/reflect/Method;

    goto :cond_done
    :try_end_5
    .catch Ljava/lang/NoSuchMethodException; {:try_start_5 .. :try_end_5} :try_3

    # --- try 3-param: (listener, String, int)  Android 10..13 ---
    :try_3
    :try_start_3
    const/4 v2, 0x3

    new-array v3, v2, [Ljava/lang/Class;

    const/4 v2, 0x0

    const-class v4, Landroid/content/IOnPrimaryClipChangedListener;

    aput-object v4, v3, v2

    const/4 v2, 0x1

    const-class v4, Ljava/lang/String;

    aput-object v4, v3, v2

    const/4 v2, 0x2

    sget-object v4, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;

    aput-object v4, v3, v2

    invoke-virtual {v0, v1, v3}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v5

    iput-object v5, p0, Link/anl/wrappers/ClipboardManager;->addPrimaryClipChangedListenerMethod:Ljava/lang/reflect/Method;

    goto :cond_done
    :try_end_3
    .catch Ljava/lang/NoSuchMethodException; {:try_start_3 .. :try_end_3} :try_2

    # --- fallback 2-param: (listener, String)  legacy ---
    :try_2
    :try_start_2
    const/4 v2, 0x2

    new-array v3, v2, [Ljava/lang/Class;

    const/4 v2, 0x0

    const-class v4, Landroid/content/IOnPrimaryClipChangedListener;

    aput-object v4, v3, v2

    const/4 v2, 0x1

    const-class v4, Ljava/lang/String;

    aput-object v4, v3, v2

    invoke-virtual {v0, v1, v3}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v5

    iput-object v5, p0, Link/anl/wrappers/ClipboardManager;->addPrimaryClipChangedListenerMethod:Ljava/lang/reflect/Method;
    :try_end_2

    :cond_done
    iget-object v0, p0, Link/anl/wrappers/ClipboardManager;->addPrimaryClipChangedListenerMethod:Ljava/lang/reflect/Method;

    return-object v0
.end method

.method private getGetPrimaryClipMethod()Ljava/lang/reflect/Method;
    .registers 8
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/NoSuchMethodException;
        }
    .end annotation

    iget-object v0, p0, Link/anl/wrappers/ClipboardManager;->getPrimaryClipMethod:Ljava/lang/reflect/Method;

    if-nez v0, :cond_done

    iget-object v0, p0, Link/anl/wrappers/ClipboardManager;->manager:Landroid/os/IInterface;

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v0

    const-string v1, "getPrimaryClip"

    # --- try 4-param: (String, String, int, int)  Android 14+ ---
    :try_start_4
    const/4 v2, 0x4

    new-array v3, v2, [Ljava/lang/Class;

    const/4 v2, 0x0

    const-class v4, Ljava/lang/String;

    aput-object v4, v3, v2

    const/4 v2, 0x1

    aput-object v4, v3, v2

    const/4 v2, 0x2

    sget-object v4, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;

    aput-object v4, v3, v2

    const/4 v2, 0x3

    aput-object v4, v3, v2

    invoke-virtual {v0, v1, v3}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v5

    iput-object v5, p0, Link/anl/wrappers/ClipboardManager;->getPrimaryClipMethod:Ljava/lang/reflect/Method;

    goto :cond_done
    :try_end_4
    .catch Ljava/lang/NoSuchMethodException; {:try_start_4 .. :try_end_4} :try_2

    # --- try 2-param: (String, int)  Android 10..13 ---
    :try_2
    :try_start_2
    const/4 v2, 0x2

    new-array v3, v2, [Ljava/lang/Class;

    const/4 v2, 0x0

    const-class v4, Ljava/lang/String;

    aput-object v4, v3, v2

    const/4 v2, 0x1

    sget-object v4, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;

    aput-object v4, v3, v2

    invoke-virtual {v0, v1, v3}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v5

    iput-object v5, p0, Link/anl/wrappers/ClipboardManager;->getPrimaryClipMethod:Ljava/lang/reflect/Method;

    goto :cond_done
    :try_end_2
    .catch Ljava/lang/NoSuchMethodException; {:try_start_2 .. :try_end_2} :try_1

    # --- fallback 1-param: (String)  legacy ---
    :try_1
    :try_start_1
    const/4 v2, 0x1

    new-array v3, v2, [Ljava/lang/Class;

    const/4 v2, 0x0

    const-class v4, Ljava/lang/String;

    aput-object v4, v3, v2

    invoke-virtual {v0, v1, v3}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v5

    iput-object v5, p0, Link/anl/wrappers/ClipboardManager;->getPrimaryClipMethod:Ljava/lang/reflect/Method;
    :try_end_1

    :cond_done
    iget-object v0, p0, Link/anl/wrappers/ClipboardManager;->getPrimaryClipMethod:Ljava/lang/reflect/Method;

    return-object v0
.end method

.method private getSetPrimaryClipMethod()Ljava/lang/reflect/Method;
    .registers 8
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/NoSuchMethodException;
        }
    .end annotation

    iget-object v0, p0, Link/anl/wrappers/ClipboardManager;->setPrimaryClipMethod:Ljava/lang/reflect/Method;

    if-nez v0, :cond_done

    iget-object v0, p0, Link/anl/wrappers/ClipboardManager;->manager:Landroid/os/IInterface;

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v0

    const-string v1, "setPrimaryClip"

    # --- try 5-param: (ClipData, String, String, int, int)  Android 14+ ---
    :try_start_5
    const/4 v2, 0x5

    new-array v3, v2, [Ljava/lang/Class;

    const/4 v2, 0x0

    const-class v4, Landroid/content/ClipData;

    aput-object v4, v3, v2

    const/4 v2, 0x1

    const-class v4, Ljava/lang/String;

    aput-object v4, v3, v2

    const/4 v2, 0x2

    aput-object v4, v3, v2

    const/4 v2, 0x3

    sget-object v4, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;

    aput-object v4, v3, v2

    const/4 v2, 0x4

    aput-object v4, v3, v2

    invoke-virtual {v0, v1, v3}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v5

    iput-object v5, p0, Link/anl/wrappers/ClipboardManager;->setPrimaryClipMethod:Ljava/lang/reflect/Method;

    goto :cond_done
    :try_end_5
    .catch Ljava/lang/NoSuchMethodException; {:try_start_5 .. :try_end_5} :try_3

    # --- try 3-param: (ClipData, String, int)  Android 10..13 ---
    :try_3
    :try_start_3
    const/4 v2, 0x3

    new-array v3, v2, [Ljava/lang/Class;

    const/4 v2, 0x0

    const-class v4, Landroid/content/ClipData;

    aput-object v4, v3, v2

    const/4 v2, 0x1

    const-class v4, Ljava/lang/String;

    aput-object v4, v3, v2

    const/4 v2, 0x2

    sget-object v4, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;

    aput-object v4, v3, v2

    invoke-virtual {v0, v1, v3}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v5

    iput-object v5, p0, Link/anl/wrappers/ClipboardManager;->setPrimaryClipMethod:Ljava/lang/reflect/Method;

    goto :cond_done
    :try_end_3
    .catch Ljava/lang/NoSuchMethodException; {:try_start_3 .. :try_end_3} :try_2

    # --- fallback 2-param: (ClipData, String)  legacy ---
    :try_2
    :try_start_2
    const/4 v2, 0x2

    new-array v3, v2, [Ljava/lang/Class;

    const/4 v2, 0x0

    const-class v4, Landroid/content/ClipData;

    aput-object v4, v3, v2

    const/4 v2, 0x1

    const-class v4, Ljava/lang/String;

    aput-object v4, v3, v2

    invoke-virtual {v0, v1, v3}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v5

    iput-object v5, p0, Link/anl/wrappers/ClipboardManager;->setPrimaryClipMethod:Ljava/lang/reflect/Method;
    :try_end_2

    :cond_done
    iget-object v0, p0, Link/anl/wrappers/ClipboardManager;->setPrimaryClipMethod:Ljava/lang/reflect/Method;

    return-object v0
.end method

.method private static addPrimaryClipChangedListener(Ljava/lang/reflect/Method;Landroid/os/IInterface;Landroid/content/IOnPrimaryClipChangedListener;)V
    .registers 9
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/reflect/InvocationTargetException;,
            Ljava/lang/IllegalAccessException;
        }
    .end annotation

    invoke-virtual {p0}, Ljava/lang/reflect/Method;->getParameterTypes()[Ljava/lang/Class;

    move-result-object v0

    array-length v0, v0

    new-array v1, v0, [Ljava/lang/Object;

    const/4 v2, 0x0

    aput-object p2, v1, v2

    const-string v3, "com.android.shell"

    const/4 v4, 0x1

    aput-object v3, v1, v4

    const/4 v2, 0x3

    if-ne v0, v2, :not_3

    const/4 v4, 0x2

    const/4 v2, 0x0

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v5

    aput-object v5, v1, v4

    goto :do_invoke

    :not_3
    const/4 v2, 0x5

    if-ne v0, v2, :do_invoke

    const/4 v4, 0x2

    const/4 v2, 0x0

    aput-object v2, v1, v4

    const/4 v4, 0x3

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v5

    aput-object v5, v1, v4

    const/4 v4, 0x4

    aput-object v5, v1, v4

    :do_invoke
    invoke-virtual {p0, p1, v1}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    return-void
.end method

.method private static getPrimaryClip(Ljava/lang/reflect/Method;Landroid/os/IInterface;)Landroid/content/ClipData;
    .registers 8
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/reflect/InvocationTargetException;,
            Ljava/lang/IllegalAccessException;
        }
    .end annotation

    invoke-virtual {p0}, Ljava/lang/reflect/Method;->getParameterTypes()[Ljava/lang/Class;

    move-result-object v0

    array-length v0, v0

    new-array v1, v0, [Ljava/lang/Object;

    const-string v2, "com.android.shell"

    const/4 v3, 0x0

    aput-object v2, v1, v3

    const/4 v4, 0x2

    if-ne v0, v4, :not_2

    const/4 v3, 0x1

    const/4 v4, 0x0

    invoke-static {v4}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v5

    aput-object v5, v1, v3

    goto :do_invoke

    :not_2
    const/4 v4, 0x4

    if-ne v0, v4, :do_invoke

    const/4 v3, 0x1

    const/4 v4, 0x0

    aput-object v4, v1, v3

    const/4 v3, 0x2

    invoke-static {v4}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v5

    aput-object v5, v1, v3

    const/4 v3, 0x3

    aput-object v5, v1, v3

    :do_invoke
    invoke-virtual {p0, p1, v1}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v6

    check-cast v6, Landroid/content/ClipData;

    return-object v6
.end method

.method private static setPrimaryClip(Ljava/lang/reflect/Method;Landroid/os/IInterface;Landroid/content/ClipData;)V
    .registers 9
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/reflect/InvocationTargetException;,
            Ljava/lang/IllegalAccessException;
        }
    .end annotation

    invoke-virtual {p0}, Ljava/lang/reflect/Method;->getParameterTypes()[Ljava/lang/Class;

    move-result-object v0

    array-length v0, v0

    new-array v1, v0, [Ljava/lang/Object;

    const/4 v2, 0x0

    aput-object p2, v1, v2

    const-string v3, "com.android.shell"

    const/4 v4, 0x1

    aput-object v3, v1, v4

    const/4 v2, 0x3

    if-ne v0, v2, :not_3

    const/4 v4, 0x2

    const/4 v2, 0x0

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v5

    aput-object v5, v1, v4

    goto :do_invoke

    :not_3
    const/4 v2, 0x5

    if-ne v0, v2, :do_invoke

    const/4 v4, 0x2

    const/4 v2, 0x0

    aput-object v2, v1, v4

    const/4 v4, 0x3

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v5

    aput-object v5, v1, v4

    const/4 v4, 0x4

    aput-object v5, v1, v4

    :do_invoke
    invoke-virtual {p0, p1, v1}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    return-void
.end method


# virtual methods
.method public addPrimaryClipChangedListener(Landroid/content/IOnPrimaryClipChangedListener;)Z
    .registers 4

    :try_start_0
    invoke-direct {p0}, Link/anl/wrappers/ClipboardManager;->getAddPrimaryClipChangedListenerMethod()Ljava/lang/reflect/Method;

    move-result-object v0

    iget-object v1, p0, Link/anl/wrappers/ClipboardManager;->manager:Landroid/os/IInterface;

    invoke-static {v0, v1, p1}, Link/anl/wrappers/ClipboardManager;->addPrimaryClipChangedListener(Ljava/lang/reflect/Method;Landroid/os/IInterface;Landroid/content/IOnPrimaryClipChangedListener;)V
    :try_end_9
    .catch Ljava/lang/reflect/InvocationTargetException; {:try_start_0 .. :try_end_9} :catch_f
    .catch Ljava/lang/IllegalAccessException; {:try_start_0 .. :try_end_9} :catch_d
    .catch Ljava/lang/NoSuchMethodException; {:try_start_0 .. :try_end_9} :catch_b

    const/4 p1, 0x1

    return p1

    :catch_b
    move-exception p1

    goto :goto_10

    :catch_d
    move-exception p1

    goto :goto_10

    :catch_f
    move-exception p1

    :goto_10
    const-string v0, "Could not invoke method"

    invoke-static {v0, p1}, Link/anl/Ln;->e(Ljava/lang/String;Ljava/lang/Throwable;)V

    const/4 p1, 0x0

    return p1
.end method

.method public getText()Ljava/lang/CharSequence;
    .registers 4

    const/4 v0, 0x0

    :try_start_1
    invoke-direct {p0}, Link/anl/wrappers/ClipboardManager;->getGetPrimaryClipMethod()Ljava/lang/reflect/Method;

    move-result-object v1

    iget-object v2, p0, Link/anl/wrappers/ClipboardManager;->manager:Landroid/os/IInterface;

    invoke-static {v1, v2}, Link/anl/wrappers/ClipboardManager;->getPrimaryClip(Ljava/lang/reflect/Method;Landroid/os/IInterface;)Landroid/content/ClipData;

    move-result-object v1

    if-eqz v1, :cond_1e

    invoke-virtual {v1}, Landroid/content/ClipData;->getItemCount()I

    move-result v2

    if-nez v2, :cond_14

    goto :goto_1e

    :cond_14
    const/4 v2, 0x0

    invoke-virtual {v1, v2}, Landroid/content/ClipData;->getItemAt(I)Landroid/content/ClipData$Item;

    move-result-object v1

    invoke-virtual {v1}, Landroid/content/ClipData$Item;->getText()Ljava/lang/CharSequence;

    move-result-object v0
    :try_end_1d
    .catch Ljava/lang/reflect/InvocationTargetException; {:try_start_1 .. :try_end_1d} :catch_23
    .catch Ljava/lang/IllegalAccessException; {:try_start_1 .. :try_end_1d} :catch_21
    .catch Ljava/lang/NoSuchMethodException; {:try_start_1 .. :try_end_1d} :catch_1f

    return-object v0

    :cond_1e
    :goto_1e
    return-object v0

    :catch_1f
    move-exception v1

    goto :goto_24

    :catch_21
    move-exception v1

    goto :goto_24

    :catch_23
    move-exception v1

    :goto_24
    const-string v2, "Could not invoke method"

    invoke-static {v2, v1}, Link/anl/Ln;->e(Ljava/lang/String;Ljava/lang/Throwable;)V

    return-object v0
.end method

.method public setText(Ljava/lang/CharSequence;)Z
    .registers 4

    :try_start_0
    invoke-direct {p0}, Link/anl/wrappers/ClipboardManager;->getSetPrimaryClipMethod()Ljava/lang/reflect/Method;

    move-result-object v0

    const/4 v1, 0x0

    invoke-static {v1, p1}, Landroid/content/ClipData;->newPlainText(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Landroid/content/ClipData;

    move-result-object p1

    iget-object v1, p0, Link/anl/wrappers/ClipboardManager;->manager:Landroid/os/IInterface;

    invoke-static {v0, v1, p1}, Link/anl/wrappers/ClipboardManager;->setPrimaryClip(Ljava/lang/reflect/Method;Landroid/os/IInterface;Landroid/content/ClipData;)V
    :try_end_e
    .catch Ljava/lang/reflect/InvocationTargetException; {:try_start_0 .. :try_end_e} :catch_14
    .catch Ljava/lang/IllegalAccessException; {:try_start_0 .. :try_end_e} :catch_12
    .catch Ljava/lang/NoSuchMethodException; {:try_start_0 .. :try_end_e} :catch_10

    const/4 p1, 0x1

    return p1

    :catch_10
    move-exception p1

    goto :goto_15

    :catch_12
    move-exception p1

    goto :goto_15

    :catch_14
    move-exception p1

    :goto_15
    const-string v0, "Could not invoke method"

    invoke-static {v0, p1}, Link/anl/Ln;->e(Ljava/lang/String;Ljava/lang/Throwable;)V

    const/4 p1, 0x0

    return p1
.end method
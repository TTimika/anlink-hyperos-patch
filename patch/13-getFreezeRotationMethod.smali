.method private getFreezeRotationMethod()Ljava/lang/reflect/Method;
    .registers 6

    iget-object v0, p0, Link/anl/wrappers/WindowManager;->freezeRotationMethod:Ljava/lang/reflect/Method;

    if-nez v0, :cond_have

    iget-object v0, p0, Link/anl/wrappers/WindowManager;->freezeRotation2arg:Ljava/lang/reflect/Method;

    if-nez v0, :cond_have

    # Android <= 13: freezeRotation(int rotation)
    :try_start_0
    iget-object v0, p0, Link/anl/wrappers/WindowManager;->manager:Landroid/os/IInterface;

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v0

    const/4 v1, 0x1

    new-array v1, v1, [Ljava/lang/Class;

    const/4 v2, 0x0

    sget-object v3, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;

    aput-object v3, v1, v2

    const-string v2, "freezeRotation"

    invoke-virtual {v0, v2, v1}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v0

    iput-object v0, p0, Link/anl/wrappers/WindowManager;->freezeRotationMethod:Ljava/lang/reflect/Method;
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    goto :cond_have

    :catch_0
    move-exception v0

    # Android 14+: freezeRotation(int displayId, int rotation)
    :try_start_1
    iget-object v1, p0, Link/anl/wrappers/WindowManager;->manager:Landroid/os/IInterface;

    invoke-virtual {v1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v1

    const/4 v2, 0x2

    new-array v2, v2, [Ljava/lang/Class;

    const/4 v3, 0x0

    sget-object v4, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;

    aput-object v4, v2, v3

    const/4 v3, 0x1

    sget-object v4, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;

    aput-object v4, v2, v3

    const-string v3, "freezeRotation"

    invoke-virtual {v1, v3, v2}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v1

    iput-object v1, p0, Link/anl/wrappers/WindowManager;->freezeRotation2arg:Ljava/lang/reflect/Method;
    :try_end_1
    .catch Ljava/lang/Throwable; {:try_start_1 .. :try_end_1} :catch_1

    :catch_1
    nop

    :cond_have
    iget-object v0, p0, Link/anl/wrappers/WindowManager;->freezeRotationMethod:Ljava/lang/reflect/Method;

    if-nez v0, :cond_ret

    iget-object v0, p0, Link/anl/wrappers/WindowManager;->freezeRotation2arg:Ljava/lang/reflect/Method;

    :cond_ret
    return-object v0
.end method

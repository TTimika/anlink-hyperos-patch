.method public thawRotation()V
    .registers 5

    :try_start_0
    invoke-direct {p0}, Link/anl/wrappers/WindowManager;->getThawRotationMethod()Ljava/lang/reflect/Method;
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    iget-object v0, p0, Link/anl/wrappers/WindowManager;->thawRotationMethod:Ljava/lang/reflect/Method;

    if-eqz v0, :cond_1arg

    # Android <= 13: thawRotation()
    :try_start_1
    iget-object v1, p0, Link/anl/wrappers/WindowManager;->manager:Landroid/os/IInterface;

    const/4 v2, 0x0

    new-array v2, v2, [Ljava/lang/Object;

    invoke-virtual {v0, v1, v2}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;
    :try_end_1
    .catch Ljava/lang/Throwable; {:try_start_1 .. :try_end_1} :catch_0

    goto :goto_ret

    :cond_1arg
    iget-object v0, p0, Link/anl/wrappers/WindowManager;->thawRotation1arg:Ljava/lang/reflect/Method;

    if-eqz v0, :goto_ret

    # Android 14+: thawRotation(displayId=0)
    :try_start_2
    iget-object v1, p0, Link/anl/wrappers/WindowManager;->manager:Landroid/os/IInterface;

    const/4 v2, 0x1

    new-array v2, v2, [Ljava/lang/Object;

    const/4 v3, 0x0

    const/4 v4, 0x0

    invoke-static {v4}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v4

    aput-object v4, v2, v3

    invoke-virtual {v0, v1, v2}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;
    :try_end_2
    .catch Ljava/lang/Throwable; {:try_start_2 .. :try_end_2} :catch_0

    goto :goto_ret

    :catch_0
    move-exception v0

    const-string v1, "Could not invoke method"

    invoke-static {v1, v0}, Link/anl/Ln;->e(Ljava/lang/String;Ljava/lang/Throwable;)V

    :goto_ret
    return-void
.end method

.method public getInputManager()Link/anl/wrappers/InputManager;
    .registers 6

    iget-object v0, p0, Link/anl/wrappers/ServiceManager;->inputManager:Link/anl/wrappers/InputManager;

    if-nez v0, :goto_ret

    # attempt 1: InputManager.getInstance() (works once fillAppInfo() ran on the main thread)
    :try_start_0
    const-class v0, Landroid/hardware/input/InputManager;

    const-string v1, "getInstance"

    const/4 v2, 0x0

    new-array v3, v2, [Ljava/lang/Class;

    invoke-virtual {v0, v1, v3}, Ljava/lang/Class;->getDeclaredMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v0

    const/4 v1, 0x0

    new-array v2, v2, [Ljava/lang/Object;

    invoke-virtual {v0, v1, v2}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/hardware/input/InputManager;

    if-nez v0, :goto_ok

    new-instance v1, Ljava/lang/NullPointerException;

    invoke-direct {v1}, Ljava/lang/NullPointerException;-><init>()V

    throw v1
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    # attempt 2: system context -> getSystemService("input") (Android 14+)
    :catch_0
    move-exception v0

    :try_start_1
    invoke-static {}, Link/anl/wrappers/ServiceManager;->getSystemContextCompat()Landroid/content/Context;

    move-result-object v0

    if-nez v0, :goto_null

    const-string v1, "input"

    invoke-virtual {v0, v1}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/hardware/input/InputManager;

    if-nez v0, :goto_ok

    :goto_null
    new-instance v0, Ljava/lang/NullPointerException;

    invoke-direct {v0}, Ljava/lang/NullPointerException;-><init>()V

    throw v0
    :try_end_1
    .catch Ljava/lang/Throwable; {:try_start_1 .. :try_end_1} :catch_1

    :catch_1
    move-exception v0

    new-instance v1, Ljava/lang/AssertionError;

    invoke-direct {v1, v0}, Ljava/lang/AssertionError;-><init>(Ljava/lang/Object;)V

    throw v1

    :goto_ok
    new-instance v1, Link/anl/wrappers/InputManager;

    invoke-direct {v1, v0}, Link/anl/wrappers/InputManager;-><init>(Landroid/hardware/input/InputManager;)V

    iput-object v1, p0, Link/anl/wrappers/ServiceManager;->inputManager:Link/anl/wrappers/InputManager;

    :goto_ret
    iget-object v0, p0, Link/anl/wrappers/ServiceManager;->inputManager:Link/anl/wrappers/InputManager;

    return-object v0
.end method

.method private static getSystemContextCompat()Landroid/content/Context;
    .registers 4

    # Use reflection so we do not hard-code the return-type descriptor of
    # ActivityThread.getSystemContext() (ContextImpl differs across ROMs).
    :try_start_0
    const-string v0, "android.app.ActivityThread"

    invoke-static {v0}, Ljava/lang/Class;->forName(Ljava/lang/String;)Ljava/lang/Class;

    move-result-object v0

    invoke-static {}, Landroid/app/ActivityThread;->currentActivityThread()Landroid/app/ActivityThread;

    move-result-object v1

    if-eqz v1, :cond_1d

    const-string v2, "getSystemContext"

    const/4 v3, 0x0

    new-array v3, v3, [Ljava/lang/Class;

    invoke-virtual {v0, v2, v3}, Ljava/lang/Class;->getDeclaredMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v0

    const/4 v2, 0x0

    new-array v2, v2, [Ljava/lang/Object;

    invoke-virtual {v0, v1, v2}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/content/Context;

    return-object v0
    :try_end_1d
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_1d} :catch_1e

    :cond_1d
    const/4 v0, 0x0

    return-object v0

    :catch_1e
    move-exception v0

    const/4 v0, 0x0

    return-object v0
.end method
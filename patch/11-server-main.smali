.method public static varargs main([Ljava/lang/String;)V
    .registers 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    new-instance v0, Link/anl/Server$5;

    invoke-direct {v0}, Link/anl/Server$5;-><init>()V

    invoke-static {v0}, Ljava/lang/Thread;->setDefaultUncaughtExceptionHandler(Ljava/lang/Thread$UncaughtExceptionHandler;)V

    invoke-static {p0}, Link/anl/Server;->createOptions([Ljava/lang/String;)Link/anl/Options;

    move-result-object p0

    invoke-virtual {p0}, Link/anl/Options;->getLogLevel()Link/anl/Ln$Level;

    move-result-object v0

    invoke-static {v0}, Link/anl/Ln;->initLogLevel(Link/anl/Ln$Level;)V

    # Build the fake ActivityThread + Application on the MAIN thread before any
    # controller/sender threads start. Android 14+ InputManager.getInstance()
    # requires ActivityThread.currentApplication() to be non-null; without this,
    # input injection fails ("Can't create handler inside thread without Looper").
    invoke-static {}, Link/anl/Workarounds;->prepareMainLooper()V

    invoke-static {}, Link/anl/Workarounds;->fillAppInfo()V

    invoke-static {p0}, Link/anl/Server;->anlink(Link/anl/Options;)V

    return-void
.end method
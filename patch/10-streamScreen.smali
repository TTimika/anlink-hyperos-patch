.method public streamScreen(Link/anl/Device;Ljava/io/FileDescriptor;)V
    .registers 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    # Looper + fake ActivityThread/Application are already prepared in Server.main
    # (main thread, before any worker threads). Do not call prepareMainLooper()
    # again here: the main thread can only create one Looper.
    invoke-direct {p0, p1, p2}, Link/anl/ScreenEncoder;->internalStreamScreen(Link/anl/Device;Ljava/io/FileDescriptor;)V

    return-void
.end method

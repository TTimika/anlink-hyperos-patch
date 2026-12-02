.method public static setScreenPowerMode(I)Z
    .registers 2

    # Display power changes are dispatched to a dedicated executor thread with
    # a 200ms delay (same idea as scrcpy Controller.scheduleDisplayPowerOff):
    # calling SurfaceControl/DisplayControl native code inline on the controller
    # thread raced with the video encoder and caused
    # "FORTIFY: pthread_mutex_lock on destroyed mutex" -> SIGSEGV (HyperOS 3.0).

    # Controller keeps treating the request as accepted (it logs
    # "Device screen turned off/on" based on this result); the actual panel
    # state flips 200ms later on the executor thread.
    invoke-static {p0}, Link/anl/wrappers/PowerOffTask;->schedule(I)V

    const/4 v0, 0x1

    return v0
.end method
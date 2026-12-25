// Link-time placeholder for build verification when USE_DOBBY=0.
// Real on-device hooking requires Dobby built for arm64 iOS.
extern "C" int DobbyHook(void* address, void* replacement, void** original)
{
    (void)address;
    (void)replacement;
    if (original)
        *original = nullptr;
    return -1;
}

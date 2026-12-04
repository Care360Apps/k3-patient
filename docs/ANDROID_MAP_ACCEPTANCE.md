# Android map acceptance (not verified)

Pinned MapLibre 0.27.1. The legacy useHybridComposition flag selects the texture surface on this plugin generation; the new androidView API is not used. Candidate TextureView renderer defaults on, with compile-time CARE360_ANDROID_MAP_TEXTURE_VIEW=false fallback for comparative debug builds. No dependencies or signing credentials changed.

Use synthetic data and test actual map pixels, not just callbacks: Nearby, hospital, lab, pharmacy/provider details and address selection; physical Android devices with different API levels, emulator, rotation/relaunch, denied permissions, airplane mode and reconnect. Test repeated reload, rapid filter updates and recenter, marker callbacks and list fallback, correct attribution and no invented positions. Record screenshots and build SHA. Debug APK compilation alone is not proof of rendering. A device showing a blank map blocks release until resolved. 

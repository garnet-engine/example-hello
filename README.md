# Hello Garnet

The smallest Garnet game: one sprite that moves with WASD, the arrow keys, a
gamepad's left stick, or the D-pad, and follows a finger on touch screens.
It builds for every platform Garnet supports.

## Installation

Clone it next to a Garnet checkout (the `cli` and `engine` repositories as
siblings) and install Crystal 1.19.1 or later. `garnet doctor` checks the
toolchain.

## Usage

```sh
garnet run                        # desktop GL (default target)
garnet run --target desktop-vulkan
garnet test                       # headless specs
garnet build --target android     # arm64 APK
```

| Target | Entry | Notes |
| --- | --- | --- |
| `desktop-gl`, `desktop-metal`, `desktop-vulkan` | `main.cr` | GLFW window; `GARNET_HELLO_LOAD=N` adds N sprites and prints frame times |
| `ios` | `ios.cr` | Shared UIKit host in `engine/native/ios/host.m` |
| `android` | `android.cr` | NativeActivity with GLES 3; see below |

### Android

`garnet doctor android` checks the SDK, NDK and build-tools. Then:

```sh
garnet build --target android
adb install -r .garnet/build/android-debug/Hello.apk
adb shell am start -n org.garnetengine.hello/android.app.NativeActivity
adb logcat -s garnet   # the game's output
```

The APK runs on arm64 devices and on arm64 emulator images (Android 10 / API
29 or later). In the emulator, `-gpu host` renders at full speed. The
SwiftShader software GPU (`-gpu swiftshader_indirect`) works but manages only
a few frames per second.

## Contributing

Open issues and pull requests on GitHub. Run `garnet test` and
`ameba` before sending changes.

## License

MIT

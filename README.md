# Lumen: open-source components

> **Lumen 0.9.7 and later contain no FFmpeg.** The FFmpeg 6.0.1 source and build script here are
> kept for Lumen 0.9.4 to 0.9.6, which included it. librtmp (below) is in every version.

Lumen, an Android media player, includes two libraries under the **GNU Lesser General Public
License 2.1** (LGPL). This repository holds their exact source code and how they were built, as
that licence requires. Lumen's own code is not part of this repository.

| In the app | What it does | Version | Licence | Source here |
|---|---|---|---|---|
| `libffmpegJNI.so` | Decodes audio formats the device can't (AC-3, E-AC-3, DTS, TrueHD/MLP, MPEG audio I–III, ALAC) | FFmpeg 6.0.1 (tag `n6.0.1`) | LGPL 2.1 or later | `sources/ffmpeg-n6.0.1.tar.gz` |
| `libffmpegJNI.so` (bridge) | Connects FFmpeg to the player | AndroidX Media3 1.9.0 FFmpeg extension | Apache 2.0 | `media3-ffmpeg-bridge/` |
| `librtmp-jni.so` | Plays rtmp:// streams | librtmp from LibRtmp-Client-for-Android 3.2.0 (commit `b853f18`) | librtmp: LGPL 2.1; wrapper: Apache 2.0 | `sources/LibRtmp-Client-for-Android-3.2.0-b853f18.tar.gz` |

Unmodified: the FFmpeg and librtmp sources are the upstream releases, byte for byte as published.

SHA-256:

- `ffmpeg-n6.0.1.tar.gz`: `98cb563487d6a652067bfb12a4b4f7fb533fc93e278f6a1821008c0b864c387f` (GitHub's archive of https://github.com/FFmpeg/FFmpeg/tree/n6.0.1)
- `LibRtmp-Client-for-Android-3.2.0-b853f18.tar.gz`: `8a6c91ddceed7c28bfafe8f67eb25cccd84dfee9ce09647c47263ed0af31a3fe` (archive of https://github.com/ant-media/LibRtmp-Client-for-Android/tree/b853f18)

## How FFmpeg was built

Static FFmpeg libraries (avcodec, avutil, swresample) for armeabi-v7a, arm64-v8a, x86 and x86_64,
Android API 24, NDK r27c, with Media3's `build_ffmpeg.sh` (in `media3-ffmpeg-bridge/jni/`):

- `--disable-everything`, then only these decoders: `ac3 eac3 dca truehd mlp mp1 mp2 mp3 alac`
- no `--enable-gpl`, no `--enable-nonfree` (configure reports "License: LGPL version 2.1 or later")

They're linked with `ffmpeg_jni.cc` into `libffmpegJNI.so` (CMake, `-Wl,-z,max-page-size=16384`)
and stripped. `build.sh` does all of this:

```
./build.sh /path/to/android-ndk /path/to/android-sdk/cmake/3.22.1/bin/cmake
```

## Replacing the libraries

The libraries are separate files in the APK (`lib/<abi>/libffmpegJNI.so`, `lib/<abi>/librtmp-jni.so`).
You may modify the sources, rebuild, and put your build in place of these files. The Java side
calls only the functions in `media3-ffmpeg-bridge/jni/ffmpeg_jni.cc` (FFmpeg) and librtmp's
JNI wrapper, so a library that keeps those functions will work.

## Licences

- `licenses/LGPL-2.1.txt`: GNU Lesser General Public License 2.1 (FFmpeg, librtmp)
- `licenses/Apache-2.0.txt`: Apache License 2.0 (Media3 and its FFmpeg extension, the RTMP wrapper)

FFmpeg is a trademark of Fabrice Bellard. This repository is not affiliated with the FFmpeg project.

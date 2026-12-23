#!/usr/bin/env bash
# Builds out/<abi>/libffmpegJNI.so (or $OUT/<abi>/…), as shipped in Lumen: FFmpeg's audio decoders
# (LGPL 2.1, configured without --enable-gpl or --enable-nonfree) linked into Media3's FFmpeg JNI
# bridge. Uses sources/ffmpeg-n6.0.1.tar.gz.
#
# Needs: make, the Android NDK (r27c tested) and CMake 3.22+ with Ninja (from the Android SDK).
#   ./build.sh /path/to/android-ndk /path/to/android-sdk/cmake/3.22.1/bin/cmake
set -euo pipefail
NDK="${1:?path to the Android NDK}"
CMAKE="${2:?path to cmake}"
FFMPEG_TAG="n6.0.1"
DECODERS=(ac3 eac3 dca truehd mlp mp1 mp2 mp3 alac)
MIN_API=24
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="${OUT:-$HERE/out}"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

mkdir -p "$WORK/main/jni"
cp "$HERE/media3-ffmpeg-bridge/jni/"* "$WORK/main/jni/"
if [[ -f "$HERE/sources/ffmpeg-$FFMPEG_TAG.tar.gz" ]]; then
  mkdir -p "$WORK/main/jni/ffmpeg" && tar xzf "$HERE/sources/ffmpeg-$FFMPEG_TAG.tar.gz" -C "$WORK/main/jni/ffmpeg" --strip-components=1
else
  git clone --depth 1 --branch "$FFMPEG_TAG" https://github.com/FFmpeg/FFmpeg.git "$WORK/main/jni/ffmpeg"
fi
# Media3's script: static FFmpeg libraries for armeabi-v7a, arm64-v8a, x86 and x86_64.
(cd "$WORK/main/jni" && bash build_ffmpeg.sh "$WORK/main" "$NDK" linux-x86_64 "$MIN_API" "${DECODERS[@]}")

for abi in armeabi-v7a arm64-v8a x86 x86_64; do
  out="$WORK/build-$abi"
  "$CMAKE" -S "$WORK/main/jni" -B "$out" -G Ninja \
    -DCMAKE_MAKE_PROGRAM="$(dirname "$CMAKE")/ninja" \
    -DCMAKE_TOOLCHAIN_FILE="$NDK/build/cmake/android.toolchain.cmake" \
    -DANDROID_ABI="$abi" -DANDROID_PLATFORM="android-$MIN_API" -DCMAKE_BUILD_TYPE=Release
  "$CMAKE" --build "$out"
  mkdir -p "$ROOT/$abi"
  "$NDK/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-strip" --strip-unneeded "$out/libffmpegJNI.so" \
    -o "$ROOT/$abi/libffmpegJNI.so"
done
echo "Done: $ROOT"

# jniLibs — FFmpeg

`arm64-v8a/libffmpeg.so` is the statically linked `ffmpeg` program that yt-dlp
runs to add the sound to a video. TikTok and other sites offer some videos in
their best quality only without sound.

- Version: n7.1.1-13-g4991c1ec92, the `ffmpeg_android_aarch64_mini.tar.gz` of
  https://github.com/yearsyan/ffmpeg-android-build/releases
- Licence: LGPL 2.1 or later (see "Third-party software" in the main README)

It is a program, not a library. It is called `lib*.so` because Android only
unpacks files with such names to `nativeLibraryDir`, the one place from which
an app may run a program since Android 10. That takes
`android:extractNativeLibs="true"` in `AndroidManifest.xml` and
`useLegacyPackaging = true` in `build.gradle.kts`.

This small FFmpeg cannot read MPEG-TS, which some sites stream. Android can:
see `StreamRemuxer.kt`.

`ffprobe` is not needed: yt-dlp asks `ffmpeg` instead.

There is no FFmpeg for `x86_64`. An APK that is built for it can do everything
but add sound. The emulators from Android 11 on run the `arm64-v8a` APK as well.

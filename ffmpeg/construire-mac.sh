#!/bin/sh
# Fabrique, depuis Linux, le ffmpeg réduit livré avec FirePlace pour macOS. Il ne sert
# qu'à lire, couper et mélanger : la capture et la compression passent par macOS.
# Demande git, make et un compilateur C pour aarch64-macos, `zig cc` par exemple.
# Licence : LGPL 2.1 ou ultérieure.
set -eu
travail=${1:?usage : construire-mac.sh DOSSIER_DE_TRAVAIL}
: "${CC:?compilateur C pour aarch64-macos}" "${AR:?archiveur}"
mkdir -p "$travail"
cd "$travail"
[ -d ffmpeg ] || git clone --depth 1 -b n8.1.4 https://github.com/FFmpeg/FFmpeg ffmpeg
mkdir -p build
cd build
../ffmpeg/configure \
  --arch=arm64 --target-os=darwin --enable-cross-compile \
  --cc="$CC" --ar="$AR" --ranlib=true --nm=llvm-nm --disable-stripping \
  --disable-everything --disable-autodetect --disable-doc --disable-ffplay \
  --disable-ffprobe --disable-network --disable-debug \
  --enable-encoder=aac,rawvideo,pcm_f32le,wrapped_avframe \
  --enable-decoder=pcm_f32le,rawvideo,h264,hevc,aac \
  --enable-demuxer=pcm_f32le,mov --enable-muxer=mp4,null,rawvideo,pcm_f32le \
  --enable-protocol=pipe,file \
  --enable-bsf=aac_adtstoasc --enable-parser=h264,hevc,aac \
  --enable-filter=fps,setpts,asetpts,format,aresample,scale,null,anull,aformat,trim,atrim,asplit,pan,amix,volume,pad
make -j"$(nproc)" ffmpeg
echo "$PWD/ffmpeg"

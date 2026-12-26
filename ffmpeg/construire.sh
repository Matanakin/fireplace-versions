#!/bin/sh
# Fabrique, depuis Linux, le ffmpeg.exe réduit livré avec FirePlace pour Windows.
# Demande git, make, nasm, pkg-config et mingw-w64. Licence : LGPL 2.1 ou ultérieure.
set -eu
ici=$(cd "$(dirname "$0")" && pwd)
travail=${1:?usage : construire.sh DOSSIER_DE_TRAVAIL}
mkdir -p "$travail/inc" "$travail/build"
cd "$travail"
base=$PWD

git clone --depth 1 -b n8.1.4 https://github.com/FFmpeg/FFmpeg ffmpeg
git clone --depth 1 https://github.com/FFmpeg/nv-codec-headers nv
git clone --depth 1 --filter=blob:none --sparse https://github.com/GPUOpen-LibrariesAndSDKs/AMF amf
git -C amf sparse-checkout set amf/public/include
git clone --depth 1 --filter=blob:none --sparse https://github.com/mingw-w64/mingw-w64 mingw
git -C mingw sparse-checkout set mingw-w64-headers/include

# Conversion des couleurs quand l'écran est en HDR.
git -C ffmpeg apply "$ici/sdr_white.patch"
make -C nv PREFIX="$base/pre" install
cp -r amf/amf/public/include inc/AMF
# Les en-têtes de capture livrés par les distributions sont souvent trop anciens.
entetes=mingw/mingw-w64-headers/include
cp "$entetes"/windows.*.h "$entetes"/inspectable.h "$entetes"/dispatcherqueue.h "$entetes"/asyncinfo.h inc/

cd build
PKG_CONFIG_LIBDIR="$base/pre/lib/pkgconfig" ../ffmpeg/configure \
  --arch=x86_64 --target-os=mingw32 --cross-prefix=x86_64-w64-mingw32- \
  --cc=x86_64-w64-mingw32-gcc-posix --cxx=x86_64-w64-mingw32-g++-posix \
  --pkg-config=pkg-config --pkg-config-flags=--static \
  --extra-cflags="-I$base/inc" --extra-cxxflags="-I$base/inc" \
  --extra-ldflags="-static -static-libgcc -static-libstdc++" \
  --disable-everything --disable-autodetect --disable-doc --disable-ffplay \
  --disable-ffprobe --disable-network --disable-debug \
  --enable-w32threads --disable-pthreads \
  --enable-d3d11va --enable-ffnvcodec --enable-nvenc --enable-amf --enable-mediafoundation \
  --enable-encoder=h264_nvenc,hevc_nvenc,av1_nvenc,h264_amf,hevc_amf,av1_amf,h264_mf,hevc_mf,mpeg4,aac,wrapped_avframe,rawvideo,pcm_f32le \
  --enable-decoder=pcm_f32le,rawvideo,wrapped_avframe --enable-demuxer=pcm_f32le,mov \
  --enable-muxer=mp4,null --enable-protocol=pipe,file --enable-indev=lavfi,gdigrab \
  --enable-bsf=aac_adtstoasc,h264_metadata,hevc_metadata,av1_metadata \
  --enable-parser=h264,hevc,av1 \
  --enable-filter=gfxcapture,ddagrab,scale_d3d11,fps,setpts,asetpts,color,format,hwupload,hwdownload,aresample,scale,null,anull,aformat,trim,atrim
make -j"$(nproc)" ffmpeg.exe
x86_64-w64-mingw32-strip ffmpeg.exe
echo "$PWD/ffmpeg.exe"

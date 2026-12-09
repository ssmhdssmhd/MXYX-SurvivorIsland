#!/usr/bin/env bash
# 幸存者岛屿 MXYX 二创工程构建脚本
# 依赖：JDK 17+、curl、unzip、Android build-tools（zipalign / apksigner）
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

BASE_APK="${BASE_APK:-base.apk}"
APKTOOL_JAR="${APKTOOL_JAR:-apktool.jar}"
APKTOOL_URL="https://github.com/iBotPeaches/Apktool/releases/download/v2.9.3/apktool_2.9.3.jar"
VERSION="$(tr -d '\r\n' < VERSION)"
STAMP="$(date +%Y%m%d%H%M)"
OUT_NAME="MXYX.SurvivorIsland.${VERSION}.${STAMP}.apk"

if [ ! -f "$BASE_APK" ]; then
  echo "错误：未找到原版 APK：$BASE_APK"
  echo "请将官方包放到仓库根目录并命名为 base.apk，或设置 BASE_APK 环境变量。"
  exit 1
fi

if [ ! -f "$APKTOOL_JAR" ]; then
  echo "下载 apktool..."
  curl -L --retry 3 -o "$APKTOOL_JAR" "$APKTOOL_URL"
fi

if [ -z "${BUILD_TOOLS:-}" ]; then
  BUILD_TOOLS="$(ls -d "${ANDROID_HOME:-/usr/lib/android-sdk}"/build-tools/* 2>/dev/null | sort -V | tail -1 || true)"
fi
if [ -z "${BUILD_TOOLS:-}" ] || [ ! -x "$BUILD_TOOLS/apksigner" ]; then
  echo "错误：未找到 Android build-tools（apksigner）。请设置 BUILD_TOOLS 环境变量。"
  exit 1
fi

rm -rf work build
mkdir -p build

echo "==> 解包"
java -Xmx4g -jar "$APKTOOL_JAR" d -s -f "$BASE_APK" -o work

if [ -d overlay ]; then
  echo "==> 应用 overlay"
  (cd overlay && for f in *; do if [ -e "$f" ]; then cp -a "$f" "$ROOT/work/"; fi; done)
fi

echo "==> 重建"
java -Xmx4g -jar "$APKTOOL_JAR" b work -o build/unsigned.apk

echo "==> 对齐与签名"
"$BUILD_TOOLS/zipalign" -p -f 4 build/unsigned.apk build/aligned.apk
"$BUILD_TOOLS/apksigner" sign \
  --ks keystore/mxyx.jks \
  --ks-key-alias mxyx \
  --ks-pass pass:mxyx123456 \
  --key-pass pass:mxyx123456 \
  --v1-signing-enabled true \
  --v2-signing-enabled true \
  --v3-signing-enabled true \
  --out "build/$OUT_NAME" build/aligned.apk
"$BUILD_TOOLS/apksigner" verify --print-certs "build/$OUT_NAME"

echo "==> 完成：build/$OUT_NAME"

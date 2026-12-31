#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
SRC="$ROOT/src"
OUT="$ROOT/output"
REPO="https://github.com/immortalwrt/immortalwrt.git"
TAG="v25.12.3"
LAN_IP="192.168.11.2"

if [ ! -d "$SRC/.git" ]; then
  git clone --depth 1 --branch "$TAG" --filter=blob:none "$REPO" "$SRC"
fi
cd "$SRC"

./scripts/feeds update -a
./scripts/feeds install -a

if [ ! -d "istore-src/.git" ]; then
  git clone --depth 1 https://github.com/linkease/istore.git istore-src
fi
for p in luci-app-store luci-lib-taskd luci-lib-xterm taskd; do
  rm -rf "package/$p"
  cp -rf "istore-src/luci/$p" "package/$p"
done

cp "$ROOT/.config" .config
sed -i "s/192\.168\.1\.1/$LAN_IP/g" package/base-files/files/bin/config_generate

make defconfig
make -j"$(nproc)" download || make -j"$(nproc)" download
make -j"$(nproc)" || make -j1 V=s

mkdir -p "$OUT"
cp -f bin/targets/x86/64/*.img.gz "$OUT"/
cp -f bin/targets/x86/64/*.manifest "$OUT"/ 2>/dev/null || true
cp -f bin/targets/x86/64/config.seed "$OUT"/ 2>/dev/null || true
echo "BUILD DONE: $OUT"

#!/usr/bin/env bash
# Uso: build_wheel.sh <paquete> <version>
# Cross-compila un paquete Rust/maturin de PyPI para Termux armv7 (Android API 24, Python 3.14).
set -euxo pipefail
NAME="$1"; VER="$2"

NDK="${ANDROID_NDK_LATEST_HOME:-${ANDROID_NDK_HOME:-${ANDROID_NDK_ROOT:-}}}"
BIN="$NDK/toolchains/llvm/prebuilt/linux-x86_64/bin"
API=24
CLANG="$BIN/armv7a-linux-androideabi${API}-clang"

export CC_armv7_linux_androideabi="$CLANG"
export CXX_armv7_linux_androideabi="${CLANG}++"
export AR_armv7_linux_androideabi="$BIN/llvm-ar"
export CARGO_TARGET_ARMV7_LINUX_ANDROIDEABI_LINKER="$CLANG"
export ANDROID_API_LEVEL="$API"
export PYO3_CROSS_LIB_DIR="$TERMUX_USR/lib"
export PYO3_CROSS_PYTHON_VERSION=3.14
export PYO3_CROSS_PYTHON_IMPLEMENTATION=CPython
export RUSTFLAGS="-C link-arg=-L$TERMUX_USR/lib -C link-arg=-lpython3.14"

python3 -m pip install --user --break-system-packages maturin wheel
export PATH="$HOME/.local/bin:$PATH"

# Fuente (sdist) desde PyPI
rm -rf src && mkdir src
python3 - "$NAME" "$VER" <<'PY'
import sys, json, urllib.request, tarfile
name, ver = sys.argv[1:3]
d = json.load(urllib.request.urlopen(f"https://pypi.org/pypi/{name}/{ver}/json"))
u = [x for x in d["urls"] if x["packagetype"] == "sdist"][0]["url"]
fn = u.rsplit("/", 1)[1]
urllib.request.urlretrieve(u, fn)
tarfile.open(fn).extractall("src")
PY
cd src/*/

mkdir -p "$GITHUB_WORKSPACE/dist"
maturin build --release --target armv7-linux-androideabi \
  --interpreter "$TERMUX_USR/bin/python3.14" \
  -o "$GITHUB_WORKSPACE/dist" || \
maturin build --release --target armv7-linux-androideabi \
  -o "$GITHUB_WORKSPACE/dist"

# Asegurar la etiqueta de plataforma que acepta pip en Termux 32 bits
cd "$GITHUB_WORKSPACE/dist"
for w in *.whl; do
  case "$w" in
    *android_24_armeabi_v7a.whl) ;;
    *) python3 -m wheel tags --platform-tag android_24_armeabi_v7a --remove "$w" ;;
  esac
done
ls -la

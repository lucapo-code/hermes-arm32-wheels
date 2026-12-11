#!/usr/bin/env bash
# Baja el paquete "python" de Termux (arm) para tener headers, libpython y sysconfigdata.
set -euxo pipefail
mkdir -p termux && cd termux
curl -fsSL "https://packages.termux.dev/apt/termux-main/pool/main/p/python/${TERMUX_PYTHON_DEB}" -o python.deb
dpkg-deb -x python.deb root
USR="$PWD/root/data/data/com.termux/files/usr"
echo "TERMUX_USR=$USR" >> "$GITHUB_ENV"
ls "$USR/lib" | grep -E "libpython" || true
ls "$USR/lib/python3.14" | grep sysconfigdata || true
ls "$USR/include/python3.14" | head -3

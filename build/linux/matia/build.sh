#!/usr/bin/env bash
#---------------------------------------------------------------------------------------------
#  Copyright (c) Microsoft Corporation. All rights reserved.
#  Licensed under the MIT License. See License.txt in the project root for license information.
#---------------------------------------------------------------------------------------------

# Se ejecuta dentro del contenedor de build/linux/matia/Dockerfile (ver scripts/empaquetar-linux.sh).
# Compila los módulos nativos con el sysroot oficial (glibc 2.28) en lugar de las librerías del
# sistema, para que el paquete funcione también en distribuciones más antiguas que la de compilación.

set -eo pipefail

case "$VSCODE_ARCH" in
	x64) DEB_ARCH=amd64; RPM_ARCH=x86_64; TRIPLE=x86_64-linux-gnu; export npm_config_arch=x64; export MAX_GLIBCXX=3.4.25 ;;
	arm64) DEB_ARCH=arm64; RPM_ARCH=aarch64; TRIPLE=aarch64-linux-gnu; export npm_config_arch=arm64; export MAX_GLIBCXX=3.4.28 ;;
	armhf) DEB_ARCH=armhf; RPM_ARCH=armv7hl; TRIPLE=arm-rpi-linux-gnueabihf; export npm_config_arch=arm; export MAX_GLIBCXX=3.4.28 ;;
	*) echo "Arquitectura no soportada: $VSCODE_ARCH" >&2; exit 1 ;;
esac

export CI=1
export ELECTRON_SKIP_BINARY_DOWNLOAD=1
export PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1
export ONNXRUNTIME_NODE_INSTALL=skip
export FOUNDRY_LOCAL_SKIP_INSTALL=1

echo "=== Dependencias ($VSCODE_ARCH)"
pnpm -C build install --frozen-lockfile
source ./build/azure-pipelines/linux/setup-env.sh
pnpm run preinstall
pnpm install --frozen-lockfile

echo "=== Compilación"
node build/lib/builtInExtensions.ts
node build/npm/electronTypes.ts
# Electron se descarga de GitHub sin reintentos: un corte de red no debe obligar a repetir todo.
for attempt in 1 2 3; do
	pnpm run gulp "vscode-linux-$VSCODE_ARCH-min" && break
	if [ "$attempt" = 3 ]; then
		exit 1
	fi
	echo "Falló el empaquetado (intento $attempt), se reintenta en 30 s..."
	sleep 30
done

echo "=== Comprobación de glibc"
node build/linux/matia/checkGlibc.ts "../VSCode-linux-$VSCODE_ARCH" "$VSCODE_CLIENT_SYSROOT_DIR/$TRIPLE/$TRIPLE/bin/objdump"

echo "=== Paquetes"
export VSCODE_SYSROOT_DIR="$VSCODE_CLIENT_SYSROOT_DIR"
export STRIP="$VSCODE_SYSROOT_DIR/$TRIPLE/$TRIPLE/bin/strip"
pnpm run gulp "vscode-linux-$VSCODE_ARCH-prepare-deb"
pnpm run gulp "vscode-linux-$VSCODE_ARCH-build-deb"
pnpm run gulp "vscode-linux-$VSCODE_ARCH-prepare-rpm"
pnpm run gulp "vscode-linux-$VSCODE_ARCH-build-rpm"

mkdir -p /out
cp ".build/linux/deb/$DEB_ARCH/deb/"*.deb /out/
cp ".build/linux/rpm/$RPM_ARCH/"*.rpm /out/
tar --owner=0 --group=0 -czf "/out/VSCode-linux-$VSCODE_ARCH.tar.gz" -C .. "VSCode-linux-$VSCODE_ARCH"
ls -lh /out

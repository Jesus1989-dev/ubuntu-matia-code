#!/usr/bin/env bash
#---------------------------------------------------------------------------------------------
#  Copyright (c) Microsoft Corporation. All rights reserved.
#  Licensed under the MIT License. See License.txt in the project root for license information.
#---------------------------------------------------------------------------------------------

# Genera el .deb, el .rpm y el .tar.gz de Matia Code dentro de un contenedor de Docker.
# Uso: ./scripts/empaquetar-linux.sh [x64|arm64|armhf]
#
# Empaqueta el último commit (no los cambios sin confirmar). Variables opcionales:
#   MATIA_BUILD_DIR  carpeta de trabajo (por defecto ~/.cache/matia-code-build; unos 10 GB)
#   MATIA_OUT_DIR    carpeta de salida (por defecto .build/linux/matia/<arquitectura>)

set -euo pipefail

ARCH="${1:-x64}"
case "$ARCH" in
	x64 | arm64 | armhf) ;;
	*) echo "Uso: $0 [x64|arm64|armhf]" >&2; exit 1 ;;
esac

ROOT="$(dirname "$(dirname "$(readlink -f "$0")")")"
WORK="${MATIA_BUILD_DIR:-$HOME/.cache/matia-code-build}"
OUT="${MATIA_OUT_DIR:-$ROOT/.build/linux/matia/$ARCH}"
NODE_VERSION="$(tr -d '[:space:]' < "$ROOT/.nvmrc")"
PNPM_VERSION="$(sed -nE 's/.*"packageManager": "pnpm@([0-9.]+).*/\1/p' "$ROOT/package.json")"

if [ -n "$(git -C "$ROOT" status --porcelain)" ]; then
	echo "Aviso: hay cambios sin confirmar que no se incluirán en el paquete." >&2
fi

# Reutiliza la imagen si ya existe con la misma receta, para no depender de la red en este paso.
IMAGE_KEY="$(cat "$ROOT/build/linux/matia/Dockerfile" <(echo "$NODE_VERSION $PNPM_VERSION") | sha256sum | cut -c1-16)"
if [ "$(docker image inspect -f '{{index .Config.Labels "matia.key"}}' matia-code-build 2>/dev/null)" != "$IMAGE_KEY" ]; then
	docker build -t matia-code-build --label matia.key="$IMAGE_KEY" --build-arg NODE_VERSION="$NODE_VERSION" --build-arg PNPM_VERSION="$PNPM_VERSION" - < "$ROOT/build/linux/matia/Dockerfile"
fi

mkdir -p "$WORK/home" "$WORK/$ARCH" "$OUT"
if [ -d "$WORK/$ARCH/src/.git" ]; then
	git -C "$WORK/$ARCH/src" fetch -q "$ROOT" HEAD
	git -C "$WORK/$ARCH/src" reset -q --hard FETCH_HEAD
	rm -rf "$WORK/$ARCH/src/.build/linux"
else
	git clone -q --no-hardlinks "$ROOT" "$WORK/$ARCH/src"
fi

docker run --rm --init --user "$(id -u):$(id -g)" \
	-e HOME=/work/home -e VSCODE_ARCH="$ARCH" -e GITHUB_TOKEN \
	-v "$WORK:/work" -v "$OUT:/out" -w "/work/$ARCH/src" \
	matia-code-build ./build/linux/matia/build.sh

echo "Paquetes en $OUT"

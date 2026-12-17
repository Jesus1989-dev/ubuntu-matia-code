# Matia Code en Linux (Ubuntu / Debian)

Guía para compilar, empaquetar e instalar Matia Code en Linux. El [README](README.md) principal cubre macOS; esto es lo equivalente para Ubuntu 22.04 o superior (y derivados: Zorin, Mint, Pop!_OS…).

- [Requisitos](#requisitos)
- [Compilar](#compilar)
- [Abrir en modo desarrollo](#abrir-en-modo-desarrollo)
- [Empaquetar](#empaquetar)
- [Instalar el .deb](#instalar-el-deb)
- [Extensiones](#extensiones)
- [Problemas conocidos](#problemas-conocidos)

## Requisitos

| Herramienta | Versión | Nota |
|---|---|---|
| Node.js | 24.22.3 | La fija [`.nvmrc`](.nvmrc). El `preinstall` exige esa versión o una 24.x posterior |
| pnpm | 12.26.0 | La fija el campo `packageManager` de [`package.json`](package.json) |
| Python | 3.9 – 3.13 | **No** 3.14: `node-gyp` no lo soporta |
| build-essential | — | `g++`, `make` para compilar módulos nativos |

Además se necesitan **cabeceras de desarrollo** para los módulos nativos, aunque en runtime solo hagan falta las librerías:

```bash
sudo apt install libx11-dev libxkbfile-dev libkrb5-dev krb5-multidev libxss1 libxtst6
sudo apt install bubblewrap socat   # recomendado: sandbox de comandos de los agentes
```

### Sin permisos de administrador (sysroot local)

Si no puedes usar `sudo`, los `.deb` se pueden descargar y extraer dentro del home, y apuntar el compilador ahí:

```bash
mkdir -p ~/.local/share/matia-code/sysroot && cd ~/.local/share/matia-code
apt-get download libx11-dev libxkbfile-dev libkrb5-dev krb5-multidev comerr-dev
for d in *.deb; do dpkg-deb -x "$d" sysroot; done
```

Y exportar antes de compilar:

```bash
export SYSROOT=~/.local/share/matia-code/sysroot
export CPATH="$SYSROOT/usr/include"
export LIBRARY_PATH="$SYSROOT/usr/lib/x86_64-linux-gnu"
export PKG_CONFIG_PATH="$SYSROOT/usr/lib/x86_64-linux-gnu/pkgconfig"
export LD_LIBRARY_PATH="$SYSROOT/usr/lib/x86_64-linux-gnu"
export npm_config_python=/usr/bin/python3.12
```

`node-pty`, `@vscode/sqlite3` y `native-keymap` se compilan desde fuente (`buildFromSource: true`), así que sin estas variables `pnpm install` falla en `kerberos` (`gssapi/gssapi.h`) o en `native-keymap` (`xkbfile.pc`).

### Si GitHub está bloqueado en tu red

Este repo descarga tres cosas de `github.com`, y las tres tienen alternativa:

| Descarga | Alternativa |
|---|---|
| Binario de Electron | `export ELECTRON_MIRROR="https://registry.npmmirror.com/-/binary/electron/"` |
| `electron.d.ts` | Extraerlo del paquete `electron` de npm (verificar checksum en `build/checksums/electron.txt`) |
| Extensiones del depurador JS | Descargar los `.vsix` de [open-vsx.org](https://open-vsx.org) y descomprimir en `.build/builtInExtensions/<nombre>/` |

## Compilar

```bash
pnpm install        # compila los módulos nativos (~10-30 min la primera vez)
pnpm run compile    # ~40 s en un equipo de 8+ núcleos
```

## Abrir en modo desarrollo

```bash
./scripts/code.sh              # editor normal
./scripts/code.sh --agents     # Agents Window (sesiones de agente)
./scripts/code-cli.sh --help   # CLI: instalar extensiones, listar, etc.
```

> **Aviso:** si tienes abierta una instancia lanzada con `--agents`, las carpetas nuevas que abras se envían a esa ventana (`AgentsHandoff`), y esa ventana no carga extensiones con código. Para trabajar con extensiones usa el editor normal.

## Empaquetar

Para generar los paquetes que se reparten a otros equipos usa el script del repo. Compila dentro de un contenedor de Docker con el sysroot oficial (glibc 2.28), así que solo necesitas [Docker](https://docs.docker.com/engine/install/ubuntu/) y unos 10 GB libres:

```bash
./scripts/empaquetar-linux.sh          # x64 (PC Intel/AMD)
./scripts/empaquetar-linux.sh arm64    # ARM de 64 bits (Raspberry Pi 4/5 con sistema de 64 bits, etc.)
./scripts/empaquetar-linux.sh armhf    # ARM de 32 bits (Raspberry Pi OS de 32 bits)
```

Empaqueta el último commit y deja en `.build/linux/matia/<arquitectura>/`:

| Archivo | Para |
|---|---|
| `code-oss_<versión>_<arq>.deb` | Ubuntu, Debian, Mint, Zorin, Pop!_OS… |
| `code-oss-<versión>.el8.<arq>.rpm` | Fedora, RHEL, Rocky, AlmaLinux, openSUSE… |
| `VSCode-linux-<arq>.tar.gz` | Cualquier distribución, sin instalar |

Antes de crear los paquetes, el script comprueba que ningún binario necesita una glibc posterior a la 2.28 y se detiene si alguno la necesita.

### Compatibilidad

Funciona en distribuciones con glibc 2.28 o posterior: Ubuntu 20.04+, Debian 10+, Fedora 29+, RHEL/Rocky/AlmaLinux 8+, openSUSE Leap 15.x, Arch y derivadas. En ARM el mínimo es Ubuntu 20.04, Debian 11 o Raspberry Pi OS 11 (Bullseye). No funciona en Alpine (usa musl, no glibc) ni en PC de 32 bits.

El paquete x64 se ha probado en Ubuntu 20.04, 22.04 y 24.04, Debian 11, 12 y 13, Fedora (`.rpm`) y Arch (`.tar.gz`).

### Compilar sin Docker

`pnpm run gulp vscode-linux-x64` genera `../VSCode-linux-x64/` con las librerías de tu propio sistema. Sirve para tu equipo, pero no para repartirlo: solo funcionará en distribuciones con una glibc igual o más nueva que la tuya.

## Instalar el .deb

```bash
sudo apt install ./code-oss_<versión>_amd64.deb
```

En Fedora y derivadas, con el `.rpm`:

```bash
sudo dnf install ./code-oss-<versión>.el8.x86_64.rpm
```

### Versión portátil (.tar.gz)

```bash
tar -xzf VSCode-linux-x64.tar.gz
./VSCode-linux-x64/bin/code-oss
```

En Ubuntu 23.10 o posterior el sistema restringe el sandbox del editor y puede que no abra. En ese caso, `bin/code-oss` muestra la orden que lo arregla (una sola vez, con `sudo`):

```bash
sudo chown root:root VSCode-linux-x64/chrome-sandbox && sudo chmod 4755 VSCode-linux-x64/chrome-sandbox
```

Queda en `/usr/share/code-oss`, el comando `/usr/bin/code-oss` y la entrada **Matia Code** del menú. Convive con el Visual Studio Code oficial (paquete `code`): no comparten nombres de paquete, binarios ni archivos.

Para desinstalarlo:

```bash
sudo apt remove code-oss
```

## Extensiones

El catálogo es **Open VSX**, configurado en [`product.json`](product.json):

```json
"extensionsGallery": {
  "serviceUrl": "https://open-vsx.org/vscode/gallery",
  "resourceUrlTemplate": "https://open-vsx.org/vscode/unpkg/{publisher}/{name}/{version}/{path}"
}
```

Es necesario porque Microsoft solo licencia su Marketplace al producto oficial: sin `extensionsGallery`, Code - OSS no muestra ninguna tienda (`No extension gallery service configured`).

Extensiones que **no** están en Open VSX: Pylance, C# Dev Kit y GitHub Copilot Chat. Alternativas: `basedpyright` en lugar de Pylance, y la extensión base de C#.

### Modo restringido (workspace trust)

Por defecto, VS Code desactiva en carpetas no confiables toda extensión que no declare `capabilities.untrustedWorkspaces` (Python, Claude Code, Cline, Kilo, opencode…). En este fork el valor por defecto está desactivado en [`src/vs/workbench/contrib/workspace/browser/workspace.contribution.ts`](src/vs/workbench/contrib/workspace/browser/workspace.contribution.ts):

```ts
[WORKSPACE_TRUST_ENABLED]: {
    default: false,   // Matia: extensiones activas desde el primer arranque
```

Para revertirlo a comportamiento estándar, cambia ese `default` a `true`.

## Problemas conocidos

- **`EMFILE: too many open files`** en el *file watcher*: subir el límite de inotify
  (`sudo sysctl fs.inotify.max_user_instances=512`).
- **`bin/code-tunnel-oss` ausente**: solo afecta a *Remote Tunnels*. El resto del editor funciona.
- **Inicio de sesión con cuenta Microsoft en sistemas antiguos**: el componente nativo que lo integra con el sistema necesita glibc 2.34 (Ubuntu 22.04+, Debian 12+). En sistemas anteriores el inicio de sesión se hace a través del navegador.
- **Avisos de Mesa/GLib** (`MESA-LOADER: failed to open dri`, `Add application/vnd.portal.*`): inofensivos, dependen del controlador gráfico.

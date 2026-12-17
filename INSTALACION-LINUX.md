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

```bash
pnpm run gulp vscode-linux-x64
```

Genera `../VSCode-linux-x64/` con el binario `code-oss`. Para distribuirlo comprimido:

```bash
tar -czf VSCode-linux-x64.tar.gz VSCode-linux-x64
```

El `.deb` se construye con dos tareas del repo:

```bash
pnpm run gulp vscode-linux-x64-prepare-deb
pnpm run gulp vscode-linux-x64-build-deb
```

Dos limitaciones a tener en cuenta:

1. **`fakeroot` es necesario** para la segunda tarea. Sin él, se puede empaquetar igualmente con
   `dpkg-deb --root-owner-group -Zxz -b <árbol> <salida>`.
2. **`prepare-deb` falla si no existe `bin/code-tunnel-oss`**, porque el cálculo de dependencias analiza ese binario. Este snapshot no incluye un `Cargo.toml` en la raíz para compilarlo, así que hay que generar el `DEBIAN/control` usando la lista de referencia de [`build/linux/debian/dep-lists.ts`](build/linux/debian/dep-lists.ts).

El paquete resultante se queda en `.build/linux/deb/amd64/deb/`.

## Instalar el .deb

```bash
sudo apt install ./code-oss_<versión>_amd64.deb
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
- **Avisos de Mesa/GLib** (`MESA-LOADER: failed to open dri`, `Add application/vnd.portal.*`): inofensivos, dependen del controlador gráfico.

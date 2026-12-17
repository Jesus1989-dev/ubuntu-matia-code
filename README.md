# Matia Code

Matia Code es un editor de código basado en [Code - OSS](https://github.com/microsoft/vscode), el proyecto de código abierto de Visual Studio Code, con la identidad visual de MATIA.

<p align="center">
  <img alt="Matia Code" src="screenshots/matia/packaged.png">
</p>

## Qué cambia respecto a Code - OSS

* Nombre del producto: **Matia Code** (título de la ventana, menús, instaladores).
* Logo y marca de agua de MATIA en el área del editor y en la barra lateral.
* Bordes de las secciones del workbench en el morado de MATIA (`#6a3fd6`), en todos los temas. Se pueden sobrescribir con `workbench.colorCustomizations`.

El resto del editor (temas, extensiones, depuración, terminal, chat) funciona igual que en Code - OSS.

## Ejecutar en Ubuntu

Probado en Zorin OS (derivado de Ubuntu), en x64. Sirve también para Ubuntu 22.04 o superior, Debian y derivados.

### 1. Instalar los requisitos

Paquetes del sistema:

```bash
sudo apt update
sudo apt install git curl build-essential python3 pkg-config libx11-dev libxkbfile-dev libkrb5-dev krb5-multidev libxss1 libxtst6
```

Python debe ser de la versión 3.9 a la 3.13 (`node-gyp` no soporta la 3.14).

[Node.js](https://nodejs.org) 24.22.3 (o una versión 24 posterior), que es la que indica [`.nvmrc`](.nvmrc). Con [nvm](https://github.com/nvm-sh/nvm#installing-and-updating) ya instalado:

```bash
nvm install 24.22.3
nvm use 24.22.3
```

[pnpm](https://pnpm.io) 12.26.0, la versión que fija [`package.json`](package.json):

```bash
npm install -g pnpm@12.26.0
```

### 2. Descargar el código

```bash
git clone https://github.com/Jesus1989-dev/ubuntu-matia-code.git
cd ubuntu-matia-code
```

### 3. Instalar dependencias, compilar y abrir

```bash
pnpm install          # dependencias y módulos nativos (10-30 min la primera vez)
pnpm run compile      # compila el código fuente
./scripts/code.sh     # abre Matia Code
```

Las siguientes veces basta con `./scripts/code.sh`. Si cambias el código, ejecuta antes `pnpm run compile`. Usa siempre `pnpm`, no `npm install` ni `yarn`.

### Instalarlo como aplicación (opcional)

Para generar la aplicación empaquetada y abrirla sin el entorno de desarrollo:

```bash
pnpm run gulp vscode-linux-x64
../VSCode-linux-x64/bin/code-oss
```

Esa versión usa las librerías de tu sistema y solo sirve para tu equipo. Para crear paquetes `.deb`, `.rpm` y `.tar.gz` que funcionen en otras distribuciones (Ubuntu 20.04+, Debian 10+, Fedora, Arch…) y en ARM, usa `./scripts/empaquetar-linux.sh`; los detalles están en la sección [Empaquetar](INSTALACION-LINUX.md#empaquetar) de la guía de Linux.

### Si algo falla

| Problema | Solución |
|---|---|
| `Please use Node.js v24.22.3 or newer` | Ejecuta `nvm use 24.22.3` en esa terminal |
| Falta `gssapi/gssapi.h` o `xkbfile.pc` durante `pnpm install` | Instala los paquetes `-dev` del paso 1 |
| `EMFILE: too many open files` | `sudo sysctl fs.inotify.max_user_instances=512` |

La guía [INSTALACION-LINUX.md](INSTALACION-LINUX.md) explica también la instalación sin `sudo`, las redes que bloquean GitHub, las extensiones y los problemas conocidos.

## macOS

Los instaladores para macOS (Apple Silicon) se publican en los [Releases](https://github.com/arielquary/matia-code/releases) del proyecto original. Para compilar, instala las Xcode Command Line Tools, sigue los pasos 2 y 3 anteriores y empaqueta con:

```bash
pnpm run gulp vscode-darwin-arm64
```

La aplicación se genera en `../VSCode-darwin-arm64/Matia Code.app`.

Para más detalles sobre el desarrollo, la depuración y las pruebas, consulta la guía [How to Contribute](https://github.com/microsoft/vscode/wiki/How-to-Contribute) de Code - OSS.

## Estructura del proyecto

* `src/`: código fuente principal del editor (TypeScript)
* `src/vs/workbench/contrib/matia/`: personalizaciones de MATIA
* `extensions/`: extensiones integradas (lenguajes, temas, Git, etc.)
* `build/`: scripts de compilación y empaquetado
* `screenshots/matia/`: capturas de Matia Code

## Reportar problemas

Abre un issue en [Jesus1989-dev/ubuntu-matia-code](https://github.com/Jesus1989-dev/ubuntu-matia-code/issues). Para problemas de seguridad, consulta [SECURITY.md](SECURITY.md).

## Créditos

Matia Code se basa en [Code - OSS](https://github.com/microsoft/vscode), desarrollado por Microsoft y la comunidad. Matia Code no es un producto de Microsoft ni está afiliado a Visual Studio Code.

## Licencia

Copyright (c) Microsoft Corporation. All rights reserved.

Publicado bajo la licencia [MIT](LICENSE.txt).

# Contribuir a Matia Code

Gracias por tu interés en contribuir a Matia Code.

## Reportar problemas y sugerencias

Antes de abrir un issue, busca en los [issues abiertos](https://github.com/arielquary/matia-code/issues) por si ya existe. Si no existe, [crea uno nuevo](https://github.com/arielquary/matia-code/issues/new).

Abre un issue por cada problema o sugerencia, e incluye:

* Versión de Matia Code (menú **Matia Code > About Matia Code**)
* Sistema operativo
* Extensiones instaladas
* Pasos para reproducir el problema (1... 2... 3...)
* Qué esperabas que pasara y qué pasó en realidad
* Capturas de pantalla o vídeos, si ayudan
* Errores de la consola de desarrollo (menú **Help > Toggle Developer Tools**)

Comprueba si el problema persiste con todas las extensiones desactivadas. Si lo causa una extensión, repórtalo en el repositorio de esa extensión.

Si el problema también ocurre en Visual Studio Code o Code - OSS, probablemente venga del proyecto original; puedes reportarlo en [microsoft/vscode](https://github.com/microsoft/vscode/issues).

## Contribuir código

1. Crea una rama a partir de `main`.
2. Haz tus cambios siguiendo las convenciones del código existente (indentación con tabuladores, cadenas visibles para el usuario localizadas con `vs/nls`, cabecera de copyright en cada archivo).
3. Abre un pull request contra `main` describiendo qué cambia y por qué.

Este repositorio instala sus dependencias con [pnpm](https://pnpm.io). Ejecuta `pnpm install` en la raíz del repositorio; pnpm usa automáticamente la versión fijada en el campo `packageManager` de [package.json](package.json). No se admite instalar con npm o yarn.

Las instrucciones para compilar y ejecutar el proyecto están en el [README](README.md#compilar-desde-el-código-fuente). Para el flujo de desarrollo, la depuración y las pruebas, la guía [How to Contribute](https://github.com/microsoft/vscode/wiki/How-to-Contribute) de Code - OSS aplica también aquí.

## Gracias

Toda contribución, grande o pequeña, ayuda a mejorar el proyecto.

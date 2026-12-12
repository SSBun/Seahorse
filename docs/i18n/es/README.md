<div align="center">
  <img src="../../assets/logo.png" width="112" height="112" alt="Seahorse">
  <h1>Seahorse</h1>
  <p><strong>Una biblioteca de macOS para enlaces, imágenes y texto.</strong></p>
  <p>Guarda referencias mientras trabajas. Recupéralas con categorías, etiquetas y búsqueda.</p>
  <p>
    <a href="https://github.com/SSBun/Seahorse/releases/latest"><img src="https://img.shields.io/github/v/release/SSBun/Seahorse?style=flat-square&amp;color=178b91" alt="GitHub release"></a>
    <img src="https://img.shields.io/badge/macOS-15.2%2B-123b49?style=flat-square&amp;logo=apple" alt="macOS 15.2+">
    <img src="https://img.shields.io/badge/Apple_Silicon-arm64-123b49?style=flat-square" alt="Apple Silicon arm64">
    <a href="https://www.swift.org/"><img src="https://img.shields.io/badge/Swift-6-F05138?style=flat-square&amp;logo=swift&amp;logoColor=white" alt="Swift 6"></a>
    <a href="../../../LICENSE"><img src="https://img.shields.io/badge/license-MIT-178b91?style=flat-square" alt="Licencia MIT"></a>
    <a href="https://github.com/SSBun/Seahorse/actions/workflows/build.yml"><img src="https://img.shields.io/github/actions/workflow/status/SSBun/Seahorse/build.yml?style=flat-square&amp;label=CI%20%28release%29" alt="Estado del flujo de compilación de versiones"></a>
  </p>
  <p><a href="https://github.com/SSBun/Seahorse/releases/latest"><strong>Descargar</strong></a> · <a href="https://ssbun.github.io/Seahorse">Sitio web</a> · <a href="#quick-start">Inicio rápido</a></p>
  <p><a href="../../../README.md">English</a> · <a href="../../../README_ZH.md">简体中文</a> · <a href="../zh-TW/README.md">繁體中文</a> · <a href="../ja/README.md">日本語</a> · <a href="../ko/README.md">한국어</a> · <a href="../de/README.md">Deutsch</a> · <a href="../fr/README.md">Français</a> · <a href="README.md">Español</a> · <a href="../pt-BR/README.md">Português (Brasil)</a> · <a href="../ru/README.md">Русский</a></p>
</div>

![Una biblioteca de macOS para enlaces, imágenes y texto.](../../assets/library.png)

<sub>La biblioteca de Seahorse con vistas previas de marcadores, categorías y etiquetas. Esta captura anterior puede diferir de la interfaz y la barra de herramientas actuales.</sub>

<a id="quick-start"></a>

## Instalar y guardar el primer elemento

Requiere macOS 15.2 o posterior. El archivo de v1.17.0 es arm64 (Apple Silicon). No se ha verificado un instalador Intel.

1. Descarga el DMG de [Releases](https://github.com/SSBun/Seahorse/releases/latest), ábrelo y arrastra `Seahorse.app` a Applications.
2. Abre Seahorse. Pega una URL con ⌘V en su ventana o usa el botón +. Comprueba que el elemento aparece en la biblioteca.
3. Para guardar desde otras apps, concede primero permiso de accesibilidad en los ajustes de macOS. Después vuelve a Ajustes → Avanzado en Seahorse y comprueba que la detección de copia esté activada. Copia el mismo contenido dos veces dentro del intervalo configurado. Seahorse debe estar abierto.

Si macOS bloquea el inicio, revisa el origen y la información de la versión antes de permitirlo en Ajustes del Sistema → Privacidad y seguridad. No elimines el atributo de cuarentena como paso normal de instalación.

## Funciones

- **Recopilar**：Guarda enlaces web, imágenes locales o remotas y texto. Los metadatos pueden aportar título, favicon y vista previa del enlace.
- **Organizar**：Usa categorías, etiquetas, favoritos, Smart Collections y papelera. Explora tarjetas o una lista compacta y busca tus materiales guardados.
- **Leer y mantener**：Previsualiza Markdown y comprueba el estado de los marcadores. Una restricción de acceso o un error de red puede dejar un enlace sin confirmar; no demuestra que esté roto.
- **Usar AI cuando haga falta**：Usa un Agent, analiza marcadores de uno en uno o por lotes y genera portadas. En Ajustes → AI, conecta Codex o configura un Provider compatible con OpenAI o Claude. El análisis automático es opcional. El acceso a modelos, los servicios de red y los costes dependen de tu cuenta.
- **Conservar una copia**：Elige la ubicación, importa marcadores HTML del navegador o exporta toda la biblioteca con datos JSON e imágenes locales. Conserva la carpeta de exportación completa para restaurarla.

## Novedades del código fuente actual

La versión 1.16.0 elimina Firebase y el instalador de npm. El menú contextual de la barra de menús queda alineado a la izquierda y sin iconos. Descarga el DMG desde GitHub Releases o busca actualizaciones desde la app con Sparkle 2. Apple no ha notarizado el DMG.

- **Interfaz e idiomas**: nuevo icono, ajustes nativos compactos e insignia GitHub Star. Cambia entre inglés, chino simplificado, chino tradicional, japonés y coreano sin reiniciar.
- **Menú de herramientas**: **Tools**, en la barra principal, reúne el análisis por lotes, la comprobación de enlaces y la generación de portadas.
- **Verificación manual de sitios**: completa por tu cuenta las verificaciones o el inicio de sesión en la vista web de la app. **Use this page** permite utilizar el contenido cargado para los metadatos o el análisis AI. Algunos sitios pueden seguir denegando el acceso.
- **Exportación con búsqueda**: una exportación completa también genera un `index.html` adaptado a pantallas móviles. Busca marcadores en el navegador y filtra por categoría o favoritos. Conserva `Data` e `Images` para restaurar toda la biblioteca.
- **Agent y MCP**: el Agent integrado puede buscar y gestionar la biblioteca. Los cambios requieren confirmación. Los clientes MCP externos pueden crear, modificar y eliminar datos; proporciona el token MCP solo a clientes de confianza.
- **Notas Markdown**: lee y edita notas en la ventana de detalle de un elemento.

## Configuración y datos

En los ajustes, **Basic** contiene idioma, apariencia, almacenamiento, copias e importación/exportación. **Organization** gestiona categorías y etiquetas. **AI** contiene Provider, análisis y MCP. **Advanced** contiene detección de copia, avisos de guardado y notificaciones. **About** ofrece la comprobación de actualizaciones y el registro de cambios.

El `index.html` exportado contiene URL y notas de los marcadores. Carga los iconos desde el servicio favicon de Google, por lo que al abrirlo se pueden enviar los dominios de los sitios a Google. Revisa su contenido antes de compartirlo.

La biblioteca local usa `Data` e `Images`. Los metadatos web, las imágenes remotas y las solicitudes AI usan servicios de red. AI envía contenido relevante al Provider seleccionado; revisa su política de datos antes de activarlo.

El código fuente actual ya no incluye compatibilidad con Firebase. La biblioteca sigue usando la ubicación de almacenamiento elegida y permite exportarla y restaurarla por completo.

## Versiones y límites

La última versión de GitHub comprobada el 2026-12-12 es [**v1.17.0**](https://github.com/SSBun/Seahorse/releases/tag/v1.17.0). Consulta el [registro de cambios](../../../CHANGELOG.md). Este README trata la app de macOS; la existencia de código iOS no implica una descarga iOS publicada.

La [extensión Raycast](../../../raycast-extension/README.md) se instala por separado desde el repositorio.

Las traducciones del README no garantizan una localización completa de la app o las guías. Este cambio documental no verifica instalación, rendimiento ni fiabilidad de los servicios AI. No se presentan nuevas mediciones.

## Guías y desarrollo

[Historial](../../../CHANGELOG.md) · [Arquitectura y código](../../analysis/SUMMARY.md) · [Configurar Raycast](../../../raycast-extension/README.md) · [Informar de un problema](https://github.com/SSBun/Seahorse/issues)

Usa Xcode 26 o posterior con Swift 6.2 o posterior. El proyecto usa el modo de lenguaje Swift 6 y admite macOS 15.2 o posterior. Compila el helper con Node.js 22.22.2 y npm y abre `Seahorse.xcodeproj`. Elige el esquema Seahorse y My Mac, configura tu equipo de firma y compila. El empaquetado tiene requisitos adicionales; revisa `scripts/create-dmg.sh` antes de ejecutarlo.

```bash
cd MCPHelper
npm ci
npm run build
cd ..
open Seahorse.xcodeproj
```

Estos comandos instalan las dependencias del helper y compilan TypeScript. No instalan la app de macOS ni crean un DMG. No se ha vuelto a compilar la app para este cambio documental.

La insignia CI muestra el estado real del flujo **Build and Release**. Se ejecuta con etiquetas de versión o de forma manual; no significa que cada commit o PR haya pasado pruebas.

## Licencia y marca

Seahorse se distribuye bajo la [licencia MIT](../../../LICENSE). Se permite usar, modificar y distribuir el proyecto, incluso con fines comerciales, siempre que se conserven los avisos de derechos de autor y de permiso. Las dependencias y los materiales de terceros conservan sus propias licencias y derechos.

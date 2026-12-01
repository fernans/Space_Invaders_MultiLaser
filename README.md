# Space_Invaders_MultiLaser

A multi-touch "Space Invaders"-style arcade game built with Adobe Flash / ActionScript 3 and Adobe AIR. Enemies ("marcianos") fall from the top of the screen, must be grabbed and held with the pointer to destroy them, and the whole interaction is driven by an external blob-tracking server (`MultiBlob`) that reads a webcam and streams detected touch points to the game over a local TCP socket. The project ships several material resolutions, a video background, two looping music tracks, an XML-based gameplay configuration, and the computer-vision `MultiBlob` AIR application itself.

> **This project is shared ONLY for educational purposes. Its use, direct or derived, for professional or economic purposes is not permitted.**

> **Note:** for security reasons, some parts of the project may have been edited or removed (for example embedded local file paths and configuration values).

## Requirements / How to run

- **Editing:** Adobe Animate CC (or Flash CS5.5) for the `.fla` sources; ActionScript 3.
- **Running the game:** Adobe Flash Player projector (standalone, Windows) for the `.swf`/`.html`, or the packaged Adobe AIR build. The game expects `config.xml`, `fondo.mov`, `sonido1.mp3` and `sonido2.mp3` next to the SWF.
- **Multi-touch server:** the prebuilt `MultiBlob.app` (Adobe AIR) needs a webcam and listens on TCP `8080`. The game connects to `127.0.0.1:8080` (localhost) to receive normalized blob coordinates.
- **Typical flow:** start `MultiBlob` → it reads the camera and serves blob data on port 8080 → open/run the game (`SpaceInvaders.swf` via Flash Player, or the AIR build) → interact by grabbing enemies with the detected pointer. Press `SPACE` to start/stop a round, `ENTER` to switch the background music track.

> **Large files / multimedia assets**: files larger than 100 MB are not stored in this repository due to size. Download `Space_Invaders_MultiLaser-assets.zip` from the **Releases** tab and extract it into the repository root, preserving the folder structure (it restores `dev/Juego/SpaceInvaders.fla`, `refs/Space_Invaders/SpaceInvaders.fla`, `material512/Fondos.rar`, `material512/wetransfer-1a73c3.zip` and `material512/wetransfer-668d49.zip`). Because these two large `.fla` files are restored this way, some embedded (previously scrubbed) asset-relink paths inside them may need to be re-linked when opening them in Animate.

## Project structure

```
Space_Invaders_MultiLaser/
├── dev/
│   ├── Juego/        # 512-material game build (AS3 + FLA + SWF + .app)
│   ├── Juego256/     # 256-material game build (same scripts, lighter assets)
│   └── MultiBlob/    # computer-vision blob tracker (webcam -> TCP 8080)
├── material256/      # sprite/material source assets (256)
├── material512/      # sprite/material source assets (512), sounds, backgrounds
├── refs/             # third-party reference implementation of Space Invaders
├── docs/             # (empty in this release)
└── release/          # (empty in this release)
```

Gameplay values (`config.xml`): round time, spawn rate, enemy sizes/speeds, scoring, special enemies and shooting behaviour.

## Disclaimer

The software is provided WITHOUT ANY WARRANTY of any kind, express or implied. No liability is accepted for any errors, data loss or damages resulting from its use. Use it at your own risk, for educational purposes only.

**AI training**: the use of the content of this repository (code, assets, documentation) to train or fine-tune machine learning models or AI systems is expressly **not permitted**. All of the repository is licensed under CC-BY-NC-4.0 (see the `LICENSE` file).

Some bundled files are third-party material (for example Adobe AIR/WebKit runtime notices, the GreenSock `greensock.swc` tweening library, `as3corelib.swc`, and asset packs under `material512/`), and their original licenses/authorship are preserved.

---

# Space_Invaders_MultiLaser (Español)

Un juego arcade tipo "Space Invaders" multitoque construido con Adobe Flash / ActionScript 3 y Adobe AIR. Los enemigos ("marcianos") caen desde la parte superior y deben atraparse y mantenerse con el puntero para destruirlos; toda la interacción la controla un servidor externo de seguimiento de *blobs* (`MultiBlob`) que lee una webcam y envía los puntos táctiles detectados al juego por un socket TCP local. El proyecto incluye varias resoluciones de material, un fondo de vídeo, dos pistas de música en bucle, una configuración de juego basada en XML y la propia aplicación AIR de visión por computador `MultiBlob`.

> **Este proyecto se comparte SOLO con valor educativo. No está permitido su uso (directo o derivado) para fines profesionales o económicos.**

> **Nota:** por motivos de seguridad, es posible que algunas partes del proyecto se encuentren editadas o eliminadas (por ejemplo, rutas de archivo locales embebidas y valores de configuración).

## Requisitos / Cómo ejecutar

- **Edición:** Adobe Animate CC (o Flash CS5.5) para las fuentes `.fla`; ActionScript 3.
- **Ejecución del juego:** Adobe Flash Player projector (independiente, Windows) para el `.swf`/`.html`, o la compilación empaquetada de Adobe AIR. El juego espera `config.xml`, `fondo.mov`, `sonido1.mp3` y `sonido2.mp3` junto al SWF.
- **Servidor multitoque:** la aplicación precompilada `MultiBlob.app` (Adobe AIR) necesita una webcam y escucha en el puerto TCP `8080`. El juego se conecta a `127.0.0.1:8080` (localhost) para recibir coordenadas de blobs normalizadas.
- **Flujo típico:** iniciar `MultiBlob` → lee la cámara y sirve los datos de blobs en el puerto 8080 → abrir/ejecutar el juego (`SpaceInvaders.swf` con Flash Player, o la compilación AIR) → interactuar atrapando enemigos con el puntero detectado. Pulsa `ESPACIO` para iniciar/detener una partida y `INTRO` para cambiar la pista de música de fondo.

> **Archivos grandes / recursos multimedia**: los archivos de más de 100 MB no se incluyen en este repositorio por su tamaño. Descarga `Space_Invaders_MultiLaser-assets.zip` desde la pestaña **Releases** y extráelo en la raíz del proyecto, manteniendo la estructura de carpetas (restaura `dev/Juego/SpaceInvaders.fla`, `refs/Space_Invaders/SpaceInvaders.fla`, `material512/Fondos.rar`, `material512/wetransfer-1a73c3.zip` y `material512/wetransfer-668d49.zip`). Como esos dos archivos `.fla` grandes se restauran de este modo, es posible que algunas rutas de re-vinculación de recursos embebidas (previamente anonimizadas) dentro de ellos necesiten re-vincularse al abrirlos en Animate.

## Estructura del proyecto

```
Space_Invaders_MultiLaser/
├── dev/
│   ├── Juego/        # compilación del juego con material 512 (AS3 + FLA + SWF + .app)
│   ├── Juego256/     # compilación del juego con material 256 (mismos scripts, recursos más ligeros)
│   └── MultiBlob/    # rastreador de blobs por visión (webcam -> TCP 8080)
├── material256/      # recursos/materiales fuente (256)
├── material512/      # recursos/materiales fuente (512), sonidos, fondos
├── refs/             # implementación de referencia de terceros de Space Invaders
├── docs/             # (vacío en esta publicación)
└── release/          # (vacío en esta publicación)
```

Valores de juego (`config.xml`): tiempo de ronda, ritmo de aparición, tamaños/velocidades de enemigos, puntuación, enemigos especiales y comportamiento de disparo.

## Aviso

El software se proporciona SIN NINGÚN TIPO DE GARANTÍA, expresa o implícita. No se acepta ningún tipo de responsabilidad por errores, pérdida de datos o daños derivados de su uso. Úsalo bajo tu propia responsabilidad y solo con fines educativos.

**Entrenamiento de IA**: no se permite expresamente el uso del contenido de este repositorio (código, recursos, documentación) para entrenar o ajustar (*fine-tune*) modelos de aprendizaje automático o sistemas de IA. Todo el repositorio se publica con licencia CC-BY-NC-4.0 (ver el archivo `LICENSE`).

Algunos archivos incluidos son material de terceros (por ejemplo, avisos del runtime Adobe AIR/WebKit, la librería de animación `greensock.swc` de GreenSock, `as3corelib.swc` y paquetes de recursos en `material512/`), y se conservan sus licencias y autoría originales.

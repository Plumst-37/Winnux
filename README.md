<div align="center">

<a href="https://plumst-37.github.io/Winnux/">
  <img src="assets/winnux-hero.svg" alt="Winnux (Winnex) — Entorno de Escritorio Linux Ligero con Soporte Nativo para Apps Windows" width="100%"/>
</a>

<br/><br/>

[![Multi-Distro](https://img.shields.io/badge/Linux-Debian%20%7C%20Ubuntu%20%7C%20Arch%20%7C%20Fedora%20%7C%20openSUSE-38BDF8?style=for-the-badge&logo=linux&logoColor=white)](https://github.com/Plumst-37/Winnux)
[![Desktop](https://img.shields.io/badge/Desktop-XFCE%204.20%20%2B%20Polybar%20%2B%20Plank-6366F1?style=for-the-badge)](https://github.com/Plumst-37/Winnux)
[![Windows Apps](https://img.shields.io/badge/Windows%20Apps-Doble%20Clic%20.EXE%20%2F%20DXVK%20%2F%20VKD3D-10B981?style=for-the-badge&logo=windows&logoColor=white)](https://github.com/Plumst-37/Winnux)
[![License](https://img.shields.io/badge/License-GPLv3-0EA5E9?style=for-the-badge)](LICENSE)

<br/>

**Winnux** *(también buscado como **Winnex**)* es un entorno de escritorio **ultraligero, moderno y listo para usar** basado en **XFCE 4.20 + Polybar + Plank + GNOME Files**, diseñado para que cualquier usuario pueda **ejecutar programas y juegos `.exe` / `.msi` de Windows en Linux con doble clic**, sin usar la terminal y con detección automática de DirectX, Vulkan, GPU dedicada y dependencias.

[**🌐 Web Oficial & Guía Rápida**](https://plumst-37.github.io/Winnux/) · [**⚡ Instalar en 1 Comando**](#-instalación-en-1-línea-cualquier-linux) · [**📊 Pruebas de Rendimiento**](#pruebas-de-rendimiento) · [**🎮 Perfiles Verificados**](config/winnux-profiles.json)

</div>

<br/>

<div align="center">
  <img src="assets/winnux-features.svg" alt="Características principales de Winnux OS" width="100%"/>
</div>

---

## ⚡ Instalación en 1 Línea (Cualquier Linux)

Abre tu terminal, pega este comando y presiona **Enter**:

```bash
curl -fsSL https://raw.githubusercontent.com/Plumst-37/Winnux/main/install.sh | bash
```

Al terminar, **cierra sesión** y elige **`Winnux`** (o `XFCE`) en tu pantalla de inicio de sesión (`SDDM`, `LightDM` o `GDM`). *(El instalador respeta tu gestor de arranque y no modifica SDDM ni GRUB).*

<details>
<summary><b>📦 Instalación manual con Git</b></summary>

```bash
git clone https://github.com/Plumst-37/Winnux.git Winnux
cd Winnux
chmod +x install.sh
./install.sh
```
</details>

---

## 🏗️ Arquitectura de Winnux

```mermaid
flowchart LR
    A["Doble clic .EXE / .MSI"] --> B["winnux-win-run"]
    B --> C["winnux-compat-check\n(38+ Perfiles + Escáner PE)"]
    C --> D{"¿Anti-Cheat o\nFalta Runtime?"}
    D -- "Alerta previa" --> E["Aviso inmediato antes de instalar"]
    D -- "Listo / 1-Clic" --> F["winnux-win-register\n(Win 10/7/XP + Deps)"]
    F --> G["Wine + DXVK / VKD3D\n+ GPU Dedicada + GameMode"]
```

---

## 📊 Comparativa Rápida

| Característica | **Winnux** | Zorin OS | Bottles | Steam + Proton |
| :--- | :---: | :---: | :---: | :---: |
| **Consumo en reposo** | **~256–380 MB** | ~750 MB | Depende del DE | Depende del DE |
| **Doble clic directo `.exe` / `.msi`** | **✅ Nativo + Icono** | ⚠️ Parcial | ❌ Manual por botella | ❌ Solo vía Steam |
| **Escáner PE (DX8–12 + Anti-Cheat)** | **✅ Automático** | ❌ | ❌ | ⚠️ Solo catálogo Steam |
| **Centro de Acción QML (Wi-Fi/Brillo/BT)** | **✅ Integrado** | ✅ GNOME | ❌ | ❌ |
| **Comparador FPS DXVK vs WineD3D** | **✅ Guiado (MangoHud)** | ❌ | ❌ | ❌ |

---

## 🐧 Distribuciones Compatibles

| Familia Linux | Gestor | Estado |
| :--- | :---: | :--- |
| **Debian / Ubuntu / Linux Mint / Pop!_OS / Zorin OS** | `apt-get` | ✅ XFCE 4.20 + GNOME Files + Wine/DXVK (`i386` + `amd64`) |
| **Arch Linux / Manjaro / EndeavourOS / CachyOS** | `pacman` | ✅ XFCE 4.20 + Wine/Vulkan |
| **Fedora / Nobara / Ultramarine** | `dnf` | ✅ XFCE 4.20 + Wine/Vulkan |
| **openSUSE Tumbleweed / Leap** | `zypper` | ✅ XFCE 4.20 + Wine/Vulkan |

En Arch y sus derivadas, Winnux usa el catálogo local de `pacman`. Si está desactualizado, completa primero la actualización normal de tu distribución y vuelve a ejecutar el instalador. Arch desaconseja refrescar el catálogo por separado porque puede dejar dependencias incompatibles. [Mantenimiento del sistema en ArchWiki](https://wiki.archlinux.org/title/System_maintenance#Partial_upgrades_are_unsupported)

En una imagen oficial de Arch aislada con Multilib habilitado y los controladores Intel de 64 bits ya instalados, se ejecutó la fase de dependencias de Winnux con `pacman`. Quedaron instalados XFCE 4.20, Wine 11.23, Mesa 26.3.1 y las bibliotecas Intel de 32 bits. Un BAT con espacios en el nombre terminó con código 0 y Wine ejecutó `cmd.exe` de 32 y 64 bits. Tras añadir `vulkan-tools` al instalador, `vulkaninfo` enumeró la Intel UHD 620 real usando el controlador Mesa de Arch. Esta validación se hizo dentro de un entorno aislado sin arrancar una sesión XFCE.

---

## 🧩 Qué Incluye Winnux

- **Escritorio optimizado y elegante:** Barra inferior `polybar` al ras, dock superior translúcido `plank` (`Winnux-Glass`), tema oscuro/claro unificado, fondo aurora `1080p` con identidad **Winnux** y botón de inicio rápido con la tecla **Windows (`Super_L`)**.
- **Centro de Acción QML (`winnux-control`):** Al pulsar Wi-Fi/estado en la barra se despliega un panel nativo con **Wi-Fi, Bluetooth, Modo Avión, Luz Nocturna, Brillo, Volumen** y perfiles de energía (*Ahorro / Equilibrado / Rendimiento*).
- **Explorador de archivos GNOME Files (`nautilus`):** Experiencia limpia estilo Fedora con soporte de doble clic gráfico para `.exe`, `.msi`, `.bat` y `.lnk`.
- **Compatibilidad Windows inteligente (`winnux-compat-check` + `38+` perfiles):** Detecta DirectX 8/9/10/11/12, Unity/Unreal, dependencias VC++/.NET (instalables en 1 clic) y alerta antes de instalar si un juego usa anti-cheat de kernel incompatible.
- **Configuración y actualizaciones integradas:** Panel **Configuración Winnux** (`winnux-settings`) + indicador de actualizaciones (`winnux-updates-status` / `winnux-update`).

---

## Pruebas de rendimiento

El lanzador acepta argumentos después de la ruta del ejecutable. Por ejemplo, con Chocolate Doom y Freedoom:

```bash
bash bin/winnux-win-run --wine -- /ruta/chocolate-doom.exe -iwad 'Z:/ruta/freedoom2.wad' -window -width 1280 -height 720 -nosound -nogui -timedemo demo1
```

Añade `--dedicated` antes de `--` para comparar la GPU alternativa con la selección automática. Para evaluar estabilidad y comparar con Windows, repite en el mismo juego, versión, resolución y escena, y registra los FPS medios y los tiempos de fotograma p95 y p99. Repite también en equipos con GPU integrada, dedicada e híbrida y en aplicaciones de 32 y 64 bits.

Con `taskset -c 0,1` en el portátil de pruebas (Core i5-8250U e Intel UHD 620), la escena sintética Direct3D 11 dio estos rangos en dos pasadas por combinación. Se usaron dos CPU lógicas de núcleos distintos, el mismo prefijo y VSync desactivado. Las ocho pasadas cerraron con código 0.

| Motor y tope | FPS medios | p99 |
| --- | ---: | ---: |
| DXVK · 120 FPS | 113,6–114,3 | 8,49–8,53 ms |
| WineD3D · 120 FPS | 114,8–115,0 | 8,69–8,70 ms |
| DXVK · 45 FPS | 43,3–43,4 | 82,72–91,09 ms |
| WineD3D · 45 FPS | 43,6–43,8 | 43,89–50,63 ms |

En la misma GPU y con la misma afinidad, Chocolate Doom de 32 bits completó una demo acelerada de 1050 ticks a 960 × 720 con el límite de 120 FPS. Una pasada con DXVK dio 106,5 FPS y una con WineD3D dio 105,0 FPS. La afinidad limita los núcleos disponibles para el proceso. Estas mediciones se hicieron en un solo equipo y no cubren otras GPU ni menores cantidades de RAM.

La escena sintética Direct3D 11 también se ejecutó con dos CPU lógicas, un tope de 120 FPS y límites de memoria aplicados solo al grupo de procesos de la prueba, sin swap dentro de ese grupo. Con 512 MiB, DXVK obtuvo 113,5 FPS y un pico de 429,8 MiB. WineD3D obtuvo 114,1 FPS y un pico de 208,6 MiB. Con 256 MiB, WineD3D completó la escena a 114,6 FPS con un pico de 210,3 MiB. El sistema terminó un proceso del grupo de DXVK por falta de memoria y esa pasada no produjo un resultado. Los picos incluyen Wine y sus procesos auxiliares. El límite del grupo simula un presupuesto para esos procesos dentro de una sesión activa.

Con el mismo aislamiento, la demo de Chocolate Doom de 32 bits completó los 1050 ticks con 512 MiB. DXVK dio 105,6 FPS con un pico de 319,6 MiB y WineD3D dio 104,1 FPS con un pico de 284,7 MiB. Con 256 MiB, el sistema terminó ambos procesos por falta de memoria antes de completar la demo.

Para calcular los tiempos en milisegundos, genera un CSV por partida y proceso. Usa el archivo detallado de MangoHud con `log_interval=0` en Linux o una captura del juego con la columna `MsBetweenPresents` en PresentMon para Windows.

En PresentMon 2.x, captura con `--v1_metrics` para obtener esa columna. Si el CSV trae varias cadenas de presentación, lista las disponibles y selecciona la que corresponde al juego. [Documentación de PresentMon](https://github.com/GameTechDev/PresentMon/blob/main/README-ConsoleApplication.md#csv-columns)

```bash
python3 tools/winnux-frametimes.py --list-streams windows.csv
python3 tools/winnux-frametimes.py --process-id 2650 --swap-chain 0xAAA windows.csv
```

```bash
python3 tools/winnux-frametimes.py --compare-windows linux.csv windows.csv
```

El informe indica el cambio porcentual de FPS medios de Winnux frente a Windows y la diferencia de p99 en milisegundos. Un p99 menor indica que el 99 % de los intervalos observados quedó por debajo de un tiempo más corto. Si necesitas `--process-id` o `--swap-chain`, ambos filtros se aplican solo al CSV de Windows en este modo. Para comparar la frecuencia de los tirones, añade `--over-ms 50 --over-ms 100`. Captura cada fotograma para que el porcentaje represente toda la escena.

Para guardar el motor más rápido, abre el perfil del ejecutable y pulsa **Elegir motor por FPS…**. Selecciona dos CSV de MangoHud del mismo juego, uno con DXVK y otro con WineD3D. Usa la misma escena, resolución y ajustes en las dos capturas. Winnux guarda como perfil Juego el motor con más FPS medios. Si empatan, elige el p99 más bajo.

Cuando MangoHud ya está activo en un juego, Winnux puede tomar una muestra local de 20 segundos durante el uso normal y mostrar los FPS al volver a abrir su perfil. La muestra se guarda al cerrar el juego normalmente. Winnux no cambia el motor durante una partida. Para recomendar otro motor, la prueba guiada usa la mediana de hasta cinco comparaciones válidas del mismo ejecutable, GPU y ajustes relevantes. Una muestra de partida con un solo motor sirve para observar su rendimiento.

Puedes usar una [versión oficial de DXVK](https://github.com/doitsujin/dxvk/releases) en distribuciones que no proporcionen `dxvk-setup`. Copia las carpetas `x32` y `x64` del archivo a `~/.local/share/winnux/dxvk` o a `$XDG_DATA_HOME/winnux/dxvk` si configuraste esa variable. El panel detecta ambas arquitecturas y el lanzador prepara únicamente el prefijo dedicado a DXVK. Usa una versión compatible con tu Wine y tu controlador Vulkan.

En Debian 13 con Wine 10 e Intel UHD 620, el lanzador preparó un prefijo vacío con el archivo oficial de [DXVK 2.6.2](https://github.com/doitsujin/dxvk/releases/tag/v2.6.2) tras verificar su SHA-256. Una prueba Direct3D 8 de 32 bits validó el píxel esperado y una prueba Direct3D 11 de 64 bits presentó 913 fotogramas con el tope de 120 FPS activo. Los registros confirmaron DXVK 2.6.2 para ambas arquitecturas y ambos procesos terminaron con código 0.

Con MangoHud instalado, marca **Mostrar FPS (MangoHud)** en el perfil del juego para ver el contador al abrirlo normalmente. **Medir y elegir el motor…** abre el juego una vez con cada motor dentro del prefijo DXVK. Durante la prueba, se desactiva el limitador de DXVK para medir ambos motores en las mismas condiciones. En cada pasada, entra en la misma escena, pulsa **Mayús izquierda + F2** una sola vez, espera a que se registren 20 segundos y cierra el juego. Winnux elige y guarda el ganador cuando las dos capturas se completan. La medición guiada está disponible para ejecutables portables o instalados en el prefijo DXVK. [Atajos de MangoHud](https://github.com/flightlessmango/MangoHud#hud-configuration)

El perfil **Juego** solicita GameMode al ejecutar con Wine cuando `gamemoderun` está disponible. El registro de Winnux indica que se solicitó. En Debian 13 con un Core i5-8250U se verificó que el servicio registró el proceso Direct3D de prueba y que el gobernador pasó de `powersave` a `performance`. Tras cerrar la prueba con código 0, GameMode volvió a inactivo y el gobernador regresó a `powersave`. El cambio depende de la configuración del servicio y del equipo. Esta prueba solo verifica la activación y restauración.

En el mismo equipo se compararon los perfiles **Programa** y **Juego** con Chocolate Doom 3.1.0 para Windows x86, Freedoom, Direct3D 9 con DXVK 2.6.0, Intel UHD 620 y ventana de 1280 × 720 sin audio. Tras una pasada de calentamiento, `-timedemo demo1` completó 2664 ticks en el orden Programa, Juego, Juego, Programa. Programa obtuvo 416,3 y 427,7 FPS, y Juego obtuvo 418,1 y 427,7 FPS. Se observó GameMode activo y el gobernador `performance` en las pasadas de Juego. La diferencia promedio fue de 0,9 FPS, dentro de la variación entre pasadas. La demo acelerada mide la velocidad de ejecución y deja pendiente el efecto de GameMode sobre los tirones en partidas largas. El código 255 acompañó el informe de finalización de `-timedemo`. [Código de Chocolate Doom 3.1.0](https://github.com/chocolate-doom/chocolate-doom/blob/chocolate-doom-3.1.0/src/doom/g_game.c#L2225-L2242)

Valores p95 y p99 más altos indican que los fotogramas lentos tardaron más, aunque el promedio de FPS sea alto. Mide sin descargas en segundo plano y con la misma configuración de energía, controlador y sincronización en cada repetición.

### Comparación Direct3D 9

Para repetir la comparación de WineD3D y DXVK con esa demo, establece `SDL_RENDER_DRIVER=direct3d` y usa un prefijo de Wine dedicado a pruebas. Mide primero con WineD3D. Después prepara DXVK en ese prefijo con la herramienta de tu distribución y verifica en el registro D3D9 qué versión de DXVK y qué GPU se cargaron. Captura ambas pasadas con el mismo ajuste de MangoHud.

En **Configuración → Apps de Windows → Elegir archivo**, usa **Probar con WineD3D** para cargar las bibliotecas integradas de Wine para Direct3D 8–11 durante ese lanzamiento, incluso si el prefijo tiene DXVK. Desde el repositorio, se puede usar `--wined3d` en lugar de `--wine`.

Si Wine devuelve un error al iniciar un ejecutable o acceso directo antes de que Winnux detecte una ventana, el diálogo de diagnóstico también ofrece **Probar con WineD3D**. El cambio de motor se aplica a ese intento y queda registrado junto al código de salida. WineD3D con OpenGL puede servir en equipos donde DXVK falla por falta de soporte Vulkan.

Para recordar la elección en los siguientes lanzamientos, abre el perfil del ejecutable o acceso directo desde **Configuración → Apps de Windows → Elegir archivo**, selecciona **Motor gráfico → WineD3D (OpenGL)** y pulsa **Guardar e Iniciar**. El perfil se guarda por ruta del archivo. Vuelve a elegir **Predeterminado** para usar el motor habitual.

En el mismo perfil puedes guardar **Procesador gráfico → GPU dedicada si está disponible**. Winnux solicita la GPU secundaria a `switcheroo-control` o usa NVIDIA PRIME si corresponde. Si no detecta una alternativa, deja que el sistema elija la GPU. **Automático** devuelve esa aplicación a la selección habitual. En el portátil de pruebas con Intel UHD 620 y NVIDIA MX130, WineD3D pasó del adaptador Intel al NVIDIA tras guardar la preferencia. DXVK ya eligió la NVIDIA en las dos pasadas. Los dos motores validaron el píxel esperado y salieron con código 0.

En **Configuración → Apps de Windows → Comprobar Vulkan** puedes consultar los adaptadores que ve Linux, su controlador y la versión de Vulkan. El diagnóstico distingue el renderizado por software, como llvmpipe, de una GPU integrada o dedicada. Detectar un adaptador confirma que Vulkan puede enumerarlo. La carga de DXVK o vkd3d y la compatibilidad con un juego se comprueban por separado en el registro de ejecución.

En el perfil de un juego, activa **Desactivar VSync (OpenGL y DXVK)** para probar la presentación sin sincronización vertical en esa aplicación. Puede aparecer desgarro de imagen. Desmarca la opción para volver a los ajustes habituales. En la prueba Direct3D 11 con DXVK 2.6.0 e Intel UHD 620, la opción cambió el modo de presentación de FIFO a inmediato y volvió a FIFO al desmarcarla. [Opciones de DXVK](https://github.com/doitsujin/dxvk/blob/v2.6/dxvk.conf)

En Debian x86-64 con `dxvk-setup` y los paquetes DXVK de 32 y 64 bits aparece **DXVK (Vulkan, prefijo separado)**. La primera ejecución prepara un entorno Wine adicional para Direct3D 8–11, si los módulos correspondientes están disponibles. Selecciona esta opción para el instalador si quieres que el programa quede en el entorno DXVK. Winnux reconoce los ejecutables y accesos directos que abras desde la unidad C: de ese prefijo. Si eliges WineD3D para uno de ellos, el programa sigue usando sus archivos y configuraciones del mismo prefijo. Las aplicaciones ya instaladas en el prefijo habitual conservan allí sus archivos. La carga efectiva de DXVK depende del soporte Vulkan del controlador. En Debian 13, un prefijo limpio creado desde esta opción cargó DXVK 2.6.0 en la Intel UHD 620 y completó la prueba Direct3D 11 de 64 bits con código 0.

Chocolate Doom de 32 bits también completó dos pasadas de `-timedemo demo1` con DXVK 2.6.0 en ese tipo de prefijo. La primera preparó el entorno y la segunda lo reutilizó. El instalador de DXVK en Debian 13 genera enlaces a dos bibliotecas Direct3D 10 que el paquete no trae. Winnux recupera los módulos de Wine desde la copia que deja el instalador. La traza de Wine confirmó que `d3d10.dll` y `d3d10_1.dll` de 32 bits se cargan junto a `d3d10core.dll` de DXVK. La prueba de Direct3D 10 verificó la carga de módulos.

Si se interrumpe la preparación después de respaldar una biblioteca de Wine y antes de crear su enlace DXVK, Winnux puede recuperar el enlace en el siguiente intento. En un prefijo temporal se reprodujo ese estado para Direct3D 9 de 32 bits y Direct3D 11 de 64 bits, y se iniciaron dos preparaciones simultáneas. Se recuperaron ambos enlaces una sola vez, los respaldos conservaron su contenido y la prueba de dibujo Direct3D 11 terminó con código 0.

Resultados con Wine 10.0 y DXVK 2.6.0. Se solicitó una ventana de 1280 × 720. El motor ajustó la relación de aspecto y el registro DXVK mostró un búfer de 960 × 720 durante la demo. Cada fila corresponde a una captura de unos siete segundos del mismo juego ligero.

| GPU | Motor | FPS medios | p99 | Fotograma más lento |
| --- | --- | ---: | ---: | ---: |
| NVIDIA MX130 | WineD3D | 178 | 28,8 ms | 67,3 ms |
| NVIDIA MX130 | DXVK | 286 | 22,3 ms | 63,4 ms |
| Intel UHD 620 | WineD3D | 303 | 28,3 ms | 40,6 ms |
| Intel UHD 620 | DXVK | 367 | 6,3 ms | 127,1 ms |

Repite antes de elegir un motor para otro título. En la Intel, la mejora en FPS y p99 coincidió con una pausa puntual más larga.


### Compatibilidad gráfica de 32 bits

Con Chocolate Doom 3.1.0 para Windows x86, Wine 10.0 y la misma escena a 720p, DXVK 2.6.0 completó la demo tanto en la Intel UHD 620 como en la NVIDIA MX130. En la Intel, el p99 de la captura bajó de 28,0 ms con WineD3D a 5,7 ms con DXVK. Los FPS de la demo completa fueron 361 y 353, respectivamente. La captura parcial sirve para observar los tirones en ese tramo y la demo completa mide el rendimiento promedio del recorrido.

El diálogo de compatibilidad lee el encabezado PE para distinguir ejecutables x86, x86-64 y ARM. Identificar la arquitectura del archivo no comprueba que el equipo pueda ejecutarlo.

### Reproducción con audio

Chocolate Doom de 32 bits también completó la demo acelerada de 1050 ticks con SDL en OpenGL y el perfil **Wine del sistema** en la Intel UHD 620. Con el contador oculto, MangoHud recibió los topes de 110 y 45 FPS. El juego midió 96,7 y 42,6 FPS, respectivamente. La traza de Wine confirmó la carga de `OPENGL32.DLL`.

La demo de Chocolate Doom 3.1.0 para Windows x86 con Freedoom, Wine 10.0 y DXVK 2.6.0 terminó con código 0 en la Intel UHD 620. En la reproducción a velocidad normal, PipeWire mostró una salida estéreo activa de 44,1 kHz. Una captura de unos 60 segundos registró 35,0 FPS de media, 34,2 ms en p99 y 62,9 ms en el fotograma más lento. Son resultados de una demo y una configuración concreta.

### Instaladores MSI

También se verificó un MSI de prueba que instala un archivo de texto. Winnux lo abrió desde una ruta con espacios, Wine instaló el archivo y su contenido coincidió con el original. La desinstalación se comprobó en un prefijo temporal. Si un MSI admite opciones de instalación, puedes pasarlas después de su ruta al usar el lanzador desde la terminal.

En Debian 13 se repitió la instalación tras seleccionar **DXVK (Vulkan, prefijo separado)** para el MSI. El archivo apareció dentro de la unidad C: del prefijo DXVK y coincidió con el original. Wine desinstaló el MSI y retiró el archivo. **Elegir archivo** muestra accesos a los prefijos Wine y DXVK que ya existen. Sus programas instalados están dentro de `drive_c`.

El lanzador también acepta argumentos después de la ruta de un `.bat` o `.cmd` al ejecutarlo con Wine. En Debian 13 se comprobaron rutas con espacios, argumentos vacíos y valores con `&`, `%` y `!`. Winnux conserva el código de salida del script y registra un error si se le pasa un argumento con comillas dobles o saltos de línea.

Al abrir un `.lnk`, el diagnóstico registra el resultado de Wine Start al abrir el acceso directo. En Wine 10.0, añadir `/wait` devolvió 4 tanto para un destino que salió con código 0 como para otro que salió con código 37. Para comprobar el código del programa, abre el ejecutable directamente.

### Prueba de 7-Zip para Windows

En Debian 13 con Wine 10.0 se instalaron y desinstalaron los MSI oficiales de 7-Zip 26.06 para x86 y x64. Se comprobó la arquitectura de cada `7z.exe`. Ambos crearon, validaron y extrajeron un archivo `.7z` con espacios, acentos y caracteres japoneses en sus rutas. Los archivos extraídos coincidieron byte a byte con los originales y el 7-Zip nativo de Linux también validó los archivos comprimidos. Se abrió y cerró además la ventana de `7zFM.exe` x64 con código 0. [Descarga oficial de 7-Zip](https://www.7-zip.org/download.html)

Se verificó además que el 7-Zip x64 instalado en la unidad C: de Wine vuelve a abrir en ese prefijo desde un enlace simbólico. El lanzador detectó la ruta real y eligió Wine sin requerir una opción adicional, con Vessel disponible como alternativa simulada.

### Prueba de Notepad++ para Windows

Las ediciones portables x86 y x64 de Notepad++ 8.9.9.1 se abrieron desde el lanzador de Winnux con Wine 10.0 en Debian 13. En cada edición se abrió un documento UTF-8 con nombre y contenido Unicode, se añadió texto desde la interfaz y se guardó con Ctrl+S. La comparación byte a byte confirmó que se conservó el texto original y se guardó el añadido. Las dos ventanas se cerraron con código 0. La prueba se hizo sin complementos ni restauración de sesión. [Versión oficial de Notepad++](https://github.com/notepad-plus-plus/notepad-plus-plus/releases/tag/v8.9.9.1)

### SuperTuxKart para Windows

Se probó SuperTuxKart 1.5 x64 con Wine 10.0 y el perfil Juego en Debian 13. La carrera automatizada de Lighthouse usó seis karts, 60 segundos de simulación, resolución de 960 × 540, OpenGL y audio desactivado. La primera pasada con MangoHud y VSync activo se quedó cerca de 1 FPS durante la cuenta regresiva y agotó el tiempo. Al desactivar VSync, el juego completó la carrera y cerró con código 0 en dos pasadas, una sin MangoHud y otra con él. Las pasadas se hicieron en ese orden y comparten datos de juego generados durante la primera, por lo que la prueba identifica una configuración que funcionó y deja abierta la causa exacta del fallo inicial. [Versión oficial de SuperTuxKart](https://github.com/supertuxkart/stk-code/releases/tag/1.5)

En la pasada con MangoHud y VSync desactivado se capturaron 2778 fotogramas durante 38 segundos en la Intel UHD 620. La media fue de 73,1 FPS y el p99 de 19,9 ms. Hubo dos fotogramas de más de 50 ms, incluido un pico de 824,4 ms. La prueba aún carece de una medición equivalente en Windows.

Para aplicaciones en carpetas de solo lectura, Winnux puede dirigir la caché de estado de DXVK a una carpeta escribible del usuario. En una prueba Direct3D 11 con DXVK 2.6.0, se desactivaron las bibliotecas de canalización gráfica para verificar esa ruta. DXVK creó la caché al iniciar desde una carpeta de solo lectura y leyó una entrada válida al repetir la ejecución.

### Prueba de Direct3D 8

Compila el ejecutable Windows de 32 bits con MinGW-w64 y guárdale el perfil DXVK en Winnux.

```bash
i686-w64-mingw32-gcc -O2 tools/winnux-d3d8-smoke.c -o winnux-d3d8-smoke.exe -ld3d8
```

El ejecutable crea un dispositivo, limpia el búfer, lee un píxel y presenta un fotograma. En Debian 13 con una Intel UHD 620, la prueba devolvió el color esperado y código 0 con DXVK 2.6.0 y con WineD3D. La traza confirmó que Wine cargó la biblioteca nativa de DXVK en el primer caso y su módulo integrado en el segundo. [Dependencias Direct3D 8 de DXVK](https://github.com/doitsujin/dxvk/blob/v2.6/README.md#dll-dependencies)

### Prueba de Direct3D 10 y 10.1

```bash
i686-w64-mingw32-gcc -O2 tools/winnux-d3d10-smoke.c -o winnux-d3d10-smoke.exe -ld3d10 -ldxguid
i686-w64-mingw32-gcc -O2 -DTEST_D3D10_1 tools/winnux-d3d10-smoke.c -o winnux-d3d10_1-smoke.exe -ldxguid
```

Los dos ejecutables de 32 bits crearon un dispositivo, limpiaron el búfer, leyeron el píxel verde esperado y presentaron un fotograma. Las cuatro combinaciones de Direct3D 10 y 10.1 con DXVK 2.6.0 y WineD3D terminaron con código 0 en Debian 13 con la Intel UHD 620. La traza confirmó el uso de los módulos de Wine `d3d10.dll` y `d3d10_1.dll` junto a `d3d10core.dll` nativo de DXVK en las pasadas Vulkan. La prueba valida la presentación de un fotograma y la lectura de su contenido.

### Prueba de Direct3D 12

En el perfil de un programa que usa Direct3D 12, selecciona **Direct3D 12 de Wine (Vulkan)** para cargar vkd3d y DXGI de Wine. Esto también funciona para ejecutables instalados dentro de la unidad C: del prefijo DXVK. [vkd3d en WineHQ](https://www.winehq.org/news/2020092201)

```bash
x86_64-w64-mingw32-gcc -O2 tools/winnux-d3d12-smoke.c -o winnux-d3d12-smoke.exe -ld3d12 -ldxgi -ldxguid
```

La prueba de 64 bits crea un dispositivo, envía una copia de búfer a la cola de Direct3D 12 y valida los datos recibidos. Con Wine 10.0 y vkd3d 1.2 en Debian 13 se completó forzando por separado los controladores Vulkan Intel UHD 620 y NVIDIA MX130 para la prueba. Con el DXGI de DXVK 2.6.0, la creación del dispositivo falló con `E_NOINTERFACE`. El perfil **Direct3D 12 de Wine (Vulkan)** volvió a completar la copia desde el mismo prefijo usando el DXGI de Wine. Esta prueba comprueba la ejecución de comandos, y quedan pendientes los sombreadores, la presentación y los FPS en juegos Direct3D 12.

### Prueba de presentación Direct3D 11

Con MinGW-w64 puedes compilar el siguiente ejecutable y usar el mismo archivo en Windows y en Wine:

```bash
x86_64-w64-mingw32-gcc -O2 tools/winnux-d3d11-smoke.c -o winnux-d3d11-smoke.exe -ld3d11 -ldxguid -ld3dcompiler
bash bin/winnux-win-run --wine -- ./winnux-d3d11-smoke.exe
```

El programa solicita un dispositivo Direct3D 11.0 y crea un búfer de 1280 × 720. Compila un sombreador de vértices y otro de píxeles, dibuja un triángulo y lee el píxel central para comprobar el resultado. Después presenta cuadros durante ocho segundos y registra el adaptador y el tiempo entre llamadas a Present completadas. Es una prueba gráfica sintética, sin la carga de texturas, escenas y lógica de un juego. En la Intel UHD 620, ambos motores cerraron con código 0 desde el lanzador de captura. El analizador rechazó ambos registros porque la escena termina antes de completar los 20 segundos exigidos para elegir un ganador.

En una prueba de recuperación se ocultaron los controladores Vulkan solo a los procesos de prueba. `vulkaninfo` devolvió `ERROR_INCOMPATIBLE_DRIVER` y DXVK 2.6.0 terminó con código 1 al crear el dispositivo Direct3D 11. En el mismo prefijo, el lanzador con `--wined3d` validó el píxel del triángulo, presentó 8347 fotogramas y terminó con código 0. El renderer OpenGL del equipo era Mesa sobre Intel UHD 620. Wine informó una HD Graphics 4000 como adaptador de Direct3D. La prueba reproduce la ausencia de Vulkan con OpenGL acelerado en ese equipo. Queda por validar el comportamiento en hardware antiguo con otras capacidades OpenGL.

Al compilar la escena con `-DWINNUX_TEST_SECONDS=25`, el panel completó la comparación de dos capturas de 20 segundos en la Intel UHD 620. El ensayo inició MangoHud automáticamente para evitar depender del atajo. Ambas pasadas terminaron con código 0. WineD3D obtuvo 514,0 FPS frente a 432,8 FPS de DXVK en esta escena sintética. El panel guardó WineD3D en el mismo prefijo y conservó el tope de 45 FPS del perfil temporal.

Al repetir la prueba desde el panel con **Mayús izquierda + F2**, ambos motores generaron capturas completas y cerraron con código 0. WineD3D obtuvo 539,0 FPS frente a 432,2 FPS de DXVK. El panel volvió a guardar WineD3D en el prefijo compartido del perfil temporal.

Con Vulkan oculto solo al proceso de prueba, el panel instalado detectó Direct3D 11 y seleccionó WineD3D al marcar **Juego**. **Guardar e Iniciar** persistió ese motor y activó el tope predeterminado de 110 FPS mediante MangoHud. En la Intel UHD 620, la escena presentó 839 cuadros, promedió 104,8 FPS y cerró con código 0. El p99 fue de 20,61 ms y el intervalo más largo de 145,75 ms.

### Escena 3D Direct3D 11

La edición Windows de [UNIGINE Heaven 4.0 Basic](https://benchmark.unigine.com/heaven) cargó su escena 3D en Wine 10.0 con DXVK 2.6.0, tanto en la Intel UHD 620 como en la NVIDIA MX130. WineD3D también cargó la escena en el perfil NVIDIA. Las tres ventanas se cerraron con código 0. La configuración usó Direct3D 11, ventana de 1280 × 720, calidad baja, sin teselación y sin antialiasing. Para comparar, se usó el tramo común entre 19 y 32 segundos después de cargar la escena, alineado con el registro de Heaven.

| GPU y motor | Resolución | FPS medios | p99 | Fotograma más lento |
| --- | --- | ---: | ---: | ---: |
| NVIDIA MX130 · WineD3D | 1280 × 720 | 44,1 | 49,4 ms | 76,6 ms |
| NVIDIA MX130 · DXVK | 1280 × 720 | 87,3 | 19,0 ms | 46,9 ms |
| Intel UHD 620 · DXVK | 1280 × 720 | 34,3 | 86,1 ms | 112,7 ms |
| Intel UHD 620 · DXVK | 960 × 540 | 50,2 | 39,9 ms | 50,2 ms |

Una pasada adicional en la MX130 con DXVK registró 80,9 FPS de media en 20 segundos, con un máximo de 132,7 ms. Los intervalos cortos pueden dejar fuera tirones aislados. El benchmark completo y la comparación con Windows quedan pendientes.

En Debian 13 x86-64, el ejecutable PE32 de Heaven cargó `libvulkan.so.1` y `libvulkan_intel.so` desde `/usr/lib/i386-linux-gnu`, verificado en los mapas de memoria del proceso. Con la Intel UHD 620 a 960 × 540 se completó una captura de 60 segundos con 2777 muestras, 46,3 FPS de media, p95 de 30,6 ms, p99 de 40,6 ms y un máximo de 201,1 ms. Hubo 15 muestras por encima de 50 ms y ocho por encima de 100 ms. Seis de estas últimas se concentraron entre los segundos 53,47 y 54,31 de la captura. MangoHud dejó en cero las lecturas de carga y frecuencia de la GPU, por lo que esta pasada no identifica la causa de los tirones. Después de guardar el CSV, el proceso alcanzó el límite de 135 segundos y quedó sin verificar el cierre limpio.

En la Intel UHD 620 a 960 × 540 se comparó el comportamiento predeterminado de DXVK (`dxgi.maxFrameRate = 0`) con un límite de 45 FPS, con VSync desactivado y en el mismo tramo de 13 segundos de Heaven.

| Límite de FPS | FPS medios | p95 | p99 | Fotograma más lento |
| --- | ---: | ---: | ---: | ---: |
| Predeterminado | 50,6 | 28,3 ms | 36,0 ms | 51,5 ms |
| 45 FPS | 44,5 | 30,2 ms | 35,1 ms | 48,1 ms |

En esta pasada, el límite de 45 redujo 6,1 FPS de media, empeoró el p95 y mejoró el p99 en 0,9 ms. La prueba se hizo una vez por ajuste y mide tiempos de fotograma.

Winnux usa **110 FPS** como tope predeterminado para las aplicaciones marcadas como **Juego** con DXVK, WineD3D, Direct3D 12 de Wine o Wine del sistema. Los perfiles de WineD3D, Direct3D 12 y Wine del sistema solicitan el tope mediante MangoHud, incluso con el contador oculto. El diálogo de compatibilidad permite escoger otro tope para cada juego. En una prueba anterior con un tope de 120 FPS, Chocolate Doom de 32 bits completó la demo acelerada a 114,4 FPS con Direct3D 9 y DXVK 2.6.0. La escena de Direct3D 11 en la Intel UHD 620 midió 115,3 FPS con WineD3D y un tope de 120 FPS, y 43,9 FPS con un tope de 45 FPS. Ambos lanzamientos cerraron con código 0.

En una repetición de Freedoom con Chocolate Doom de 32 bits, Direct3D 9 e Intel UHD 620, la captura automática de 20 segundos midió **35,1 FPS** con DXVK y **34,9 FPS** con WineD3D. El p99 fue de **31,2 ms** y **59,7 ms**, respectivamente. Ambos procesos llegaron al límite de tiempo después de guardar las capturas. Al importar esos registros, el panel eligió y guardó DXVK en un perfil temporal. Para repetir la captura en una demo reproducible, el lanzador admite `--capture-fps-auto MOTOR DIRECTORIO -- EJECUTABLE`.

También se probó la asociación gráfica `.exe` generada por el instalador en un perfil temporal. La prueba Direct3D 11 con DXVK abrió desde esa asociación, recibió el tope de 120 FPS y cerró con código 0. Promedió 115,8 FPS con un p99 de 8,46 ms en la Intel UHD 620.

Con la misma Intel UHD 620 a 960 × 540 se repitió la escena con los perfiles Programa, Juego y Programa, en ese orden. Las tres pasadas cargaron DXVK 2.6.0 y cerraron con código 0. En Juego se observó GameMode activo y el gobernador `performance`; en las otras dos, GameMode inactivo y `powersave`. Estas cifras corresponden al tramo común de 19 a 32 segundos después de cargar la escena.

| Perfil | FPS medios | p99 | Fotogramas por encima de 50 ms |
| --- | ---: | ---: | ---: |
| Programa, primera pasada | 52,5 | 74,0 ms | 21 de 681 |
| Juego | 56,6 | 28,4 ms | 0 de 734 |
| Programa, segunda pasada | 47,5 | 65,7 ms | 44 de 616 |

La captura completa de 24 segundos de Juego sí incluyó tres fotogramas por encima de 50 ms y un máximo de 145,7 ms. El resultado corresponde a una sola pasada de Juego en esta escena. El perfil también cambia cómo se aplica la prioridad de E/S, por lo que la prueba compara los perfiles de Winnux completos.


## ⌨️ Atajos de Teclado

| Atajo | Acción |
| :--- | :--- |
| `Win + D` | Mostrar u ocultar escritorio |
| `Win + E` | Abrir gestor de archivos (**Thunar**) |
| `Win + R` / `Win + Espacio` | Abrir buscador de aplicaciones (**Whisker Menu**) |
| `Win + I` | Abrir **Configuración** |
| `Ctrl + Shift + Esc` | Administrador de tareas |
| `Win + Flechas` | Acoplar, maximizar o minimizar ventanas |
| `Win + L` | Bloquear pantalla |
| `Print` / `Win + Shift + S` | Captura completa / de área |
| `Alt + F4` | Cerrar ventana |

---

## 🗑️ Desinstalación

```bash
./uninstall.sh
```

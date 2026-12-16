# CHAOS;CHILD en castellano

**Traducción no oficial para la versión de Steam en Windows.** Requiere una copia legítima del juego. La versión `v1.0.1` incluye guiones, elementos de la interfaz, gráficos y subtítulos de determinados vídeos. La traducción se instala sobre Committee of Zero 2.2.0 y conserva sus mejoras.

## Descargar e instalar

1. Instala **Committee of Zero 2.2.0 para Steam** desde su [página oficial](https://sonome.dareno.me/projects/chaoschild-steam.html).
2. Descarga `CHAOS-CHILD-ES-v1.0.1-Windows.zip` desde [la publicación `v1.0.1`](https://github.com/rubocopter/chaos-child-steam-es/releases/tag/v1.0.1) y extrae el ZIP completo.
3. Cierra el juego y su lanzador. Abre `Instalar.cmd`.
4. Comprueba la carpeta detectada o pulsa **Examinar…** y selecciona la que contiene `Game.exe`.
5. Pulsa **Instalar**. Cuando termine, inicia CHAOS;CHILD desde Steam.

El instalador comprueba los archivos de CoZ mediante SHA-256. Si informa de una incompatibilidad, comprueba que seleccionaste la instalación de Steam con CoZ 2.2.0. Si Windows deniega el acceso, abre el lanzador como administrador con el mismo usuario de Windows.

## Desinstalar o actualizar

- Para volver a CoZ 2.2.0, cierra el juego, abre `Desinstalar.cmd` y selecciona la carpeta del juego. El instalador restaura los 14 archivos gestionados y conserva las partidas guardadas.
- Para actualizar, extrae el ZIP nuevo y ejecuta su `Instalar.cmd`. Los respaldos se guardan por instalación en `%LOCALAPPDATA%\Onitaku\CCSteamES\Instalador`. Usa el mismo usuario de Windows para actualizar o desinstalar.

## Código y créditos

El código fuente del instalador y sus pruebas están en `installer/` y `tests/`. El generador del paquete y los datos de trabajo permanecen en el proyecto privado. El ZIP de GitHub Releases contiene las diferencias VCDIFF que se aplican sobre la instalación local de CoZ.

Proyecto de **Onitaku (rubocopter)**, con asistencia de Codex en la traducción, las herramientas y el instalador. Gracias a **Committee of Zero** por el parche base y sus mejoras. El instalador usa Xdelta y los glifos españoles añadidos se generaron a partir de Noto Sans CJK JP. Consulta [derechos, créditos y reutilización](DERECHOS_Y_REUTILIZACION.md). Proyecto independiente, no afiliado ni respaldado por MAGES., Spike Chunsoft o Committee of Zero.

Para ejecutar las pruebas del instalador, pasa la ruta de `installer/xdelta3.exe` del ZIP extraído a `tests/Test-Instalador.ps1` mediante `-Xdelta`. Las pruebas usan archivos sintéticos en una carpeta temporal.

# 🐇 Conejo Blanco CLI & Terminal Agent (v2.8.10)

```text
Conejo_blanco;
by Traker
```

![Versión](https://img.shields.io/badge/Versión-v2.8.10-brightgreen.svg)
![Plataformas](https://img.shields.io/badge/Plataformas-Linux%20%7C%20macOS%20%7C%20Windows%20%7C%20Android-blueviolet.svg)
![Python](https://img.shields.io/badge/Python-3.8+-blue.svg?logo=python&logoColor=white)
![Motor](https://img.shields.io/badge/Motor-Ollama%20Local-black.svg)
![Modelos](https://img.shields.io/badge/Modelos-Gemma%202%20%7C%20Qwen2.5--Coder-orange.svg)

**Conejo Blanco** es un cliente y **agente autónomo de línea de comandos (CLI)** 100% local para interactuar con modelos de inteligencia artificial mediante **Ollama**. Incluye notificaciones sonoras interactivas de 3 tonos en el chat de texto, memoria de tareas de sesión, ejecución asíncrona no bloqueante, temporizador countdown de 5 minutos, historial de auditoría de terminal, guardián de seguridad para comandos peligrosos y auto-actualización por sistema operativo.

---

## Capturas de pantalla

### Debian
![Captura Debian](screenshot_deb.png)

### ElementaryOS
![Captura ElementaryOS](screenshot_ele.png)

### Termux Android
![Captura Termux Android](screenshot_ter.png)

### Windows 11
![Captura Windows 11](screenshot_win.png)

---

## ✨ Novedades Principales (v2.8.10)

* **🔔 Notificaciones Sonoras Interactivas de 3 Tonos en Modo Texto:**
  1. **Tono de envío (`Do5 -> Mi5`):** Suena cuando el usuario envía una petición o comando.
  2. **Tono de respuesta IA (`Sol5 -> Si5`):** Suena justo cuando la IA comienza a contestar.
  3. **Tono de espera (`La4 -> Do5`):** Suena al finalizar el turno cuando se inicia de nuevo la espera de respuesta del usuario.
* **🧹 Interfaz Limpia y Ligera (100% Texto):** Se eliminó por completo el chat de voz (`STT/TTS`) de todos los instaladores, menús y autocompletado.
* **🔢 Selección Numerada en `/modelos` y `/desinstalar`:** Despliega la lista numerada de modelos instalados para cambiar o eliminar cualquier modelo escribiendo únicamente su número.
* **🗂️ Memoria de Tareas de Sesión (`/tareas`):** Registra automáticamente en `~/.conejo_blanco/memoria_tareas.json` los **archivos creados/modificados**, las **dependencias instaladas** y los **pasos realizados**.
* **🔄 Ejecución Asíncrona No Bloqueante (`/procesos`):** Si un comando tarda más de 10 segundos, puedes enviarlo a segundo plano con `Ctrl+C` para seguir conversando mientras trabaja en paralelo.
* **⏳ Control de Tiempo con Countdown de 5 Minutos:** Temporizador visible (`[⏳ 05:00]` → `[⏳ 00:00]`) que detiene el árbol de procesos automáticamente si alcanza los 5 minutos.
* **🚨 Guardián de Seguridad en Modo Automático (`/auto`):** Intercepta operaciones destructivas o críticas (`rm -rf`, formateo de discos, `chmod 777`, `DROP DATABASE`, `shutdown`, `curl | sh`, etc.) y exige confirmación explícita `[s/N]`.

---

## 📂 Archivos del Repositorio

| Archivo | Sistema Operativo | Descripción |
| :--- | :--- | :--- |
| `instalar_conejo_blanco_linux.sh` | **Linux** (Debian/Ubuntu/elementary OS) | Instalador/actualizador en Bash con soporte `apt`, detección de `SUDO_USER` y lanzador global en `/usr/local/bin`. |
| `instalar_conejo_blanco_mac.sh` | **macOS** (Apple Silicon / Intel) | Instalador/actualizador mediante Homebrew (`brew`) con soporte Metal GPU y registro automático en `/opt/homebrew/bin` o `/usr/local/bin`. |
| `instalar_conejo_blanco_windows.ps1` | **Windows 10 / 11** | Instalador/actualizador en PowerShell mediante `winget` con registro automático en el `PATH` del usuario (`conejo.cmd`). |
| `instalar_conejo_blanco_android_termux.sh` | **Android** (Termux) | Instalador/actualizador nativo sin `sudo` mediante `pkg` y registro en `$PREFIX/bin`. |

---

## ⚡ Invocación Rápida

```bash
conejo
```
También admite argumentos directos como `conejo -a` (modo agente), `conejo --lite` o `conejo --fetch`.

---

## 🚀 Instalación por Sistema Operativo

### 1. 🐧 Linux (Debian, Ubuntu, Linux Mint, elementary OS)
```bash
git clone https://github.com/TrakerDev/conejo_blanco.git
cd conejo_blanco
chmod +x instalar_conejo_blanco_linux.sh
./instalar_conejo_blanco_linux.sh
```

### 2. 🍎 macOS (Apple Silicon M1/M2/M3/M4 e Intel)
```bash
git clone https://github.com/TrakerDev/conejo_blanco.git
cd conejo_blanco
chmod +x instalar_conejo_blanco_mac.sh
./instalar_conejo_blanco_mac.sh
```

### 3. 🪟 Windows 10 / 11 (PowerShell / Windows Terminal)
```powershell
git clone https://github.com/TrakerDev/conejo_blanco.git
cd conejo_blanco
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass; .\instalar_conejo_blanco_windows.ps1
```

### 4. 📱 Android (Termux)
```bash
pkg install -y git
git clone https://github.com/TrakerDev/conejo_blanco.git
cd conejo_blanco
chmod +x instalar_conejo_blanco_android_termux.sh
./instalar_conejo_blanco_android_termux.sh
```

---

## 💻 Comandos Disponibles

| Comando | Descripción |
| :--- | :--- |
| `/agente` | Enciende o apaga el **Modo Agente** (muestra un **Plan de Acción** numerado antes de ejecutar comandos). |
| `/lite` | Activa/desactiva el **Modo Ultrarrápido** (omite memoria y reglas pesadas; compatible con `/agente`). |
| `/skills` | Lista las *skills* especializadas en `~/.conejo_blanco/skills/` (`ffmpeg`, `linux_admin`, `docker`, `git` y personalizadas). |
| `/skill <nombre>` | Activa o desactiva manualmente una *skill* en la sesión actual (`/skill off` para volver a auto-detección). |
| `/crear_skill <nombre>` | Crea una nueva plantilla `.md` en `~/.conejo_blanco/skills/`. |
| `/auto` | Alterna ejecución automática para comandos seguros (los comandos peligrosos **siempre** piden autorización). |
| `/tareas` | Muestra los archivos creados, dependencias instaladas y pasos realizados en la sesión. |
| `/historial` | Muestra el registro de comandos ejecutados con su estado, duración y resumen de salida. |
| `/procesos` | Lista los procesos enviados a segundo plano con su tiempo restante y resultado. |
| `/instalar <modelo>` | Descarga e instala un modelo nuevo mediante Ollama con progreso en vivo. |
| `/desinstalar [modelo\|#]` | Muestra la tabla enumerada de modelos y pide el número del que deseas eliminar. |
| `/modelos` | Muestra la tabla enumerada de modelos instalados y permite escribir el número al que deseas cambiar. |
| `/modelo <nombre>` | Cambia el modelo activo e inicia un nuevo chat limpio conservando tu memoria persistente. |
| `/actualizar` | Verifica en GitHub si hay una nueva versión, descarga el instalador de tu SO y actualiza (`--forzar` reinstala). |
| `/memoria` | Muestra los hechos y preferencias guardadas en `memoria_usuario.json`. |
| `/recordar <dato>` | Guarda manualmente una preferencia o regla permanente. |
| `/olvidar` | Borra la memoria persistente de largo plazo. |
| `/archivo <ruta>` | Carga un archivo local al contexto de la sesión. |
| `/guardar [archivo.md]` | Exporta la conversación completa a Markdown. |
| `/temp <0.0 - 2.0>` | Ajusta la temperatura del modelo en la sesión actual. |
| `/fetch` | Muestra una ficha técnica estilo Neofetch/Fastfetch con el arte ASCII de Conejo Blanco y datos del sistema. |
| `/config` | Muestra los parámetros activos, versión y ruta de `config.json`. |
| `/limpiar` | Reinicia la conversación y memoria de tareas desde cero. |
| `/salir` | Limpia la sesión actual y cierra el programa. |

---

## 🗑️ Desinstalación Completa por Sistema Operativo

Los siguientes comandos eliminan por completo **Conejo Blanco** (`~/.conejo_blanco`, entorno virtual, modelos previos de voz si existieran, configuraciones, memoria y lanzadores globales):

### 1. 🐧 Linux (Debian, Ubuntu, Linux Mint, elementary OS)
```bash
rm -rf ~/.conejo_blanco && sudo rm -f /usr/local/bin/conejo /usr/local/bin/conejo_blanco
```
*(Opcional, si instalaste `libportaudio2` en versiones anteriores con voz)*:
```bash
sudo apt-get remove --purge -y libportaudio2 && sudo apt-get autoremove -y
```

### 2. 🍎 macOS (Apple Silicon / Intel)
```bash
rm -rf ~/.conejo_blanco && sudo rm -f /usr/local/bin/conejo /usr/local/bin/conejo_blanco /opt/homebrew/bin/conejo /opt/homebrew/bin/conejo_blanco
```
*(Opcional, si instalaste `portaudio` vía Homebrew en versiones anteriores)*:
```bash
brew uninstall portaudio
```

### 3. 🪟 Windows 10 / 11 (PowerShell)
```powershell
Remove-Item -Recurse -Force "$env:USERPROFILE\.conejo_blanco" -ErrorAction SilentlyContinue
$UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
$BinDir = Join-Path $env:USERPROFILE ".conejo_blanco\bin"
$CleanPath = ($UserPath -split ';' | Where-Object { $_ -and $_ -ne $BinDir }) -join ';'
[Environment]::SetEnvironmentVariable("Path", $CleanPath, "User")
```

### 4. 📱 Android (Termux)
```bash
rm -rf ~/.conejo_blanco $PREFIX/bin/conejo $PREFIX/bin/conejo_blanco
```

*(Nota: Si también deseas eliminar el motor **Ollama** y los modelos locales descargados, ejecuta adicionalmente `rm -rf ~/.ollama` y desinstala el paquete `ollama` de tu sistema).*

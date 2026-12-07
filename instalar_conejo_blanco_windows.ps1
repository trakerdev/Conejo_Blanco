$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$CONEJO_VERSION = "2.7.3"

$AppDir = Join-Path $env:USERPROFILE ".conejo_blanco"
$VenvDir = Join-Path $AppDir "venv"
$PythonVenv = Join-Path $VenvDir "Scripts\python.exe"
$PipVenv = Join-Path $VenvDir "Scripts\pip.exe"
$CliPyPath = Join-Path $AppDir "cli.py"
$ConfigFile = Join-Path $AppDir "config.json"

Write-Host ""
Write-Host "      ▄██▄                    ▄██▄      " -ForegroundColor Cyan
Write-Host "     ██▀▀██                  ██▀▀██     " -ForegroundColor Cyan
Write-Host "    ██     ██              ██     ██    " -ForegroundColor Cyan
Write-Host "    ██ ▄    ██            ██    ▄ ██    " -ForegroundColor Cyan
Write-Host "    ██ █    ██            ██    █ ██    " -ForegroundColor Cyan
Write-Host "    ██ ▀    ██            ██    ▀ ██     " -ForegroundColor Cyan
Write-Host "     ██    ██              ██    ██     " -ForegroundColor Cyan
Write-Host "     ██    ██              ██    ██     " -ForegroundColor Cyan
Write-Host "      ██    ██    ▄▄▄▄▄▄  ██    ██      " -ForegroundColor Cyan
Write-Host "       ██     ████████████     ██       " -ForegroundColor Cyan
Write-Host "        ██                    ██        " -ForegroundColor Cyan
Write-Host "       ██                      ██       " -ForegroundColor Cyan
Write-Host "       ██  ███            ███  ██       " -ForegroundColor Cyan
Write-Host "       ██  ███            ███  ██       " -ForegroundColor Cyan
Write-Host "      ▄██                      ██▄      " -ForegroundColor Cyan
Write-Host "  ▄▄██████▄▄    ▀▄    ▄▀    ▄▄██████▄▄  " -ForegroundColor Cyan
Write-Host "  ▀▀  ██  ▀▀█▄    ▀██▀    ▄█▀▀  ██  ▀▀  " -ForegroundColor Cyan
Write-Host "      ████████     ██     ████████      " -ForegroundColor Cyan
Write-Host "   ▄██▀    ▀██▄  ▄█▀▀█▄  ▄██▀    ▀██▄   " -ForegroundColor Cyan
Write-Host "             ▀████████████▀             " -ForegroundColor Cyan
Write-Host "                 ▀▀▀▀▀▀" -ForegroundColor Cyan
Write-Host ""

Write-Host "=== INSTALADOR / ACTUALIZADOR DE CONEJO BLANCO v$CONEJO_VERSION (WINDOWS 10 / 11) ===" -ForegroundColor Cyan
Write-Host ""

$ModoActualizacion = $false
if ((Test-Path $CliPyPath) -and (Test-Path $PythonVenv) -and (Get-Command ollama -ErrorAction SilentlyContinue)) {
    $ModoActualizacion = $true
    Write-Host "ℹ Instalación previa detectada en $AppDir. Se actualizarán los scripts manteniendo tu entorno y memoria." -ForegroundColor Green
    Write-Host ""
}

Write-Host "Selecciona el modelo de IA local predeterminado para Conejo Blanco:" -ForegroundColor Yellow
Write-Host "  1) gemma2:2b          (Ultraligero ~1.6 GB, muy rápido)" -ForegroundColor Cyan
Write-Host "  2) qwen2.5-coder:3b   (Especializado en código y agente terminal ~1.9 GB)" -ForegroundColor Cyan
$OpcionModelo = Read-Host "Elige una opción [1/2] (por defecto 1)"
if ($OpcionModelo -eq "2") {
    $ModeloElegido = "qwen2.5-coder:3b"
} else {
    $ModeloElegido = "gemma2:2b"
}
Write-Host "✔ Modelo seleccionado: $ModeloElegido" -ForegroundColor Green
Write-Host ""

if (-not $ModoActualizacion) {
    Write-Host "[Paso 1/6] Verificando instalación de Python 3 y Ollama..." -ForegroundColor Yellow
    if (-not (Get-Command python -ErrorAction SilentlyContinue)) {
        Write-Host "Instalando Python 3.12 mediante winget..."
        winget install -e --id Python.Python.3.12 --accept-package-agreements --accept-source-agreements
        $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
    }
    if (-not (Get-Command ollama -ErrorAction SilentlyContinue)) {
        Write-Host "Instalando Ollama mediante winget..."
        winget install -e --id Ollama.Ollama --accept-package-agreements --accept-source-agreements
        $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
    }
    Write-Host "✔ Dependencias base listas." -ForegroundColor Green
    Write-Host ""
} else {
    Write-Host "[Paso 1/6] Omitiendo instalación de paquetes winget (ya instalados)." -ForegroundColor Yellow
    Write-Host ""
}

if (-not (Test-Path $AppDir)) { New-Item -ItemType Directory -Path $AppDir | Out-Null }
Remove-Item -Path (Join-Path $AppDir "historial_sesiones.jsonl") -ErrorAction SilentlyContinue

Write-Host "[Paso 2/6] Verificando servicio activo de Ollama..." -ForegroundColor Yellow
if (-not (Get-Process -Name "ollama*" -ErrorAction SilentlyContinue)) {
    Start-Process -FilePath "ollama" -ArgumentList "serve" -WindowStyle Hidden
    Start-Sleep -Seconds 4
}
Write-Host "✔ Motor Ollama activo." -ForegroundColor Green
Write-Host ""

Write-Host "[Paso 3/6] Verificando / descargando el modelo ($ModeloElegido)..." -ForegroundColor Yellow
ollama pull $ModeloElegido
Write-Host "✔ Modelo $ModeloElegido listo." -ForegroundColor Green
Write-Host ""

Write-Host "[Paso 4/6] Verificando entorno virtual de Python y dependencias..." -ForegroundColor Yellow
if (-not (Test-Path $PythonVenv)) { python -m venv $VenvDir }
& $PipVenv install --quiet --upgrade pip
& $PipVenv install --quiet requests rich prompt_toolkit
Write-Host "✔ Entorno virtual listo." -ForegroundColor Green
Write-Host ""

Write-Host "[Paso 5/6] Guardando modelo seleccionado en $ConfigFile..." -ForegroundColor Yellow
& $PythonVenv -c "import json, os, sys; cfg=sys.argv[1]; mod=sys.argv[2]; d={'default_model':mod,'temperature':0.3,'system_prompt':'Eres un asistente técnico y agente de terminal directo, preciso y útil que responde en español.'}; d.update(json.load(open(cfg,'r',encoding='utf-8-sig'))) if os.path.isfile(cfg) else None; d['default_model']=mod; json.dump(d,open(cfg,'w',encoding='utf-8'),indent=2,ensure_ascii=False)" "$ConfigFile" "$ModeloElegido"
Write-Host "✔ Configuración actualizada con $ModeloElegido." -ForegroundColor Green
Write-Host ""

Write-Host "[Paso 6/6] Actualizando el código fuente del cliente y agente CLI (cli.py) y lanzador global..." -ForegroundColor Yellow
$PythonCode = @'
#!/usr/bin/env python3
import sys
import os
import re
import math
import json
import time
import signal
import shutil
import tempfile
import threading
import argparse
import subprocess
from datetime import datetime
import requests
from rich.console import Console
from rich.markdown import Markdown
from rich.panel import Panel
from rich.live import Live
from rich.text import Text
from rich.table import Table
from prompt_toolkit import PromptSession
from prompt_toolkit.styles import Style
from prompt_toolkit.history import FileHistory
from prompt_toolkit.completion import Completer, Completion, PathCompleter

if sys.platform == "win32":
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    sys.stderr.reconfigure(encoding="utf-8", errors="replace")

VERSION = "2.7.3"
GITHUB_RAW_BASE = "https://raw.githubusercontent.com/TrakerDev/conejo_blanco/main"

OLLAMA_BASE = "http://localhost:11434"
OLLAMA_CHAT_URL = f"{OLLAMA_BASE}/api/chat"
OLLAMA_TAGS_URL = f"{OLLAMA_BASE}/api/tags"
OLLAMA_PULL_URL = f"{OLLAMA_BASE}/api/pull"
OLLAMA_DELETE_URL = f"{OLLAMA_BASE}/api/delete"

APP_DIR = os.path.expanduser("~/.conejo_blanco")
HISTORY_FILE = os.path.join(APP_DIR, "historial_prompts")
CONFIG_FILE = os.path.join(APP_DIR, "config.json")
MEMORY_FILE = os.path.join(APP_DIR, "memoria_usuario.json")
SESSION_LOG_FILE = os.path.join(APP_DIR, "historial_sesiones.jsonl")
TERMINAL_LOG_FILE = os.path.join(APP_DIR, "historial_terminal.jsonl")
TASK_MEMORY_FILE = os.path.join(APP_DIR, "memoria_tareas.json")
SKILLS_DIR = os.path.join(APP_DIR, "skills")
VOICE_DIR = os.path.join(APP_DIR, "voz")
OLLAMA_LOG = os.path.join(APP_DIR, "ollama_serve.log")

PIPER_VOZ_NOMBRE = "es_MX-claude-high"
PIPER_VOZ_BASE_URL = "https://huggingface.co/rhasspy/piper-voices/resolve/main/es/es_MX/claude/high"

TIMEOUT_MAXIMO_SEGUNDOS = 300  # 5 minutos máximo (countdown 05:00 -> 00:00)

DEFAULT_CONFIG = {
    "default_model": "gemma2:2b",
    "temperature": 0.3,
    "input_device": None,
    "system_prompt": "Eres un asistente técnico y agente de terminal directo, preciso y útil que responde en español."
}

MODELOS_SUGERIDOS = {
    "gemma2:2b": "Google Gemma 2 (2B) - Ultraligero ~1.6 GB",
    "qwen2.5-coder:3b": "Qwen 2.5 Coder (3B) - Ideal para código y agente ~1.9 GB",
    "qwen2.5-coder:7b": "Qwen 2.5 Coder (7B) - Alta precisión técnica ~4.7 GB",
    "llama3.2:3b": "Meta Llama 3.2 (3B) - Propósito general rápido ~2.0 GB",
    "llama3.2:1b": "Meta Llama 3.2 (1B) - Mínimo consumo de RAM ~1.3 GB",
    "deepseek-coder-v2": "DeepSeek Coder V2 - Especializado en programación",
    "phi3.5": "Microsoft Phi-3.5 (3.8B) - Razonamiento compacto ~2.2 GB",
    "mistral": "Mistral (7B) - Modelo general robusto ~4.1 GB"
}

REGLAS_PELIGRO = [
    (r"\brm\s+(-[a-zA-Z]*r[a-zA-Z]*f|-[a-zA-Z]*f[a-zA-Z]*r|--recursive\s+--force)\b",
     "Eliminación recursiva forzada de archivos o directorios sin posibilidad de recuperación."),
    (r"\brm\s+.*(/|\*|~|\$HOME|%USERPROFILE%)\b",
     "Borrado con comodines o sobre rutas críticas del sistema/usuario."),
    (r"\b(rmdir|del\s+/[sq]|rd\s+/[sq]|Remove-Item\s+.*-Recurse)\b",
     "Eliminación masiva de carpetas y subdirectorios."),
    (r"\b(mkfs|fdisk|parted|gdisk|diskpart|format\s+[a-zA-Z]:)\b",
     "Formateo o modificación de tabla de particiones de disco (pérdida total de datos)."),
    (r"\bdd\s+.*of=/dev/",
     "Escritura directa a nivel de bloque sobre un dispositivo físico o partición."),
    (r"\bchmod\s+(-R\s+)?(777|000)\b|\bchown\s+-R\s+root\b",
     "Alteración crítica de permisos o propiedad de archivos que puede comprometer la seguridad o el arranque."),
    (r"\b(shutdown|reboot|halt|poweroff|init\s+[06]|Stop-Computer|Restart-Computer)\b",
     "Apagado o reinicio inmediato del sistema operativo, interrumpiendo procesos activos."),
    (r"\b(kill\s+-9\s+-1|killall|pkill\s+-9|taskkill\s+/f)\b",
     "Terminación forzada de procesos del sistema sin guardado previo."),
    (r"\b(DROP\s+DATABASE|DROP\s+TABLE|TRUNCATE\s+TABLE|DELETE\s+FROM\s+\w+\s*;)\b",
     "Destrucción irreversible de bases de datos, tablas o registros completos."),
    (r"\b(iptables\s+-F|ufw\s+disable|systemctl\s+(stop|disable)\s+(ssh|sshd|networking|NetworkManager))\b",
     "Desactivación del firewall o corte de conectividad de red/SSH del equipo."),
    (r"(curl|wget)\s+.*\|\s*(sudo\s+)?(ba)?sh\b",
     "Descarga y ejecución remota directa de scripts sin revisión previa de su contenido."),
    (r">\s*/etc/(passwd|shadow|sudoers|fstab|hosts)",
     "Sobrescritura directa de archivos críticos de configuración o autenticación del sistema.")
]

INSTRUCCIONES_AGENTE = """Eres un agente híbrido en {os_name} (dir: {cwd}) con acceso a terminal mediante <EJECUTAR>comando</EJECUTAR>.

REGLAS:
1. Si el usuario solo conversa o pregunta teoría, responde directo en español sin usar <PLAN> ni <EJECUTAR>.
2. Si pide una acción en el sistema (instalar, crear, revisar, ejecutar):
   - En el primer paso, escribe un plan breve (máx. 3-4 pasos) en <PLAN>...</PLAN>, una línea explicando qué harás, y el primer comando en <EJECUTAR>comando</EJECUTAR>.
   - En los pasos siguientes, responde SOLO con <EJECUTAR>siguiente_comando</EJECUTAR> sin repetir el plan.
   - Al terminar y verificar, resume el resultado en español normal sin etiquetas.
3. Usa UN solo comando por turno, compatible con {os_name}. Nunca repitas comandos ya ejecutados ni inventes salidas.
4. Pide confirmación antes de acciones destructivas (borrar carpetas, formatear, alterar permisos críticos)."""

INSTRUCCIONES_AGENTE_LITE = """Agente en {os_name} ({cwd}). Si es charla, responde directo. Si requiere acción en terminal, responde SOLO con <EJECUTAR>comando</EJECUTAR> (un comando por turno, sin <PLAN> ni rodeos). Al terminar, resume breve."""

ASCII_ART = r"""Conejo_blanco;
by Traker"""

RABBIT_BIG_ART = r"""      ▄██▄                    ▄██▄      
     ██▀▀██                  ██▀▀██     
    ██     ██              ██     ██    
    ██ ▄    ██            ██    ▄ ██    
    ██ █    ██            ██    █ ██    
    ██ ▀    ██            ██    ▀ ██     
     ██    ██              ██    ██     
     ██    ██              ██    ██     
      ██    ██    ▄▄▄▄▄▄  ██    ██      
       ██     ████████████     ██       
        ██                    ██        
       ██                      ██       
       ██  ███            ███  ██       
       ██  ███            ███  ██       
      ▄██                      ██▄      
  ▄▄██████▄▄    ▀▄    ▄▀    ▄▄██████▄▄  
  ▀▀  ██  ▀▀█▄    ▀██▀    ▄█▀▀  ██  ▀▀  
      ████████     ██     ████████      
   ▄██▀    ▀██▄  ▄█▀▀█▄  ▄██▀    ▀██▄   
             ▀████████████▀             
                 ▀▀▀▀▀▀"""

BRAILLE_MAP = [
    [0x01, 0x08],
    [0x02, 0x10],
    [0x04, 0x20],
    [0x40, 0x80],
]

console = Console()

COMANDOS_INTERNOS = {
    "/agente": "Activa/desactiva el modo agente ejecutor con plan de acción",
    "/lite": "Activa/desactiva el modo ultrarrápido (sin memoria pesada, ideal para respuestas al instante)",
    "/auto": "Activa/desactiva la ejecución automática (mantiene protección ante comandos peligrosos)",
    "/skills": "Lista las skills especializadas disponibles en ~/.conejo_blanco/skills/",
    "/skill": "Activa o desactiva una skill en la sesión actual (ej. /skill ffmpeg o /skill off)",
    "/crear_skill": "Crea una plantilla de skill nueva en ~/.conejo_blanco/skills/ (ej. /crear_skill nginx)",
    "/tareas": "Muestra la memoria de tareas (archivos creados, dependencias instaladas y pasos realizados)",
    "/historial": "Muestra el historial de comandos ejecutados en terminal con duración y estado",
    "/procesos": "Muestra procesos ejecutándose en segundo plano y permite consultar su salida",
    "/instalar": "Descarga e instala un modelo nuevo en Ollama (ej. /instalar qwen2.5-coder:3b)",
    "/desinstalar": "Muestra los modelos enumerados para elegir cuál eliminar de Ollama",
    "/modelos": "Muestra los modelos instalados enumerados para cambiar de modelo",
    "/modelo": "Cambia el modelo activo e inicia un chat limpio (ej. /modelo qwen2.5-coder:3b)",
    "/actualizar": "Verifica en GitHub si hay una versión nueva y actualiza este sistema",
    "/memoria": "Muestra los hechos y preferencias recordadas sobre ti",
    "/recordar": "Guarda un dato permanente en memoria (ej. /recordar Uso Fish shell)",
    "/olvidar": "Borra la memoria persistente de largo plazo",
    "/temp": "Ajusta la temperatura en caliente (ej. /temp 0.2)",
    "/fetch": "Muestra información del sistema y Conejo Blanco estilo Neofetch/Fastfetch",
    "/config": "Muestra la configuración activa y ruta de config.json",
    "/archivo": "Carga un archivo al contexto de la sesión",
    "/guardar": "Exporta la conversación actual a Markdown (.md)",
    "/limpiar": "Reinicia la conversación y memoria de tareas desde cero",
    "/salir": "Limpia la sesión actual y cierra Conejo Blanco"
}

# Registro global de procesos asíncronos enviados a segundo plano
PROCESOS_BG = {}

def es_termux():
    return "com.termux" in os.environ.get("PREFIX", "")

if not es_termux():
    COMANDOS_INTERNOS["/voz"] = "Activa/desactiva el modo conversación por voz (escucha por micrófono y responde hablando)"
    COMANDOS_INTERNOS["/microfono"] = "Lista los micrófonos disponibles enumerados para seleccionar y guardar el de entrada"
    COMANDOS_INTERNOS["/instalar_voz"] = "Instala los modelos ligeros offline de voz (Faster-Whisper Base + Piper TTS en español)"

def detectar_so():
    if sys.platform == "win32":
        return "Windows (PowerShell/CMD)"
    elif sys.platform == "darwin":
        return "macOS (zsh/bash)"
    elif es_termux():
        return "Android / Termux (bash)"
    return "Linux / Unix (bash)"

def obtener_script_instalador_so():
    if sys.platform == "win32":
        return "instalar_conejo_blanco_windows.ps1"
    elif sys.platform == "darwin":
        return "instalar_conejo_blanco_mac.sh"
    elif "com.termux" in os.environ.get("PREFIX", ""):
        return "instalar_conejo_blanco_android_termux.sh"
    return "instalar_conejo_blanco_linux.sh"

def parsear_version(v_str):
    try:
        return tuple(int(x) for x in re.findall(r"\d+", v_str))
    except Exception:
        return (0, 0, 0)

def formatear_tiempo(segundos):
    segundos = max(0, int(segundos))
    mins = segundos // 60
    segs = segundos % 60
    return f"{mins:02d}:{segs:02d}"


# ==========================================================
# MÓDULO DE VOZ LOCAL OFFLINE (STT: faster-whisper | TTS: piper-tts)
# ==========================================================
def _importar_piper_voice():
    try:
        from piper_tts.voice import PiperVoice
        return PiperVoice
    except ImportError:
        import warnings
        with warnings.catch_warnings():
            warnings.simplefilter("ignore", DeprecationWarning)
            from piper.voice import PiperVoice
            return PiperVoice

def guardar_input_device_config(device_id):
    os.makedirs(APP_DIR, exist_ok=True)
    cfg = cargar_configuracion()
    cfg["input_device"] = device_id
    try:
        with open(CONFIG_FILE, "w", encoding="utf-8") as f:
            json.dump(cfg, f, indent=2, ensure_ascii=False)
    except Exception:
        pass

def _obtener_api_host_dispositivo(sd, dev_info):
    try:
        hostapis = sd.query_hostapis()
        idx_api = dev_info.get("hostapi", 0)
        return hostapis[idx_api].get("name", "")
    except Exception:
        return ""

def _resolver_dispositivo_entrada(sd, cfg):
    """Devuelve (device_id, fs_nativa, nombre_mic). En Windows prioriza WASAPI/DirectSound sobre MME si no hay uno guardado."""
    dev_id = cfg.get("input_device")
    if dev_id is not None:
        try:
            info = sd.query_devices(dev_id, kind="input")
            return dev_id, int(info.get("default_samplerate", 44100)), info.get("name", f"Dispositivo {dev_id}")
        except Exception:
            dev_id = None

    try:
        default_in = sd.default.device[0] if isinstance(sd.default.device, (list, tuple)) else sd.default.device
        info_def = sd.query_devices(default_in, kind="input")
        nombre_def = info_def.get("name", "Predeterminado")
        api_def = _obtener_api_host_dispositivo(sd, info_def)

        # En Windows, MME suele lanzar PaErrorCode -9999; buscar el mismo mic en WASAPI o DirectSound
        if sys.platform == "win32" and "MME" in api_def.upper():
            base_name = nombre_def.split("(")[0].strip().lower()
            mejor_id = None
            mejor_info = None
            for idx, d in enumerate(sd.query_devices()):
                if d.get("max_input_channels", 0) > 0:
                    api_d = _obtener_api_host_dispositivo(sd, d).upper()
                    if base_name and base_name in d.get("name", "").lower():
                        if "WASAPI" in api_d:
                            mejor_id, mejor_info = idx, d
                            break
                        elif "DIRECTSOUND" in api_d and mejor_id is None:
                            mejor_id, mejor_info = idx, d
            if mejor_id is not None:
                return mejor_id, int(mejor_info.get("default_samplerate", 44100)), f"{mejor_info.get('name')} [WASAPI/DS]"

        return default_in, int(info_def.get("default_samplerate", 44100)), nombre_def
    except Exception:
        return None, 44100, "Predeterminado"

def seleccionar_microfono(session):
    if es_termux():
        return None
    try:
        import sounddevice as sd
    except ImportError:
        console.print("[yellow]⚠ El módulo de audio no está instalado. Ejecuta [bold]/instalar_voz[/bold] primero.[/yellow]\n")
        return None

    try:
        dispositivos = sd.query_devices()
        default_in = sd.default.device[0] if isinstance(sd.default.device, (list, tuple)) else sd.default.device
    except Exception as exc:
        console.print(f"[bold red]✖ No se pudieron consultar los micrófonos:[/bold red] {exc}\n")
        return None

    cfg = cargar_configuracion()
    guardado_id = cfg.get("input_device")
    entradas = []
    for idx, dev in enumerate(dispositivos):
        if dev.get("max_input_channels", 0) > 0:
            entradas.append((idx, dev))

    if not entradas:
        console.print("[red]✖ No se detectaron micrófonos disponibles en el sistema.[/red]\n")
        return None

    tabla = Table(title="🎙️ Micrófonos Disponibles", border_style="cyan")
    tabla.add_column("#", justify="right", style="bold yellow", width=4)
    tabla.add_column("Estado", justify="center", style="green", width=12)
    tabla.add_column("Dispositivo de Entrada", style="bold white")
    tabla.add_column("Controlador", style="magenta", width=18)
    tabla.add_column("Frecuencia", justify="right", style="cyan", width=11)

    for num, (dev_idx, dev) in enumerate(entradas, 1):
        es_sel = (guardado_id == dev_idx) or (guardado_id is None and dev_idx == default_in)
        estado = "● Activo" if es_sel else ""
        api_name = _obtener_api_host_dispositivo(sd, dev) or "Nativo"
        sr = f"{int(dev.get('default_samplerate', 44100))} Hz"
        tabla.add_row(str(num), estado, dev.get("name", f"Dispositivo {dev_idx}"), api_name[:18], sr)

    console.print()
    console.print(tabla)
    console.print()

    entrada = session.prompt([('class:prompt', f'Escribe el número del micrófono que quieres usar [1-{len(entradas)}] (Enter para cancelar): ')]).strip()
    if not entrada:
        console.print("[dim]Selección de micrófono cancelada.[/dim]\n")
        return guardado_id
    if not entrada.isdigit() or not (1 <= int(entrada) <= len(entradas)):
        console.print(f"[yellow]✖ Número inválido. Elige entre 1 y {len(entradas)}.[/yellow]\n")
        return guardado_id

    dev_idx_elegido, dev_elegido = entradas[int(entrada) - 1]
    guardar_input_device_config(dev_idx_elegido)
    console.print(f"[green]✔ Micrófono configurado:[/green] [bold]{dev_elegido.get('name')}[/bold]\n")
    return dev_idx_elegido

def verificar_dependencias_voz():
    if es_termux():
        return False
    try:
        import sounddevice  # noqa: F401
        import scipy.io.wavfile  # noqa: F401
        import faster_whisper  # noqa: F401
        _importar_piper_voice()
    except ImportError:
        return False
    onnx_path = os.path.join(VOICE_DIR, f"{PIPER_VOZ_NOMBRE}.onnx")
    json_path = os.path.join(VOICE_DIR, f"{PIPER_VOZ_NOMBRE}.onnx.json")
    return os.path.isfile(onnx_path) and os.path.isfile(json_path)

def instalar_modulo_voz():
    if es_termux():
        return False
    os.makedirs(VOICE_DIR, exist_ok=True)
    console.print("[cyan]🎙️ Instalando módulo de voz local offline (Faster-Whisper Base + Piper TTS)...[/cyan]")
    console.print("[dim]Descargando paquetes precompilados en el entorno virtual de Conejo Blanco (~220 MB)...[/dim]\n")

    paquetes = ["faster-whisper>=1.1.0", "piper-tts", "sounddevice", "scipy", "numpy"]
    cmd_pip = [
        sys.executable, "-m", "pip", "install",
        "--upgrade", "--prefer-binary", "--disable-pip-version-check", "--progress-bar", "off"
    ] + paquetes

    estado_pip = {"linea": "Resolviendo dependencias de audio y voz...", "log": []}

    proc = subprocess.Popen(
        cmd_pip,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
        encoding="utf-8",
        errors="replace",
        bufsize=1
    )

    def _drenar_salida_pip():
        try:
            for raw_line in iter(proc.stdout.readline, ""):
                linea = raw_line.strip()
                if linea:
                    estado_pip["log"].append(linea)
                    if len(estado_pip["log"]) > 40:
                        estado_pip["log"].pop(0)
                    if linea.startswith(("Collecting ", "Downloading ", "Installing collected ", "Successfully installed")):
                        estado_pip["linea"] = linea[:72]
        except Exception:
            pass

    hilo_lector = threading.Thread(target=_drenar_salida_pip, daemon=True)
    hilo_lector.start()

    with Live(render_onda_animada(0, estado_pip["linea"]), console=console, refresh_per_second=16) as live:
        tick = 0
        while proc.poll() is None:
            live.update(render_onda_animada(tick, estado_pip["linea"]))
            tick += 1
            time.sleep(0.06)
        hilo_lector.join(timeout=2)
        live.update(Text(""))

    if proc.returncode != 0:
        err = "\n".join(estado_pip["log"][-12:])
        console.print(f"[bold red]✖ Error al instalar paquetes de voz:[/bold red]\n{err[:800]}")
        if sys.platform.startswith("linux"):
            console.print("[yellow]Tip Linux:[/yellow] Si falla sounddevice/PortAudio, ejecuta: [cyan]sudo apt install -y libportaudio2 alsa-utils[/cyan]\n")
        return False

    archivos_voz = [
        (f"{PIPER_VOZ_NOMBRE}.onnx", f"{PIPER_VOZ_BASE_URL}/{PIPER_VOZ_NOMBRE}.onnx?download=true"),
        (f"{PIPER_VOZ_NOMBRE}.onnx.json", f"{PIPER_VOZ_BASE_URL}/{PIPER_VOZ_NOMBRE}.onnx.json?download=true"),
    ]
    for nombre_arch, url in archivos_voz:
        destino = os.path.join(VOICE_DIR, nombre_arch)
        if os.path.isfile(destino) and os.path.getsize(destino) > 1000:
            continue
        console.print(f"[cyan]⬇️ Descargando modelo de voz en español ({nombre_arch})...[/cyan]")
        try:
            with requests.get(url, stream=True, timeout=180) as r:
                r.raise_for_status()
                with open(destino, "wb") as f:
                    for chunk in r.iter_content(chunk_size=65536):
                        if chunk:
                            f.write(chunk)
        except Exception as exc:
            console.print(f"[bold red]✖ Error descargando {nombre_arch}:[/bold red] {exc}\n")
            return False

    console.print("[green]✔ Módulo de voz offline instalado correctamente. Actívalo con [bold]/voz[/bold] o elige micrófono con [bold]/microfono[/bold].[/green]\n")
    return True

def limpiar_texto_para_voz(texto):
    """Limpia etiquetas internas, bloques de código, emojis y formato Markdown para lectura natural en voz alta."""
    limpio = re.sub(r"<PLAN>.*?</PLAN>", "", texto, flags=re.DOTALL | re.IGNORECASE)
    limpio = re.sub(r"<EJECUTAR>.*?(?:</EJECUTAR>|$)", "", limpio, flags=re.DOTALL | re.IGNORECASE)
    limpio = re.sub(r"<RECORDAR>.*?</RECORDAR>", "", limpio, flags=re.DOTALL | re.IGNORECASE)
    limpio = re.sub(r"```.*?```", " Te dejo el bloque de código en pantalla. ", limpio, flags=re.DOTALL)
    limpio = re.sub(r"`([^`]+)`", r"\1", limpio)
    # Eliminar emojis, pictogramas y selectores de variación Unicode para que TTS nunca los lea
    limpio = re.sub(
        r"[\U0001F000-\U0001FAFF\U00002600-\U000027BF\U0000FE00-\U0000FE0F\U0000200D\U00002300-\U000023FF\U00002B00-\U00002BFF]",
        " ",
        limpio
    )
    limpio = re.sub(r"[#*_~>|\[\]()]", " ", limpio)
    limpio = re.sub(r"\s+", " ", limpio).strip()
    return limpio

def reproducir_sonido_voz(tipo="ok"):
    """
    Reproduce un tono acústico claro y audible sintetizado localmente:
    - 'ok': doble campanilla ascendente (660 Hz -> 880 Hz) al detectar 'Oye Conejo'.
    - 'error': doble pulso grave descendente (330 Hz -> 220 Hz) cuando no se entiende o no hubo consulta.
    Incluye colchón de apertura/cierre de audio y pausa interactiva para que el micrófono no capture el eco.
    """
    if es_termux():
        return
    try:
        import numpy as np
        import sounddevice as sd

        fs = 22050
        pad_ini = np.zeros(int(fs * 0.05), dtype=np.float32)
        pad_fin = np.zeros(int(fs * 0.08), dtype=np.float32)

        if tipo == "ok":
            t1 = np.linspace(0, 0.10, int(fs * 0.10), endpoint=False)
            t2 = np.linspace(0, 0.14, int(fs * 0.14), endpoint=False)
            env1 = np.sin(np.pi * (t1 / 0.10))
            env2 = np.sin(np.pi * (t2 / 0.14))
            nota1 = 0.68 * env1 * np.sin(2 * np.pi * 659.25 * t1)
            nota2 = 0.75 * env2 * np.sin(2 * np.pi * 880.00 * t2)
            onda = np.concatenate([pad_ini, nota1, nota2, pad_fin]).astype(np.float32)
        else:
            t1 = np.linspace(0, 0.12, int(fs * 0.12), endpoint=False)
            t2 = np.linspace(0, 0.16, int(fs * 0.16), endpoint=False)
            env1 = np.sin(np.pi * (t1 / 0.12))
            env2 = np.sin(np.pi * (t2 / 0.16))
            nota1 = 0.68 * env1 * np.sin(2 * np.pi * 329.63 * t1)
            nota2 = 0.72 * env2 * np.sin(2 * np.pi * 220.00 * t2)
            onda = np.concatenate([pad_ini, nota1, nota2, pad_fin]).astype(np.float32)

        sd.play(onda, samplerate=fs)
        sd.wait()
        time.sleep(0.32)
    except Exception:
        pass

def hablar_respuesta_tts(texto):
    """Sintetiza y reproduce en voz alta la respuesta usando Piper TTS local."""
    if es_termux():
        return
    texto_hablado = limpiar_texto_para_voz(texto)
    if not texto_hablado:
        return
    onnx_path = os.path.join(VOICE_DIR, f"{PIPER_VOZ_NOMBRE}.onnx")
    if not os.path.isfile(onnx_path):
        return
    try:
        import wave
        import numpy as np
        import sounddevice as sd

        PiperVoice = _importar_piper_voice()
        voz = PiperVoice.load(onnx_path)
        sample_rate = getattr(getattr(voz, "config", None), "sample_rate", 22050)

        tmp_wav = tempfile.NamedTemporaryFile(suffix=".wav", delete=False)
        tmp_wav_path = tmp_wav.name
        tmp_wav.close()

        if hasattr(voz, "synthesize_wav"):
            with wave.open(tmp_wav_path, "wb") as wav_file:
                wav_file.setnchannels(1)
                wav_file.setsampwidth(2)
                wav_file.setframerate(sample_rate)
                voz.synthesize_wav(texto_hablado, wav_file)
        else:
            with wave.open(tmp_wav_path, "wb") as wav_file:
                wav_file.setnchannels(1)
                wav_file.setsampwidth(2)
                wav_file.setframerate(sample_rate)
                res = voz.synthesize(texto_hablado, wav_file)
                if res is not None:
                    for chunk in res:
                        audio_bytes = getattr(chunk, "audio_int16_bytes", None)
                        if audio_bytes:
                            wav_file.writeframes(audio_bytes)

        with wave.open(tmp_wav_path, "rb") as wf:
            fs = wf.getframerate()
            frames = wf.readframes(wf.getnframes())
            audio_np = np.frombuffer(frames, dtype=np.int16)

        if len(audio_np) > 0:
            sd.play(audio_np, samplerate=fs)
            sd.wait()
        try:
            os.remove(tmp_wav_path)
        except Exception:
            pass
    except Exception as exc:
        console.print(f"[dim yellow]⚠ No se pudo reproducir el audio TTS: {exc}[/dim yellow]")

_MODELO_WHISPER_CACHE = None

def _obtener_modelo_whisper():
    global _MODELO_WHISPER_CACHE
    if _MODELO_WHISPER_CACHE is None:
        from faster_whisper import WhisperModel
        _MODELO_WHISPER_CACHE = WhisperModel("base", device="cpu", compute_type="int8", download_root=VOICE_DIR)
    return _MODELO_WHISPER_CACHE

def _remuestrear_16k(audio_f32, fs_nativa):
    import numpy as np
    from scipy.signal import resample_poly
    from math import gcd
    audio_f32 = audio_f32 - np.mean(audio_f32)
    pico = float(np.max(np.abs(audio_f32)))
    if pico > 0:
        audio_f32 = (audio_f32 / pico) * 0.85
    if fs_nativa != 16000:
        g = gcd(fs_nativa, 16000)
        return resample_poly(audio_f32, 16000 // g, fs_nativa // g).astype(np.float32)
    return audio_f32.astype(np.float32)

def _es_alucinacion_o_eco_wake(texto):
    limpio = re.sub(r"[^a-záéíóúüñ0-9]", "", texto.lower())
    alucinaciones = {
        "",
        "subtítulosrealizadosporlacomunidaddeamaraorg",
        "graciasporverelvideo",
        "suscríbete",
        "amén",
    }
    if limpio in alucinaciones:
        return True
    # Solo descartar si el texto completo es literalmente solo "oye conejo" o "conejo blanco" repetido sin comando
    solo_wake = re.sub(r"^(?:oye|olle)?conej[oa]s?(?:blanco)?$", "", limpio)
    return solo_wake == ""

def grabar_y_transcribir_stt(session):
    """
    Modo conversación manos libres (v2.7.3):
    1. Escucha en Fase 1 hasta oír "oye conejo" (o "conejo blanco").
    2. Reproduce sonido de confirmación ("ok") y espera breve para evitar eco del tono.
    3. En Fase 2 captura la instrucción completa con sensibilidad adaptada para que no se pierdan
       palabras ni se corte antes de terminar, enviando al detectar ~1.6s de silencio.
    """
    if es_termux():
        return "SALIR_VOZ", None
    try:
        import numpy as np
        import sounddevice as sd
    except ImportError:
        console.print("[yellow]El módulo de voz no está instalado. Ejecuta [bold]/instalar_voz[/bold] primero.[/yellow]\n")
        return "SALIR_VOZ", None

    cfg = cargar_configuracion()
    dev_id, fs_nativa, nombre_mic = _resolver_dispositivo_entrada(sd, cfg)

    with Live(render_onda_animada(0, "Preparando oído local (Whisper)..."), console=console, refresh_per_second=16) as live:
        try:
            modelo_stt = _obtener_modelo_whisper()
        except Exception as exc:
            live.update(Text(""))
            console.print(f"[bold red]Error cargando Whisper:[/bold red] {exc}\n")
            return "SALIR_VOZ", None
        live.update(Text(""))

    try:
        cal_audio = sd.rec(int(fs_nativa * 0.4), samplerate=fs_nativa, channels=1, dtype="float32", device=dev_id)
        sd.wait()
        cal_f32 = cal_audio[:, 0] - np.mean(cal_audio[:, 0])
        ruido_base = float(np.sqrt(np.mean(cal_f32 ** 2)))
    except Exception as exc:
        console.print(f"[bold red]Error de micrófono ({nombre_mic}):[/bold red] {exc}")
        console.print("[yellow]Desactivando modo voz. Usa [bold]/microfono[/bold] para elegir otro dispositivo.[/yellow]\n")
        return "ERROR_MIC", None

    umbral_escucha = max(0.0012, min(0.018, ruido_base * 1.5))
    umbral_instruccion = max(0.0015, min(0.022, ruido_base * 1.6))

    # FASE 1: Detección de "Oye Conejo"
    frase_directa = ""
    wake_detectado = False
    chunk_dur = 0.25
    chunk_samples = int(fs_nativa * chunk_dur)
    max_ventana_chunks = 14
    ventana_wake = []
    chunks_con_voz = 0
    chunks_desde_eval = 0
    silencio_seguido = 0

    def _medidor_nivel(rms_val):
        nivel = min(5, max(0, int((rms_val / max(umbral_instruccion, 0.001)) * 2.5)))
        return "▮" * nivel + "▯" * (5 - nivel)

    try:
        with sd.InputStream(device=dev_id, samplerate=fs_nativa, channels=1, dtype="float32", blocksize=chunk_samples) as stream:
            with Live(render_onda_animada(0, f"En espera: di 'Oye Conejo' para hablar (Ctrl+C salir)... [{nombre_mic}]"), console=console, refresh_per_second=16) as live:
                tick = 0
                while not wake_detectado:
                    data, _ = stream.read(chunk_samples)
                    bloque = data[:, 0].copy()
                    bloque_ac = bloque - np.mean(bloque)
                    rms = float(np.sqrt(np.mean(bloque_ac ** 2)))
                    barra = _medidor_nivel(rms)

                    ventana_wake.append(bloque)
                    if len(ventana_wake) > max_ventana_chunks:
                        ventana_wake.pop(0)

                    if rms >= umbral_escucha:
                        chunks_con_voz += 1
                        silencio_seguido = 0
                        chunks_desde_eval += 1
                        live.update(render_onda_animada(tick, f"Escuchando [{barra}]... di 'Oye Conejo'"))
                    else:
                        silencio_seguido += 1
                        if chunks_con_voz > 0:
                            chunks_desde_eval += 1
                        live.update(render_onda_animada(tick, f"En espera [{barra}]: di 'Oye Conejo' para hablar (Ctrl+C teclado)..."))

                    debe_evaluar = (
                        chunks_con_voz >= 2
                        and (silencio_seguido == 2 or chunks_desde_eval >= 5)
                    )

                    if debe_evaluar:
                        chunks_desde_eval = 0
                        audio_wake = np.concatenate(ventana_wake, axis=0)
                        live.update(render_onda_animada(tick, "Verificando 'Oye Conejo'..."))
                        audio_16k = _remuestrear_16k(audio_wake, fs_nativa)
                        segs, _ = modelo_stt.transcribe(
                            audio_16k,
                            language="es",
                            initial_prompt="Oye Conejo.",
                            beam_size=3,
                            vad_filter=False,
                            condition_on_previous_text=False,
                            no_speech_threshold=0.75
                        )
                        txt_wake = " ".join(s.text.strip() for s in segs).strip()
                        txt_low = txt_wake.lower()

                        if any(k in txt_low for k in ["desactivar voz", "salir de voz", "apagar voz"]):
                            live.update(Text(""))
                            return "SALIR_VOZ", None

                        patron_cmd = r"\b(?:(?:oye|olle|o\s*ye)[,.:;!?\s]+conej[oa]s?|conej[oa]\s+blanco)\b[,.:;!?\s]*(.*)"
                        m_wake = re.search(patron_cmd, txt_low, flags=re.IGNORECASE)
                        if m_wake:
                            wake_detectado = True
                            m_orig = re.search(patron_cmd, txt_wake, flags=re.IGNORECASE)
                            resto = m_orig.group(1).strip() if m_orig else ""
                            if len(resto) >= 4 and not _es_alucinacion_o_eco_wake(resto):
                                frase_directa = resto
                        elif silencio_seguido >= 2:
                            ventana_wake.clear()
                            chunks_con_voz = 0

                    if silencio_seguido >= 4:
                        chunks_con_voz = 0
                        chunks_desde_eval = 0

                    tick += 1
                live.update(Text(""))
    except KeyboardInterrupt:
        console.print("\n[dim]Saliendo del modo voz...[/dim]\n")
        return "SALIR_VOZ", None
    except Exception as exc:
        console.print(f"[bold red]Error de micrófono ({nombre_mic}):[/bold red] {exc}")
        console.print("[yellow]Desactivando modo voz. Usa [bold]/microfono[/bold] para elegir otro dispositivo.[/yellow]\n")
        return "ERROR_MIC", None

    # Confirmación acústica de activación
    reproducir_sonido_voz("ok")

    if frase_directa:
        console.print(f"[bold green]Tú:[/bold green] [white]{frase_directa}[/white]")
        return "OK", frase_directa

    # FASE 2: Captura abierta de la instrucción con margen generoso y pausa de 1.6s al terminar
    buffer_activo = []
    pre_roll_f2 = []
    habla_iniciada = False
    silencio_chunks = 0
    espera_sin_habla = 0
    max_chunks_espera_inicio = int(10.0 / chunk_dur)   # hasta 10s para empezar a hablar
    max_chunks_grabacion = int(35.0 / chunk_dur)       # hasta 35s de instrucción
    chunks_silencio_fin = int(1.6 / chunk_dur)         # 1.6s de silencio tras hablar = enviar

    try:
        with sd.InputStream(device=dev_id, samplerate=fs_nativa, channels=1, dtype="float32", blocksize=chunk_samples) as stream:
            # Descartar 2 bloques iniciales (~0.5s) para evitar eco del tono
            for _ in range(2):
                stream.read(chunk_samples)

            with Live(render_onda_animada(0, "Te escucho... di tu instrucción y haz pausa para enviar"), console=console, refresh_per_second=16) as live:
                tick = 0
                while len(buffer_activo) < max_chunks_grabacion:
                    data, _ = stream.read(chunk_samples)
                    bloque = data[:, 0].copy()
                    bloque_ac = bloque - np.mean(bloque)
                    rms = float(np.sqrt(np.mean(bloque_ac ** 2)))
                    barra = _medidor_nivel(rms)

                    if rms >= umbral_instruccion:
                        silencio_chunks = 0
                        if not habla_iniciada:
                            habla_iniciada = True
                            buffer_activo.extend(pre_roll_f2)
                            pre_roll_f2.clear()
                        buffer_activo.append(bloque)
                        live.update(render_onda_animada(tick, f"Grabando instrucción [{barra}]... (pausa para enviar)"))
                    else:
                        if not habla_iniciada:
                            espera_sin_habla += 1
                            pre_roll_f2.append(bloque)
                            if len(pre_roll_f2) > 4:
                                pre_roll_f2.pop(0)
                            live.update(render_onda_animada(tick, f"Te escucho [{barra}]... habla ahora"))
                            if espera_sin_habla >= max_chunks_espera_inicio:
                                live.update(Text(""))
                                reproducir_sonido_voz("error")
                                console.print("[dim]No escuché instrucción tras 'Oye Conejo'. Volviendo a espera...[/dim]")
                                return "VACIO", None
                        else:
                            # Incluir bloques de pausa breve dentro de la frase para no cortar sílabas o palabras suaves
                            buffer_activo.append(bloque)
                            silencio_chunks += 1
                            live.update(render_onda_animada(tick, f"Pausa ({silencio_chunks * chunk_dur:.1f}s/1.6s)..."))
                            if silencio_chunks >= chunks_silencio_fin:
                                break
                    tick += 1
                live.update(Text(""))
    except KeyboardInterrupt:
        console.print("\n[dim]Saliendo del modo voz...[/dim]\n")
        return "SALIR_VOZ", None
    except Exception as exc:
        console.print(f"[bold red]Error de micrófono:[/bold red] {exc}\n")
        return "ERROR_MIC", None

    if not habla_iniciada or len(buffer_activo) < 3:
        reproducir_sonido_voz("error")
        console.print("[dim]No se detectó voz en la instrucción. Volviendo a espera ('Oye Conejo')...[/dim]")
        return "VACIO", None

    audio_total = np.concatenate(buffer_activo, axis=0)
    audio_16k = _remuestrear_16k(audio_total, fs_nativa)

    texto_transcrito = ""
    with Live(render_onda_animada(0, "Transcribiendo instrucción con Whisper local..."), console=console, refresh_per_second=16) as live:
        try:
            segmentos, _ = modelo_stt.transcribe(
                audio_16k,
                language="es",
                beam_size=5,
                vad_filter=False,
                condition_on_previous_text=False,
                no_speech_threshold=0.75
            )
            texto_transcrito = " ".join(seg.text.strip() for seg in segmentos).strip()
        except Exception as exc:
            live.update(Text(""))
            console.print(f"[bold red]Error al transcribir audio:[/bold red] {exc}\n")
            return "VACIO", None
        live.update(Text(""))

    if _es_alucinacion_o_eco_wake(texto_transcrito):
        reproducir_sonido_voz("error")
        console.print("[dim]No se entendió instrucción nueva. Volviendo a espera ('Oye Conejo')...[/dim]")
        return "VACIO", None

    if any(k in texto_transcrito.lower() for k in ["desactivar voz", "salir de voz", "apagar voz"]):
        console.print(f"[bold green]Tú:[/bold green] [white]{texto_transcrito}[/white]")
        return "SALIR_VOZ", None

    console.print(f"[bold green]Tú:[/bold green] [white]{texto_transcrito}[/white]")
    return "OK", texto_transcrito

# ==========================================================
# GESTIÓN DE SKILLS BAJO DEMANDA (~/.conejo_blanco/skills/)
# ==========================================================
DEFAULT_SKILLS = {
    "ffmpeg.md": """---
nombre: ffmpeg
descripcion: Procesamiento, conversión, recorte y extracción de audio/video con FFmpeg
keywords: ffmpeg, video, audio, mp4, mkv, mp3, transcodificar, comprimir video, rtsp, hls
---
Usa siempre `-hide_banner -loglevel error` para mantener salidas limpias.
- Convertir a MP4 H.264 compatible: `ffmpeg -hide_banner -loglevel error -i entrada.mkv -c:v libx264 -crf 22 -preset fast -c:a aac salida.mp4`
- Extraer audio MP3: `ffmpeg -hide_banner -loglevel error -i video.mp4 -vn -ab 192k audio.mp3`
- Recortar sin recodificar: `ffmpeg -hide_banner -loglevel error -ss 00:01:00 -to 00:02:00 -i entrada.mp4 -c copy salida.mp4`
""",
    "linux_admin.md": """---
nombre: linux_admin
descripcion: Diagnóstico de sistema, servicios systemd, red, discos y procesos en Linux
keywords: systemd, systemctl, puerto, puertos, disco, particion, memoria ram, cpu, servicio, journalctl, nginx
---
Prioriza comandos no interactivos y rápidos:
- Ver uso de disco y montajes: `df -hT`
- Ver RAM y swap: `free -h`
- Ver puertos en escucha: `ss -tulpn`
- Estado de servicio: `systemctl status <servicio> --no-pager`
- Últimos logs de servicio: `journalctl -u <servicio> -n 30 --no-pager`
""",
    "docker.md": """---
nombre: docker
descripcion: Gestión de contenedores, imágenes, logs y Docker Compose
keywords: docker, contenedor, contenedores, docker-compose, imagen, imagenes, dockerfile
---
Usa flags no interactivos (`-d`, `--tail`):
- Listar contenedores activos/todos: `docker ps -a --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"`
- Ver logs recientes: `docker logs --tail 40 <contenedor>`
- Levantar stack Compose: `docker compose up -d`
- Limpiar recursos huérfanos seguros: `docker image prune -f`
""",
    "git.md": """---
nombre: git
descripcion: Flujo de control de versiones, commits, ramas y sincronización con GitHub
keywords: git, commit, push, pull, rama, branch, repositorio, github, merge, status
---
- Revisar estado y cambios: `git status -s && git diff --stat`
- Subir cambios: `git add . && git commit -m "mensaje descriptivo" && git push`
- Ver historial compacto: `git log --oneline -n 10`
"""
}

def inicializar_skills_por_defecto():
    os.makedirs(SKILLS_DIR, exist_ok=True)
    # Solo poblar las skills base si la carpeta está vacía
    existentes = [f for f in os.listdir(SKILLS_DIR) if f.endswith(".md")]
    if not existentes:
        for fname, contenido in DEFAULT_SKILLS.items():
            try:
                with open(os.path.join(SKILLS_DIR, fname), "w", encoding="utf-8") as f:
                    f.write(contenido.strip() + "\n")
            except Exception:
                pass

def listar_skills_disponibles():
    os.makedirs(SKILLS_DIR, exist_ok=True)
    skills = {}
    for archivo in sorted(os.listdir(SKILLS_DIR)):
        if archivo.endswith(".md"):
            nombre = archivo[:-3]
            ruta = os.path.join(SKILLS_DIR, archivo)
            try:
                with open(ruta, "r", encoding="utf-8") as f:
                    contenido = f.read()
                desc = "Skill personalizada"
                keywords = [nombre.lower()]
                m_desc = re.search(r"^descripcion:\s*(.+)$", contenido, re.IGNORECASE | re.MULTILINE)
                if m_desc:
                    desc = m_desc.group(1).strip()
                m_kw = re.search(r"^keywords:\s*(.+)$", contenido, re.IGNORECASE | re.MULTILINE)
                if m_kw:
                    kws = [k.strip().lower() for k in m_kw.group(1).split(",") if k.strip()]
                    if kws:
                        keywords = kws
                skills[nombre] = {"ruta": ruta, "descripcion": desc, "keywords": keywords}
            except Exception:
                continue
    return skills

def cargar_contenido_skill(nombre):
    if not nombre:
        return None
    ruta = os.path.join(SKILLS_DIR, f"{nombre}.md")
    if not os.path.isfile(ruta):
        return None
    try:
        with open(ruta, "r", encoding="utf-8") as f:
            texto = f.read()
        texto_limpio = re.sub(r"^---.*?---\s*", "", texto, flags=re.DOTALL).strip()
        return texto_limpio
    except Exception:
        return None

def detectar_skill_automatica(texto_usuario):
    """Detecta en <1ms si el prompt del usuario coincide con alguna skill instalada."""
    texto_low = texto_usuario.lower()
    skills = listar_skills_disponibles()
    for nombre, info in skills.items():
        for kw in info["keywords"]:
            if re.search(rf"\b{re.escape(kw)}\b", texto_low):
                return nombre
    return None

def mostrar_skills(skill_activa):
    skills = listar_skills_disponibles()
    if not skills:
        console.print(f"[yellow]No hay skills en {SKILLS_DIR}. Usa [bold]/crear_skill <nombre>[/bold].[/yellow]\n")
        return
    tabla = Table(title=f"🧩 Skills Disponibles ({SKILLS_DIR})", border_style="cyan")
    tabla.add_column("Estado", justify="center", style="green", width=10)
    tabla.add_column("Nombre", style="bold yellow", width=16)
    tabla.add_column("Descripción", style="white")
    tabla.add_column("Palabras clave", style="dim")

    for nombre, info in skills.items():
        estado = "● Activa" if nombre == skill_activa else ""
        kws = ", ".join(info["keywords"][:5])
        tabla.add_row(estado, nombre, info["descripcion"], kws)

    console.print()
    console.print(tabla)
    console.print("[dim]Activa una skill fija con [bold]/skill <nombre>[/bold] (o se cargarán automáticamente según tu consulta).[/dim]\n")

def crear_plantilla_skill(nombre):
    nombre_limpio = re.sub(r"[^a-zA-Z0-9_-]", "_", nombre.strip().lower())
    if not nombre_limpio:
        console.print("[yellow]Especifica un nombre. Ejemplo: [bold]/crear_skill nginx[/bold][/yellow]\n")
        return
    os.makedirs(SKILLS_DIR, exist_ok=True)
    ruta = os.path.join(SKILLS_DIR, f"{nombre_limpio}.md")
    if os.path.isfile(ruta):
        console.print(f"[yellow]La skill '{nombre_limpio}' ya existe en:[/yellow] [cyan]{ruta}[/cyan]\n")
        return
    plantilla = f"""---
nombre: {nombre_limpio}
descripcion: Instrucciones y comandos especializados para {nombre_limpio}
keywords: {nombre_limpio}
---
Reglas y comandos recomendados para {nombre_limpio}:
- Comando principal: `<comando_aqui>`
"""
    with open(ruta, "w", encoding="utf-8") as f:
        f.write(plantilla)
    console.print(f"[green]✔ Skill creada en:[/green] [bold cyan]{ruta}[/bold cyan]")
    console.print(f"[dim]Edítala para agregar tus comandos y actívala con [bold]/skill {nombre_limpio}[/bold].[/dim]\n")

# ==========================================================
# 1. MEMORIA DE TAREAS (Archivos, Dependencias y Pasos)
# ==========================================================
def cargar_memoria_tareas():
    vacia = {"archivos_creados": [], "dependencias_instaladas": [], "pasos_realizados": []}
    if not os.path.isfile(TASK_MEMORY_FILE):
        return vacia
    try:
        with open(TASK_MEMORY_FILE, "r", encoding="utf-8") as f:
            data = json.load(f)
        for k in vacia:
            if k not in data or not isinstance(data[k], list):
                data[k] = []
        return data
    except Exception:
        return vacia

def guardar_memoria_tareas(data):
    os.makedirs(APP_DIR, exist_ok=True)
    try:
        with open(TASK_MEMORY_FILE, "w", encoding="utf-8") as f:
            json.dump(data, f, indent=2, ensure_ascii=False)
    except Exception:
        pass

def limpiar_memoria_tareas():
    try:
        if os.path.isfile(TASK_MEMORY_FILE):
            os.remove(TASK_MEMORY_FILE)
    except Exception:
        pass

def analizar_y_registrar_tarea(comando, codigo_salida, salida):
    """Extrae automáticamente archivos creados/modificados, dependencias instaladas y pasos ejecutados."""
    if codigo_salida != 0:
        return
    mem = cargar_memoria_tareas()
    ts = datetime.now().strftime("%H:%M:%S")
    cmd_limpio = comando.strip()

    # Registrar paso completado
    paso_entry = f"[{ts}] {cmd_limpio}"
    if paso_entry not in mem["pasos_realizados"]:
        mem["pasos_realizados"].append(paso_entry)
        mem["pasos_realizados"] = mem["pasos_realizados"][-30:]

    # Detectar dependencias instaladas (pip, apt, npm, brew, pkg, winget, cargo, go)
    patrones_dep = [
        r"(?:pip3?|python3?\s+-m\s+pip)\s+install\s+([^\n;&|]+)",
        r"(?:apt|apt-get)\s+install\s+(?:-y\s+)?([^\n;&|]+)",
        r"npm\s+(?:install|i)\s+(?:-g\s+)?([^\n;&|]+)",
        r"brew\s+install\s+([^\n;&|]+)",
        r"pkg\s+install\s+(?:-y\s+)?([^\n;&|]+)",
        r"winget\s+install\s+([^\n;&|]+)",
    ]
    for pat in patrones_dep:
        for m in re.finditer(pat, cmd_limpio, re.IGNORECASE):
            paquetes = re.sub(r"\s+--?[a-zA-Z0-9_-]+", "", m.group(1)).strip()
            if paquetes and paquetes not in mem["dependencias_instaladas"]:
                mem["dependencias_instaladas"].append(paquetes)

    # Detectar archivos creados o modificados (cat >, tee, touch, mkdir, redirección >, -o / --output)
    patrones_arch = [
        r"(?:cat\s+<<[^\n]+>\s*|tee\s+(?:-a\s+)?|touch\s+|mkdir\s+(?:-p\s+)?|>\s*)([a-zA-Z0-9_./~-]+\.[a-zA-Z0-9]+|[a-zA-Z0-9_./~-]+)",
        r"(?:-o|--output|--out)\s+([a-zA-Z0-9_./~-]+)",
        r"git\s+clone\s+\S+(?:\s+([a-zA-Z0-9_./~-]+))?"
    ]
    for pat in patrones_arch:
        for m in re.finditer(pat, cmd_limpio):
            ruta = m.group(1)
            if ruta and not ruta.startswith("-") and ruta not in ("/dev/null",):
                if ruta not in mem["archivos_creados"]:
                    mem["archivos_creados"].append(ruta)

    guardar_memoria_tareas(mem)

def mostrar_memoria_tareas():
    mem = cargar_memoria_tareas()
    if not any(mem.values()):
        console.print("[yellow]No hay tareas, archivos ni dependencias registradas en la sesión actual.[/yellow]\n")
        return

    tabla = Table(title="🗂️ Memoria de Tareas de la Sesión Actual", border_style="cyan")
    tabla.add_column("Categoría", style="bold yellow", width=24)
    tabla.add_column("Elementos Registrados", style="white")

    archivos = "\n".join(f"• {a}" for a in mem["archivos_creados"]) or "[dim]Ninguno[/dim]"
    deps = "\n".join(f"• {d}" for d in mem["dependencias_instaladas"]) or "[dim]Ninguna[/dim]"
    pasos = "\n".join(f"{i}. {p}" for i, p in enumerate(mem["pasos_realizados"][-10:], 1)) or "[dim]Ninguno[/dim]"

    tabla.add_row("Archivos creados/mod.", archivos)
    tabla.add_row("Dependencias instaladas", deps)
    tabla.add_row("Pasos realizados", pasos)

    console.print()
    console.print(tabla)
    console.print()

# ==========================================================
# 4. HISTORIAL DE TERMINAL (Comandos, Salidas, Errores, Duración)
# ==========================================================
def registrar_historial_terminal(comando, codigo_salida, salida, duracion_seg, estado="completado"):
    os.makedirs(APP_DIR, exist_ok=True)
    registro = {
        "timestamp": datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
        "cwd": os.getcwd(),
        "comando": comando,
        "codigo_salida": codigo_salida,
        "duracion_segundos": round(duracion_seg, 2),
        "estado": estado,
        "salida": salida[:3000]
    }
    try:
        with open(TERMINAL_LOG_FILE, "a", encoding="utf-8") as f:
            f.write(json.dumps(registro, ensure_ascii=False) + "\n")
    except Exception:
        pass

def mostrar_historial_terminal(limite=15):
    if not os.path.isfile(TERMINAL_LOG_FILE):
        console.print("[yellow]Aún no se han ejecutado comandos en la terminal.[/yellow]\n")
        return
    try:
        with open(TERMINAL_LOG_FILE, "r", encoding="utf-8") as f:
            lineas = f.readlines()[-limite:]
    except Exception as e:
        console.print(f"[bold red]Error al leer el historial:[/bold red] {e}\n")
        return

    if not lineas:
        console.print("[yellow]El historial de terminal está vacío.[/yellow]\n")
        return

    tabla = Table(title=f"📜 Historial de Terminal (Últimos {len(lineas)} comandos)", border_style="cyan")
    tabla.add_column("Hora", style="dim", width=10)
    tabla.add_column("Comando", style="bold white")
    tabla.add_column("Estado / Código", justify="center", width=16)
    tabla.add_column("Duración", justify="right", style="cyan", width=10)
    tabla.add_column("Resumen de Salida / Error", style="dim")

    for linea in lineas:
        try:
            item = json.loads(linea)
            hora = item.get("timestamp", "")[-8:]
            cmd = item.get("comando", "")
            code = item.get("codigo_salida", -1)
            est = item.get("estado", "")
            dur = f"{item.get('duracion_segundos', 0):.2f}s"
            resumen = item.get("salida", "").replace("\n", " ").strip()[:65]
            if est == "timeout":
                badge = "[bold red]TIMEOUT (5m)[/bold red]"
            elif est == "segundo_plano":
                badge = "[bold yellow]BG (Activo)[/bold yellow]"
            elif code == 0:
                badge = "[bold green]OK (0)[/bold green]"
            else:
                badge = f"[bold red]ERR ({code})[/bold red]"
            tabla.add_row(hora, cmd[:40], badge, dur, resumen)
        except Exception:
            continue

    console.print()
    console.print(tabla)
    console.print(f"[dim]Registro completo guardado en: {TERMINAL_LOG_FILE}[/dim]\n")

# ==========================================================
# 5. EVALUACIÓN DE RIESGO / OPERACIONES PELIGROSAS
# ==========================================================
def evaluar_peligrosidad_comando(comando):
    """Analiza si un comando representa un riesgo destructivo o crítico y devuelve la razón."""
    for patron, motivo in REGLAS_PELIGRO:
        if re.search(patron, comando, re.IGNORECASE):
            return True, motivo
    return False, None

# ==========================================================
# ANIMACIÓN ONDA BRAILLE + COUNTDOWN 5 MINUTOS + ASYNC BG
# ==========================================================
def generar_frame_onda(tick):
    phase = (tick * 0.24) % (math.pi * 2)
    dots = [[False] * 6 for _ in range(4)]
    for x in range(6):
        y = (0.5 - math.sin(((x + 0.5) / 6.0) * 7.2257 - phase) * 0.42) * 3.0
        r = max(0, min(3, round(y)))
        dots[r][x] = True

    out = ""
    for c in range(3):
        mask = 0
        for dy in range(4):
            for dx in range(2):
                if dots[dy][c * 2 + dx]:
                    mask |= BRAILLE_MAP[dy][dx]
        out += chr(0x2800 + mask)
    return out

def render_onda_animada(tick, mensaje_estado, extra_info=""):
    onda = generar_frame_onda(tick)
    t = Text()
    t.append(f"{onda} ", style="bold #10b981")
    t.append(mensaje_estado, style="bold cyan")
    if extra_info:
        t.append(f"  {extra_info}", style="bold yellow")
    return t

def terminar_arbol_procesos(proc):
    """Finaliza de forma segura un proceso y sus subprocesos si excede el timeout."""
    try:
        if sys.platform == "win32":
            subprocess.run(["taskkill", "/F", "/T", "/PID", str(proc.pid)],
                           stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        else:
            os.killpg(os.getpgid(proc.pid), signal.SIGTERM)
            time.sleep(0.3)
            if proc.poll() is None:
                os.killpg(os.getpgid(proc.pid), signal.SIGKILL)
    except Exception:
        try:
            proc.kill()
        except Exception:
            pass

def monitorear_proceso_bg(proc_id, proc, comando, inicio_ts):
    """Hilo en segundo plano que sigue trabajando si el usuario desacopla un comando largo."""
    try:
        stdout_data, stderr_data = proc.communicate(timeout=TIMEOUT_MAXIMO_SEGUNDOS)
        duracion = time.time() - inicio_ts
        salida = ""
        if stdout_data:
            salida += f"STDOUT:\n{stdout_data}\n"
        if stderr_data:
            salida += f"STDERR:\n{stderr_data}\n"
        if not salida.strip():
            salida = "(Finalizó sin salida en pantalla)"
        PROCESOS_BG[proc_id]["estado"] = "finalizado"
        PROCESOS_BG[proc_id]["codigo"] = proc.returncode
        PROCESOS_BG[proc_id]["salida"] = salida
        PROCESOS_BG[proc_id]["duracion"] = round(duracion, 2)
        registrar_historial_terminal(comando, proc.returncode, salida, duracion, estado="bg_completado")
        analizar_y_registrar_tarea(comando, proc.returncode, salida)
    except subprocess.TimeoutExpired:
        terminar_arbol_procesos(proc)
        duracion = time.time() - inicio_ts
        PROCESOS_BG[proc_id]["estado"] = "timeout"
        PROCESOS_BG[proc_id]["codigo"] = -1
        PROCESOS_BG[proc_id]["salida"] = "Proceso terminado por exceder el límite de 5 minutos (05:00)."
        PROCESOS_BG[proc_id]["duracion"] = round(duracion, 2)
        registrar_historial_terminal(comando, -1, "Timeout de 5 minutos alcanzado en segundo plano.", duracion, estado="timeout")

def mostrar_procesos_bg():
    if not PROCESOS_BG:
        console.print("[yellow]No hay procesos en segundo plano registrados en esta sesión.[/yellow]\n")
        return

    tabla = Table(title="⚙️ Procesos Asíncronos en Segundo Plano", border_style="cyan")
    tabla.add_column("ID", justify="center", style="bold yellow")
    tabla.add_column("PID", justify="center", style="dim")
    tabla.add_column("Comando", style="white")
    tabla.add_column("Estado", justify="center")
    tabla.add_column("Tiempo / Salida", style="dim")

    for pid_key, info in PROCESOS_BG.items():
        est = info["estado"]
        if est == "ejecutando":
            transcurrido = int(time.time() - info["inicio"])
            restante = max(0, TIMEOUT_MAXIMO_SEGUNDOS - transcurrido)
            badge = "[bold green]● Trabajando[/bold green]"
            detalle = f"Restante: {formatear_tiempo(restante)}"
        elif est == "finalizado":
            code = info.get("codigo", 0)
            badge = f"[cyan]✔ Terminado ({code})[/cyan]"
            detalle = info.get("salida", "").replace("\n", " ")[:55]
        else:
            badge = "[bold red]⏱ Timeout[/bold red]"
            detalle = "Excedió 05:00"

        tabla.add_row(str(pid_key), str(info["pid"]), info["comando"][:38], badge, detalle)

    console.print()
    console.print(tabla)
    console.print()

def ejecutar_comando_sistema(comando):
    """
    Ejecuta un comando con:
    - Countdown de 5 minutos máximo (05:00 -> 00:00)
    - Ejecución asíncrona no bloqueante (si tarda >12s o presionas Ctrl+C, pasa a segundo plano y sigue trabajando)
    - Registro en historial de terminal y memoria de tareas
    """
    console.print(Panel(f"[bold yellow]$ {comando}[/bold yellow]", title="⚡ Ejecutando en terminal", border_style="yellow", expand=False))

    inicio_ts = time.time()
    try:
        if sys.platform == "win32":
            proc = subprocess.Popen(
                comando,
                shell=True,
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                text=True,
                encoding="utf-8",
                errors="replace"
            )
        else:
            proc = subprocess.Popen(
                comando,
                shell=True,
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                text=True,
                encoding="utf-8",
                errors="replace",
                preexec_fn=os.setsid
            )
    except Exception as exc:
        duracion = time.time() - inicio_ts
        msg = f"Error al iniciar el comando: {exc}"
        console.print(f"[bold red]{msg}[/bold red]\n")
        registrar_historial_terminal(comando, -1, msg, duracion, estado="error")
        return -1, msg

    tick = 0
    desacoplado = False

    with Live(render_onda_animada(0, "Ejecutando proceso...", "[⏳ 05:00]"), console=console, refresh_per_second=16) as live:
        while proc.poll() is None:
            transcurrido = time.time() - inicio_ts
            restante = TIMEOUT_MAXIMO_SEGUNDOS - transcurrido

            # 3. Control de tiempo: Timeout máximo de 5 minutos (300 segundos)
            if restante <= 0:
                terminar_arbol_procesos(proc)
                live.update(Text(""))
                duracion = time.time() - inicio_ts
                msg = f"Error: Tiempo límite de 5 minutos (05:00) agotado. Proceso PID {proc.pid} detenido."
                console.print(f"[bold red]⏱ {msg}[/bold red]\n")
                registrar_historial_terminal(comando, -1, msg, duracion, estado="timeout")
                return -1, msg

            countdown_str = f"[⏳ {formatear_tiempo(restante)}]"
            if transcurrido >= 10:
                estado_txt = "Proceso largo en curso (Ctrl+C para enviar a 2do plano)..."
            else:
                estado_txt = "Ejecutando proceso en terminal..."

            live.update(render_onda_animada(tick, estado_txt, countdown_str))
            tick += 1

            try:
                time.sleep(0.06)
            except KeyboardInterrupt:
                # 2. Ejecución asíncrona: pasar a segundo plano sin bloquear la conversación
                desacoplado = True
                live.update(Text(""))
                break

        if not desacoplado:
            live.update(Text(""))

    if desacoplado:
        proc_id = len(PROCESOS_BG) + 1
        PROCESOS_BG[proc_id] = {
            "pid": proc.pid,
            "comando": comando,
            "inicio": inicio_ts,
            "estado": "ejecutando",
            "codigo": None,
            "salida": "",
            "duracion": 0
        }
        hilo_bg = threading.Thread(
            target=monitorear_proceso_bg,
            args=(proc_id, proc, comando, inicio_ts),
            daemon=True
        )
        hilo_bg.start()

        duracion_parcial = time.time() - inicio_ts
        registrar_historial_terminal(comando, 0, f"Movido a segundo plano (ID #{proc_id}, PID {proc.pid})", duracion_parcial, estado="segundo_plano")
        msg_bg = (
            f"Proceso largo enviado a segundo plano (Tarea #{proc_id} | PID {proc.pid}). "
            "Sigue trabajando de forma asíncrona (límite 5 min). Usa /procesos para ver su avance."
        )
        console.print(Panel(f"[bold cyan]🔄 {msg_bg}[/bold cyan]", border_style="cyan", expand=False))
        console.print()
        return 0, msg_bg

    stdout_data, stderr_data = proc.communicate()
    duracion = time.time() - inicio_ts

    salida = ""
    if stdout_data:
        salida += f"STDOUT:\n{stdout_data}\n"
    if stderr_data:
        salida += f"STDERR:\n{stderr_data}\n"
    if not salida.strip():
        salida = "(El comando finalizó sin salida en pantalla)"

    if len(salida) > 6000:
        salida = salida[:6000] + "\n... [SALIDA TRUNCADA POR LONGITUD] ..."

    resumen = f"Código de salida: {proc.returncode} | Duración: {duracion:.2f}s\n{salida}"
    console.print(Panel(resumen.strip(), title=f"📋 Resultado del comando ({duracion:.2f}s)", border_style="dim", expand=False))
    console.print()

    registrar_historial_terminal(comando, proc.returncode, salida, duracion, estado="completado" if proc.returncode == 0 else "error")
    analizar_y_registrar_tarea(comando, proc.returncode, salida)

    return proc.returncode, resumen

# ==========================================================
# GESTIÓN DE ACTUALIZACIONES, OLLAMA Y MEMORIA PERSISTENTE
# ==========================================================
def verificar_y_actualizar(forzar=False):
    script_nombre = obtener_script_instalador_so()
    url_script = f"{GITHUB_RAW_BASE}/{script_nombre}"

    console.print(f"[cyan]🔍 Buscando actualizaciones en GitHub para [bold]{detectar_so()}[/bold]...[/cyan]")
    console.print(f"[dim]Archivo objetivo: {script_nombre} (Versión local: v{VERSION})[/dim]")

    try:
        resp = requests.get(url_script, timeout=10)
        if resp.status_code == 404:
            console.print(f"[bold red]Error:[/bold red] No se encontró [cyan]{script_nombre}[/cyan] en el repositorio de GitHub.\n")
            return
        resp.raise_for_status()
        contenido_remoto = resp.text
    except Exception as e:
        console.print(f"[bold red]Error de conexión con GitHub:[/bold red] {e}\n")
        return

    match_ver = re.search(r'CONEJO_VERSION\s*=\s*["\']?([0-9]+\.[0-9]+\.[0-9]+)["\']?', contenido_remoto)
    if not match_ver:
        match_ver = re.search(r'VERSION\s*=\s*["\']([0-9]+\.[0-9]+\.[0-9]+)["\']', contenido_remoto)

    version_remota = match_ver.group(1) if match_ver else None

    if version_remota:
        console.print(f"[cyan]📦 Versión disponible en GitHub:[/cyan] [bold green]v{version_remota}[/bold green]")
        if not forzar and parsear_version(version_remota) <= parsear_version(VERSION):
            console.print(f"[green]✔ Ya tienes la última versión instalada (v{VERSION}).[/green]\n")
            return
    else:
        console.print("[yellow]⚠ No se detectó etiqueta de versión en el script remoto.[/yellow]")
        if not forzar:
            console.print("[dim]Usa [bold]/actualizar --forzar[/bold] si deseas reinstalar de todos modos.[/dim]\n")
            return

    console.print(f"\n[bold yellow]⚡ Descargando e iniciando actualización automática ({script_nombre})...[/bold yellow]\n")

    try:
        if sys.platform == "win32":
            update_dir = os.path.join(APP_DIR, "update")
            os.makedirs(update_dir, exist_ok=True)
            ruta_script = os.path.abspath(os.path.join(update_dir, script_nombre))
            with open(ruta_script, "w", encoding="utf-8-sig", newline="\r\n") as f:
                f.write(contenido_remoto)

            comando_una_linea = f'Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass && {ruta_script}'
            console.print(Panel(
                f"[bold green]✔ Actualización descargada correctamente en:[/bold green]\n"
                f"[cyan]{ruta_script}[/cyan]\n\n"
                f"[bold yellow]Para completar la actualización en Windows, copia y ejecuta este comando en tu terminal PowerShell:[/bold yellow]\n\n"
                f"[bold white]{comando_una_linea}[/bold white]",
                title="🪟 Instrucción de Actualización (Windows)",
                border_style="cyan",
                expand=False
            ))
            console.print()
            return

        tmp_dir = tempfile.mkdtemp(prefix="conejo_update_")
        ruta_script = os.path.join(tmp_dir, script_nombre)
        with open(ruta_script, "w", encoding="utf-8", newline="\n") as f:
            f.write(contenido_remoto)

        if "com.termux" in os.environ.get("PREFIX", ""):
            os.chmod(ruta_script, 0o755)
            os.execvp("/data/data/com.termux/files/usr/bin/bash", ["/data/data/com.termux/files/usr/bin/bash", ruta_script])
        else:
            os.chmod(ruta_script, 0o755)
            os.execvp("bash", ["bash", ruta_script])
    except Exception as e:
        console.print(f"[bold red]Error al preparar/ejecutar el actualizador:[/bold red] {e}\n")

def instalar_modelo_ollama(nombre_modelo, session):
    nombre_modelo = nombre_modelo.strip()
    if not nombre_modelo:
        console.print("[yellow]Especifica el modelo a instalar. Ejemplo: [bold]/instalar qwen2.5-coder:3b[/bold][/yellow]\n")
        return None

    console.print(f"[cyan]⬇️ Solicitando descarga de [bold white]{nombre_modelo}[/bold white] en Ollama...[/cyan]")

    estado_pull = {
        "status": "Conectando con registro de Ollama...",
        "porcentaje": "",
        "finalizado": False,
        "error": None
    }

    def _pull_worker():
        try:
            with requests.post(OLLAMA_PULL_URL, json={"name": nombre_modelo, "stream": True}, stream=True, timeout=600) as r:
                if r.status_code != 200:
                    estado_pull["error"] = f"HTTP {r.status_code}: {r.text}"
                    return
                for linea in r.iter_lines():
                    if linea:
                        datos = json.loads(linea.decode("utf-8"))
                        if "error" in datos:
                            estado_pull["error"] = datos["error"]
                            return
                        st = datos.get("status", "")
                        total = datos.get("total", 0)
                        completed = datos.get("completed", 0)
                        if total > 0:
                            pct = (completed / total) * 100
                            mb_done = completed / (1024 ** 2)
                            mb_tot = total / (1024 ** 2)
                            estado_pull["porcentaje"] = f" ({pct:.1f}% - {mb_done:.0f}/{mb_tot:.0f} MB)"
                        else:
                            estado_pull["porcentaje"] = ""
                        if st:
                            estado_pull["status"] = st
        except Exception as exc:
            estado_pull["error"] = str(exc)
        finally:
            estado_pull["finalizado"] = True

    hilo = threading.Thread(target=_pull_worker, daemon=True)
    hilo.start()

    tick = 0
    with Live(render_onda_animada(0, estado_pull["status"]), console=console, refresh_per_second=16) as live:
        while not estado_pull["finalizado"]:
            msg = f"{estado_pull['status']}{estado_pull['porcentaje']}"
            live.update(render_onda_animada(tick, msg))
            tick += 1
            time.sleep(0.06)
        live.update(Text(""))

    if estado_pull["error"]:
        console.print(f"[bold red]✖ Error al instalar '{nombre_modelo}':[/bold red] {estado_pull['error']}\n")
        return None

    console.print(f"[green]✔ Modelo [bold]{nombre_modelo}[/bold] instalado correctamente en Ollama.[/green]")
    resp = session.prompt([('class:prompt', f'¿Deseas activar {nombre_modelo} ahora mismo? [S/n]: ')]).strip().lower()
    if resp in ["", "s", "si", "sí", "y", "yes"]:
        return nombre_modelo
    console.print()
    return None

def desinstalar_modelo_ollama(nombre_modelo, modelo_actual, session):
    nombre_modelo = nombre_modelo.strip()
    if not nombre_modelo:
        modelos = listar_modelos(modelo_actual, mostrar_pie=False)
        if not modelos:
            return None
        entrada = session.prompt([('class:prompt', f'Escribe el número del modelo que quieres desinstalar [1-{len(modelos)}] (Enter para cancelar): ')]).strip()
        if not entrada:
            console.print("[dim]✖ Operación cancelada.[/dim]\n")
            return None
        if not entrada.isdigit():
            console.print("[yellow]✖ Debes escribir un número válido de la lista.[/yellow]\n")
            return None
        idx = int(entrada)
        if not (1 <= idx <= len(modelos)):
            console.print(f"[yellow]✖ Número fuera de rango. Elige entre 1 y {len(modelos)}.[/yellow]\n")
            return None
        nombre_modelo = modelos[idx - 1].get("name", "")
    elif nombre_modelo.isdigit():
        modelos = obtener_modelos_locales()
        idx = int(nombre_modelo)
        if 1 <= idx <= len(modelos):
            nombre_modelo = modelos[idx - 1].get("name", "")
        else:
            console.print(f"[yellow]✖ Número fuera de rango. Elige entre 1 y {len(modelos)}.[/yellow]\n")
            return None

    if not validar_modelo(nombre_modelo):
        console.print(f"[red]✖ El modelo '[bold]{nombre_modelo}[/bold]' no está instalado localmente en Ollama.[/red]\n")
        return None

    es_activo = (nombre_modelo == modelo_actual or f"{nombre_modelo}:latest" == modelo_actual or nombre_modelo == f"{modelo_actual}:latest")
    aviso_activo = "\n[bold red]⚠ Este es el modelo que tienes ACTIVO en este momento.[/bold red]" if es_activo else ""

    console.print(Panel(
        f"[bold yellow]Se eliminará permanentemente del disco el modelo:[/bold yellow] [bold white]{nombre_modelo}[/bold white]{aviso_activo}",
        title="🗑️ Desinstalar Modelo de Ollama",
        border_style="yellow",
        expand=False
    ))
    resp = session.prompt([('class:prompt', f'¿Confirmas eliminar {nombre_modelo}? [s/N]: ')]).strip().lower()
    if resp not in ["s", "si", "sí", "y", "yes"]:
        console.print("[dim]✖ Operación cancelada.[/dim]\n")
        return None

    try:
        r = requests.delete(OLLAMA_DELETE_URL, json={"name": nombre_modelo}, timeout=30)
        if r.status_code == 200:
            console.print(f"[green]✔ Modelo [bold]{nombre_modelo}[/bold] desinstalado correctamente.[/green]\n")
            return nombre_modelo
        else:
            console.print(f"[bold red]✖ Error al desinstalar '{nombre_modelo}':[/bold red] HTTP {r.status_code} - {r.text}\n")
            return None
    except Exception as exc:
        console.print(f"[bold red]✖ Error de conexión con Ollama:[/bold red] {exc}\n")
        return None

def cargar_memoria_largo_plazo():
    if not os.path.isfile(MEMORY_FILE):
        return []
    try:
        with open(MEMORY_FILE, "r", encoding="utf-8") as f:
            data = json.load(f)
        return data.get("hechos", [])
    except Exception:
        return []

def guardar_hecho_memoria(nuevo_hecho):
    nuevo_hecho = nuevo_hecho.strip()
    if not nuevo_hecho:
        return False
    hechos = cargar_memoria_largo_plazo()
    if nuevo_hecho not in hechos:
        hechos.append(nuevo_hecho)
        hechos = hechos[-40:]
        os.makedirs(APP_DIR, exist_ok=True)
        with open(MEMORY_FILE, "w", encoding="utf-8") as f:
            json.dump({
                "ultima_actualizacion": datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
                "hechos": hechos
            }, f, indent=2, ensure_ascii=False)
        return True
    return False

def limpiar_sesion_temporal():
    try:
        if os.path.isfile(SESSION_LOG_FILE):
            os.remove(SESSION_LOG_FILE)
    except Exception:
        pass

def mostrar_memoria():
    hechos = cargar_memoria_largo_plazo()
    if not hechos:
        console.print("[yellow]La memoria persistente está vacía. Usa [bold]/recordar <dato>[/bold] o conversa con el asistente.[/yellow]\n")
        return
    tabla = Table(title=f"🧠 Memoria Persistente del Usuario ({MEMORY_FILE})", border_style="cyan")
    tabla.add_column("#", justify="right", style="dim")
    tabla.add_column("Dato / Preferencia Aprendida", style="white")
    for idx, hecho in enumerate(hechos, 1):
        tabla.add_row(str(idx), hecho)
    console.print()
    console.print(tabla)
    console.print("[dim]Esta memoria se comparte automáticamente entre todos los modelos instalados.[/dim]\n")

def asegurar_ollama_activo():
    try:
        requests.get(OLLAMA_BASE, timeout=1.5)
        return
    except requests.exceptions.RequestException:
        pass

    ollama_bin = shutil.which("ollama")
    if not ollama_bin and sys.platform == "darwin":
        for ruta_brew in ["/opt/homebrew/bin/ollama", "/usr/local/bin/ollama"]:
            if os.path.isfile(ruta_brew):
                ollama_bin = ruta_brew
                break

    if not ollama_bin:
        console.print("[bold red]Error:[/bold red] El binario 'ollama' no está instalado o no está en el PATH.")
        sys.exit(1)

    os.makedirs(APP_DIR, exist_ok=True)
    with Live(render_onda_animada(0, "Despertando motor local de Ollama..."), console=console, refresh_per_second=16) as live:
        try:
            with open(OLLAMA_LOG, "a", encoding="utf-8") as log_file:
                if sys.platform == "win32":
                    creation_flags = subprocess.DETACHED_PROCESS | subprocess.CREATE_NEW_PROCESS_GROUP | subprocess.CREATE_NO_WINDOW
                    subprocess.Popen(
                        [ollama_bin, "serve"],
                        stdout=log_file,
                        stderr=log_file,
                        creationflags=creation_flags
                    )
                else:
                    subprocess.Popen(
                        [ollama_bin, "serve"],
                        stdout=log_file,
                        stderr=log_file,
                        start_new_session=True
                    )
        except Exception as e:
            live.update(Text(""))
            console.print(f"[bold red]Error al intentar arrancar Ollama:[/bold red] {e}")
            sys.exit(1)

        for tick in range(150):
            time.sleep(0.1)
            live.update(render_onda_animada(tick, "Despertando motor local de Ollama..."))
            if tick % 5 == 0:
                try:
                    requests.get(OLLAMA_BASE, timeout=0.6)
                    live.update(Text(""))
                    return
                except requests.exceptions.RequestException:
                    continue

    console.print("[bold red]Error:[/bold red] Ollama tardó demasiado en responder.")
    console.print(f"Revisa el registro en [cyan]{OLLAMA_LOG}[/cyan] o ejecuta [cyan]ollama serve[/cyan] manualmente.")
    sys.exit(1)

def cargar_configuracion():
    os.makedirs(APP_DIR, exist_ok=True)
    if not os.path.isfile(CONFIG_FILE):
        try:
            with open(CONFIG_FILE, "w", encoding="utf-8") as f:
                json.dump(DEFAULT_CONFIG, f, indent=2, ensure_ascii=False)
        except Exception:
            pass
        return DEFAULT_CONFIG.copy()
    try:
        with open(CONFIG_FILE, "r", encoding="utf-8-sig") as f:
            datos = json.load(f)
        config = DEFAULT_CONFIG.copy()
        config.update(datos)
        return config
    except Exception:
        return DEFAULT_CONFIG.copy()

def construir_system_prompt(base_prompt, modo_agente, modo_lite=False, skill_nombre=None, modo_voz=False):
    bloque_voz = "\n\nREGLA DE VOZ ACTIVA: Tus respuestas se leerán en voz alta. NO uses ningún emoji, emoticono ni símbolos decorativos." if modo_voz else ""
    bloque_skill = ""
    if skill_nombre:
        contenido_sk = cargar_contenido_skill(skill_nombre)
        if contenido_sk:
            bloque_skill = f"\n\nSKILL ESPECIALIZADA ({skill_nombre}):\n{contenido_sk}"

    if modo_lite:
        if not modo_agente:
            return f"Responde directo y conciso en español.{bloque_voz}{bloque_skill}"
        return f"{INSTRUCCIONES_AGENTE_LITE.format(os_name=detectar_so(), cwd=os.getcwd())}{bloque_voz}{bloque_skill}"

    hechos = cargar_memoria_largo_plazo()
    bloque_memoria = ""
    if hechos:
        lista_hechos = "\n".join(f"- {h}" for h in hechos[-15:])
        bloque_memoria = f"\n\nPreferencias del usuario:\n{lista_hechos}"

    tareas = cargar_memoria_tareas()
    bloque_tareas = ""
    if any(tareas.values()):
        partes = []
        if tareas["archivos_creados"]:
            partes.append("Archivos: " + ", ".join(tareas["archivos_creados"][-10:]))
        if tareas["dependencias_instaladas"]:
            partes.append("Paquetes: " + ", ".join(tareas["dependencias_instaladas"][-10:]))
        if tareas["pasos_realizados"]:
            partes.append("Pasos previos: " + " | ".join(tareas["pasos_realizados"][-4:]))
        bloque_tareas = "\n\nContexto de sesión:\n" + "\n".join(partes)

    if not modo_agente:
        return f"{base_prompt}{bloque_memoria}{bloque_voz}{bloque_skill}"

    extra = INSTRUCCIONES_AGENTE.format(os_name=detectar_so(), cwd=os.getcwd())
    return f"{base_prompt}{bloque_memoria}{bloque_tareas}{bloque_voz}{bloque_skill}\n\n{extra}"

class ConejoCompleter(Completer):
    def __init__(self):
        self.path_completer = PathCompleter(expanduser=True)

    def get_completions(self, document, complete_event):
        texto = document.text_before_cursor
        if texto.startswith("/") and " " not in texto:
            for cmd, desc in COMANDOS_INTERNOS.items():
                if cmd.startswith(texto.lower()):
                    yield Completion(cmd, start_position=-len(texto), display_meta=desc)
            return
        if texto.lower().startswith("/archivo ") or texto.lower().startswith("/guardar "):
            prefijo = texto.split(" ", 1)[1]
            sub_doc = document.__class__(prefijo, len(prefijo))
            for comp in self.path_completer.get_completions(sub_doc, complete_event):
                yield comp
            return
        if texto.lower().startswith("/modelo ") or texto.lower().startswith("/desinstalar "):
            prefijo = texto.split(" ", 1)[1].lower()
            for m in obtener_modelos_locales():
                nombre = m.get("name", "")
                if nombre.lower().startswith(prefijo):
                    tamano_gb = m.get("size", 0) / (1024 ** 3)
                    yield Completion(nombre, start_position=-len(prefijo), display_meta=f"{tamano_gb:.2f} GB")
            return
        if texto.lower().startswith("/instalar "):
            prefijo = texto.split(" ", 1)[1].lower()
            for nombre, desc in MODELOS_SUGERIDOS.items():
                if nombre.lower().startswith(prefijo):
                    yield Completion(nombre, start_position=-len(prefijo), display_meta=desc)
            return
        if texto.lower().startswith("/skill "):
            prefijo = texto.split(" ", 1)[1].lower()
            if "off".startswith(prefijo):
                yield Completion("off", start_position=-len(prefijo), display_meta="Desactiva la skill fija actual")
            for nombre, info in listar_skills_disponibles().items():
                if nombre.lower().startswith(prefijo):
                    yield Completion(nombre, start_position=-len(prefijo), display_meta=info["descripcion"])


# ==========================================================
# COMANDO /FETCH (Estilo Neofetch / Fastfetch)
# ==========================================================
def obtener_info_sistema_fetch(modelo_actual, temperatura_actual, modo_agente, auto_ejecutar, modo_lite, skill_activa):
    import platform
    import getpass

    usuario = getpass.getuser()
    host = platform.node() or "localhost"
    os_info = f"{platform.system()} {platform.release()}"
    try:
        if os.path.isfile("/etc/os-release"):
            with open("/etc/os-release", "r", encoding="utf-8") as f:
                for line in f:
                    if line.startswith("PRETTY_NAME="):
                        os_info = line.split("=", 1)[1].strip().strip('"')
                        break
    except Exception:
        pass

    arch = platform.machine() or "desconocida"
    python_ver = platform.python_version()
    shell_env = os.path.basename(os.environ.get("SHELL", os.environ.get("ComSpec", "terminal")))

    # Memoria RAM del sistema (Linux / macOS / fallback)
    ram_str = "N/D"
    try:
        if os.path.isfile("/proc/meminfo"):
            mem_total = mem_avail = 0
            with open("/proc/meminfo", "r", encoding="utf-8") as f:
                for line in f:
                    if line.startswith("MemTotal:"):
                        mem_total = int(line.split()[1]) / (1024 ** 2)
                    elif line.startswith("MemAvailable:"):
                        mem_avail = int(line.split()[1]) / (1024 ** 2)
            if mem_total > 0:
                usada = max(0.0, mem_total - mem_avail)
                ram_str = f"{usada:.1f} GB / {mem_total:.1f} GB"
        elif sys.platform == "darwin":
            out_mem = subprocess.check_output(["sysctl", "-n", "hw.memsize"], text=True).strip()
            ram_str = f"{int(out_mem) / (1024 ** 3):.1f} GB Total"
    except Exception:
        pass

    # CPU
    cpu_str = platform.processor() or "CPU Local"
    try:
        if os.path.isfile("/proc/cpuinfo"):
            with open("/proc/cpuinfo", "r", encoding="utf-8") as f:
                for line in f:
                    if "model name" in line:
                        cpu_str = line.split(":", 1)[1].strip()
                        break
    except Exception:
        pass
    cpu_str = re.sub(r"\s+", " ", cpu_str)[:36]

    # Modelos Ollama y Skills
    modelos_loc = obtener_modelos_locales()
    num_modelos = len(modelos_loc)
    skills_disp = listar_skills_disponibles()
    num_skills = len(skills_disp)
    num_hechos = len(cargar_memoria_largo_plazo())

    modos = []
    modos.append("Agente ON" if modo_agente else "Chat")
    if auto_ejecutar:
        modos.append("Auto")
    if modo_lite:
        modos.append("Lite")
    estado_modos = " | ".join(modos)

    filas_info = [
        f"[bold cyan]{usuario}@{host}[/bold cyan]",
        "[dim]────────────────────────────────────────[/dim]",
        f"[bold yellow]CLI:[/bold yellow]         Conejo Blanco v{VERSION}",
        f"[bold yellow]SO:[/bold yellow]          {os_info} ({arch})",
        f"[bold yellow]CPU:[/bold yellow]         {cpu_str}",
        f"[bold yellow]RAM:[/bold yellow]         {ram_str}",
        f"[bold yellow]Shell:[/bold yellow]       {shell_env} | Python {python_ver}",
        f"[bold yellow]Directorio:[/bold yellow]  {os.getcwd()}",
        "",
        "[bold cyan]Motor IA & Agente Local[/bold cyan]",
        "[dim]────────────────────────────────────────[/dim]",
        f"[bold green]Motor:[/bold green]       Ollama ({OLLAMA_BASE})",
        f"[bold green]Modelo:[/bold green]      {modelo_actual} (Temp: {temperatura_actual})",
        f"[bold green]Instalados:[/bold green]  {num_modelos} modelos locales",
        f"[bold green]Modo:[/bold green]        {estado_modos}",
        f"[bold green]Skills:[/bold green]      {num_skills} disponibles ({skill_activa or 'Auto'})",
        f"[bold green]Memoria:[/bold green]     {num_hechos} hechos persistentes",
        f"[bold green]Timeout:[/bold green]     {TIMEOUT_MAXIMO_SEGUNDOS}s (05:00 max)",
        "",
        "[on #0f172a]   [/on #0f172a][on #ef4444]   [/on #ef4444][on #10b981]   [/on #10b981][on #f59e0b]   [/on #f59e0b][on #3b82f6]   [/on #3b82f6][on #a855f7]   [/on #a855f7][on #06b6d4]   [/on #06b6d4][on #f8fafc]   [/on #f8fafc]"
    ]
    return filas_info

def mostrar_fetch(modelo_actual, temperatura_actual, modo_agente, auto_ejecutar, modo_lite, skill_activa):
    art_lines = [line.rstrip() for line in RABBIT_BIG_ART.splitlines() if line.strip()]
    info_lines = obtener_info_sistema_fetch(
        modelo_actual, temperatura_actual, modo_agente, auto_ejecutar, modo_lite, skill_activa
    )

    tabla = Table.grid(padding=(0, 3))
    tabla.add_column(justify="left", no_wrap=True)
    tabla.add_column(justify="left", overflow="fold")

    total_rows = max(len(art_lines), len(info_lines))
    pad_top = max(0, (total_rows - len(info_lines)) // 2)
    info_padded = ([""] * pad_top) + info_lines

    for idx in range(total_rows):
        art_cell = Text(art_lines[idx] if idx < len(art_lines) else "", style="bold bright_white", no_wrap=True)
        info_cell = Text.from_markup(info_padded[idx] if idx < len(info_padded) else "")
        tabla.add_row(art_cell, info_cell)

    console.print()
    console.print(tabla)
    console.print()

def mostrar_banner(modelo_actual, temperatura, modo_agente, auto_ejecutar, modo_lite=False, skill_activa=None):
    estado_agente = "[bold green]ON[/bold green]" if modo_agente else "[dim]OFF[/dim]"
    estado_auto = "[bold red]AUTO[/bold red]" if auto_ejecutar else "[cyan]MANUAL[/cyan]"
    estado_lite = " | [bold magenta]LITE: ON[/bold magenta]" if modo_lite else ""
    estado_skill = f" | [bold green]Skill:[/bold green] {skill_activa}" if skill_activa else ""
    num_hechos = len(cargar_memoria_largo_plazo())
    activos_bg = sum(1 for p in PROCESOS_BG.values() if p["estado"] == "ejecutando")
    bg_str = f" | [bold yellow]BG:[/bold yellow] {activos_bg}" if activos_bg > 0 else ""

    voz_cmd_str = "" if es_termux() else "[bold yellow]/voz[/bold yellow] | "
    banner_text = Text.from_markup(
        f"[bold bright_white]{ASCII_ART}[/bold bright_white]  [dim]v{VERSION}[/dim]\n\n"
        f"[bold cyan]Modelo:[/bold cyan] {modelo_actual} | [bold cyan]Temp:[/bold cyan] {temperatura} | "
        f"[bold cyan]Agente:[/bold cyan] {estado_agente} ({estado_auto}){estado_lite}{estado_skill} | [bold cyan]Memoria:[/bold cyan] {num_hechos}{bg_str}\n"
        f"[dim]Comandos (Tab):[/dim] [bold yellow]/agente[/bold yellow] | [bold yellow]/lite[/bold yellow] | {voz_cmd_str}[bold yellow]/auto[/bold yellow] | "
        f"[bold yellow]/skills[/bold yellow] | [bold yellow]/tareas[/bold yellow] | [bold yellow]/historial[/bold yellow] | [bold yellow]/procesos[/bold yellow]\n"
        f"[dim]Sistema:[/dim]         [bold yellow]/fetch[/bold yellow] | [bold yellow]/instalar[/bold yellow] | [bold yellow]/desinstalar[/bold yellow] | [bold yellow]/modelos[/bold yellow] | [bold yellow]/modelo[/bold yellow] | "
        f"[bold yellow]/memoria[/bold yellow] | [bold yellow]/guardar[/bold yellow] | [bold yellow]/actualizar[/bold yellow] | [bold yellow]/limpiar[/bold yellow] | [bold yellow]/salir[/bold yellow]"
    )
    console.print(Panel(banner_text, border_style="cyan", expand=False))
    console.print()

def mostrar_config(modelo_actual, temperatura, system_prompt):
    tabla = Table(title=f"Configuración Activa ({CONFIG_FILE})", border_style="cyan")
    tabla.add_column("Parámetro", style="bold yellow")
    tabla.add_column("Valor Actual", style="white")
    tabla.add_row("Versión CLI", f"v{VERSION}")
    tabla.add_row("Sistema detectado", detectar_so())
    tabla.add_row("Instalador asignado", obtener_script_instalador_so())
    tabla.add_row("Modelo activo", modelo_actual)
    tabla.add_row("Temperatura", str(temperatura))
    tabla.add_row("Timeout máximo", f"{TIMEOUT_MAXIMO_SEGUNDOS}s (05:00)")
    tabla.add_row("Hechos en memoria", str(len(cargar_memoria_largo_plazo())))
    tabla.add_row("System Prompt Base", system_prompt)
    console.print()
    console.print(tabla)
    console.print("[dim]Edita ~/.conejo_blanco/config.json para cambiar tus valores permanentes.[/dim]\n")

def obtener_modelos_locales():
    try:
        r = requests.get(OLLAMA_TAGS_URL, timeout=3)
        r.raise_for_status()
        return r.json().get("models", [])
    except Exception:
        return []

def listar_modelos(modelo_actual, mostrar_pie=True):
    modelos = obtener_modelos_locales()
    if not modelos:
        console.print("[yellow]No se encontraron modelos descargados en Ollama.[/yellow]\n")
        return []
    tabla = Table(title="Modelos Locales en Ollama", border_style="cyan")
    tabla.add_column("#", justify="right", style="bold yellow", width=4)
    tabla.add_column("Estado", justify="center", style="green")
    tabla.add_column("Nombre del Modelo", style="bold white")
    tabla.add_column("Tamaño", justify="right", style="cyan")
    tabla.add_column("Parámetros", style="dim")
    for idx, m in enumerate(modelos, 1):
        nombre = m.get("name", "desconocido")
        tamano_gb = m.get("size", 0) / (1024 ** 3)
        detalles = m.get("details", {})
        info_extra = f"{detalles.get('parameter_size', '?')} ({detalles.get('quantization_level', '?')})"
        activo = "● Activo" if nombre == modelo_actual or nombre == f"{modelo_actual}:latest" else ""
        tabla.add_row(str(idx), activo, nombre, f"{tamano_gb:.2f} GB", info_extra)
    console.print()
    console.print(tabla)
    if mostrar_pie:
        console.print("[dim]Usa [bold yellow]/instalar <modelo>[/bold yellow] para descargar uno nuevo o [bold yellow]/desinstalar[/bold yellow] para eliminar.[/dim]\n")
    else:
        console.print()
    return modelos

def seleccionar_modelo_por_numero(modelo_actual, session):
    modelos = listar_modelos(modelo_actual, mostrar_pie=False)
    if not modelos:
        return None
    entrada = session.prompt([('class:prompt', f'Escribe el número del modelo al que quieres cambiar [1-{len(modelos)}] (Enter para cancelar): ')]).strip()
    if not entrada:
        console.print("[dim]Cambio de modelo cancelado.[/dim]\n")
        return None
    if not entrada.isdigit():
        console.print("[yellow]✖ Debes escribir un número válido de la lista.[/yellow]\n")
        return None
    idx = int(entrada)
    if not (1 <= idx <= len(modelos)):
        console.print(f"[yellow]✖ Número fuera de rango. Elige entre 1 y {len(modelos)}.[/yellow]\n")
        return None
    elegido = modelos[idx - 1].get("name", "")
    if elegido == modelo_actual or elegido == f"{modelo_actual}:latest":
        console.print(f"[cyan]ℹ Ya tienes activo el modelo [bold]{elegido}[/bold].[/cyan]\n")
        return None
    return elegido

def validar_modelo(nombre_modelo):
    nombres = [m.get("name", "") for m in obtener_modelos_locales()]
    return nombre_modelo in nombres or f"{nombre_modelo}:latest" in nombres

def leer_archivo(ruta):
    ruta_expandida = os.path.expanduser(ruta)
    if not os.path.isfile(ruta_expandida):
        console.print(f"[bold red]Error:[/bold red] No se encontró el archivo '{ruta}'.")
        sys.exit(1)
    with open(ruta_expandida, "r", encoding="utf-8", errors="replace") as f:
        return f.read()

def exportar_markdown(mensajes, modelo_actual, temperatura, nombre_archivo=None):
    conversacion = [m for m in mensajes if m.get("role") != "system"]
    if not conversacion:
        console.print("[yellow]No hay mensajes en la conversación actual para guardar.[/yellow]\n")
        return

    ahora = datetime.now()
    if not nombre_archivo:
        nombre_archivo = f"conejo_blanco_{ahora.strftime('%Y-%m-%d_%H-%M-%S')}.md"
    elif not nombre_archivo.endswith(".md"):
        nombre_archivo += ".md"

    ruta_salida = os.path.abspath(os.path.expanduser(nombre_archivo))
    try:
        os.makedirs(os.path.dirname(ruta_salida), exist_ok=True)
        with open(ruta_salida, "w", encoding="utf-8") as f:
            f.write("# 🐇 Sesión de Conejo Blanco CLI\n\n")
            f.write(f"- **Fecha y hora:** {ahora.strftime('%Y-%m-%d %H:%M:%S')}\n")
            f.write(f"- **Sistema:** {detectar_so()}\n")
            f.write(f"- **Modelo activo:** `{modelo_actual}` (Temperatura: `{temperatura}`)\n\n")
            f.write("---\n\n")
            for msg in conversacion:
                rol = msg.get("role")
                contenido = msg.get("content", "")
                if rol == "user":
                    f.write(f"### 👤 Usuario\n\n{contenido}\n\n")
                elif rol == "assistant":
                    f.write(f"### 🤖 Conejo Blanco (`{modelo_actual}`)\n\n{contenido}\n\n")
                f.write("---\n\n")
        console.print(f"[green]✔ Conversación exportada en:[/green] [bold cyan]{ruta_salida}[/bold cyan]\n")
    except Exception as e:
        console.print(f"[bold red]Error al guardar el archivo:[/bold red] {e}\n")

def consultar_modelo(mensajes, modelo, temperatura, modo_lite=False):
    payload = {
        "model": modelo,
        "messages": mensajes,
        "stream": True,
        "keep_alive": "10m",
        "options": {
            "temperature": temperatura,
            "num_ctx": 1024 if modo_lite else 2048
        }
    }

    estado_stream = {
        "texto": "",
        "primer_token": False,
        "finalizado": False,
        "error": None,
        "not_found": False
    }

    def _leer_stream():
        try:
            with requests.post(OLLAMA_CHAT_URL, json=payload, stream=True) as r:
                if r.status_code == 404:
                    estado_stream["not_found"] = True
                    return
                r.raise_for_status()
                for linea in r.iter_lines():
                    if linea:
                        datos = json.loads(linea.decode('utf-8'))
                        fragmento = datos.get("message", {}).get("content", "")
                        if fragmento:
                            estado_stream["texto"] += fragmento
                            estado_stream["primer_token"] = True
        except Exception as exc:
            estado_stream["error"] = exc
        finally:
            estado_stream["finalizado"] = True

    hilo = threading.Thread(target=_leer_stream, daemon=True)
    hilo.start()

    tick = 0
    with Live(render_onda_animada(0, f"Procesando con {modelo}..."), console=console, refresh_per_second=16) as live:
        while not estado_stream["finalizado"]:
            texto_actual = estado_stream["texto"]
            vista_limpia = re.sub(r"<RECORDAR>.*?(?:</RECORDAR>|$)", "", texto_actual, flags=re.DOTALL | re.IGNORECASE).strip()
            if not estado_stream["primer_token"]:
                live.update(render_onda_animada(tick, f"Procesando con {modelo}..."))
            elif "<PLAN>" in texto_actual and "</PLAN>" not in texto_actual:
                live.update(render_onda_animada(tick, "Elaborando plan de acción..."))
            elif "<EJECUTAR>" in texto_actual:
                live.update(render_onda_animada(tick, "Preparando comando de terminal..."))
            else:
                vista_sin_tags = re.sub(r"<PLAN>.*?</PLAN>", "", vista_limpia, flags=re.DOTALL | re.IGNORECASE).strip()
                live.update(Markdown(vista_sin_tags + " ▌"))
            tick += 1
            time.sleep(0.06)

        if estado_stream["not_found"]:
            live.update(Text(""))
            console.print(f"[bold red]Error:[/bold red] El modelo '[yellow]{modelo}[/yellow]' no está instalado.")
            console.print(f"Instálalo con: [cyan]/instalar {modelo}[/cyan]\n")
            return None

        if estado_stream["error"] is not None:
            live.update(Text(""))
            raise estado_stream["error"]

        respuesta_final = estado_stream["texto"]
        vista_final_limpia = re.sub(r"<RECORDAR>.*?</RECORDAR>", "", respuesta_final, flags=re.DOTALL | re.IGNORECASE).strip()
        if "<EJECUTAR>" in respuesta_final or "<PLAN>" in respuesta_final:
            live.update(Text(""))
        else:
            live.update(Markdown(vista_final_limpia))

    return estado_stream["texto"]

def normalizar_comando(cmd):
    return re.sub(r"\s+", " ", cmd.strip())

def extraer_plan_accion(respuesta):
    match = re.search(r"<PLAN>(.*?)(?:</PLAN>|<EJECUTAR>|$)", respuesta, re.DOTALL | re.IGNORECASE)
    if match:
        plan = match.group(1).strip()
        if plan:
            return plan
    return None

def extraer_comando_agente(respuesta):
    match = re.search(r"<EJECUTAR>(.*?)(?:</EJECUTAR>|$)", respuesta, re.DOTALL | re.IGNORECASE)
    if match:
        cmd = match.group(1).strip()
        cmd = re.sub(r"^```(?:bash|sh|zsh|powershell)?\s*|\s*```$", "", cmd, flags=re.IGNORECASE).strip()
        if cmd:
            return cmd

    match_md = re.search(r"```(?:bash|sh|zsh|powershell)?\s*\n(.*?)\n```", respuesta, re.DOTALL | re.IGNORECASE)
    if match_md:
        return match_md.group(1).strip()

    return None

def procesar_turno_agente(mensajes, modelo_actual, temperatura_actual, modo_agente, auto_ejecutar, session, base_prompt, modo_lite=False, modo_voz=False):
    max_iteraciones = 8
    iteracion = 0
    temp_efectiva = min(temperatura_actual, 0.15) if modo_agente else temperatura_actual

    historial_comandos = {}
    ultimo_error_firma = None
    fallos_consecutivos = 0
    plan_mostrado = False

    while iteracion < max_iteraciones:
        iteracion += 1

        mensajes_envio = list(mensajes)
        if modo_agente and historial_comandos:
            lista_prev = ", ".join(f"`{c}`" for c in historial_comandos.keys())
            mensajes_envio.append({
                "role": "system",
                "content": f"No repitas comandos ya ejecutados: {lista_prev}."
            })

        respuesta = consultar_modelo(mensajes_envio, modelo_actual, temp_efectiva, modo_lite=modo_lite)
        if respuesta is None:
            mensajes.pop()
            return

        for match_rec in re.finditer(r"<RECORDAR>(.*?)</RECORDAR>", respuesta, re.DOTALL | re.IGNORECASE):
            dato = match_rec.group(1).strip()
            if guardar_hecho_memoria(dato):
                console.print(f"[dim cyan]🧠 Memoria actualizada: {dato}[/dim cyan]")
                mensajes[0]["content"] = construir_system_prompt(base_prompt, modo_agente, modo_lite)

        respuesta_limpia = re.sub(r"<RECORDAR>.*?</RECORDAR>", "", respuesta, flags=re.DOTALL | re.IGNORECASE).strip()

        if modo_agente and not modo_lite and not plan_mostrado:
            plan_texto = extraer_plan_accion(respuesta_limpia)
            if plan_texto:
                console.print(Panel(
                    Markdown(plan_texto),
                    title="📋 Plan de Acción del Agente",
                    border_style="cyan",
                    expand=False
                ))
                # Mostrar explicación breve si el modelo escribió texto fuera de las etiquetas
                texto_explicativo = re.sub(r"<PLAN>.*?</PLAN>", "", respuesta_limpia, flags=re.DOTALL | re.IGNORECASE)
                texto_explicativo = re.sub(r"<EJECUTAR>.*?(?:</EJECUTAR>|$)", "", texto_explicativo, flags=re.DOTALL | re.IGNORECASE).strip()
                if texto_explicativo:
                    console.print(Markdown(texto_explicativo))
                console.print()
                plan_mostrado = True

        mensajes.append({"role": "assistant", "content": respuesta_limpia})

        if not modo_agente:
            console.print()
            if modo_voz:
                hablar_respuesta_tts(respuesta_limpia)
            return

        comando = extraer_comando_agente(respuesta_limpia)
        if not comando:
            if plan_mostrado and iteracion == 1:
                mensajes.append({
                    "role": "user",
                    "content": "Ahora ejecuta el Paso 1 respondiendo ÚNICAMENTE con <EJECUTAR>comando</EJECUTAR>."
                })
                continue
            console.print()
            if modo_voz:
                hablar_respuesta_tts(respuesta_limpia)
            return

        cmd_norm = normalizar_comando(comando)
        veces_ejecutado = historial_comandos.get(cmd_norm, 0)

        if veces_ejecutado >= 1:
            console.print(f"[bold yellow]🛡️ Protección anti-bucle:[/bold yellow] El agente intentó repetir `[white]{comando}[/white]`.")
            if veces_ejecutado >= 2:
                console.print("[bold red]🛑 Bucle detectado:[/bold red] Deteniendo ejecución autónoma para evitar ciclos infinitos.\n")
                mensajes.append({
                    "role": "user",
                    "content": (
                        f"SISTEMA: Ejecución detenida porque intentaste repetir `{comando}` múltiples veces. "
                        "Explica al usuario qué lograste hasta ahora y qué problema impidió continuar."
                    )
                })
                resp_cierre = consultar_modelo(mensajes, modelo_actual, temp_efectiva)
                if resp_cierre:
                    mensajes.append({"role": "assistant", "content": resp_cierre})
                console.print()
                return

            historial_comandos[cmd_norm] = veces_ejecutado + 1
            mensajes.append({
                "role": "user",
                "content": (
                    f"ADVERTENCIA ANTI-BUCLE: El comando `{comando}` YA fue ejecutado anteriormente y ya tienes su resultado arriba. "
                    "ESTÁ PROHIBIDO volver a ejecutarlo. Usa un comando DIFERENTE para avanzar o entrega la respuesta final en texto."
                )
            })
            continue

        # 5. Modo de confirmación: pedir autorización SIEMPRE si es operación peligrosa, incluso en modo /auto
        es_peligroso, motivo_peligro = evaluar_peligrosidad_comando(comando)
        autorizado = auto_ejecutar

        if es_peligroso:
            console.print(Panel(
                f"[bold red]⚠️ OPERACIÓN POTENCIALMENTE PELIGROSA DETECTADA[/bold red]\n\n"
                f"[bold white]Comando:[/bold white] [yellow]{comando}[/yellow]\n"
                f"[bold white]Motivo de riesgo:[/bold white] {motivo_peligro}\n"
                f"[dim]La confirmación obligatoria está activa incluso en modo automático (/auto).[/dim]",
                title="🚨 Alerta de Seguridad",
                border_style="red",
                expand=False
            ))
            resp_usuario = session.prompt([('class:prompt', '¿Confirmas que deseas ejecutar esta operación riesgosa? [s/N]: ')]).strip().lower()
            autorizado = resp_usuario in ['s', 'si', 'sí', 'y', 'yes']
        elif not auto_ejecutar:
            console.print(f"[bold yellow]⚠ El agente solicita ejecutar:[/bold yellow] [bold white]{comando}[/bold white]")
            resp_usuario = session.prompt([('class:prompt', '¿Autorizar ejecución? [s/N]: ')]).strip().lower()
            autorizado = resp_usuario in ['s', 'si', 'sí', 'y', 'yes']

        if autorizado:
            historial_comandos[cmd_norm] = 1
            codigo_salida, salida_comando = ejecutar_comando_sistema(comando)

            if codigo_salida != 0:
                fallos_consecutivos += 1
                firma_actual = f"{codigo_salida}:{salida_comando[:200]}"
                if firma_actual == ultimo_error_firma or fallos_consecutivos >= 3:
                    console.print("[bold red]🛑 Protección anti-bucle:[/bold red] Múltiples fallos consecutivos sin progreso. Deteniendo ciclo.\n")
                    mensajes.append({
                        "role": "user",
                        "content": (
                            f"SALIDA DEL SISTEMA tras ejecutar `{comando}`:\n{salida_comando}\n\n"
                            "SISTEMA: Se detuvo la ejecución automática tras 3 errores consecutivos. "
                            "Resume claramente el error ocurrido y sugiere la solución al usuario sin emitir más etiquetas <EJECUTAR>."
                        )
                    })
                    resp_final = consultar_modelo(mensajes, modelo_actual, temp_efectiva)
                    if resp_final:
                        mensajes.append({"role": "assistant", "content": resp_final})
                    console.print()
                    return
                ultimo_error_firma = firma_actual
            else:
                fallos_consecutivos = 0
                ultimo_error_firma = None

            mensajes.append({
                "role": "user",
                "content": (
                    f"SALIDA DEL SISTEMA tras ejecutar `{comando}`:\n{salida_comando}\n\n"
                    "Analiza este resultado respecto al plan. Si hubo un error, corrígelo con un comando NUEVO. "
                    "Si falta el siguiente paso del plan, emite <EJECUTAR>nuevo_comando</EJECUTAR>. "
                    "Si todos los pasos del plan ya terminaron con éxito, entrega el resumen final en texto normal."
                )
            })
        else:
            console.print("[dim]✖ Ejecución rechazada por el usuario.[/dim]\n")
            historial_comandos[cmd_norm] = 2
            registrar_historial_terminal(comando, -2, "Rechazado por el usuario (alerta de seguridad/confirmación).", 0.0, estado="rechazado")
            mensajes.append({
                "role": "user",
                "content": f"Comando `{comando}` rechazado por el usuario por precaución. No vuelvas a pedirlo; busca una alternativa segura o detente."
            })

    console.print("[yellow]⚠ Se alcanzó el límite máximo de 8 pasos autónomos por turno.[/yellow]\n")

def iniciar_mensajes_limpios(base_prompt, modo_agente, modo_lite=False, skill_nombre=None):
    """Crea una sesión de conversación completamente nueva sin tareas ni comandos pendientes."""
    limpiar_sesion_temporal()
    limpiar_memoria_tareas()
    return [{"role": "system", "content": construir_system_prompt(base_prompt, modo_agente, modo_lite, skill_nombre)}]

def main():
    config = cargar_configuracion()

    parser = argparse.ArgumentParser(prog="conejo", description="Agente y Cliente CLI local para Ollama con memoria persistente.")
    parser.add_argument("prompt", nargs="*", help="Instrucción directa.")
    parser.add_argument("-m", "--model", default=config["default_model"], help="Modelo local.")
    parser.add_argument("-t", "--temperature", type=float, default=float(config["temperature"]), help="Temperatura.")
    parser.add_argument("-a", "--agent", action="store_true", help="Inicia con el modo agente activado.")
    parser.add_argument("--lite", action="store_true", help="Inicia en modo ultrarrápido sin memoria ni instrucciones pesadas.")
    if not es_termux():
        parser.add_argument("--voz", action="store_true", help="Inicia con el modo conversación por voz activado.")
    parser.add_argument("-y", "--yes", action="store_true", help="Autoriza automáticamente comandos seguros del agente.")
    parser.add_argument("-l", "--list-models", action="store_true", help="Lista modelos locales.")
    parser.add_argument("-f", "--file", action="append", help="Archivos de contexto.")
    parser.add_argument("--update", action="store_true", help="Verifica en GitHub si hay una nueva versión y actualiza.")
    parser.add_argument("--fetch", action="store_true", help="Muestra el resumen del sistema estilo Neofetch/Fastfetch.")
    parser.add_argument("-v", "--version", action="store_true", help="Muestra la versión instalada.")
    args = parser.parse_args()

    if args.version:
        console.print(f"Conejo Blanco CLI v{VERSION} ({detectar_so()})")
        return

    if args.update:
        verificar_y_actualizar(forzar=False)
        return

    asegurar_ollama_activo()
    inicializar_skills_por_defecto()

    modelo_actual = args.model
    temperatura_actual = args.temperature
    base_prompt = config["system_prompt"]
    modo_agente = args.agent
    modo_lite = args.lite
    modo_voz = False if es_termux() else getattr(args, "voz", False)
    auto_ejecutar = args.yes
    skill_fija = None

    if args.list_models:
        listar_modelos(modelo_actual)
        return

    if args.fetch:
        mostrar_fetch(modelo_actual, temperatura_actual, modo_agente, auto_ejecutar, modo_lite, skill_fija)
        return

    mensajes = iniciar_mensajes_limpios(base_prompt, modo_agente, modo_lite, skill_fija)

    contexto_extra = []
    if not sys.stdin.isatty():
        datos_pipe = sys.stdin.read().strip()
        if datos_pipe:
            contexto_extra.append(f"--- ENTRADA POR TUBERÍA (STDIN) ---\n{datos_pipe}")
    if args.file:
        for ruta in args.file:
            contexto_extra.append(f"--- ARCHIVO: {ruta} ---\n{leer_archivo(ruta)}")

    prompt_inicial = " ".join(args.prompt).strip()

    estilo_prompt = Style.from_dict({
        'prompt': 'ansicyan bold',
        'completion-menu.completion': 'bg:#1e1e1e #ffffff',
        'completion-menu.completion.current': 'bg:#00afaf #000000 bold',
        'completion-menu.meta.completion': 'bg:#1e1e1e #888888',
        'completion-menu.meta.completion.current': 'bg:#00afaf #111111',
    })
    session = PromptSession(
        style=estilo_prompt,
        history=FileHistory(HISTORY_FILE),
        completer=ConejoCompleter(),
        complete_while_typing=False
    )

    if prompt_inicial or contexto_extra:
        bloque_contexto = "\n\n".join(contexto_extra)
        mensaje_usuario = f"{bloque_contexto}\n\n{prompt_inicial}".strip()
        mensajes.append({"role": "user", "content": mensaje_usuario})
        console.print()
        procesar_turno_agente(mensajes, modelo_actual, temperatura_actual, modo_agente, auto_ejecutar, session, base_prompt, modo_lite, modo_voz)
        limpiar_sesion_temporal()
        return

    mostrar_banner(modelo_actual, temperatura_actual, modo_agente, auto_ejecutar, modo_lite)

    try:
        while True:
            try:
                if modo_agente and modo_lite:
                    prefijo_agente = "⚡🚀"
                elif modo_agente:
                    prefijo_agente = "⚡"
                elif modo_lite:
                    prefijo_agente = "🚀"
                else:
                    prefijo_agente = "❯"
                if modo_voz:
                    estado_stt, entrada = grabar_y_transcribir_stt(session)
                    if estado_stt in ("SALIR_VOZ", "ERROR_MIC"):
                        modo_voz = False
                        console.print("Modo Voz: [yellow]DESACTIVADO[/yellow]\n")
                        continue
                    if estado_stt != "OK" or not entrada:
                        continue
                else:
                    entrada = session.prompt([('class:prompt', f'[{modelo_actual}] {prefijo_agente} ')]).strip()

                if not entrada:
                    continue
                if entrada.lower() in ['/salir', 'exit', 'quit']:
                    mensajes.clear()
                    limpiar_sesion_temporal()
                    limpiar_memoria_tareas()
                    console.print("[dim]Sesión limpiada. Desconectando de la Matrix...[/dim]")
                    break
                if entrada.lower() == '/actualizar' or entrada.lower().startswith('/actualizar '):
                    forzar_act = "--forzar" in entrada.lower() or "-f" in entrada.lower()
                    verificar_y_actualizar(forzar=forzar_act)
                    continue
                if entrada.lower() == '/instalar' or entrada.lower().startswith('/instalar '):
                    modelo_a_instalar = entrada[9:].strip() if len(entrada) > 9 else ""
                    instalado = instalar_modelo_ollama(modelo_a_instalar, session)
                    if instalado:
                        modelo_actual = instalado
                        mensajes = iniciar_mensajes_limpios(base_prompt, modo_agente, modo_lite)
                        console.print(f"[green]✔ Modelo activo cambiado a [bold]{modelo_actual}[/bold] (nuevo chat limpio).[/green]\n")
                    continue
                if entrada.lower() == '/desinstalar' or entrada.lower().startswith('/desinstalar '):
                    modelo_a_borrar = entrada[12:].strip() if len(entrada) > 12 else ""
                    eliminado = desinstalar_modelo_ollama(modelo_a_borrar, modelo_actual, session)
                    if eliminado and (eliminado == modelo_actual or f"{eliminado}:latest" == modelo_actual or eliminado == f"{modelo_actual}:latest"):
                        restantes = obtener_modelos_locales()
                        if restantes:
                            modelo_actual = restantes[0].get("name", modelo_actual)
                            mensajes = iniciar_mensajes_limpios(base_prompt, modo_agente, modo_lite, skill_fija)
                            console.print(f"[cyan]ℹ Modelo activo cambiado automáticamente a [bold]{modelo_actual}[/bold].[/cyan]\n")
                        else:
                            console.print("[yellow]⚠ No quedan modelos locales instalados. Usa [bold]/instalar <modelo>[/bold] antes de chatear.[/yellow]\n")
                    continue
                if entrada.lower() == '/tareas':
                    mostrar_memoria_tareas()
                    continue
                if entrada.lower() == '/historial':
                    mostrar_historial_terminal()
                    continue
                if entrada.lower() == '/procesos':
                    mostrar_procesos_bg()
                    continue
                if entrada.lower() == '/agente':
                    modo_agente = not modo_agente
                    mensajes[0]["content"] = construir_system_prompt(base_prompt, modo_agente, modo_lite)
                    estado = "[bold green]ACTIVADO[/bold green]" if modo_agente else "[yellow]DESACTIVADO[/yellow]"
                    console.print(f"Modo Agente ejecutor: {estado}\n")
                    continue
                if entrada.lower() == '/lite':
                    modo_lite = not modo_lite
                    mensajes = iniciar_mensajes_limpios(base_prompt, modo_agente, modo_lite, skill_fija)
                    estado = "[bold magenta]ACTIVADO (ultrarrápido, sin memoria ni instrucciones pesadas)[/bold magenta]" if modo_lite else "[cyan]DESACTIVADO (modo completo)[/cyan]"
                    console.print(f"Modo Lite: {estado}\n")
                    continue
                if not es_termux() and entrada.lower() == '/instalar_voz':
                    instalar_modulo_voz()
                    continue
                if not es_termux() and entrada.lower() == '/microfono':
                    seleccionar_microfono(session)
                    continue
                if not es_termux() and entrada.lower() in ['/voz', 'desactivar voz', 'salir de voz']:
                    if not modo_voz and not verificar_dependencias_voz():
                        console.print("[yellow]⚠ El módulo de voz aún no está instalado.[/yellow]")
                        resp_v = session.prompt([('class:prompt', '¿Deseas instalar Faster-Whisper Base + Piper TTS ahora mismo (~220 MB)? [S/n]: ')]).strip().lower()
                        if resp_v in ["", "s", "si", "sí", "y", "yes"]:
                            if not instalar_modulo_voz():
                                continue
                        else:
                            continue
                    modo_voz = not modo_voz
                    estado = "[bold green]ACTIVADO (di 'Oye Conejo' para hablar; al guardar silencio se envía solo)[/bold green]" if modo_voz else "[yellow]DESACTIVADO[/yellow]"
                    console.print(f"Modo Voz: {estado}\n")
                    continue
                if entrada.lower() == '/skills':
                    mostrar_skills(skill_fija)
                    continue
                if entrada.lower().startswith('/crear_skill'):
                    nombre_sk = entrada[12:].strip() if len(entrada) > 12 else ""
                    crear_plantilla_skill(nombre_sk)
                    continue
                if entrada.lower() == '/skill' or entrada.lower().startswith('/skill '):
                    arg_sk = entrada[6:].strip() if len(entrada) > 6 else ""
                    if not arg_sk:
                        mostrar_skills(skill_fija)
                        continue
                    if arg_sk.lower() in ["off", "ninguna", "none", "quitar"]:
                        skill_fija = None
                        mensajes[0]["content"] = construir_system_prompt(base_prompt, modo_agente, modo_lite, None)
                        console.print("[cyan]✔ Skill fija desactivada (detección automática activa).[/cyan]\n")
                    elif arg_sk in listar_skills_disponibles():
                        skill_fija = arg_sk
                        mensajes[0]["content"] = construir_system_prompt(base_prompt, modo_agente, modo_lite, skill_fija)
                        console.print(f"[green]🧩 Skill activada en sesión:[/green] [bold]{skill_fija}[/bold]\n")
                    else:
                        console.print(f"[red]✖ La skill '{arg_sk}' no existe en {SKILLS_DIR}.[/red]")
                        console.print("[dim]Usa [bold]/skills[/bold] para ver las disponibles o [bold]/crear_skill <nombre>[/bold].[/dim]\n")
                    continue
                if entrada.lower() == '/auto':
                    auto_ejecutar = not auto_ejecutar
                    if auto_ejecutar and not modo_agente:
                        modo_agente = True
                        mensajes[0]["content"] = construir_system_prompt(base_prompt, modo_agente, modo_lite)
                    estado = "[bold red]AUTOMÁTICO (comandos peligrosos siguen pidiendo permiso)[/bold red]" if auto_ejecutar else "[cyan]MANUAL (pide confirmación)[/cyan]"
                    console.print(f"Ejecución de comandos: {estado}\n")
                    continue
                if entrada.lower() == '/memoria':
                    mostrar_memoria()
                    continue
                if entrada.lower().startswith('/recordar '):
                    dato = entrada[10:].strip()
                    if guardar_hecho_memoria(dato):
                        mensajes[0]["content"] = construir_system_prompt(base_prompt, modo_agente, modo_lite)
                        console.print(f"[green]🧠 Guardado en memoria permanente:[/green] [white]{dato}[/white]\n")
                    else:
                        console.print("[yellow]Ese dato ya estaba en memoria o está vacío.[/yellow]\n")
                    continue
                if entrada.lower() == '/olvidar':
                    if os.path.isfile(MEMORY_FILE):
                        os.remove(MEMORY_FILE)
                    mensajes[0]["content"] = construir_system_prompt(base_prompt, modo_agente, modo_lite)
                    console.print("[yellow]🧹 Memoria persistente de largo plazo borrada.[/yellow]\n")
                    continue
                if entrada.lower() == '/limpiar':
                    skill_fija = None
                    mensajes = iniciar_mensajes_limpios(base_prompt, modo_agente, modo_lite, None)
                    console.clear()
                    mostrar_banner(modelo_actual, temperatura_actual, modo_agente, auto_ejecutar, modo_lite, None)
                    console.print("[dim]✔ Conversación, skills y memoria de tareas reiniciadas desde cero.[/dim]\n")
                    continue
                if entrada.lower() in ['/fetch', '/neofetch', '/fastfetch']:
                    mostrar_fetch(modelo_actual, temperatura_actual, modo_agente, auto_ejecutar, modo_lite, skill_fija)
                    continue
                if entrada.lower() == '/config':
                    mostrar_config(modelo_actual, temperatura_actual, base_prompt)
                    continue
                if entrada.lower().startswith('/temp '):
                    try:
                        nueva_temp = float(entrada[6:].strip())
                        if 0.0 <= nueva_temp <= 2.0:
                            temperatura_actual = nueva_temp
                            console.print(f"[green]✔ Temperatura ajustada a [bold]{temperatura_actual}[/bold].[/green]\n")
                        else:
                            console.print("[yellow]Debe estar entre 0.0 y 2.0.[/yellow]\n")
                    except ValueError:
                        console.print("[yellow]Valor inválido. Ej: /temp 0.2[/yellow]\n")
                    continue
                if entrada.lower() in ['/modelos', '/models']:
                    elegido = seleccionar_modelo_por_numero(modelo_actual, session)
                    if elegido:
                        modelo_actual = elegido
                        mensajes = iniciar_mensajes_limpios(base_prompt, modo_agente, modo_lite, skill_fija)
                        console.print(f"[green]✔ Modelo cambiado a [bold]{modelo_actual}[/bold] (nuevo chat limpio iniciado).[/green]\n")
                    continue
                if entrada.lower() == '/guardar' or entrada.lower().startswith('/guardar '):
                    archivo_destino = entrada[8:].strip() if len(entrada) > 8 else None
                    exportar_markdown(mensajes, modelo_actual, temperatura_actual, archivo_destino)
                    continue
                if entrada.lower() == '/modelo' or entrada.lower().startswith('/modelo '):
                    nuevo_modelo = entrada[8:].strip() if len(entrada) > 8 else ""
                    if not nuevo_modelo:
                        elegido = seleccionar_modelo_por_numero(modelo_actual, session)
                        if elegido:
                            modelo_actual = elegido
                            mensajes = iniciar_mensajes_limpios(base_prompt, modo_agente, modo_lite, skill_fija)
                            console.print(f"[green]✔ Modelo cambiado a [bold]{modelo_actual}[/bold] (nuevo chat limpio iniciado).[/green]\n")
                        continue
                    if nuevo_modelo.isdigit():
                        modelos_loc = obtener_modelos_locales()
                        idx = int(nuevo_modelo)
                        if 1 <= idx <= len(modelos_loc):
                            nuevo_modelo = modelos_loc[idx - 1].get("name", "")
                    if validar_modelo(nuevo_modelo):
                        modelo_actual = nuevo_modelo
                        mensajes = iniciar_mensajes_limpios(base_prompt, modo_agente, modo_lite, skill_fija)
                        console.print(f"[green]✔ Modelo cambiado a [bold]{modelo_actual}[/bold] (nuevo chat limpio iniciado).[/green]\n")
                    else:
                        console.print(f"[red]✖ El modelo '{nuevo_modelo}' no está instalado.[/red]")
                        console.print(f"[dim]Descárgalo ahora con: [bold yellow]/instalar {nuevo_modelo}[/bold yellow][/dim]\n")
                    continue
                if entrada.lower().startswith('/archivo '):
                    ruta = os.path.expanduser(entrada[9:].strip())
                    if os.path.isfile(ruta):
                        contenido = leer_archivo(ruta)
                        mensajes.append({"role": "user", "content": f"Contenido del archivo '{ruta}':\n\n{contenido}"})
                        mensajes.append({"role": "assistant", "content": f"He leído `{ruta}`."})
                        console.print(f"[green]✔ Archivo '{ruta}' cargado.[/green]\n")
                    else:
                        console.print(f"[red]✖ Archivo no encontrado.[/red]\n")
                    continue

                skill_turno = skill_fija or detectar_skill_automatica(entrada)
                if skill_turno and not skill_fija:
                    console.print(f"[dim green]🧩 Skill detectada automáticamente: {skill_turno}[/dim green]")
                mensajes[0]["content"] = construir_system_prompt(base_prompt, modo_agente, modo_lite, skill_turno, modo_voz=modo_voz)
                mensajes.append({"role": "user", "content": entrada})
                console.print()
                procesar_turno_agente(mensajes, modelo_actual, temperatura_actual, modo_agente, auto_ejecutar, session, base_prompt, modo_lite, modo_voz)

            except KeyboardInterrupt:
                console.print("\n[dim]Usa /salir para cerrar o /limpiar para reiniciar el chat.[/dim]")
            except EOFError:
                mensajes.clear()
                limpiar_sesion_temporal()
                limpiar_memoria_tareas()
                break
            except Exception as e:
                console.print(f"\n[bold red]Error:[/bold red] {e}\n")
    finally:
        limpiar_sesion_temporal()

if __name__ == "__main__":
    main()

'@
Set-Content -Path $CliPyPath -Value $PythonCode -Encoding UTF8

$BinDir = Join-Path $AppDir "bin"
if (-not (Test-Path $BinDir)) { New-Item -ItemType Directory -Path $BinDir | Out-Null }

Remove-Item -Path (Join-Path $BinDir "conejo_blanco.cmd") -ErrorAction SilentlyContinue
$CmdLauncher = Join-Path $BinDir "conejo.cmd"
$CmdContent = "@echo off`r`n`"$PythonVenv`" `"$CliPyPath`" %*"
Set-Content -Path $CmdLauncher -Value $CmdContent -Encoding ASCII

$UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($UserPath -notlike "*$BinDir*") {
    $NewPath = if ($UserPath) { "$UserPath;$BinDir" } else { $BinDir }
    [Environment]::SetEnvironmentVariable("Path", $NewPath, "User")
    $env:Path += ";$BinDir"
}
Write-Host "✔ Scripts de ejecución actualizados correctamente." -ForegroundColor Green
Write-Host ""

Write-Host "========================================================================" -ForegroundColor Cyan
Write-Host "Elige la pildora correcta, ejecuta el comando conejo para iniciar" -ForegroundColor Green
Write-Host "========================================================================" -ForegroundColor Cyan

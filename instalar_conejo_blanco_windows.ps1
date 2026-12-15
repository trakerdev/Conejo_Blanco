$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$CONEJO_VERSION = "2.8.19"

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

Write-Host "=== CONEJO BLANCO v$CONEJO_VERSION INSTALLER / UPDATER (WINDOWS 10 / 11) ===" -ForegroundColor Cyan
Write-Host ""

Write-Host "Select language / Selecciona el idioma:" -ForegroundColor Yellow
Write-Host "  1) Español" -ForegroundColor Cyan
Write-Host "  2) English" -ForegroundColor Cyan
$OpcionIdioma = Read-Host "Choose [1/2] (default 1)"
if ($OpcionIdioma -eq "2") {
    $IdiomaElegido = "en"
    $MsgPrev = "ℹ Previous installation detected in $AppDir. Updating scripts while keeping your venv and memory."
    $MsgModelTitle = "Select the default local LLM model for Conejo Blanco:"
    $MsgModel1 = "  1) gemma2:2b          (Ultra-light ~1.6 GB, very fast)"
    $MsgModel2 = "  2) qwen2.5-coder:3b   (Specialized in code & terminal agent ~1.9 GB)"
    $MsgModelPrompt = "Choose [1/2] (default 1)"
    $MsgModelOk = "✔ Selected model:"
    $MsgNickPrompt = "Enter a short chat nickname (max. 10 chars)"
    $MsgNickErr = "⚠ Must be at most 10 characters. Try again."
    $MsgNickOk = "✔ Nickname set:"
    $MsgS1Run = "[Step 1/6] Checking Python 3 and Ollama..."
    $MsgS1Skip = "[Step 1/6] Skipping winget package installation (already installed)."
    $MsgS2Run = "[Step 2/6] Checking Ollama service..."
    $MsgS2Ok = "✔ Ollama engine active."
    $MsgS3Run = "[Step 3/6] Checking / pulling model"
    $MsgS3Ok = "✔ Model ready:"
    $MsgS4Run = "[Step 4/6] Checking Python virtual environment and dependencies..."
    $MsgS4Ok = "✔ Virtual environment ready."
    $MsgS5Run = "[Step 5/6] Saving selected model to $ConfigFile..."
    $MsgS5Ok = "✔ Configuration updated with"
    $MsgS6Run = "[Step 6/6] Updating CLI source code (cli.py) and global launcher..."
    $MsgS6Ok = "✔ Execution scripts updated."
    $MsgDone = "Choose the right pill, run conejo to start"
    $SysPromptDef = "You are a direct, accurate, and helpful technical assistant and terminal agent that replies in English."
} else {
    $IdiomaElegido = "es"
    $MsgPrev = "ℹ Instalación previa detectada en $AppDir. Se actualizarán los scripts manteniendo tu entorno y memoria."
    $MsgModelTitle = "Selecciona el modelo de IA local predeterminado para Conejo Blanco:"
    $MsgModel1 = "  1) gemma2:2b          (Ultraligero ~1.6 GB, muy rápido)"
    $MsgModel2 = "  2) qwen2.5-coder:3b   (Especializado en código y agente terminal ~1.9 GB)"
    $MsgModelPrompt = "Elige una opción [1/2] (por defecto 1)"
    $MsgModelOk = "✔ Modelo seleccionado:"
    $MsgNickPrompt = "Elige tu nickname corto para el chat (máx. 10 caracteres)"
    $MsgNickErr = "⚠ Debe tener máximo 10 caracteres. Intenta de nuevo."
    $MsgNickOk = "✔ Nickname configurado:"
    $MsgS1Run = $MsgS1Run
    $MsgS1Skip = $MsgS1Skip
    $MsgS2Run = $MsgS2Run
    $MsgS2Ok = $MsgS2Ok
    $MsgS3Run = "[Paso 3/6] Verificando / descargando el modelo"
    $MsgS3Ok = "✔ Modelo listo:"
    $MsgS4Run = $MsgS4Run
    $MsgS4Ok = $MsgS4Ok
    $MsgS5Run = $MsgS5Run
    $MsgS5Ok = "✔ Configuración actualizada con"
    $MsgS6Run = $MsgS6Run
    $MsgS6Ok = $MsgS6Ok
    $MsgDone = "Elige la pildora correcta, ejecuta el comando conejo para iniciar"
    $SysPromptDef = "Eres un asistente técnico y agente de terminal directo, preciso y útil que responde en español."
}
Write-Host ""

$ModoActualizacion = $false
if ((Test-Path $CliPyPath) -and (Test-Path $PythonVenv) -and (Get-Command ollama -ErrorAction SilentlyContinue)) {
    $ModoActualizacion = $true
    Write-Host $MsgPrev -ForegroundColor Green
    Write-Host ""
}

Write-Host $MsgModelTitle -ForegroundColor Yellow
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

$NickActual = "Traker"
if (Test-Path $ConfigFile) {
    try {
        $CfgObj = Get-Content -Path $ConfigFile -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($CfgObj.nickname) {
            $NickActual = ([string]$CfgObj.nickname).Trim()
            if ($NickActual.Length -gt 10) { $NickActual = $NickActual.Substring(0, 10) }
        }
    } catch {}
}
while ($true) {
    $NickInput = Read-Host $MsgNickPrompt
    $NickInput = ($NickInput -replace '\s+', '')
    if ([string]::IsNullOrWhiteSpace($NickInput)) {
        $NickElegido = if ($env:USERNAME) { $env:USERNAME.Substring(0, [Math]::Min(10, $env:USERNAME.Length)) } else { "Usuario" }
        break
    }
    if ($NickInput.Length -le 10) {
        $NickElegido = $NickInput
        break
    }
    Write-Host $MsgNickErr -ForegroundColor Yellow
}
Write-Host "$MsgNickOk $NickElegido" -ForegroundColor Green
Write-Host ""

if (-not $ModoActualizacion) {
    Write-Host $MsgS1Run -ForegroundColor Yellow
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
    Write-Host $MsgS1Skip -ForegroundColor Yellow
    Write-Host ""
}

if (-not (Test-Path $AppDir)) { New-Item -ItemType Directory -Path $AppDir | Out-Null }
Remove-Item -Path (Join-Path $AppDir "historial_sesiones.jsonl") -ErrorAction SilentlyContinue

Write-Host $MsgS2Run -ForegroundColor Yellow
if (-not (Get-Process -Name "ollama*" -ErrorAction SilentlyContinue)) {
    Start-Process -FilePath "ollama" -ArgumentList "serve" -WindowStyle Hidden
    Start-Sleep -Seconds 4
}
Write-Host $MsgS2Ok -ForegroundColor Green
Write-Host ""

Write-Host "$MsgS3Run ($ModeloElegido)..." -ForegroundColor Yellow
ollama pull $ModeloElegido
Write-Host "$MsgS3Ok $ModeloElegido" -ForegroundColor Green
Write-Host ""

Write-Host $MsgS4Run -ForegroundColor Yellow
if (-not (Test-Path $PythonVenv)) { python -m venv $VenvDir }
& $PipVenv install --quiet --upgrade pip
& $PipVenv install --quiet requests rich prompt_toolkit numpy sounddevice
Write-Host $MsgS4Ok -ForegroundColor Green
Write-Host ""

Write-Host $MsgS5Run -ForegroundColor Yellow
& $PythonVenv -c "import json, os, sys; cfg=sys.argv[1]; mod=sys.argv[2]; nick=sys.argv[3][:10]; lang=sys.argv[4] if len(sys.argv)>4 else 'es'; sp=sys.argv[5] if len(sys.argv)>5 else 'Eres un asistente técnico y agente de terminal directo, preciso y útil que responde en español.'; d={'language':lang,'nickname':nick,'default_model':mod,'temperature':0.3,'system_prompt':sp}; d.update(json.load(open(cfg,'r',encoding='utf-8-sig'))) if os.path.isfile(cfg) else None; d['default_model']=mod; d['nickname']=nick; d['language']=lang; d['system_prompt']=sp; json.dump(d,open(cfg,'w',encoding='utf-8'),indent=2,ensure_ascii=False)" "$ConfigFile" "$ModeloElegido" "$NickElegido" "$IdiomaElegido" "$SysPromptDef"
Write-Host "$MsgS5Ok $ModeloElegido." -ForegroundColor Green
Write-Host ""

Write-Host $MsgS6Run -ForegroundColor Yellow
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

VERSION = "2.8.19"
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
OLLAMA_LOG = os.path.join(APP_DIR, "ollama_serve.log")

TIMEOUT_MAXIMO_SEGUNDOS = 300  # 5 minutos máximo (countdown 05:00 -> 00:00)

DEFAULT_CONFIG = {
    "language": "es",
    "nickname": "Traker",
    "default_model": "gemma2:2b",
    "temperature": 0.3,
    "system_prompt": "Eres un asistente técnico y agente de terminal directo, preciso y útil que responde en español."
}

TEXTOS_UI = {
    "es": {
        "sys_prompt": "Eres un asistente técnico y agente de terminal directo, preciso y útil que responde en español.",
        "lite_chat": "Responde directo y conciso en español.",
        "agent_plan_title": "📋 Plan de Acción del Agente",
        "agent_step1": "Ahora ejecuta el Paso 1 respondiendo ÚNICAMENTE con <EJECUTAR>comando</EJECUTAR>.",
        "agent_loop_warn": "ADVERTENCIA ANTI-BUCLE: El comando `{cmd}` YA fue ejecutado anteriormente y ya tienes su resultado arriba. ESTÁ PROHIBIDO volver a ejecutarlo. Usa un comando DIFERENTE para avanzar o entrega la respuesta final en texto.",
        "agent_loop_stop": "SISTEMA: Ejecución detenida porque intentaste repetir `{cmd}` múltiples veces. Explica al usuario qué lograste hasta ahora y qué problema impidió continuar.",
        "agent_err_stop": "SALIDA DEL SISTEMA tras ejecutar `{cmd}`:\n{out}\n\nSISTEMA: Se detuvo la ejecución automática tras 3 errores consecutivos. Resume claramente el error ocurrido y sugiere la solución al usuario sin emitir más etiquetas <EJECUTAR>.",
        "agent_ok_next": "SALIDA DEL SISTEMA tras ejecutar `{cmd}`:\n{out}\n\nAnaliza este resultado respecto al plan. Si hubo un error, corrígelo con un comando NUEVO. Si falta el siguiente paso del plan, emite <EJECUTAR>nuevo_comando</EJECUTAR>. Si todos los pasos del plan ya terminaron con éxito, entrega el resumen final en texto normal.",
        "agent_rejected": "Comando `{cmd}` rechazado por el usuario por precaución. No vuelvas a pedirlo; busca una alternativa segura o detente.",
        "menu_cmd_label": "Comandos (Tab):",
        "menu_cmd_items": "/lite | /agente | /auto | /skills | /tareas | /historial | /procesos",
        "menu_sys_label": "Sistema:        ",
        "menu_sys_items": "/fetch | /instalar | /desinstalar | /modelos | /memoria | /guardar | /limpiar | /actualizar | /salir",
    },
    "en": {
        "sys_prompt": "You are a direct, accurate, and helpful technical assistant and terminal agent that replies in English.",
        "lite_chat": "Reply directly and concisely in English.",
        "agent_plan_title": "📋 Agent Action Plan",
        "agent_step1": "Now execute Step 1 by replying ONLY with <EJECUTAR>command</EJECUTAR>.",
        "agent_loop_warn": "ANTI-LOOP WARNING: Command `{cmd}` was ALREADY executed and its result is above. Re-running it is FORBIDDEN. Use a DIFFERENT command or provide the final answer.",
        "agent_loop_stop": "SYSTEM: Execution stopped because you tried to repeat `{cmd}` multiple times. Explain what was achieved and what blocked progress.",
        "agent_err_stop": "SYSTEM OUTPUT after running `{cmd}`:\n{out}\n\nSYSTEM: Auto-execution stopped after 3 consecutive errors. Summarize the error and suggest a fix without <EJECUTAR> tags.",
        "agent_ok_next": "SYSTEM OUTPUT after running `{cmd}`:\n{out}\n\nAnalyze this result against the plan. If there was an error, fix it with a NEW command. If another step is needed, emit <EJECUTAR>new_command</EJECUTAR>. Otherwise give the final summary.",
        "agent_rejected": "Command `{cmd}` was rejected by the user for safety. Do not ask for it again; find a safe alternative or stop.",
        "menu_cmd_label": "Commands (Tab):",
        "menu_cmd_items": "/lite | /agent | /auto | /skills | /task | /history | /processes",
        "menu_sys_label": "System:        ",
        "menu_sys_items": "/fetch | /install | /uninstall | /models | /memory | /save | /clear | /update | /exit",
    },
}

def obtener_idioma(config=None):
    cfg = config if isinstance(config, dict) else cargar_configuracion()
    lang = str(cfg.get("language") or "es").strip().lower()
    return "en" if lang.startswith("en") else "es"

def tr(key, lang=None, **kwargs):
    code = lang if lang in TEXTOS_UI else obtener_idioma()
    tpl = TEXTOS_UI[code].get(key, TEXTOS_UI["es"].get(key, key))
    return tpl.format(**kwargs) if kwargs else tpl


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

from rich.theme import Theme
CONEJO_THEME = Theme({
    "markdown.paragraph": "bright_white",
    "markdown.text": "bright_white",
    "markdown.item": "bright_white",
    "markdown.item.bullet": "bold #20ffc4",
    "markdown.item.number": "bold #20ffc4",
    "markdown.h1": "bold bright_white",
    "markdown.h2": "bold bright_white",
    "markdown.h3": "bold bright_white",
    "markdown.strong": "bold bright_white",
    "markdown.em": "italic bright_white",
    "markdown.block_quote": "bright_white",
    "markdown.code": "bold #20ffc4",
})
console = Console(theme=CONEJO_THEME)

COMANDOS_INTERNOS = {
    "/agente": "Activa/desactiva el modo agente ejecutor con plan de acción",
    "/lite": "Activa/desactiva el modo ultrarrápido (sin memoria pesada, ideal para respuestas al instante)",
    "/auto": "Activa/desactiva la ejecución automática (mantiene protección ante comandos peligrosos)",
    "/skills": "Lista las skills especializadas disponibles en ~/.conejo_blanco/skills/",
    "/skill": "Activa o desactiva una skill en la sesión actual (ej. /skill ffmpeg o /skill off)",
    "/crear_skill": "Crea una plantilla de skill nueva en ~/.conejo_blanco/skills/ (ej. /crear_skill nginx)",
    "/generarskill": "Genera automáticamente una skill completa con IA (ej. /generarskill wget)",
    "/generaskill": "Alias de /generarskill para crear una skill completa con IA",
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
    "/salir": "Limpia la sesión actual y cierra Conejo Blanco",
    "/agent": "Toggle executor agent mode with action plan",
    "/task": "Show session task memory (created files, installed packages, steps)",
    "/history": "Show executed terminal command history with duration and status",
    "/processes": "Show background processes and inspect their output",
    "/install": "Pull and install a new model in Ollama (e.g. /install qwen2.5-coder:3b)",
    "/uninstall": "List numbered models to choose one to remove from Ollama",
    "/models": "List installed models to switch the active model",
    "/model": "Switch active model and start a clean chat",
    "/memory": "Show remembered facts and user preferences",
    "/remember": "Save a permanent fact to memory",
    "/forget": "Clear long-term persistent memory",
    "/save": "Export current conversation to Markdown (.md)",
    "/clear": "Reset conversation and task memory from scratch",
    "/update": "Check GitHub for a new release and update this CLI",
    "/exit": "Clear current session and exit Conejo Blanco"
}

# Registro global de procesos asíncronos enviados a segundo plano
PROCESOS_BG = {}

def obtener_nickname(config=None):
    cfg = config if isinstance(config, dict) else cargar_configuracion()
    nick = str(cfg.get("nickname") or os.environ.get("USER") or os.environ.get("USERNAME") or "Usuario").strip()
    nick = re.sub(r"\s+", "", nick)[:10]
    return nick or "Usuario"

def es_termux():
    return "com.termux" in os.environ.get("PREFIX", "")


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
# NOTIFICACIONES SONORAS INTERACTIVAS UNIFICADAS (WAV CLIPS)
# ==========================================================
SONIDOS_DIR = os.path.join(APP_DIR, "sonidos")
SONIDOS_VERSION_TAG = "v2_44100hz"

EVENTOS_SONIDO = {
    # Tono 1: Usuario envía petición (Do5 -> Mi5, suave y definido)
    "envio": [(523.25, 0.075, 0.46), (659.25, 0.095, 0.52)],
    # Tono 2: La IA comienza a responder (Sol5 -> Si5, cristalino)
    "ia": [(783.99, 0.085, 0.50), (987.77, 0.115, 0.56)],
    # Tono 3: Turno terminado, listo para esperar al usuario (La4 -> Do5)
    "espera": [(440.00, 0.065, 0.42), (523.25, 0.085, 0.48)],
}

def _construir_archivo_wav(evento, ruta_wav):
    """Genera un archivo WAV PCM 16-bit 44.1kHz idéntico en todos los sistemas operativos."""
    import wave
    import struct

    fs = 44100
    notas = EVENTOS_SONIDO.get(evento, EVENTOS_SONIDO["envio"])

    # Silencio inicial breve para evitar cortes del driver de audio (especialmente en Windows)
    muestras = [0] * int(fs * 0.04)
    for freq, dur, amp in notas:
        total = int(fs * dur)
        for i in range(total):
            progreso = i / total
            # Envolvente Hann suave (sin clics al inicio ni al final)
            env = 0.5 * (1.0 - math.cos(2.0 * math.pi * progreso))
            # Fundamental + armónico sutil para calidez acústica en altavoces y audífonos
            onda = (0.88 * math.sin(2.0 * math.pi * freq * (i / fs)) +
                    0.12 * math.sin(2.0 * math.pi * (freq * 2.0) * (i / fs)))
            val = amp * env * onda
            muestras.append(max(-32767, min(32767, int(val * 32767))))
    muestras.extend([0] * int(fs * 0.05))

    os.makedirs(os.path.dirname(ruta_wav), exist_ok=True)
    with wave.open(ruta_wav, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(fs)
        wf.writeframes(struct.pack(f"<{len(muestras)}h", *muestras))

def asegurar_archivos_sonido():
    """Pre-genera los 3 clips WAV en ~/.conejo_blanco/sonidos/ (omitido en Termux)."""
    if es_termux():
        return
    os.makedirs(SONIDOS_DIR, exist_ok=True)
    marca = os.path.join(SONIDOS_DIR, ".version")
    regenerar = True
    if os.path.isfile(marca):
        try:
            with open(marca, "r", encoding="utf-8") as f:
                if f.read().strip() == SONIDOS_VERSION_TAG:
                    regenerar = False
        except Exception:
            pass

    for ev in EVENTOS_SONIDO:
        ruta = os.path.join(SONIDOS_DIR, f"{ev}.wav")
        if regenerar or not os.path.isfile(ruta) or os.path.getsize(ruta) < 100:
            try:
                _construir_archivo_wav(ev, ruta)
            except Exception:
                pass

    if regenerar:
        try:
            with open(marca, "w", encoding="utf-8") as f:
                f.write(SONIDOS_VERSION_TAG + "\n")
        except Exception:
            pass

def reproducir_tono(evento="envio"):
    """
    Reproduce el clip WAV correspondiente al evento ('envio', 'ia', 'espera')
    usando el motor nativo de audio de cada SO (deshabilitado en Termux para evitar pausas):
    - Windows: winsound.PlaySound (reproduce el WAV real, nunca el Beep del sistema)
    - macOS:   afplay
    - Linux:   pw-play / paplay / aplay
    """
    if es_termux():
        return
    try:
        ruta_wav = os.path.join(SONIDOS_DIR, f"{evento}.wav")
        if not os.path.isfile(ruta_wav):
            _construir_archivo_wav(evento, ruta_wav)

        if sys.platform == "win32":
            import winsound
            winsound.PlaySound(ruta_wav, winsound.SND_FILENAME | winsound.SND_NODEFAULT)
            return

        if sys.platform == "darwin":
            if shutil.which("afplay"):
                subprocess.run(["afplay", ruta_wav], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            return

        for bin_audio in ["pw-play", "paplay", "aplay"]:
            if shutil.which(bin_audio):
                subprocess.run([bin_audio, ruta_wav], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
                return
    except Exception:
        pass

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
""",
    "leerweb.md": """---
nombre: leerweb
descripcion: Descarga una URL, limpia etiquetas HTML/scripts/estilos y extrae solo texto legible para resumir o comprender
keywords: leerweb, leer web, url, http, https, pagina, articulo, resumir web, web
---
Cuando el usuario envíe una URL (por ejemplo `https://ejemplo.com`):
- Si ya recibiste en el contexto el bloque `[CONTENIDO WEB EXTRAÍDO]`, responde directo resumiendo, explicando o respondiendo preguntas sobre ese texto sin repetir comandos.
- Si necesitas consultar una URL adicional o actualizar el texto, usa un comando no interactivo con timeout corto (máx. 15s) y trunca a un máximo razonable de caracteres para no saturar el contexto.
""",
    "generarskill.md": """---
nombre: generarskill
descripcion: Genera y guarda una skill especializada en ~/.conejo_blanco/skills/ para cualquier herramienta o proceso
keywords: generarskill, generaskill, generar skill, nueva skill, crear skill
---
Eres un generador de skills para Conejo Blanco CLI.
Cuando se te pida generar o crear una skill para un `<proceso>` o herramienta (por ejemplo `wget`, `curl`, `ffmpeg`, `docker`):
1. Redacta el contenido Markdown completo de la skill con frontmatter YAML (`nombre`, `descripcion`, `keywords`) e instrucciones prácticas y comandos listos para usar.
2. **GUARDADO OBLIGATORIO DEL ARCHIVO** en la carpeta de skills del usuario:
   - **En Windows (CMD / PowerShell):** NO uses `cat << 'EOF'` ni `~` sin expandir porque `cmd.exe` falla con heredocs de Bash. Usa Python o PowerShell:
     `python -c "import pathlib; p=pathlib.Path.home()/'.conejo_blanco'/'skills'/'<proceso>.md'; p.parent.mkdir(parents=True, exist_ok=True); p.write_text('...', encoding='utf-8')"`
   - **En Linux / macOS / Android Termux:**
     `mkdir -p "$HOME/.conejo_blanco/skills" && cat << 'EOF' > "$HOME/.conejo_blanco/skills/<proceso>.md"`
3. Verifica que el archivo exista y confirma al usuario la ruta exacta donde quedó guardado.
"""
}

def inicializar_skills_por_defecto():
    os.makedirs(SKILLS_DIR, exist_ok=True)
    existentes = [f for f in os.listdir(SKILLS_DIR) if f.endswith(".md")]
    if not existentes:
        for fname, contenido in DEFAULT_SKILLS.items():
            try:
                with open(os.path.join(SKILLS_DIR, fname), "w", encoding="utf-8") as f:
                    f.write(contenido.strip() + "\n")
            except Exception:
                pass
    else:
        for fname in ("generarskill.md", "leerweb.md"):
            ruta_sk = os.path.join(SKILLS_DIR, fname)
            if not os.path.isfile(ruta_sk) and fname in DEFAULT_SKILLS:
                try:
                    with open(ruta_sk, "w", encoding="utf-8") as f:
                        f.write(DEFAULT_SKILLS[fname].strip() + "\n")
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

def generar_skill_con_ia(proceso, modelo_actual, temperatura_actual, session):
    """Genera una skill completa con IA para el proceso indicado y la guarda en ~/.conejo_blanco/skills/."""
    proceso_raw = proceso.strip()
    if not proceso_raw:
        console.print("[yellow]Especifica el proceso o herramienta. Ejemplo: [bold]/generarskill wget[/bold][/yellow]\n")
        return None

    nombre_limpio = re.sub(r"[^a-zA-Z0-9_-]", "_", proceso_raw.split()[0].lower())
    os.makedirs(SKILLS_DIR, exist_ok=True)
    ruta = os.path.join(SKILLS_DIR, f"{nombre_limpio}.md")

    console.print(f"[cyan]🧩 Generando skill especializada para [bold]{proceso_raw}[/bold] con {modelo_actual}...[/cyan]")

    # Si es una herramienta CLI en el sistema, obtener una vista rápida de --help para enriquecer al modelo
    ayuda_local = ""
    bin_path = shutil.which(proceso_raw.split()[0])
    if bin_path:
        try:
            res_h = subprocess.run([bin_path, "--help"], capture_output=True, text=True, timeout=3)
            salida_h = (res_h.stdout or res_h.stderr or "").strip()
            if salida_h:
                ayuda_local = f"\n\nReferencia rápida de `{proceso_raw.split()[0]} --help`:\n{salida_h[:1500]}"
        except Exception:
            pass

    prompt_sistema = (
        "Eres un experto en automatización de terminal y generador de skills para Conejo Blanco CLI. "
        "Genera ÚNICAMENTE el contenido de un archivo Markdown de skill (sin bloques ```markdown externos ni explicaciones fuera del archivo). "
        "Debe empezar exactamente con:\n"
        "---\n"
        f"nombre: {nombre_limpio}\n"
        "descripcion: <descripción en español de una línea>\n"
        f"keywords: {nombre_limpio}, <palabras clave separadas por coma>\n"
        "---\n"
        "Seguido de instrucciones prácticas en español y comandos listos para usar. "
        "Si la herramienta trabaja con URLs o red (como wget o curl), incluye instrucciones claras para recibir una URL del usuario, "
        "descargar/leer su contenido (por ejemplo a stdout con `-qO-` o archivo temporal) y extraer o procesar la información que el usuario pida."
    )

    mensajes_gen = [
        {"role": "system", "content": prompt_sistema},
        {"role": "user", "content": f"Crea la skill completa para: {proceso_raw}{ayuda_local}"}
    ]

    try:
        respuesta = consultar_modelo(mensajes_gen, modelo_actual, min(temperatura_actual, 0.25), modo_lite=False)
    except Exception as e:
        console.print(f"[bold red]Error al generar la skill:[/bold red] {e}\n")
        return None

    if not respuesta:
        return None

    contenido_md = respuesta.strip()
    contenido_md = re.sub(r"^```(?:markdown|md)?\s*|\s*```$", "", contenido_md, flags=re.IGNORECASE).strip()

    if not contenido_md.startswith("---"):
        contenido_md = (
            f"---\nnombre: {nombre_limpio}\n"
            f"descripcion: Skill especializada para {proceso_raw}\n"
            f"keywords: {nombre_limpio}\n---\n\n{contenido_md}"
        )

    os.makedirs(os.path.dirname(ruta), exist_ok=True)
    with open(ruta, "w", encoding="utf-8", newline="\n") as f:
        f.write(contenido_md + "\n")

    if not os.path.isfile(ruta) or os.path.getsize(ruta) == 0:
        console.print(f"[bold red]✖ No se pudo verificar el archivo de skill en:[/bold red] {ruta}\n")
        return None

    console.print(f"[green]✔ Skill [bold]{nombre_limpio}[/bold] generada y guardada en:[/green] [bold cyan]{ruta}[/bold cyan]\n")
    return nombre_limpio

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

def comando_usa_sudo_linux(comando):
    """Detecta si estamos en Linux (no Termux) y el comando invoca sudo."""
    if not sys.platform.startswith("linux") or es_termux():
        return False
    return bool(re.search(r"(^|[;&|\s(])sudo\b", comando))

def pedir_password_sudo_linux():
    """Solicita la contraseña de sudo ocultando caracteres y valida si ya hay caché de credenciales."""
    import getpass
    try:
        chk = subprocess.run(["sudo", "-n", "true"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        if chk.returncode == 0:
            return ""
    except Exception:
        pass

    console.print("[bold yellow]🔐 Este comando requiere privilegios de administrador (sudo) en Linux.[/bold yellow]")
    try:
        pwd = getpass.getpass("Contraseña de sudo: ")
        return pwd
    except (KeyboardInterrupt, EOFError):
        return None

def preparar_comando_sudo_linux(comando, password_sudo):
    """Inyecta sudo -S en las invocaciones de sudo para leer la contraseña desde stdin sin bloquear."""
    if password_sudo is None:
        return comando
    # Si ya tiene credenciales cacheadas (password_sudo == ""), usar sudo -n para evitar cuelgues
    if password_sudo == "":
        return re.sub(r"(^|[;&|\s(])sudo(?!\s+-[nSk])\b", r"\1sudo -n", comando)
    return re.sub(r"(^|[;&|\s(])sudo(?!\s+-[nSk])\b", r"\1sudo -S -p ''", comando)

def ejecutar_comando_sistema(comando):
    """
    Ejecuta un comando con:
    - Solicitud interactiva de contraseña si usa sudo en Linux
    - Countdown de 5 minutos máximo (05:00 -> 00:00)
    - Ejecución asíncrona no bloqueante (si tarda >10s o presionas Ctrl+C, pasa a segundo plano y sigue trabajando)
    - Registro en historial de terminal y memoria de tareas
    """
    console.print(Panel(f"[bold yellow]$ {comando}[/bold yellow]", title="⚡ Ejecutando en terminal", border_style="yellow", expand=False))

    usa_sudo = comando_usa_sudo_linux(comando)
    password_sudo = None
    comando_real = comando

    if usa_sudo:
        password_sudo = pedir_password_sudo_linux()
        if password_sudo is None:
            msg = "Ejecución cancelada: no se proporcionó contraseña de sudo."
            console.print(f"[dim]✖ {msg}[/dim]\n")
            registrar_historial_terminal(comando, -2, msg, 0.0, estado="rechazado")
            return -2, msg
        comando_real = preparar_comando_sudo_linux(comando, password_sudo)

    inicio_ts = time.time()
    try:
        if sys.platform == "win32":
            proc = subprocess.Popen(
                comando_real,
                shell=True,
                stdin=subprocess.PIPE if usa_sudo else None,
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                text=True,
                encoding="utf-8",
                errors="replace"
            )
        else:
            proc = subprocess.Popen(
                comando_real,
                shell=True,
                stdin=subprocess.PIPE if usa_sudo else None,
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                text=True,
                encoding="utf-8",
                errors="replace",
                preexec_fn=os.setsid
            )
        if usa_sudo and proc.stdin is not None:
            try:
                if password_sudo:
                    proc.stdin.write(password_sudo + "\n")
                proc.stdin.flush()
                proc.stdin.close()
            except Exception:
                pass
            finally:
                password_sudo = None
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

def construir_system_prompt(base_prompt, modo_agente, modo_lite=False, skill_nombre=None):
    bloque_skill = ""
    if skill_nombre:
        contenido_sk = cargar_contenido_skill(skill_nombre)
        if contenido_sk:
            bloque_skill = f"\n\nSKILL ESPECIALIZADA ({skill_nombre}):\n{contenido_sk}"

    if modo_lite:
        if not modo_agente:
            return f"{tr('lite_chat')}{bloque_skill}"
        return f"{INSTRUCCIONES_AGENTE_LITE.format(os_name=detectar_so(), cwd=os.getcwd())}{bloque_skill}"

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
        return f"{base_prompt}{bloque_memoria}{bloque_skill}"

    extra = INSTRUCCIONES_AGENTE.format(os_name=detectar_so(), cwd=os.getcwd())
    return f"{base_prompt}{bloque_memoria}{bloque_tareas}{bloque_skill}\n\n{extra}"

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
        if texto.lower().startswith(("/archivo ", "/guardar ", "/save ")):
            prefijo = texto.split(" ", 1)[1]
            sub_doc = document.__class__(prefijo, len(prefijo))
            for comp in self.path_completer.get_completions(sub_doc, complete_event):
                yield comp
            return
        if texto.lower().startswith(("/modelo ", "/model ", "/desinstalar ", "/uninstall ")):
            prefijo = texto.split(" ", 1)[1].lower()
            for m in obtener_modelos_locales():
                nombre = m.get("name", "")
                if nombre.lower().startswith(prefijo):
                    tamano_gb = m.get("size", 0) / (1024 ** 3)
                    yield Completion(nombre, start_position=-len(prefijo), display_meta=f"{tamano_gb:.2f} GB")
            return
        if texto.lower().startswith(("/instalar ", "/install ")):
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

def comprobar_actualizacion_inicio():
    """Consulta en GitHub si hay una versión más reciente (timeout breve para no retrasar el arranque)."""
    try:
        script_nombre = obtener_script_instalador_so()
        url_script = f"{GITHUB_RAW_BASE}/{script_nombre}"
        resp = requests.get(url_script, timeout=2.5)
        if resp.status_code != 200:
            return None
        contenido = resp.text
        match_ver = re.search(r'CONEJO_VERSION\s*=\s*["\']?([0-9]+\.[0-9]+\.[0-9]+)["\']?', contenido)
        if not match_ver:
            match_ver = re.search(r'VERSION\s*=\s*["\']([0-9]+\.[0-9]+\.[0-9]+)["\']', contenido)
        if match_ver:
            version_remota = match_ver.group(1)
            if parsear_version(version_remota) > parsear_version(VERSION):
                return version_remota
    except Exception:
        pass
    return None

def mostrar_banner(modelo_actual, temperatura, modo_agente, auto_ejecutar, modo_lite=False, skill_activa=None):
    estado_agente = "[bold green]ON[/bold green]" if modo_agente else "[dim]OFF[/dim]"
    estado_auto = "[bold red]AUTO[/bold red]" if auto_ejecutar else "[cyan]MANUAL[/cyan]"
    estado_lite = " | [bold magenta]LITE: ON[/bold magenta]" if modo_lite else ""
    estado_skill = f" | [bold green]Skill:[/bold green] {skill_activa}" if skill_activa else ""
    num_hechos = len(cargar_memoria_largo_plazo())
    activos_bg = sum(1 for p in PROCESOS_BG.values() if p["estado"] == "ejecutando")
    bg_str = f" | [bold yellow]BG:[/bold yellow] {activos_bg}" if activos_bg > 0 else ""

    lang_act = obtener_idioma()
    lbl_cmd = tr("menu_cmd_label", lang_act)
    lbl_sys = tr("menu_sys_label", lang_act)
    cmd_markup = " | ".join(f"[bold yellow]{c.strip()}[/bold yellow]" for c in tr("menu_cmd_items", lang_act).split("|"))
    sys_markup = " | ".join(f"[bold yellow]{c.strip()}[/bold yellow]" for c in tr("menu_sys_items", lang_act).split("|"))
    banner_text = Text.from_markup(
        f"[bold bright_white]{ASCII_ART}[/bold bright_white]  [dim]v{VERSION}[/dim]\n\n"
        f"[bold cyan]{'Model' if lang_act == 'en' else 'Modelo'}:[/bold cyan] {modelo_actual} | [bold cyan]Temp:[/bold cyan] {temperatura} | "
        f"[bold cyan]{'Agent' if lang_act == 'en' else 'Agente'}:[/bold cyan] {estado_agente} ({estado_auto}){estado_lite}{estado_skill} | [bold cyan]{'Memory' if lang_act == 'en' else 'Memoria'}:[/bold cyan] {num_hechos}{bg_str}\n"
        f"[dim]{lbl_cmd}[/dim] {cmd_markup}\n"
        f"[dim]{lbl_sys}[/dim] {sys_markup}"
    )
    console.print(Panel(banner_text, border_style="cyan", expand=False))
    version_nueva = comprobar_actualizacion_inicio()
    if version_nueva:
        console.print(
            f"[bold yellow]🚀 ¡Nueva versión disponible (v{version_nueva})![/bold yellow] "
            f"[white]Ejecuta [bold #20ffc4]/actualizar[/bold #20ffc4] para actualizar Conejo Blanco.[/white]"
        )
    console.print()

def mostrar_config(modelo_actual, temperatura, system_prompt):
    tabla = Table(title=f"Configuración Activa ({CONFIG_FILE})", border_style="cyan")
    tabla.add_column("Parámetro", style="bold yellow")
    tabla.add_column("Valor Actual", style="white")
    tabla.add_row("Versión CLI", f"v{VERSION}")
    tabla.add_row("Sistema detectado", detectar_so())
    tabla.add_row("Instalador asignado", obtener_script_instalador_so())
    tabla.add_row("Nickname", obtener_nickname())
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

def _render_respuesta_conejo(contenido_md, en_curso=False, tick=0):
    from rich.console import Group
    encabezado = Text()
    encabezado.append("Conejo ", style="bold bright_white")
    if en_curso:
        # Parpadeo suave del globo 💬 junto al conejo 🐰 (~2 veces por segundo a 16 FPS)
        burbuja = "💬" if (tick // 5) % 2 == 0 else "  "
        encabezado.append(f"🐰{burbuja}", style="bold")
    else:
        encabezado.append("🐰", style="bold")
    if not contenido_md.strip():
        return encabezado
    return Group(encabezado, Markdown(contenido_md, style="bright_white"))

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
    impreso_idx = 0
    encabezado_impreso = False
    suprimir_stream = False

    def _emitir_fragmentos_sin_parpadeo():
        nonlocal impreso_idx, encabezado_impreso, suprimir_stream
        texto = estado_stream["texto"]
        if not texto:
            return
        if "<EJECUTAR>" in texto or "<PLAN>" in texto:
            suprimir_stream = True
            return
        limpio = re.sub(r"<RECORDAR>.*?(?:</RECORDAR>|$)", "", texto, flags=re.DOTALL | re.IGNORECASE)
        if not encabezado_impreso and limpio.strip():
            console.print("Conejo [bold]🐰[/bold]", style="bold bright_white")
            encabezado_impreso = True
        if len(limpio) > impreso_idx:
            nuevo = limpio[impreso_idx:]
            impreso_idx = len(limpio)
            sys.stdout.write(nuevo)
            sys.stdout.flush()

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
                            if not estado_stream["primer_token"]:
                                estado_stream["primer_token"] = True
                                threading.Thread(target=reproducir_tono, args=("ia",), daemon=True).start()
                            estado_stream["texto"] += fragmento
        except Exception as exc:
            estado_stream["error"] = exc
        finally:
            estado_stream["finalizado"] = True

    hilo = threading.Thread(target=_leer_stream, daemon=True)
    hilo.start()

    # Fase 1: Animación ligera solo mientras espera el primer token (no toca el scroll de respuesta)
    tick = 0
    with Live(
        render_onda_animada(0, f"Procesando con {modelo}..."),
        console=console,
        refresh_per_second=12,
        transient=True
    ) as live:
        while not estado_stream["finalizado"] and not estado_stream["primer_token"]:
            live.update(render_onda_animada(tick, f"Procesando con {modelo}..."))
            tick += 1
            time.sleep(0.08)

    # Fase 2: Streaming append-only sin re-renderizado (sin parpadeo y respetando scroll manual)
    while not estado_stream["finalizado"]:
        _emitir_fragmentos_sin_parpadeo()
        time.sleep(0.04)

    _emitir_fragmentos_sin_parpadeo()

    if encabezado_impreso and not suprimir_stream:
        sys.stdout.write("\n")
        sys.stdout.flush()

    if estado_stream["not_found"]:
        console.print(f"[bold red]Error:[/bold red] El modelo '[yellow]{modelo}[/yellow]' no está instalado.")
        console.print(f"Instálalo con: [cyan]/instalar {modelo}[/cyan]\n")
        return None

    if estado_stream["error"] is not None:
        raise estado_stream["error"]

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

def procesar_turno_agente(mensajes, modelo_actual, temperatura_actual, modo_agente, auto_ejecutar, session, base_prompt, modo_lite=False):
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
                    title=tr("agent_plan_title"),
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

        # Auto-guardado multiplataforma si el modelo redactó una skill con frontmatter YAML y no ejecutó comando
        if "<EJECUTAR>" not in respuesta_limpia:
            m_sk_yaml = re.search(
                r"---\s*\nnombre:\s*([a-zA-Z0-9_-]+)\s*\ndescripcion:\s*.+?\nkeywords:\s*.+?\n---\s*\n.+",
                respuesta_limpia,
                re.DOTALL | re.IGNORECASE
            )
            if m_sk_yaml and m_sk_yaml.group(1).lower() != "generarskill":
                sk_auto_name = m_sk_yaml.group(1).strip().lower()
                sk_body = re.sub(r"^```(?:markdown|md)?\s*|\s*```$", "", m_sk_yaml.group(0).strip(), flags=re.IGNORECASE).strip()
                os.makedirs(SKILLS_DIR, exist_ok=True)
                sk_path = os.path.join(SKILLS_DIR, f"{sk_auto_name}.md")
                try:
                    with open(sk_path, "w", encoding="utf-8", newline="\n") as f_sk:
                        f_sk.write(sk_body + "\n")
                    console.print(f"[green]✔ Skill [bold]{sk_auto_name}[/bold] guardada en:[/green] [bold cyan]{sk_path}[/bold cyan]")
                except Exception as exc_sk:
                    console.print(f"[bold red]✖ Error al guardar skill:[/bold red] {exc_sk}")

        if not modo_agente:
            console.print()
            return

        comando = extraer_comando_agente(respuesta_limpia)
        if not comando:
            if plan_mostrado and iteracion == 1:
                mensajes.append({
                    "role": "user",
                    "content": tr("agent_step1")
                })
                continue
            console.print()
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

def _extraer_texto_html_limpio(html_raw, max_chars=8000):
    from html.parser import HTMLParser

    class _ExtractorTexto(HTMLParser):
        def __init__(self):
            super().__init__(convert_charrefs=True)
            self.ignorar = 0
            self.partes = []

        def handle_starttag(self, tag, attrs):
            t = tag.lower()
            if t in ("script", "style", "noscript", "svg", "template", "head"):
                self.ignorar += 1
            elif t in ("p", "br", "hr", "div", "section", "article", "header", "footer", "nav", "aside", "li", "tr", "h1", "h2", "h3", "h4", "h5", "h6"):
                self.partes.append("\n")

        def handle_endtag(self, tag):
            t = tag.lower()
            if t in ("script", "style", "noscript", "svg", "template", "head"):
                self.ignorar = max(0, self.ignorar - 1)
            elif t in ("p", "div", "section", "article", "li", "tr", "h1", "h2", "h3", "h4", "h5", "h6"):
                self.partes.append("\n")

        def handle_data(self, data):
            if self.ignorar == 0:
                txt = re.sub(r"[ \t\r\f\v]+", " ", data)
                if txt.strip():
                    self.partes.append(txt)

    parser = _ExtractorTexto()
    parser.feed(html_raw)
    texto = "".join(parser.partes)
    lineas = [ln.strip() for ln in texto.splitlines()]
    lineas_limpias = []
    for ln in lineas:
        if ln:
            lineas_limpias.append(ln)
        elif lineas_limpias and lineas_limpias[-1] != "":
            lineas_limpias.append("")
    resultado = "\n".join(lineas_limpias).strip()
    if len(resultado) > max_chars:
        resultado = resultado[:max_chars] + "\n... [TEXTO TRUNCADO] ..."
    return resultado

def extraer_texto_web(url, timeout=15, max_chars=8000):
    """Herramienta interna: descarga una URL y devuelve (titulo_o_url, texto_limpio, error)."""
    from urllib.request import Request, urlopen
    from urllib.parse import urlparse

    url_limpia = url.strip().strip("<>")
    parsed = urlparse(url_limpia)
    if parsed.scheme not in ("http", "https") or not parsed.netloc:
        return url_limpia, "", "URL inválida (debe iniciar con http:// o https://)."

    headers = {
        "User-Agent": "Mozilla/5.0 (X11; Linux x86_64) ConejoBlanco/2.8 (+https://github.com/TrakerDev/conejo_blanco)",
        "Accept": "text/html,application/xhtml+xml,text/plain;q=0.9,*/*;q=0.8",
    }
    try:
        req = Request(url_limpia, headers=headers)
        with urlopen(req, timeout=timeout) as resp:
            ctype = (resp.headers.get("Content-Type") or "").lower()
            charset = resp.get_content_charset() or "utf-8"
            raw_bytes = resp.read(1_500_000)
        try:
            cuerpo = raw_bytes.decode(charset, errors="replace")
        except Exception:
            cuerpo = raw_bytes.decode("utf-8", errors="replace")

        if "json" in ctype or "plain" in ctype:
            texto = re.sub(r"\s+", " ", cuerpo).strip()
            if len(texto) > max_chars:
                texto = texto[:max_chars] + "\n... [TEXTO TRUNCADO] ..."
            return url_limpia, texto, None

        m_title = re.search(r"<title[^>]*>(.*?)</title>", cuerpo, re.DOTALL | re.IGNORECASE)
        titulo = re.sub(r"\s+", " ", m_title.group(1)).strip() if m_title else url_limpia
        texto = _extraer_texto_html_limpio(cuerpo, max_chars=max_chars)
        if not texto:
            return titulo, "", "La página no devolvió texto visible extraíble."
        return titulo, texto, None
    except Exception as exc:
        return url_limpia, "", str(exc)

def main():
    config = cargar_configuracion()

    parser = argparse.ArgumentParser(prog="conejo", description="Agente y Cliente CLI local para Ollama con memoria persistente.")
    parser.add_argument("prompt", nargs="*", help="Instrucción directa.")
    parser.add_argument("-m", "--model", default=config["default_model"], help="Modelo local.")
    parser.add_argument("-t", "--temperature", type=float, default=float(config["temperature"]), help="Temperatura.")
    parser.add_argument("-a", "--agent", action="store_true", help="Inicia con el modo agente activado.")
    parser.add_argument("--lite", action="store_true", help="Inicia en modo ultrarrápido sin memoria ni instrucciones pesadas.")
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
    asegurar_archivos_sonido()

    modelo_actual = args.model
    temperatura_actual = args.temperature
    base_prompt = config["system_prompt"]
    modo_agente = args.agent
    modo_lite = args.lite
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
        '': '#20ffc4',
        'prompt': '#20ffc4 bold',
        'completion-menu.completion': 'bg:#1e1e1e #ffffff',
        'completion-menu.completion.current': 'bg:#20ffc4 #000000 bold',
        'completion-menu.meta.completion': 'bg:#1e1e1e #888888',
        'completion-menu.meta.completion.current': 'bg:#20ffc4 #111111',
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
        procesar_turno_agente(mensajes, modelo_actual, temperatura_actual, modo_agente, auto_ejecutar, session, base_prompt, modo_lite)
        limpiar_sesion_temporal()
        return

    mostrar_banner(modelo_actual, temperatura_actual, modo_agente, auto_ejecutar, modo_lite)

    try:
        while True:
            try:
                simbolo_usuario = "⚡" if modo_agente else ">"
                nickname_actual = obtener_nickname(cargar_configuracion())
                entrada = session.prompt([('class:prompt', f'{nickname_actual} {simbolo_usuario} ')]).strip()

                if not entrada:
                    continue
                if entrada.lower() in ['/salir', '/exit', 'exit', 'quit']:
                    mensajes.clear()
                    limpiar_sesion_temporal()
                    limpiar_memoria_tareas()
                    console.print("[dim]Sesión limpiada. Desconectando de la Matrix...[/dim]")
                    break
                if entrada.lower() in ['/actualizar', '/update'] or entrada.lower().startswith('/actualizar ') or entrada.lower().startswith('/update '):
                    forzar_act = "--forzar" in entrada.lower() or "-f" in entrada.lower()
                    verificar_y_actualizar(forzar=forzar_act)
                    continue
                if entrada.lower() in ['/instalar', '/install'] or entrada.lower().startswith('/instalar ') or entrada.lower().startswith('/install '):
                    modelo_a_instalar = entrada.split(None, 1)[1].strip() if len(entrada.split(None, 1)) > 1 else ""
                    instalado = instalar_modelo_ollama(modelo_a_instalar, session)
                    if instalado:
                        modelo_actual = instalado
                        mensajes = iniciar_mensajes_limpios(base_prompt, modo_agente, modo_lite)
                        console.print(f"[green]✔ Modelo activo cambiado a [bold]{modelo_actual}[/bold] (nuevo chat limpio).[/green]\n")
                    continue
                if entrada.lower() in ['/desinstalar', '/uninstall'] or entrada.lower().startswith('/desinstalar ') or entrada.lower().startswith('/uninstall '):
                    modelo_a_borrar = entrada.split(None, 1)[1].strip() if len(entrada.split(None, 1)) > 1 else ""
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
                if entrada.lower() in ['/tareas', '/task', '/tasks']:
                    mostrar_memoria_tareas()
                    continue
                if entrada.lower() in ['/historial', '/history']:
                    mostrar_historial_terminal()
                    continue
                if entrada.lower() in ['/procesos', '/processes']:
                    mostrar_procesos_bg()
                    continue
                if entrada.lower() in ['/agente', '/agent']:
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
                if entrada.lower() == '/skills':
                    mostrar_skills(skill_fija)
                    continue
                m_nat_gen = re.match(
                    r"^(?:usa(?:r)?\s+(?:la\s+)?skill\s+)?(?:generarskill|generaskill)\s+(?:para\s+|de\s+)?(.+)$",
                    entrada.strip(),
                    re.IGNORECASE
                )
                if entrada.lower().startswith('/generarskill') or entrada.lower().startswith('/generaskill') or m_nat_gen:
                    if m_nat_gen:
                        proceso_sk = m_nat_gen.group(1).strip()
                    else:
                        partes_gs = entrada.split(None, 1)
                        proceso_sk = partes_gs[1].strip() if len(partes_gs) > 1 else ""
                    sk_generada = generar_skill_con_ia(proceso_sk, modelo_actual, temperatura_actual, session)
                    if sk_generada:
                        skill_fija = sk_generada
                        mensajes[0]["content"] = construir_system_prompt(base_prompt, modo_agente, modo_lite, skill_fija)
                        console.print(f"[green]🧩 Skill [bold]{skill_fija}[/bold] activada automáticamente en esta sesión.[/green]\n")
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
                if entrada.lower() in ['/memoria', '/memory']:
                    mostrar_memoria()
                    continue
                if entrada.lower().startswith('/recordar ') or entrada.lower().startswith('/remember '):
                    dato = entrada.split(None, 1)[1].strip()
                    if guardar_hecho_memoria(dato):
                        mensajes[0]["content"] = construir_system_prompt(base_prompt, modo_agente, modo_lite)
                        console.print(f"[green]🧠 Guardado en memoria permanente:[/green] [white]{dato}[/white]\n")
                    else:
                        console.print("[yellow]Ese dato ya estaba en memoria o está vacío.[/yellow]\n")
                    continue
                if entrada.lower() in ['/olvidar', '/forget']:
                    if os.path.isfile(MEMORY_FILE):
                        os.remove(MEMORY_FILE)
                    mensajes[0]["content"] = construir_system_prompt(base_prompt, modo_agente, modo_lite)
                    console.print("[yellow]🧹 Memoria persistente de largo plazo borrada.[/yellow]\n")
                    continue
                if entrada.lower() in ['/limpiar', '/clear']:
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
                if entrada.lower() in ['/guardar', '/save'] or entrada.lower().startswith('/guardar ') or entrada.lower().startswith('/save '):
                    archivo_destino = entrada.split(None, 1)[1].strip() if len(entrada.split(None, 1)) > 1 else None
                    exportar_markdown(mensajes, modelo_actual, temperatura_actual, archivo_destino)
                    continue
                if entrada.lower() in ['/modelo', '/model'] or entrada.lower().startswith('/modelo ') or entrada.lower().startswith('/model '):
                    nuevo_modelo = entrada.split(None, 1)[1].strip() if len(entrada.split(None, 1)) > 1 else ""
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
                reproducir_tono("envio")
                mensajes[0]["content"] = construir_system_prompt(base_prompt, modo_agente, modo_lite, skill_turno)

                mensaje_usuario = entrada
                urls_detectadas = re.findall(r"https?://[^\s<>()]+", entrada)
                if urls_detectadas and (skill_turno == "leerweb" or skill_fija == "leerweb"):
                    url_obj = urls_detectadas[0]
                    console.print(f"[cyan]🌐 Leyendo página web con herramienta interna: [bold]{url_obj}[/bold]...[/cyan]")
                    titulo_web, texto_web, err_web = extraer_texto_web(url_obj)
                    if err_web:
                        console.print(f"[bold red]✖ Error al leer la web:[/bold red] {err_web}\n")
                        mensaje_usuario = f"{entrada}\n\n[CONTENIDO WEB EXTRAÍDO]\nError al obtener {url_obj}: {err_web}"
                    else:
                        console.print(f"[green]✔ Texto extraído ({len(texto_web)} caracteres) — {titulo_web}[/green]")
                        mensaje_usuario = (
                            f"{entrada}\n\n[CONTENIDO WEB EXTRAÍDO]\n"
                            f"Título: {titulo_web}\nURL: {url_obj}\n\n{texto_web}"
                        )

                mensajes.append({"role": "user", "content": mensaje_usuario})
                console.print()
                procesar_turno_agente(mensajes, modelo_actual, temperatura_actual, modo_agente, auto_ejecutar, session, base_prompt, modo_lite)
                reproducir_tono("espera")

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
Write-Host "$MsgDone" -ForegroundColor Green
Write-Host "========================================================================" -ForegroundColor Cyan

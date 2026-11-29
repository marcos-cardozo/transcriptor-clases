@echo off
title Transcriptor de clases
cd /d "%~dp0"

rem Para transcribir videos sin subtitulos, quita el "rem" de la linea de abajo y pon tu clave de Groq:
rem set GROQ_API_KEY=tu_clave_aqui

rem Si ya habia un transcriptor corriendo, lo apaga para arrancar siempre con el codigo actualizado
powershell -NoProfile -Command "Get-NetTCPConnection -LocalPort 5000 -State Listen -ErrorAction SilentlyContinue | ForEach-Object { Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue } | Where-Object { $_.ProcessName -like 'python*' } | Stop-Process -Force"

rem Crea el entorno e instala las librerias si todavia no existen
if not exist ".venv\Scripts\python.exe" (
    echo Preparando el proyecto por primera vez...
    python -m venv .venv
    ".venv\Scripts\python.exe" -m pip install -r requirements.txt
)

rem Abre el navegador unos segundos despues de arrancar el servidor
start "" /min cmd /c "timeout /t 3 >nul & start http://localhost:5000"

echo.
echo  Transcriptor corriendo en http://localhost:5000
echo  Cierra esta ventana para apagarlo.
echo.
".venv\Scripts\python.exe" app.py

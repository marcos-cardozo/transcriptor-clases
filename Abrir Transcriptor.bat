@echo off
setlocal
title Transcriptor de clases
cd /d "%~dp0"

rem Para transcribir videos sin subtitulos, quita el "rem" de la linea de abajo y pon tu clave de Groq:
rem set GROQ_API_KEY=tu_clave_aqui

rem Si ya habia un transcriptor corriendo, lo apaga para arrancar siempre con el codigo actualizado
powershell -NoProfile -Command "Get-NetTCPConnection -LocalPort 5000 -State Listen -ErrorAction SilentlyContinue | ForEach-Object { Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue } | Where-Object { $_.ProcessName -like 'python*' } | Stop-Process -Force"

rem Si el entorno existe pero ya no funciona (por ejemplo, se desinstalo Python), se rehace
if exist ".venv\Scripts\python.exe" (
    ".venv\Scripts\python.exe" -c "pass" >nul 2>&1 && goto :deps
    echo  El entorno del proyecto esta roto, se va a crear de nuevo...
    rmdir /s /q ".venv"
)

echo.
echo  Preparando el transcriptor por primera vez. Puede tardar unos minutos...
echo.
call :find_python
if not defined PY call :install_python
if not defined PY (
    echo.
    echo  No se pudo instalar Python automaticamente.
    echo  Instalalo desde https://www.python.org/downloads/ marcando "Add python.exe to PATH"
    echo  y vuelve a abrir este archivo.
    echo.
    pause
    exit /b 1
)
echo  Creando el entorno del proyecto...
"%PY%" -m venv .venv
if errorlevel 1 (
    echo  No se pudo crear el entorno del proyecto.
    pause
    exit /b 1
)

:deps
rem Instala las librerias si faltan (primera vez, o si una instalacion anterior quedo a medias)
".venv\Scripts\python.exe" -c "import flask, yt_dlp, requests, imageio_ffmpeg" >nul 2>&1
if errorlevel 1 (
    echo  Instalando las librerias del proyecto...
    ".venv\Scripts\python.exe" -m pip install --disable-pip-version-check -q -r requirements.txt
    if errorlevel 1 (
        echo.
        echo  No se pudieron instalar las librerias. Revisa tu conexion a internet y vuelve a intentarlo.
        pause
        exit /b 1
    )
)

rem Abre el navegador unos segundos despues de arrancar el servidor
start "" /min cmd /c "timeout /t 3 >nul & start http://localhost:5000"

echo.
echo  Transcriptor corriendo en http://localhost:5000
echo  Cierra esta ventana para apagarlo.
echo.
".venv\Scripts\python.exe" app.py
echo.
echo  El transcriptor se detuvo.
pause
exit /b


rem ---------- Busca un Python 3.10 o mas nuevo ----------
:find_python
set "PY="
for %%P in (python py) do (
    if not defined PY (
        %%P -c "import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)" >nul 2>&1 && set "PY=%%P"
    )
)
rem Recien instalado: todavia no esta en el PATH de esta ventana, asi que se busca en su carpeta
if not defined PY (
    for /d %%D in ("%LOCALAPPDATA%\Programs\Python\Python3*") do (
        if exist "%%D\python.exe" set "PY=%%D\python.exe"
    )
)
exit /b


rem ---------- Instala Python para este usuario (sin permisos de administrador) ----------
:install_python
echo  Python no esta instalado. Instalandolo automaticamente...
where winget >nul 2>&1
if not errorlevel 1 (
    winget install -e --id Python.Python.3.13 --scope user --silent --accept-package-agreements --accept-source-agreements
    call :find_python
)
if defined PY exit /b

rem Respaldo si no hay winget: instalador oficial de python.org
echo  Descargando Python desde python.org...
set "PYINST=%TEMP%\python-installer-transcriptor.exe"
curl -L -s -o "%PYINST%" https://www.python.org/ftp/python/3.13.2/python-3.13.2-amd64.exe
if exist "%PYINST%" (
    echo  Instalando Python...
    start "" /wait "%PYINST%" /quiet InstallAllUsers=0 PrependPath=1 Include_test=0
    del "%PYINST%" >nul 2>&1
)
call :find_python
exit /b

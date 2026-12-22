@echo off
cd /d "%~dp0"
if not exist ".venv\Scripts\python.exe" (
    echo Creating Python virtual environment...
    python -m venv .venv
    .venv\Scripts\pip.exe install -r requirements.txt
)
if not exist "config.json" (
    echo Running first-time Bambu Cloud setup...
    .venv\Scripts\python.exe setup_auth.py
)
echo Starting P1S iPad Bridge on port 5055...
.venv\Scripts\python.exe bridge.py
pause

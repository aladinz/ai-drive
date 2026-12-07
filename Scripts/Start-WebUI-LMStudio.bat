@echo off
setlocal
title Aladdin WebUI (LM Studio)

set "ROOT=%~dp0.."
set "PY=C:\Python315\python.exe"
if not exist "%PY%" (
  echo ERROR: Python runtime not found:
  echo   %PY%
  pause
  exit /b 1
)
if not exist "%ROOT%\WebUI\serve_webui.py" (
  echo ERROR: Missing WebUI proxy server script:
  echo   %ROOT%\WebUI\serve_webui.py
  pause
  exit /b 1
)

echo ============================================
echo   Aladdin WebUI ^+ LM Studio
echo ============================================
echo.
echo URL: http://127.0.0.1:8090/index.html
echo Backend: http://127.0.0.1:1234
echo.

echo Starting VoiceBox ^(background^)...
if exist "%ROOT%\ai-drive\modules\voicebox\docker-start-detached.bat" (
  call "%ROOT%\ai-drive\modules\voicebox\docker-start-detached.bat"
) else (
  echo VoiceBox start script not found; voice features will be unavailable.
)
echo.

powershell -NoProfile -Command "$c=Get-NetTCPConnection -LocalPort 8090 -State Listen -ErrorAction SilentlyContinue | Select-Object -First 1; if($c){ Stop-Process -Id $c.OwningProcess -Force -ErrorAction SilentlyContinue }"

start "Aladdin WebUI Server" /min "%PY%" "%ROOT%\WebUI\serve_webui.py" --host 127.0.0.1 --port 8090 --backend http://127.0.0.1:1234

echo Waiting for WebUI server...
powershell -NoProfile -Command "$deadline=(Get-Date).AddSeconds(20); while((Get-Date) -lt $deadline){ try { $r=Invoke-WebRequest -Uri 'http://127.0.0.1:8090/index.html' -UseBasicParsing -TimeoutSec 2; if($r.StatusCode -ge 200 -and $r.StatusCode -lt 500){ exit 0 } } catch {}; Start-Sleep -Milliseconds 500 }; exit 1" >nul 2>&1
if errorlevel 1 (
  echo ERROR: WebUI server did not become ready on port 8090.
  echo Check the "Aladdin WebUI Server" window for details.
  pause
  exit /b 1
)

start "" "http://127.0.0.1:8090/index.html"
echo WebUI is running. Close the "Aladdin WebUI Server" window to stop it.

pause

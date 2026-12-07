@echo off
set "PYTHON=C:\Python315\python.exe"

echo ============================================
echo   Estate Knowledge Base - First-Time Setup
echo ============================================
echo.
echo Installing required packages...
"%PYTHON%" -m pip install pymupdf scikit-learn pydantic yfinance duckduckgo-search
echo.
echo Setup complete! You can close this window.
echo Next step: double-click start.bat
pause

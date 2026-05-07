@echo off
REM Quiz launcher script for Windows
REM Converts questions and opens the quiz app in your default browser

echo.
echo 🎯 Claude Architect Practice Quiz
echo.

cd /d "%~dp0\03-practice"

echo Converting questions...
call convert-questions.sh
if errorlevel 1 (
    echo Error converting questions
    pause
    exit /b 1
)

echo.
echo ✅ Questions converted!
echo 🌐 Opening quiz in browser...
echo.

start "" "%~dp0\03-practice\quiz-app.html"

echo ✨ Ready! Good luck with your practice!
echo.

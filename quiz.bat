@echo off
REM Quiz launcher script for Windows
REM Converts questions and opens the quiz app in your default browser

echo.
echo Claude Architect Practice Quiz
echo.

cd /d "%~dp0\03-practice"

echo Converting questions...

REM Use PowerShell to convert JSON question files to JavaScript modules
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$ErrorActionPreference = 'Stop';" ^
    "New-Item -ItemType Directory -Force -Path 'questions-js' | Out-Null;" ^
    "$jsFiles = @();" ^
    "Get-ChildItem -Path 'questions' -Filter '*.json' | ForEach-Object {" ^
    "    $json = Get-Content $_.FullName -Raw -Encoding UTF8;" ^
    "    $outName = $_.BaseName + '.js';" ^
    "    $outPath = 'questions-js\' + $outName;" ^
    "    $content = 'var questionsData = ' + $json + ';';" ^
    "    [System.IO.File]::WriteAllText((Resolve-Path 'questions-js').Path + '\' + $outName, $content, [System.Text.Encoding]::UTF8);" ^
    "    $jsFiles += $outName;" ^
    "    Write-Host ('Converted: ' + $_.Name);" ^
    "};" ^
    "$index = 'const questionSetIndex = [' + [Environment]::NewLine;" ^
    "for ($i = 0; $i -lt $jsFiles.Count; $i++) {" ^
    "    $comma = if ($i -lt $jsFiles.Count - 1) { ',' } else { '' };" ^
    "    $index += '    \"' + $jsFiles[$i] + '\"' + $comma + [Environment]::NewLine;" ^
    "};" ^
    "$index += '];';" ^
    "[System.IO.File]::WriteAllText((Resolve-Path 'questions-js').Path + '\index.js', $index, [System.Text.Encoding]::UTF8);" ^
    "Write-Host ('Generated index.js with ' + $jsFiles.Count + ' set(s)');"

if errorlevel 1 (
    echo Error converting questions
    pause
    exit /b 1
)

echo.
echo Questions converted!
echo Opening quiz in browser...
echo.

start "" "%~dp0\03-practice\quiz-app.html"

echo Ready! Good luck with your practice!
echo.

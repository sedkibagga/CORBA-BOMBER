@echo off
REM Start BomberMan Server

set JAVA_HOME=C:\Program Files\Java\jdk1.8.0_202
set PATH=%JAVA_HOME%\bin;%PATH%

echo Starting BomberMan Server...
echo Make sure the Naming Service is running first!
echo.

cd /d "%~dp0"

java -cp "target/classes;target/dependency/*" tn.edu.eniso.kombla.KomblaGame

pause

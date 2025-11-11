@echo off
REM Start BomberMan Client

set JAVA_HOME=C:\Program Files\Java\jdk1.8.0_202
set PATH=%JAVA_HOME%\bin;%PATH%

echo Starting BomberMan Client...
echo Make sure the Naming Service and Server are running first!
echo.

cd /d "%~dp0"

java -cp "target/classes;target/dependency/*" tn.edu.eniso.kombla.KomblaGame

pause

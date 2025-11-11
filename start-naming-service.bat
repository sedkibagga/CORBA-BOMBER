@echo off
REM Start CORBA Naming Service (orbd)
REM This must be running before starting server or client

echo Starting CORBA Naming Service on port 1050...
echo Keep this window open while playing the game
echo Press Ctrl+C to stop the naming service

"C:\Program Files\Java\jdk1.8.0_202\bin\orbd.exe" -ORBInitialPort 1050 -ORBInitialHost localhost

pause

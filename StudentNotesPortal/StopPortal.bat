@echo off
title Student Notes Portal - Shutdown
color 0C
cls

echo ============================================================
echo     STUDENT NOTES PORTAL - SHUTDOWN
echo ============================================================
echo.

set "TOMCAT_HOME=C:\Users\kushk\Downloads\apache-tomcat-10.1.55-windows-x64\apache-tomcat-10.1.55"
set "CATALINA_BASE=C:\Users\kushk\eclipse-workspace\.metadata\.plugins\org.eclipse.wst.server.core\tmp0"
set "JAVA_HOME=C:\Program Files\Java\jdk-22"

echo [1/2] Stopping Tomcat server...
set "CATALINA_HOME=%TOMCAT_HOME%"
call "%TOMCAT_HOME%\bin\shutdown.bat" 2>nul

:: Also kill any java process on port 8080
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":8080" ^| findstr "LISTENING" 2^>nul') do (
    echo       Killing process %%a on port 8080...
    taskkill /PID %%a /F >nul 2>&1
)
echo       [OK] Tomcat stopped.
echo.

echo [2/2] MySQL service will keep running (other apps may need it).
echo       To stop MySQL manually: net stop MySQL80
echo.

echo ============================================================
echo     PORTAL HAS BEEN SHUT DOWN
echo ============================================================
echo.
pause

@echo off
title Student Notes Portal - Launcher
color 0A
cls

echo ============================================================
echo     STUDENT NOTES SHARING PORTAL - ONE CLICK LAUNCHER
echo ============================================================
echo.

:: ---------------------------------------------------------------
:: CONFIGURATION - Edit these paths if your setup is different
:: ---------------------------------------------------------------
set "TOMCAT_HOME=C:\Users\kushk\Downloads\apache-tomcat-10.1.55-windows-x64\apache-tomcat-10.1.55"
set "CATALINA_BASE=C:\Users\kushk\eclipse-workspace\.metadata\.plugins\org.eclipse.wst.server.core\tmp0"
set "JAVA_HOME=C:\Program Files\Java\jdk-22"
set "MYSQL_BIN=C:\Program Files\MySQL\MySQL Server 8.0\bin"
set "PROJECT_DIR=C:\Users\kushk\eclipse-workspace\StudentNotesPortal"
set "DEPLOY_DIR=%CATALINA_BASE%\wtpwebapps\StudentNotesPortal"
set "MYSQL_USER=root"
set "MYSQL_PASS=Kush@12345"
set "DB_NAME=notes_portal"
set "PORTAL_URL=http://localhost:8080/StudentNotesPortal/"

:: ---------------------------------------------------------------
:: STEP 1: Check Java
:: ---------------------------------------------------------------
echo [1/6] Checking Java installation...
if exist "%JAVA_HOME%\bin\java.exe" (
    echo       [OK] Java found at %JAVA_HOME%
) else (
    echo       [ERROR] Java not found at %JAVA_HOME%
    echo       Please install JDK 22 or update JAVA_HOME in this script.
    pause
    exit /b 1
)
echo.

:: ---------------------------------------------------------------
:: STEP 2: Check and Start MySQL Service
:: ---------------------------------------------------------------
echo [2/6] Checking MySQL service...
sc query MySQL80 | findstr /i "RUNNING" >nul 2>&1
if %errorlevel%==0 (
    echo       [OK] MySQL service is already running.
) else (
    echo       [INFO] Starting MySQL service...
    net start MySQL80 >nul 2>&1
    if %errorlevel%==0 (
        echo       [OK] MySQL service started successfully.
    ) else (
        echo       [WARNING] Could not start MySQL service automatically.
        echo       Please start MySQL manually from Services.
        echo       Trying to continue anyway...
    )
)
echo.

:: ---------------------------------------------------------------
:: STEP 3: Verify Database Connection and Setup
:: ---------------------------------------------------------------
echo [3/6] Verifying database connection...
"%MYSQL_BIN%\mysql.exe" -u %MYSQL_USER% -p%MYSQL_PASS% -e "USE %DB_NAME%; SELECT COUNT(*) AS user_count FROM users;" 2>nul | findstr /r "[0-9]" >nul 2>&1
if %errorlevel%==0 (
    echo       [OK] Database '%DB_NAME%' is connected and ready.
) else (
    echo       [INFO] Database not found. Creating database and tables...
    "%MYSQL_BIN%\mysql.exe" -u %MYSQL_USER% -p%MYSQL_PASS% < "%PROJECT_DIR%\schema.sql" 2>nul
    if %errorlevel%==0 (
        echo       [OK] Database created and seeded successfully.
    ) else (
        echo       [ERROR] Failed to create database. Check MySQL credentials.
        pause
        exit /b 1
    )
)
echo.

:: ---------------------------------------------------------------
:: STEP 4: Compile and Deploy Java Classes
:: ---------------------------------------------------------------
echo [4/6] Compiling and deploying Java classes...

:: Create output directory
if not exist "%DEPLOY_DIR%\WEB-INF\classes" mkdir "%DEPLOY_DIR%\WEB-INF\classes"

:: Find all Java source files
set "SRC_DIR=%PROJECT_DIR%\src\main\java"
set "WEBAPP_DIR=%PROJECT_DIR%\src\main\webapp"
set "LIB_JAR="

:: Find MySQL connector JAR
for %%f in ("%WEBAPP_DIR%\WEB-INF\lib\mysql-connector*.jar") do set "LIB_JAR=%%f"
if "%LIB_JAR%"=="" (
    for %%f in ("%DEPLOY_DIR%\WEB-INF\lib\mysql-connector*.jar") do set "LIB_JAR=%%f"
)

:: Build classpath
set "CLASSPATH=%TOMCAT_HOME%\lib\servlet-api.jar;%TOMCAT_HOME%\lib\jakarta.servlet-api.jar"
for %%f in ("%TOMCAT_HOME%\lib\*.jar") do call set "CLASSPATH=%%CLASSPATH%%;%%f"
if not "%LIB_JAR%"=="" set "CLASSPATH=%CLASSPATH%;%LIB_JAR%"

:: Compile all Java files
"%JAVA_HOME%\bin\javac" --release 22 -cp "%CLASSPATH%" -d "%DEPLOY_DIR%\WEB-INF\classes" "%SRC_DIR%\db\DBConnection.java" "%SRC_DIR%\servlet\RegisterServlet.java" "%SRC_DIR%\servlet\LoginServlet.java" "%SRC_DIR%\servlet\LogoutServlet.java" "%SRC_DIR%\servlet\UploadServlet.java" "%SRC_DIR%\servlet\DownloadServlet.java" "%SRC_DIR%\servlet\DeleteNoteServlet.java" "%SRC_DIR%\servlet\DeleteUserServlet.java" 2>nul

if %errorlevel%==0 (
    echo       [OK] Java classes compiled and deployed.
) else (
    echo       [WARNING] Compilation had issues. Using existing classes...
)

:: Copy webapp files (JSP, CSS, JS, web.xml)
echo       Syncing webapp files...
xcopy "%WEBAPP_DIR%\*.jsp" "%DEPLOY_DIR%\" /Y /Q >nul 2>&1
xcopy "%WEBAPP_DIR%\css\*" "%DEPLOY_DIR%\css\" /Y /Q /I >nul 2>&1
xcopy "%WEBAPP_DIR%\js\*" "%DEPLOY_DIR%\js\" /Y /Q /I >nul 2>&1
xcopy "%WEBAPP_DIR%\WEB-INF\web.xml" "%DEPLOY_DIR%\WEB-INF\" /Y /Q >nul 2>&1
xcopy "%WEBAPP_DIR%\WEB-INF\lib\*" "%DEPLOY_DIR%\WEB-INF\lib\" /Y /Q /I >nul 2>&1
echo       [OK] Webapp files synced.
echo.

:: ---------------------------------------------------------------
:: STEP 5: Start Tomcat Server
:: ---------------------------------------------------------------
echo [5/6] Starting Apache Tomcat server...

:: Check if Tomcat is already running on port 8080
netstat -ano | findstr ":8080" | findstr "LISTENING" >nul 2>&1
if %errorlevel%==0 (
    echo       [INFO] Port 8080 is already in use. Tomcat may already be running.
    echo       [OK] Skipping Tomcat start.
) else (
    set "CATALINA_HOME=%TOMCAT_HOME%"
    start "Tomcat Server" /min cmd /c "set CATALINA_HOME=%TOMCAT_HOME%&& set CATALINA_BASE=%CATALINA_BASE%&& set JAVA_HOME=%JAVA_HOME%&& "%TOMCAT_HOME%\bin\catalina.bat" run"
    echo       [OK] Tomcat is starting...
    echo       Waiting 5 seconds for server to initialize...
    timeout /t 5 /nobreak >nul
)
echo.

:: ---------------------------------------------------------------
:: STEP 6: Open Browser and Project Folder
:: ---------------------------------------------------------------
echo [6/6] Opening portal in browser...
start "" "%PORTAL_URL%"
echo       [OK] Browser opened: %PORTAL_URL%
echo.

:: Open project folder in Explorer
start "" explorer "%PROJECT_DIR%"

:: ---------------------------------------------------------------
:: DONE
:: ---------------------------------------------------------------
echo ============================================================
echo     PORTAL IS READY!
echo ============================================================
echo.
echo     URL:    %PORTAL_URL%
echo     Admin:  http://localhost:8080/StudentNotesPortal/adminLogin.jsp
echo.
echo     Admin Credentials:
echo       Username: admin
echo       Password: admin123
echo.
echo     Press any key to keep this window open...
echo     Close this window OR press Ctrl+C to stop the launcher.
echo ============================================================
echo.
pause >nul

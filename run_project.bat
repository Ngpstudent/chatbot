@echo off
:: BatchGotAdmin
:-------------------------------------
REM  --> Check for permissions
    IF "%PROCESSOR_ARCHITECTURE%" EQU "amd64" (
>nul 2>&1 "%SYSTEMROOT%\SysWOW64\cacls.exe" "%SYSTEMROOT%\SysWOW64\config\system"
) ELSE (
>nul 2>&1 "%SYSTEMROOT%\system32\cacls.exe" "%SYSTEMROOT%\system32\config\system"
)

REM --> If error flag set, we do not have admin.
if '%errorlevel%' NEQ '0' (
    echo Requesting administrative privileges...
    goto UACPrompt
) else ( goto gotAdmin )

:UACPrompt
    echo Set UAC = CreateObject^("Shell.Application"^) > "%temp%\getadmin.vbs"
    set params= %*
    echo UAC.ShellExecute "cmd.exe", "/c ""%~s0"" %params:"=""%", "", "runas", 1 >> "%temp%\getadmin.vbs"

    "%temp%\getadmin.vbs"
    del "%temp%\getadmin.vbs"
    exit /B

:gotAdmin
    pushd "%CD%"
    CD /D "%~dp0"
:--------------------------------------
set "JAVA_HOME=C:\Program Files\Eclipse Adoptium\jdk-8.0.482.8-hotspot"
set "CATALINA_HOME=C:\Program Files\Apache Software Foundation\Tomcat 9.0"
set "MYSQL_HOME=C:\Program Files\MySQL\MySQL Server 8.0"
set "PROJECT_ROOT=c:\Project_finalyear"

echo ==========================================
echo       MEDIBOT CLEAN DEPLOYMENT
echo ==========================================
echo.
echo IMPORTANT: Please ensure the previous Tomcat window is CLOSED.
echo.

:: 1. Database Setup
echo [1/5] Setting up Database...
"%MYSQL_HOME%\bin\mysql.exe" -u root -pBenny@2112 < "%PROJECT_ROOT%\medibot_pl.sql"
:: Continue even if error (DB might exist)

:: 2. Compile Java
echo [2/5] Compiling Java Code...
if not exist "%PROJECT_ROOT%\src\main\webapp\WEB-INF\classes" mkdir "%PROJECT_ROOT%\src\main\webapp\WEB-INF\classes"

"%JAVA_HOME%\bin\javac.exe" -encoding UTF-8 -cp "%PROJECT_ROOT%\lib\servlet-api.jar;%PROJECT_ROOT%\lib\jsp-api.jar" -d "%PROJECT_ROOT%\src\main\webapp\WEB-INF\classes" "%PROJECT_ROOT%\src\main\java\com\medibot\DBConnection.java" "%PROJECT_ROOT%\src\main\java\com\medibot\SymptomChecker.java" "%PROJECT_ROOT%\src\main\java\com\medibot\ChatServlet.java"

if %errorlevel% neq 0 (
    echo Error: Compilation failed.
    pause
    exit /b %errorlevel%
)

:: 3. Prepare Deployment (Clean Cache)
echo [3/5] Cleaning Old Cache (Fixes ClassNotFound errors)...
if exist "%CATALINA_HOME%\webapps\Medibot" rmdir /s /q "%CATALINA_HOME%\webapps\Medibot"
if exist "%CATALINA_HOME%\webapps\Medibot.war" del /f /q "%CATALINA_HOME%\webapps\Medibot.war"
if exist "%CATALINA_HOME%\work\Catalina\localhost\Medibot" rmdir /s /q "%CATALINA_HOME%\work\Catalina\localhost\Medibot"

:: 4. Package WAR
echo [4/5] Creating WAR Package...
"%JAVA_HOME%\bin\jar.exe" -cvf "%PROJECT_ROOT%\Medibot.war" -C "%PROJECT_ROOT%\src\main\webapp" .

:: 5. Deploy & Start
echo [5/5] Deploying ^& Starting Server...
copy /y "%PROJECT_ROOT%\Medibot.war" "%CATALINA_HOME%\webapps\"

if %errorlevel% neq 0 (
    echo Error: Failed to deploy. Run as Administrator!
    pause
    exit /b %errorlevel%
)

call "%CATALINA_HOME%\bin\startup.bat"

echo.
echo ===================================================
echo DONE!
echo Test Database: http://localhost:8080/Medibot/test_db.jsp
echo Main App:      http://localhost:8080/Medibot/index.jsp
echo ===================================================
echo Waiting 10 seconds for server to start...
timeout /t 10
start http://localhost:8080/Medibot/index.jsp
pause

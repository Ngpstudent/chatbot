@echo off
set "JAVA_HOME=C:\Program Files\Eclipse Adoptium\jdk-8.0.482.8-hotspot"
set "CATALINA_HOME=C:\Program Files\Apache Software Foundation\Tomcat 9.0"
set "PROJECT_ROOT=c:\Project_finalyear"

echo [1/3] Compiling Java Code...
if not exist "%PROJECT_ROOT%\src\main\webapp\WEB-INF\classes" mkdir "%PROJECT_ROOT%\src\main\webapp\WEB-INF\classes"
"%JAVA_HOME%\bin\javac.exe" -cp "%PROJECT_ROOT%\lib\servlet-api.jar;%PROJECT_ROOT%\lib\jsp-api.jar" -d "%PROJECT_ROOT%\src\main\webapp\WEB-INF\classes" "%PROJECT_ROOT%\src\main\java\com\medibot\DBConnection.java" "%PROJECT_ROOT%\src\main\java\com\medibot\SymptomChecker.java" "%PROJECT_ROOT%\src\main\java\com\medibot\ChatServlet.java"

echo [2/3] Creating WAR Package...
"%JAVA_HOME%\bin\jar.exe" -cvf "%PROJECT_ROOT%\Medibot.war" -C "%PROJECT_ROOT%\src\main\webapp" .

echo [3/3] Deploying to Tomcat...
copy /y "%PROJECT_ROOT%\Medibot.war" "%CATALINA_HOME%\webapps\"

echo Build and Deploy Complete.

# MEDIBOT Project Setup Guide

## Project Overview
MEDIBOT is a web-based medical chatbot that provides first aid guidance and symptom analysis. It uses Java Servlets for the backend and HTML/CSS/JS for the frontend.

## Prerequisites
- Java Development Kit (JDK) 8 or higher
- Apache Tomcat Server (v9.0 recommended)
- MySQL Database Server
- An IDE like Eclipse or IntelliJ IDEA (Optional but recommended)

## Installation Guide (Prerequisites)
Since this is a JSP/Servlet project, you need to install the following software manually:

### 1. Java Development Kit (JDK)
You need JDK 8 or higher to compile the Java code.
- **Download Link**: [Oracle JDK Downloads](https://www.oracle.com/java/technologies/downloads/#java8-windows) or [Adoptium (Open Source)](https://adoptium.net/)
- **Install Step**: Run the installer and click Next > Next > Finish.
- **Verify**: Open Command Prompt (`cmd`) and type `java -version`.

### 2. Apache Tomcat Server
This is the web server that runs your Java code.
- **Download Page**: [Apache Tomcat 9 Downloads](https://tomcat.apache.org/download-90.cgi)
- **Action**: Scroll down to **"Binary Distributions"** > **"Core"** and click on **"32-bit/64-bit Windows Service Installer"**.
- **Install Step**: Run the installer. When asked for "JRE", point it to the Java folder you installed in step 1.
- **Verify**: Go to `http://localhost:8080` in your browser after installation.

### 3. MySQL Community Server
This is the database where user and symptom data is stored.
- **Download Link**: [MySQL Installer](https://dev.mysql.com/downloads/installer/)
- **Select**: Download the **"mysql-installer-community"** (larger file).
- **Install Step**: Run installer, select "Server Only" or "Developer Default". Set root password to something simple (or empty) for this project.
- **Verify**: Open "MySQL Command Line Client" from Start Menu and login.

## Quick Start (Demo Mode)
If you do not have Java or a server installed, you can view the frontend prototype directly:
1. Open the file `src/main/webapp/index.html` in your web browser.
2. This version uses a simulated backend to demonstrate the chatbot and AR features.

## Setup Instructions

### 1. Database Setup
1. **Install MySQL Server**: If you haven't already.
2. Open your MySQL Command Line or Workbench.
3. Run the script `medibot_pl.sql`:
   ```sql
   source c:/Project_finalyear/medibot_pl.sql;
   ```

### 2. Application Deployment
**Prerequisites:**
- **Java JDK 8+** (Required to compile)
- **Apache Tomcat 9+** (Required to run)

**Note:** The MySQL JDBC Driver (`mysql-connector-java-8.0.30.jar`) has been automatically downloaded to `src/main/webapp/WEB-INF/lib` for you.

**Option A: One-Click Run (Recommended)**
1.  Go to the project folder `c:\Project_finalyear`.
2.  **Right-click** `run_project.bat` and select **"Run as Administrator"**.
    *   *Required because Tomcat is installed in Program Files.*
    *   This script will automatically:
        *   Setup the database (Password: `root` or empty).
        *   Compile the Java code.
        *   Deploy to Tomcat.
        *   Start the server.
3.  Once the server starts, go to `http://localhost:8080/Medibot`.

**Option B: Using Eclipse (Manual)**
1. Open Eclipse and go to `File > New > Dynamic Web Project`.
2. Name it `Medibot`.
3. Copy the contents of `src/main/webapp` to `WebContent` (or `src/main/webapp` depending on project structure).
4. Copy `src/main/java` content to `Java Resources/src`.
5. Add Servlet API 3.1+ to your build path (usually included with Tomcat Runtime).
6. Right-click project > `Run As > Run on Server`.

**Option B: Manual Deployment to Tomcat**
1. Compile the Java files in `src/main/java`.
   ```bash
   javac -cp "path/to/tomcat/lib/servlet-api.jar" -d classes src/main/java/com/medibot/*.java
   ```
2. Create a WAR file structure:
   ```
   Medibot/
   ├── index.jsp
   ├── css/
   ├── js/
   └── WEB-INF/
       └── classes/
           └── com/
               └── medibot/
                   ├── ChatServlet.class
                   └── SymptomChecker.class
   ```
3. Copy this folder to `tomcat/webapps/`.
4. Start Tomcat (`bin/startup.bat`).
5. Access the app at `http://localhost:8080/Medibot`.

## Project Structure
- `MEDIBOT_Project_Report.md`: Complete final year project report.
- `medibot_pl.sql`: Database schema.
- `src/main/java`: Backend Java Servlet code.
- `src/main/webapp`: Frontend HTML/CSS/JS code.

## Notes
- The AR module is a frontend simulation for demonstration purposes.
- Ensure your browser allows camera access if you implement the full WebXR version later.

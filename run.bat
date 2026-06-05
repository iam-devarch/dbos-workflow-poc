@echo off
REM ============================================================
REM WINDOWS — Start DBOS POC node
REM Usage: run.bat [PORT]
REM Default port: 7070
REM Examples:
REM   run.bat        -> starts on 7070
REM   run.bat 7071   -> starts on 7071
REM   run.bat 7072   -> starts on 7072
REM   run.bat 7073   -> starts on 7073
REM ============================================================

IF "%1"=="" (SET PORT=7070) ELSE (SET PORT=%1)

SET PGUSER=postgres
SET PGPASSWORD=dbos
SET DBOS_SYSTEM_JDBC_URL=jdbc:postgresql://localhost:5432/dbos_poc
SET DBOS_CONDUCTOR_KEY=<your_conductor_key_here>

echo Starting DBOS POC node on port %PORT% ...
mvn spring-boot:run -Dspring-boot.run.arguments="--server.port=%PORT%"

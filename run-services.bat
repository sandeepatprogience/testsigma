@echo off
REM Testsigma Services Management Script (Windows Batch)
REM Usage: run-services.bat [start|stop|restart|status]

setlocal

set ACTION=%1
if "%ACTION%"=="" set ACTION=start

cd /d "%~dp0"

echo ========================================
echo   Testsigma Services Management
echo ========================================
echo.

if "%ACTION%"=="start" (
    echo Starting all services...
    echo.
    docker-compose -f docker-compose.build.yml up -d
    if %ERRORLEVEL% EQU 0 (
        echo.
        echo Services started successfully!
        echo.
        echo Waiting for services to be ready...
        timeout /t 5 /nobreak >nul
        echo.
        docker-compose -f docker-compose.build.yml ps
        echo.
        echo Access the application:
        echo   Frontend: https://localhost:443/ui/
        echo   Backend:  http://localhost:9090
    ) else (
        echo Failed to start services!
        exit /b 1
    )
) else if "%ACTION%"=="stop" (
    echo Stopping all services...
    echo.
    docker-compose -f docker-compose.build.yml down
    if %ERRORLEVEL% EQU 0 (
        echo.
        echo All services stopped successfully!
    ) else (
        echo Failed to stop services!
        exit /b 1
    )
) else if "%ACTION%"=="restart" (
    echo Restarting all services...
    echo.
    docker-compose -f docker-compose.build.yml restart
    if %ERRORLEVEL% EQU 0 (
        echo.
        echo Services restarted successfully!
        echo.
        docker-compose -f docker-compose.build.yml ps
    ) else (
        echo Failed to restart services!
        exit /b 1
    )
) else if "%ACTION%"=="status" (
    echo Service Status:
    echo.
    docker-compose -f docker-compose.build.yml ps
    echo.
    echo Container Health:
    docker ps --filter "name=testsigma" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
) else (
    echo Invalid action: %ACTION%
    echo.
    echo Usage: run-services.bat [start^|stop^|restart^|status]
    echo.
    echo   start    - Start all services
    echo   stop     - Stop all services
    echo   restart  - Restart all services
    echo   status   - Show service status
    exit /b 1
)

echo.

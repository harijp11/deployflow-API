
@echo off
setlocal

set "ROOT_DIR=%~dp0"
set "SERVICE=%~1"
set "ACTION=%~2"
set "SEEDER_NAME=%~3"

if "%SERVICE%"=="" goto usage
if "%ACTION%"=="" goto usage

rem Identify service
if /i "%SERVICE%"=="auth" goto auth
if /i "%SERVICE%"=="auth-service" goto auth
if /i "%SERVICE%"=="user" goto user
if /i "%SERVICE%"=="user-service" goto user

echo Error: Invalid service. Use auth or user.
exit /b 1

:auth
set "DATABASE_ENV=auth-service/.env"
set "SEEDER_DIR=auth-service/seeders"
goto execute

:user
set "DATABASE_ENV=user-service/.env"
set "SEEDER_DIR=user-service/seeders"
goto execute

:execute
cd /d "%ROOT_DIR%"

rem Check Docker availability
docker info >nul 2>&1
if errorlevel 1 (
    echo Error: Docker is not running.
    exit /b 1
)

rem Check environment file
if not exist "%DATABASE_ENV%" (
    echo Error: Environment file not found: %DATABASE_ENV%
    exit /b 1
)

rem Map custom actions to Goose actions
if /i "%ACTION%"=="seed" (
    set "GOOSE_ACTION=up"
    goto run_seeder
)

if /i "%ACTION%"=="unseed" (
    set "GOOSE_ACTION=down"
    goto run_seeder
)

if /i "%ACTION%"=="status" (
    set "GOOSE_ACTION=status"
    goto run_seeder
)

if /i "%ACTION%"=="create" goto create_seeder

echo Error: Invalid action. Use create, seed, unseed, or status.
exit /b 1

:run_seeder
echo.
echo Service: %SERVICE%
echo Action: %ACTION%
echo Running Goose seeder inside temporary Docker container...
echo.

docker run --rm ^
    --env-file "%DATABASE_ENV%" ^
    -v "%ROOT_DIR%%SEEDER_DIR%:/seeders" ^
    ghcr.io/pressly/goose:latest ^
    -dir /seeders -table goose_seed_version %GOOSE_ACTION%

exit /b %ERRORLEVEL%

:create_seeder
if "%SEEDER_NAME%"=="" (
    echo Error: Seeder name is required.
    echo Usage: seeder.bat auth create seeder_name
    exit /b 1
)

if not exist "%SEEDER_DIR%" mkdir "%SEEDER_DIR%"

echo.
echo Creating seeder: %SEEDER_NAME%
echo.

docker run --rm ^
    -v "%ROOT_DIR%%SEEDER_DIR%:/seeders" ^
    ghcr.io/pressly/goose:latest ^
    -dir /seeders create %SEEDER_NAME% sql

exit /b %ERRORLEVEL%

:usage
echo.
echo Usage:
echo   seeder.bat service action [seeder_name]
echo.
echo Examples:
echo   seeder.bat auth create roles_seeder
echo   seeder.bat auth status
echo   seeder.bat auth seed
echo   seeder.bat auth unseed
echo   seeder.bat user create seed_users
echo   seeder.bat user status
echo   seeder.bat user seed
echo   seeder.bat user unseed
echo.
exit /b 1

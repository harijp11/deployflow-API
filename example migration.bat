
@echo off
setlocal

set "ROOT_DIR=%~dp0"
set "SERVICE=%~1"
set "ACTION=%~2"
set "MIGRATION_NAME=%~3"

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
set "MIGRATION_DIR=auth-service/migrations"
goto execute

:user
set "DATABASE_ENV=user-service/.env"
set "MIGRATION_DIR=user-service/migrations"
goto execute

:execute
cd /d "%ROOT_DIR%"

rem Check Docker availability
docker info >nul 2>&1
if errorlevel 1 (
    echo Error: Docker is not running.
    exit /b 1
)

rem Check migration directory
if not exist "%MIGRATION_DIR%" mkdir "%MIGRATION_DIR%"

rem Create migration
if /i "%ACTION%"=="create" goto create_migration

rem Check environment file
if not exist "%DATABASE_ENV%" (
    echo Error: Environment file not found: %DATABASE_ENV%
    exit /b 1
)

rem Validate migration action
if /i "%ACTION%"=="up" goto run_migration
if /i "%ACTION%"=="down" goto run_migration
if /i "%ACTION%"=="status" goto run_migration
if /i "%ACTION%"=="version" goto run_migration

echo Error: Invalid action. Use create, up, down, status, or version.
exit /b 1

:run_migration
echo.
echo Service: %SERVICE%
echo Action: %ACTION%
echo Running Goose migration inside temporary Docker container...
echo.

docker run --rm ^
    --env-file "%DATABASE_ENV%" ^
    -v "%ROOT_DIR%%MIGRATION_DIR%:/migrations" ^
    ghcr.io/pressly/goose:latest ^
    -dir /migrations %ACTION%

exit /b %ERRORLEVEL%

:create_migration
if "%MIGRATION_NAME%"=="" (
    echo Error: Migration name is required.
    echo Usage: migration.bat auth create migration_name
    exit /b 1
)

echo.
echo Creating migration: %MIGRATION_NAME%
echo.

docker run --rm ^
    -v "%ROOT_DIR%%MIGRATION_DIR%:/migrations" ^
    ghcr.io/pressly/goose:latest ^
    -dir /migrations create %MIGRATION_NAME% sql

exit /b %ERRORLEVEL%

:usage
echo.
echo Usage:
echo   migration.bat service action [migration_name]
echo.
echo Examples:
echo   migration.bat auth create add_roles
echo   migration.bat auth up
echo   migration.bat auth down
echo   migration.bat auth status
echo   migration.bat user create add_profile_fields
echo   migration.bat user up
echo   migration.bat user down
echo   migration.bat user status
echo.
exit /b 1

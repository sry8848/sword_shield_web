@echo off
setlocal

rem 1. Start the enhanced project's Docker dependencies.
set "launcher_dir=%~dp0"
cd /d "%launcher_dir%sword_shield_web" || goto :failed
docker compose -p sword-shield-enhanced -f docker-compose.min.yml -f "%launcher_dir%start-local.compose.yml" up -d || goto :failed

rem 2. Install the Maven modules before starting them in separate windows.
call mvn.cmd -DskipTests install || goto :failed

rem 3. Prefer the installed Node 24 and install frontend dependencies on first use.
rem Keep the system's default Node version for other projects.
if defined NVM_HOME if exist "%NVM_HOME%\v24.18.0\node.exe" set "PATH=%NVM_HOME%\v24.18.0;%PATH%"
if not exist "sword-shield-web-ui\node_modules\vite\package.json" (
    call npm.cmd --prefix sword-shield-web-ui ci || goto :failed
)

rem 4. Start the business services, then the gateway and the frontend.
set "REDIS_URL=redis://127.0.0.1:16379"
rem Dubbo services can select the same automatic port when started together.
set "DUBBO_PORT=20890"
for %%m in (user activity content interaction file admin ai payment gateway) do (
    set /a DUBBO_PORT+=1 >nul
    start "sword-shield-%%m" /D "sword-shield-%%m" cmd /k "mvn.cmd spring-boot:run"
)
start "sword-shield-web-ui" /D "sword-shield-web-ui" cmd /k "npm.cmd run dev"

echo.
echo Open http://localhost:5173/ when the frontend is ready.
echo Admin login: http://localhost:5173/admin/login
echo Check each service window for its startup logs.
pause
exit /b 0

:failed
echo.
echo Startup failed. See the error above.
pause
exit /b 1

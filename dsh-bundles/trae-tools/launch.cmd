@echo off
setlocal EnableExtensions

rem Trae CN plugin MCP launcher for DeepSeek Harness.
rem Usage: launch.cmd <plugin-name>
rem Overrides: TRAE_DATA_HOME (default %USERPROFILE%\.trae-cn),
rem            TRAE_PLUGIN_REGISTRY (default trae-remote-official),
rem            TRAE_TOOLS_NODE (node.exe path).

if "%~1"=="" (
  echo [trae-tools] usage: launch.cmd ^<plugin-name^> 1>&2
  exit /b 2
)

rem ---- locate a node runtime ----
set "NODE_EXE="
if defined TRAE_TOOLS_NODE if exist "%TRAE_TOOLS_NODE%" set "NODE_EXE=%TRAE_TOOLS_NODE%"

if not defined NODE_EXE (
  for /d %%R in ("%LOCALAPPDATA%\Programs\DeepSeek Harness\resources\runtime\*") do (
    if exist "%%~fR\dependencies\node\bin\node.exe" set "NODE_EXE=%%~fR\dependencies\node\bin\node.exe"
  )
)

if not defined NODE_EXE (
  if exist "%USERPROFILE%\.dsh\dsh-runtimes\dsh-primary-runtime\dependencies\node\bin\node.exe" (
    set "NODE_EXE=%USERPROFILE%\.dsh\dsh-runtimes\dsh-primary-runtime\dependencies\node\bin\node.exe"
  )
)

if not defined NODE_EXE (
  for /d %%R in ("%USERPROFILE%\.trae-cn\sdks\versions\node\*") do (
    if exist "%%~fR\bin\node.exe" set "NODE_EXE=%%~fR\bin\node.exe"
  )
)

if not defined NODE_EXE (
  for /d %%R in ("%USERPROFILE%\.trae-cn\binaries\node\versions\*") do (
    if exist "%%~fR\node.exe" set "NODE_EXE=%%~fR\node.exe"
  )
)

if not defined NODE_EXE (
  for /f "delims=" %%N in ('where node 2^>nul') do (
    if not defined NODE_EXE set "NODE_EXE=%%N"
  )
)

rem Fallback: run Trae's Electron in Node mode.
if not defined NODE_EXE (
  set "TRAE_HOME="
  if defined TRAE_CN_HOME if exist "%TRAE_CN_HOME%\Trae CN.exe" set "TRAE_HOME=%TRAE_CN_HOME%"
  if not defined TRAE_HOME (
    for /f "delims=" %%P in ('where trae-cn.cmd 2^>nul') do (
      for %%Q in ("%%~dpP..") do (
        if exist "%%~fQ\Trae CN.exe" set "TRAE_HOME=%%~fQ"
      )
    )
  )
  if defined TRAE_HOME (
    set "NODE_EXE=%TRAE_HOME%\Trae CN.exe"
    set "ELECTRON_RUN_AS_NODE=1"
  )
)

if not defined NODE_EXE (
  echo [trae-tools] Node runtime not found. Set TRAE_TOOLS_NODE to node.exe. 1>&2
  exit /b 3
)

"%NODE_EXE%" "%~dp0launch.mjs" "%~1"
exit /b %ERRORLEVEL%

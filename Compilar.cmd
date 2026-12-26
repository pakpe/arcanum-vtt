@echo off
setlocal
pushd "%~dp0" || exit /b 1
if not defined GODOT_EXE set "GODOT_EXE=%ProgramFiles(x86)%\Steam\steamapps\common\Godot Engine\godot.windows.opt.tools.64.exe"
if not exist "%GODOT_EXE%" (
    echo No se encontro Godot. Defini GODOT_EXE con la ruta al editor de Godot 4.8.
    goto fallo
)
set "OUT=%CD%\build\windows"
if not exist "%OUT%\" mkdir "%OUT%"
if not exist "%OUT%\" goto fallo
echo Importando recursos...
start "" /wait "%GODOT_EXE%" --headless --path "%CD%\godot" --log-file "%OUT%\import.log" --import
if errorlevel 1 goto fallo
findstr /C:"ERROR:" "%OUT%\import.log" >nul && goto fallo
echo Exportando Arcanum para Windows x64...
start "" /wait "%GODOT_EXE%" --headless --path "%CD%\godot" --log-file "%OUT%\export.log" --export-release "Windows Desktop" "%OUT%\Arcanum.exe"
if errorlevel 1 goto fallo
findstr /C:"ERROR:" "%OUT%\export.log" >nul && goto fallo
if not exist "%OUT%\Arcanum.exe" goto fallo
copy /Y "%CD%\PRUEBA_LAN.md" "%OUT%\PRUEBA_LAN.md" >nul || goto fallo
copy /Y "%CD%\TRASLADO.md" "%OUT%\TRASLADO.md" >nul || goto fallo
echo Listo: "%OUT%\Arcanum.exe"
popd
if /i not "%~1"=="--auto" pause
exit /b 0

:fallo
echo No se pudo compilar. Cerra Arcanum y revisa los registros de build\windows.
popd
if /i not "%~1"=="--auto" pause
exit /b 1

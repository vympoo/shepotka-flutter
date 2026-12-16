@echo off
pushd "%~dp0build\windows\x64\runner\Release" || exit /b 1
start "" "shepotka.exe"
popd

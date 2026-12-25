@echo off
setlocal
if not exist build_kt mkdir build_kt
call kotlinc kotlin\com\genesisai\*.kt -include-runtime -d build_kt\omni_namespace_kt.jar
if errorlevel 1 exit /b 1
java -jar build_kt\omni_namespace_kt.jar

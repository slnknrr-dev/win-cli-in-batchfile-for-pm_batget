@echo off
rem where and whoami of banix print exactly what the Windows ones print.
setlocal
set "T=%TEMP%\banix-win-test"
md "%T%" 2>NUL
call :same where "cmd"
call :same where "/Q cmd"
call :same where "/Q nope_banix_zz"
call :same where "notepad.exe"
call :same whoami ""
call :same whoami "/user"
goto :eof

:same
"%SystemRoot%\System32\%~1.exe" %~2 >"%T%\real.txt" 2>NUL
set "rr=%errorlevel%"
call "%BIN%\%~1" %~2 >"%T%\banix.txt" 2>NUL
set "rb=%errorlevel%"
fc /b "%T%\real.txt" "%T%\banix.txt" >NUL 2>&1
if errorlevel 1 (echo FAIL %~1 %~2: output differs from %~1.exe& goto :eof)
if not "%rr%" == "%rb%" (echo FAIL %~1 %~2: exit %rb%, %~1.exe gives %rr%& goto :eof)
echo ok %~1 %~2
goto :eof

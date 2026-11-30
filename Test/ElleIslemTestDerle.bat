@echo off
rem ElleIslemTestDerle.bat - Test\ElleIslemTest.dpr dosyasini Win64 derler; .exe bin\Win64\Release icine konur.
rem Gercek sunucu gerekir (FBTEST_* ortam degiskenleri).
call "C:\Program Files (x86)\Embarcadero\Studio\23.0\bin\rsvars.bat"
cd /d "%~dp0"
if not exist "%TEMP%\elleislemtest_dcu" mkdir "%TEMP%\elleislemtest_dcu"
dcc64.exe -Q -B ElleIslemTest.dpr "-U..\Kaynak" "-I..\Kaynak" "-NSSystem;Xml;Data;Datasnap;Web;Soap;Winapi;System.Win;Data.Win;Vcl;Vcl.Imaging;Vcl.Touch;Vcl.Samples;Vcl.Shell" -E..\bin\Win64\Release -N0%TEMP%\elleislemtest_dcu
exit /b %errorlevel%

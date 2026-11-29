@echo off
rem OturumTestDerle.bat - Test\OturumTest.dpr dosyasini Win64 derler (veritabani gerekmez).
rem Calistirma: ..\bin\Win64\Release\OturumTest.exe   (istege bagli: set FBTEST_CIKTI=%TEMP%\oturumtest.txt)
call "C:\Program Files (x86)\Embarcadero\Studio\23.0\bin\rsvars.bat"
cd /d "%~dp0"
if not exist "%TEMP%\oturumtest_dcu" mkdir "%TEMP%\oturumtest_dcu"
dcc64.exe -Q -B OturumTest.dpr -U..\Kaynak -I..\Kaynak "-NSSystem;Xml;Data;Datasnap;Web;Soap;Winapi;System.Win;Data.Win;Vcl;Vcl.Imaging;Vcl.Touch;Vcl.Samples;Vcl.Shell" -E..\bin\Win64\Release -N0%TEMP%\oturumtest_dcu
exit /b %errorlevel%

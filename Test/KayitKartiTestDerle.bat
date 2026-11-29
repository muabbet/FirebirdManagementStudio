@echo off
rem KayitKartiTestDerle.bat - Test\KayitKartiTest.dpr dosyasini Win64 derler (veritabani gerekmez).
rem Calistirma: ..\bin\Win64\Release\KayitKartiTest.exe   (istege bagli: set FBTEST_CIKTI=%TEMP%\karttest.txt)
call "C:\Program Files (x86)\Embarcadero\Studio\23.0\bin\rsvars.bat"
cd /d "%~dp0"
if not exist "%TEMP%\karttest_dcu" mkdir "%TEMP%\karttest_dcu"
dcc64.exe -Q -B KayitKartiTest.dpr -U..\Kaynak -I..\Kaynak "-NSSystem;Xml;Data;Datasnap;Web;Soap;Winapi;System.Win;Data.Win;Vcl;Vcl.Imaging;Vcl.Touch;Vcl.Samples;Vcl.Shell" -E..\bin\Win64\Release -N0%TEMP%\karttest_dcu
exit /b %errorlevel%

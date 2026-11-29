@echo off
rem ParametreTestDerle.bat - Test\ParametreTest.dpr dosyasini Win64 derler; .exe bin\Win64\Release icine konur.
rem Veritabani gerekmez. Calistirinca sonucu ekrana yazar (FBTEST_CIKTI verilirse o dosyaya).
call "C:\Program Files (x86)\Embarcadero\Studio\23.0\bin\rsvars.bat"
cd /d "%~dp0"
if not exist "%TEMP%\parametretest_dcu" mkdir "%TEMP%\parametretest_dcu"
dcc64.exe -Q -B ParametreTest.dpr "-U..\Kaynak" "-I..\Kaynak" "-NSSystem;Xml;Data;Datasnap;Web;Soap;Winapi;System.Win;Data.Win;Vcl;Vcl.Imaging;Vcl.Touch;Vcl.Samples;Vcl.Shell" -E..\bin\Win64\Release -N0%TEMP%\parametretest_dcu
exit /b %errorlevel%

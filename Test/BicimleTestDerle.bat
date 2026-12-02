@echo off
rem BicimleTestDerle.bat - Test\BicimleTest.dpr dosyasini Win64 derler; .exe bin\Win64\Release icine konur.
rem Veritabani ve SynEdit gerekmez. Calistirinca sonucu ekrana yazar (FBTEST_CIKTI verilirse o dosyaya).
call "C:\Program Files (x86)\Embarcadero\Studio\23.0\bin\rsvars.bat"
cd /d "%~dp0"
if not exist "%TEMP%\bicimletest_dcu" mkdir "%TEMP%\bicimletest_dcu"
dcc64.exe -Q -B BicimleTest.dpr "-U..\Kaynak" "-I..\Kaynak" "-NSSystem;Xml;Data;Datasnap;Web;Soap;Winapi;System.Win;Data.Win;Vcl;Vcl.Imaging;Vcl.Touch;Vcl.Samples;Vcl.Shell" -E..\bin\Win64\Release -N0%TEMP%\bicimletest_dcu
exit /b %errorlevel%

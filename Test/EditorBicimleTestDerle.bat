@echo off
rem EditorBicimleTestDerle.bat - Test\EditorBicimleTest.dpr dosyasini Win64 derler; .exe bin\Win64\Release icine konur.
rem Veritabani gerekmez. Calistirinca sonucu ekrana yazar (FBTEST_CIKTI verilirse o dosyaya).
call "C:\Program Files (x86)\Embarcadero\Studio\23.0\bin\rsvars.bat"
cd /d "%~dp0"
if not exist "%TEMP%\editorbicimle_dcu" mkdir "%TEMP%\editorbicimle_dcu"
rem SynEdit kaynak klasoru (uEditor kullanir). Baska yerdeyse asagidaki yolu degistirin.
set SYNEDIT=C:\Baris\Componnt\Ortak\SynEdit\Source
dcc64.exe -Q -B EditorBicimleTest.dpr "-U..\Kaynak;%SYNEDIT%;%SYNEDIT%\Highlighters" "-I..\Kaynak;%SYNEDIT%" "-NSSystem;Xml;Data;Datasnap;Web;Soap;Winapi;System.Win;Data.Win;Vcl;Vcl.Imaging;Vcl.Touch;Vcl.Samples;Vcl.Shell" -E..\bin\Win64\Release -N0%TEMP%\editorbicimle_dcu
exit /b %errorlevel%

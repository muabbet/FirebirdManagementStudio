@echo off
rem YeniOzellik2TestDerle.bat - Test\YeniOzellik2Test.dpr dosyasini Win64 derler; .exe bin\Win64\Release icine konur
rem (orada "istemci" klasoru var, program fbclient.dll'i oradan yukler).
rem Calistirmadan once ortam degiskenlerini ayarlayin (sifre hicbir dosyaya yazilmaz):
rem   set FBTEST_SUNUCU=localhost
rem   set FBTEST_PORT=3050
rem   set FBTEST_YOL=C:\...\gecici_test.fdb      (SUNUCUDAKI yol; gecici/test veritabani olmali)
rem   set FBTEST_KULLANICI=SYSDBA
rem   set FBTEST_SIFRE=...
rem   set FBTEST_CIKTI=%TEMP%\yeniozellik2test.txt
call "C:\Program Files (x86)\Embarcadero\Studio\23.0\bin\rsvars.bat"
cd /d "%~dp0"
set SYNEDIT=C:\Baris\Componnt\Ortak\SynEdit\Source
if not exist "%TEMP%\yeniozellik2test_dcu" mkdir "%TEMP%\yeniozellik2test_dcu"
dcc64.exe -Q -B YeniOzellik2Test.dpr "-U..\Kaynak;%SYNEDIT%;%SYNEDIT%\Highlighters" "-I..\Kaynak;%SYNEDIT%" "-NSSystem;Xml;Data;Datasnap;Web;Soap;Winapi;System.Win;Data.Win;Vcl;Vcl.Imaging;Vcl.Touch;Vcl.Samples;Vcl.Shell" -E..\bin\Win64\Release -N0%TEMP%\yeniozellik2test_dcu
exit /b %errorlevel%


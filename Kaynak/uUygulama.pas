unit uUygulama;

{ Uygulamanin adi ve surum numarasi tek yerde durur (acilis ekrani ve hakkinda yazilari buradan okur).
  Surum degisince yalniz UYGULAMA_SURUMU degistirilir (ve FirebirdManagementStudio.dproj icindeki FileVersion/ProductVersion). }

interface

uses
  Vcl.ComCtrls;

const
  { Windows gorev cubugu bu kimlikle gruplar ve ikonu buradan okur. Kimlik yeni verilince Windows'un eski (onbellekteki) ikonu atlanir. }
  UYGULAMA_KIMLIGI = 'FirebirdManagementStudio.Ana';
  UYGULAMA_ADI = 'Firebird Management Studio';
  UYGULAMA_SURUMU = '0.19';
  { Fikir, oneri ve hata bildirimi: GitHub Issues (hazir sablonlar var). Hakkinda penceresindeki dugme acar. }
  GERI_BILDIRIM_ADRESI = 'https://github.com/muabbet/FirebirdManagementStudio/issues/new/choose';

{ Program acilirken, ilk form olusmadan once cagrilir. }
procedure UygulamaKimliginiAyarla;

{ Adresi kullanicinin varsayilan tarayicisinda acar. }
procedure AdresiAc(const Adres: string);

{ Dosya Gezgini'ni dosyanin klasorunde, dosya secili olarak acar. }
procedure KlasordeGoster(const Dosya: string);

{ Uzun suren bir is bitti: kullanici o sirada baska bir programdaysa gorev cubugundaki dugme yanip soner. }
procedure ArkaPlandaysaUyar(BaslangicTik: UInt64);

{ Rapor gorunumundeki listeyi basliklariyla (sekme ayrili) panoya kopyalar. }
procedure ListeyiPanoyaKopyala(Liste: TListView);

implementation

uses
  Winapi.Windows, Winapi.ShellAPI, Winapi.ShlObj, System.SysUtils, Vcl.Forms, Vcl.Clipbrd;

const
  UZUN_IS_MS = 5000;

procedure UygulamaKimliginiAyarla;
begin
  SetCurrentProcessExplicitAppUserModelID(UYGULAMA_KIMLIGI);
end;

procedure AdresiAc(const Adres: string);
begin
  ShellExecute(0, 'open', PChar(Adres), nil, nil, SW_SHOWNORMAL);
end;

procedure KlasordeGoster(const Dosya: string);
begin
  ShellExecute(0, 'open', 'explorer.exe', PChar('/select,"' + ExpandFileName(Dosya) + '"'), nil, SW_SHOWNORMAL);
end;

procedure ArkaPlandaysaUyar(BaslangicTik: UInt64);
var
  Bilgi: TFlashWInfo;
  Surec: DWORD;
begin
  if GetTickCount64 - BaslangicTik < UZUN_IS_MS then
    Exit;
  Surec := 0;
  GetWindowThreadProcessId(GetForegroundWindow, @Surec);
  if Surec = GetCurrentProcessId then
    Exit;
  Bilgi := Default(TFlashWInfo);
  Bilgi.cbSize := SizeOf(Bilgi);
  Bilgi.hwnd := Application.MainFormHandle;
  Bilgi.dwFlags := FLASHW_ALL or FLASHW_TIMERNOFG;
  FlashWindowEx(Bilgi);
end;

procedure ListeyiPanoyaKopyala(Liste: TListView);
var
  Metin, Satir: string;
  i, j: Integer;
begin
  Metin := '';
  for j := 0 to Liste.Columns.Count - 1 do
  begin
    if j > 0 then
      Metin := Metin + #9;
    Metin := Metin + Liste.Columns[j].Caption;
  end;
  Metin := Metin + #13#10;
  for i := 0 to Liste.Items.Count - 1 do
  begin
    Satir := Liste.Items[i].Caption;
    for j := 0 to Liste.Items[i].SubItems.Count - 1 do
      Satir := Satir + #9 + Liste.Items[i].SubItems[j];
    Metin := Metin + Satir + #13#10;
  end;
  Clipboard.AsText := Metin;
end;

end.

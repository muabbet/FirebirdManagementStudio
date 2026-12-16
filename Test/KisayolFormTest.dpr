program KisayolFormTest;

{ Gercek ana formu acar ve 7w-51..52 ile agac Enter/F5 maddelerini surec icinden dener: sekme gecisi
  (Ctrl+Tab, Alt+rakam), "Degeri SQL olarak kopyala", agacta Enter ve F5, sorgu sonucunda "Satiri INSERT olarak
  kopyala". Yalniz okur. Kayitli baglantilara dokunmaz: veri klasoru gecici bir klasore yonlendirilir.
  Ortam: FBTEST_SUNUCU, FBTEST_PORT, FBTEST_YOL, FBTEST_KULLANICI, FBTEST_SIFRE, FBTEST_CIKTI, FBTEST_KLASOR. }

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, System.IOUtils,
  Vcl.Forms, Vcl.Controls, Vcl.ComCtrls, Vcl.DBGrids, Vcl.Clipbrd,
  uDil, uBaglanti, fSorguSekme, fTabloSekme, fAna;

{$R ..\Kaynak\Paket.res}

var
  Rapor: TStringList;
  Hata: Integer;

procedure Kontrol(const Ad: string; Sart: Boolean; const Ek: string = '');
begin
  if Sart then
    Rapor.Add('OK    ' + Ad)
  else
  begin
    Rapor.Add('HATA  ' + Ad + '  ' + Ek);
    Inc(Hata);
  end;
  Rapor.SaveToFile(GetEnvironmentVariable('FBTEST_CIKTI'), TEncoding.UTF8);
end;

procedure Bekle(Ms: Cardinal);
var
  Son: UInt64;
begin
  Son := GetTickCount64 + Ms;
  repeat
    Application.ProcessMessages;
    Sleep(10);
  until GetTickCount64 > Son;
end;

{ Odaktaki pencereye gercek tus mesaji gonderir (formun KeyPreview yolu calisir). }
procedure Tus(Kod: Word; Ctrl, Shift, Alt: Boolean);
var
  Durum: TKeyboardState;
  Mesaj: UINT;
  Ek: LPARAM;
begin
  GetKeyboardState(Durum);
  if Ctrl then Durum[VK_CONTROL] := $80 else Durum[VK_CONTROL] := 0;
  if Shift then Durum[VK_SHIFT] := $80 else Durum[VK_SHIFT] := 0;
  if Alt then Durum[VK_MENU] := $80 else Durum[VK_MENU] := 0;
  SetKeyboardState(Durum);
  Mesaj := WM_KEYDOWN;
  Ek := 0;
  if Alt then
  begin
    Mesaj := WM_SYSKEYDOWN;
    Ek := 1 shl 29;
  end;
  SendMessage(GetFocus, Mesaj, Kod, Ek);
  Durum[VK_CONTROL] := 0;
  Durum[VK_SHIFT] := 0;
  Durum[VK_MENU] := 0;
  SetKeyboardState(Durum);
  Bekle(300);
end;

{ Pano baska programlarca (Ditto) kisa sure tutulabilir. }
function Pano: string;
var
  i: Integer;
begin
  for i := 1 to 20 do
    try
      Exit(Clipboard.AsText);
    except
      Sleep(100);
    end;
  Result := '(pano okunamadi)';
end;

procedure PanoyuBosalt;
var
  i: Integer;
begin
  Bekle(300);
  for i := 1 to 20 do
    try
      Clipboard.AsText := '-';
      Exit;
    except
      Sleep(100);
    end;
end;

function Cerceve(Sayfa: TTabSheet): TControl;
begin
  Result := Sayfa.Controls[0];
end;

procedure Calistir;
var
  Tanim: TBaglantiTanimi;
  Bag, Dal, Tablo: TTreeNode;
  Sorgu: TSorguSekme;
  TabloSekmesi: TTabloSekme;
  Once, Son: string;
  Sayi, i: Integer;
begin
  Tanim := Default(TBaglantiTanimi);
  Tanim.Ad := 'TEST';
  Tanim.Sunucu := GetEnvironmentVariable('FBTEST_SUNUCU');
  Tanim.Port := StrToInt(GetEnvironmentVariable('FBTEST_PORT'));
  Tanim.VeritabaniYolu := GetEnvironmentVariable('FBTEST_YOL');
  Tanim.Kullanici := GetEnvironmentVariable('FBTEST_KULLANICI');
  Tanim.Sifre := GetEnvironmentVariable('FBTEST_SIFRE');
  Tanim.KarakterSeti := VARSAYILAN_KARAKTER_SETI;
  Tanim.SifreyiKaydet := True;
  BaglantiKaydet(Tanim);

  Application.CreateForm(TfrmAna, frmAna);
  frmAna.Show;
  Bekle(1500);

  { Baglanti: agacta Enter }
  Bag := frmAna.tvNesneler.Items.GetFirstNode;
  frmAna.tvNesneler.Selected := Bag;
  frmAna.tvNesneler.SetFocus;
  Tus(VK_RETURN, False, False, False);
  Bekle(1500);
  Kontrol('Agacta Enter: baglantiya baglanir', (FbAcikBaglanti('TEST') <> nil) and (Bag.Count > 0));

  { F5: agac yenilenir (eski nesne dugumleri yerine yenileri kurulur) }
  Once := frmAna.memSonuc.Lines.Text;
  frmAna.tvNesneler.Selected := Bag;
  frmAna.tvNesneler.SetFocus;
  Tus(VK_F5, False, False, False);
  Bekle(1500);
  Son := frmAna.memSonuc.Lines.Text;
  Kontrol('Agacta F5: baglanti yenilenir', (Son <> Once) and
    Son.Contains(TF('MSG_AGAC_YENILENDI', ['TEST'])), Son);

  { Enter ile tablo acma }
  Dal := Bag.getFirstChild;
  Dal.Expand(False);
  Tablo := Dal.getFirstChild;
  Kontrol('Test veritabaninda tablo var', Tablo <> nil);
  if Tablo = nil then
    Exit;
  Sayi := frmAna.pcCalisma.PageCount;
  frmAna.tvNesneler.Selected := Tablo;
  frmAna.tvNesneler.SetFocus;
  Tus(VK_RETURN, False, False, False);
  Bekle(1500);
  Kontrol('Agacta Enter: tablo sekmesi acilir', (frmAna.pcCalisma.PageCount = Sayi + 1) and
    (Cerceve(frmAna.pcCalisma.ActivePage) is TTabloSekme), Tablo.Text);

  { Tablo sekmesinde Degeri SQL olarak kopyala }
  TabloSekmesi := Cerceve(frmAna.pcCalisma.ActivePage) as TTabloSekme;
  PanoyuBosalt;
  TabloSekmesi.gridVeri.SelectedIndex := 0;
  TabloSekmesi.miSqlDegeriClick(nil);
  Bekle(300);
  Kontrol('Tablo sekmesi: Degeri SQL olarak kopyala (' + Tablo.Text + ')', (Pano <> '-') and (Pano <> ''), Pano);
  Rapor.Add('      pano: ' + Pano);

  { Iki sorgu sekmesi }
  frmAna.tvNesneler.Selected := Bag;
  frmAna.tvNesneler.SetFocus;
  Tus(Ord('T'), True, False, False);
  Sorgu := Cerceve(frmAna.pcCalisma.ActivePage) as TSorguSekme;
  Sorgu.MetinYaz('select 12 as SAYI, ''a''''b'' as YAZI, cast(null as integer) as BOS from rdb$database');
  Sorgu.Calistir;
  Bekle(1000);

  { Sorgu sonucunda Degeri SQL olarak kopyala: metin, sayi, NULL }
  for i := 0 to 2 do
  begin
    PanoyuBosalt;
    Sorgu.gridSonuc.SetFocus;
    Sorgu.gridSonuc.SelectedIndex := i;
    Sorgu.pmSonucPopup(nil);
    Sorgu.miSqlDegeri.Click;
    Bekle(300);
    case i of
      0: Kontrol('Sonuc: SQL degeri sayi', Pano = '12', Pano);
      1: Kontrol('Sonuc: SQL degeri metin', Pano = '''a''''b''', Pano);
      2: Kontrol('Sonuc: SQL degeri NULL', Pano = 'NULL', Pano);
    end;
  end;

  PanoyuBosalt;
  Sorgu.pmSonucPopup(nil);
  Sorgu.miInsertKopyala.Click;
  Bekle(300);
  Kontrol('Sonuc: Satiri INSERT olarak kopyala', Pano.StartsWith('INSERT INTO') and Pano.Contains('TABLO_ADI')
    and Pano.Contains('(12, ''a''''b'', NULL)'), Pano);
  Rapor.Add('      pano: ' + Pano.Trim);

  { Sekme gecisi: odak editorde }
  Tus(Ord('T'), True, False, False);
  Sayi := frmAna.pcCalisma.PageCount;
  Kontrol('En az uc sekme', Sayi >= 3, IntToStr(Sayi));
  Sorgu := Cerceve(frmAna.pcCalisma.ActivePage) as TSorguSekme;
  Sorgu.EditoreOdaklan;
  Tus(VK_TAB, True, False, False);
  Kontrol('Ctrl+Tab: sondan basa doner', frmAna.pcCalisma.ActivePageIndex = 0,
    IntToStr(frmAna.pcCalisma.ActivePageIndex));
  frmAna.pcCalisma.ActivePageIndex := Sayi - 1;
  Sorgu.EditoreOdaklan;
  Tus(VK_TAB, True, True, False);
  Kontrol('Ctrl+Shift+Tab: onceki sekme', frmAna.pcCalisma.ActivePageIndex = Sayi - 2,
    IntToStr(frmAna.pcCalisma.ActivePageIndex));
  for i := 1 to Sayi do
  begin
    frmAna.tvNesneler.SetFocus;
    Tus(Ord('0') + i, False, False, True);
    Kontrol('Alt+' + IntToStr(i), frmAna.pcCalisma.ActivePageIndex = i - 1,
      IntToStr(frmAna.pcCalisma.ActivePageIndex));
  end;
  Tus(Ord('9'), False, False, True);
  Kontrol('Alt+9: o sirada sekme yoksa degismez', frmAna.pcCalisma.ActivePageIndex = Sayi - 1);
end;

var
  Klasor: string;
begin
  Rapor := TStringList.Create;
  Klasor := GetEnvironmentVariable('FBTEST_KLASOR');
  ForceDirectories(Klasor);
  VeriKlasoruAyarla(Klasor);
  Application.Initialize;
  try
    Calistir;
  except
    on E: Exception do
      Kontrol('BEKLENMEYEN HATA', False, E.ClassName + ': ' + E.Message);
  end;
  { Ana form programdaki gibi kapatilir (kapanis sorulari ve oturum kaydi dahil) ve serbest birakilir. }
  try
    if frmAna <> nil then
    begin
      Kontrol('Kapanis: form kapanmayi kabul eder', frmAna.CloseQuery);
      FreeAndNil(frmAna);
      Bekle(500);
    end;
    Kontrol('Kapanis: form hatasiz serbest birakilir', True);
  except
    on E: Exception do
      Kontrol('Kapanis', False, E.ClassName + ': ' + E.Message);
  end;
  Rapor.Add('Hata sayisi: ' + IntToStr(Hata));
  Rapor.SaveToFile(GetEnvironmentVariable('FBTEST_CIKTI'), TEncoding.UTF8);
  Halt(Hata);
end.

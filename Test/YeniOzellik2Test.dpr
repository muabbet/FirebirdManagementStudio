program YeniOzellik2Test;

{ Gercek ana formu acar ve 7w-65.. maddelerini surec icinden dener: dal adlarini kopyala, tetikleyicinin tablosunu ac,
  tablo listesini kopyala, degeri dosyaya yaz. FBTEST_YOL yeni bir dosya olmali (olusturulur, gecici tablo/tetikleyici kurulur).
  Ortam: FBTEST_SUNUCU, FBTEST_PORT, FBTEST_YOL, FBTEST_KULLANICI, FBTEST_SIFRE, FBTEST_CIKTI, FBTEST_KLASOR. }

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, System.IOUtils,
  Vcl.Forms, Vcl.Controls, Vcl.ComCtrls, Vcl.DBGrids, Vcl.Clipbrd,
  Data.DB, FireDAC.Comp.Client, uDil, uBaglanti, uSorgu, uKayitKarti, fSorguSekme, fTabloSekme, fTabloListe, fAna;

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
  Acik: TAcikBaglanti;
  Bag, Dal, Dugme: TTreeNode;
  Liste: TTabloListeSekme;
  Sorgu: TSorguSekme;
  Veri: TFDMemTable;
  Dosya: string;
  Sayi, i: Integer;

  function DalBul(const Metin: string): TTreeNode;
  begin
    Result := Bag.getFirstChild;
    while (Result <> nil) and not Result.Text.StartsWith(Metin) do
      Result := Result.getNextSibling;
  end;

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
  if not FileExists(Tanim.VeritabaniYolu) then
    FbVeritabaniOlustur(Tanim);
  Acik := FbGeciciBaglan(Tanim);
  try
    SorguCalistir(Acik, 'RECREATE TABLE STOK (ID INTEGER, AD VARCHAR(20))').Free;
    SorguCalistir(Acik, 'CREATE OR ALTER TRIGGER STOK_BI FOR STOK BEFORE INSERT AS BEGIN END').Free;
    SorguCalistir(Acik, 'RECREATE TABLE CARI (ID INTEGER)').Free;
  finally
    Acik.Free;
  end;
  BaglantiKaydet(Tanim);

  Application.CreateForm(TfrmAna, frmAna);
  frmAna.Show;
  Bekle(1500);
  Bag := frmAna.tvNesneler.Items.GetFirstNode;
  frmAna.tvNesneler.Selected := Bag;
  frmAna.tvNesneler.SetFocus;
  Tus(VK_RETURN, False, False, False);
  Bekle(1500);

  { Dal adlarini kopyala }
  Dal := DalBul(T('AGAC_TABLOLAR'));
  Kontrol('Tablolar dali var', Dal <> nil, Bag.getFirstChild.Text);
  PanoyuBosalt;
  frmAna.tvNesneler.Selected := Dal;
  frmAna.miAdlariKopyalaClick(nil);
  Bekle(300);
  Kontrol('Dal: adlari kopyala', Pano.Trim = 'CARI' + #13#10 + 'STOK', Pano);

  { Tetikleyicinin tablosunu ac }
  Dal := DalBul(T('AGAC_TETIKLEYICILER'));
  Kontrol('Trigger dali var', (Dal <> nil) and (Dal.Count > 0));
  Sayi := frmAna.pcCalisma.PageCount;
  frmAna.tvNesneler.Selected := Dal.getFirstChild;
  frmAna.miTablosunuAcClick(nil);
  Bekle(1000);
  Kontrol('Trigger: tablosunu ac', (frmAna.pcCalisma.PageCount = Sayi + 1) and
    (Cerceve(frmAna.pcCalisma.ActivePage) is TTabloSekme) and
    ((Cerceve(frmAna.pcCalisma.ActivePage) as TTabloSekme).TabloAdi = 'STOK'),
    frmAna.memSonuc.Lines.Text);

  { Tablo listesini kopyala }
  frmAna.tvNesneler.Selected := DalBul(T('AGAC_TABLOLAR'));
  frmAna.tvNesneler.SetFocus;
  Tus(VK_RETURN, False, False, False);
  Bekle(1000);
  Liste := nil;
  for i := 0 to frmAna.pcCalisma.PageCount - 1 do
    if Cerceve(frmAna.pcCalisma.Pages[i]) is TTabloListeSekme then
      Liste := TTabloListeSekme(Cerceve(frmAna.pcCalisma.Pages[i]));
  Kontrol('Tablo listesi acildi', Liste <> nil);
  if Liste <> nil then
  begin
    PanoyuBosalt;
    Liste.miListeKopyalaClick(nil);
    Bekle(300);
    Kontrol('Tablo listesi: kopyala', Pano.Contains('CARI' + #9 + '1') and Pano.Contains('STOK' + #9 + '2'), Pano);
  end;

  { Adi sorguya ekle ve sekme tasima }
  frmAna.tvNesneler.SetFocus;
  Tus(Ord('T'), True, False, False);
  Dal := DalBul(T('AGAC_TABLOLAR'));
  frmAna.tvNesneler.Selected := Dal.getFirstChild;
  Sorgu := Cerceve(frmAna.pcCalisma.ActivePage) as TSorguSekme;
  frmAna.miAdiSorguyaClick(nil);
  Kontrol('Adi sorguya ekle', Sorgu.TumMetin.Trim = 'CARI', Sorgu.TumMetin);
  Sayi := frmAna.pcCalisma.ActivePage.PageIndex;
  frmAna.miSekmeSolaClick(nil);
  Kontrol('Sekme sola', frmAna.pcCalisma.ActivePage.PageIndex = Sayi - 1);
  frmAna.miSekmeSagaClick(nil);
  Kontrol('Sekme saga', frmAna.pcCalisma.ActivePage.PageIndex = Sayi);

  { Baglanti listesi disa / ice aktarma (test veri klasorunde) }
  Dosya := TPath.Combine(GetEnvironmentVariable('FBTEST_KLASOR'), 'disa.json');
  KlasorEkle('K1');
  BaglantiKlasoruAyarla('TEST', 'K1');
  BaglantilariDisaAktar(Dosya);
  Kontrol('Disa aktar: sifre yok', not TFile.ReadAllText(Dosya).Contains('"SifreDpapi": "A'));
  Kontrol('Disa aktar: asil sifre duruyor', KayitliBaglantiBul('TEST', Tanim) and (Tanim.Sifre <> ''));
  Kontrol('Ice aktar: ayni ad atlanir', Length(BaglantilariIceAktar(Dosya)) = 0);
  BaglantiListedenKaldir('TEST');
  KlasorKaldir('K1');
  Kontrol('Ice aktar: ekler', Length(BaglantilariIceAktar(Dosya)) = 1);
  Kontrol('Ice aktar: klasor ve sifresiz', KayitliBaglantiBul('TEST', Tanim) and (Tanim.Klasor = 'K1') and
    (Tanim.Sifre = '') and not Tanim.SifreyiKaydet);
  TFile.WriteAllText(Dosya, 'merhaba');
  try
    BaglantilariIceAktar(Dosya);
    Kontrol('Ice aktar: baska dosya reddedilir', False);
  except
    on E: EKayitKurali do
      Kontrol('Ice aktar: baska dosya reddedilir, dosya yerinde', TFile.Exists(Dosya));
  end;

  { Degeri dosyaya yaz }
  Veri := TFDMemTable.Create(nil);
  try
    Veri.FieldDefs.Add('Y', ftString, 10);
    Veri.FieldDefs.Add('B', ftBlob);
    Veri.CreateDataSet;
    Veri.Append;
    Veri.FieldByName('Y').AsString := #$015F#$011F;
    Veri.FieldByName('B').AsBytes := TBytes.Create(1, 0, 255);
    Veri.Post;
    Dosya := TPath.Combine(GetEnvironmentVariable('FBTEST_KLASOR'), 'deger.bin');
    DegeriDosyayaYaz(Veri.FieldByName('B'), Dosya);
    Kontrol('Dosyaya: ikili bayt bayt', (Length(TFile.ReadAllBytes(Dosya)) = 3) and (TFile.ReadAllBytes(Dosya)[2] = 255));
    DegeriDosyayaYaz(Veri.FieldByName('Y'), Dosya);
    Kontrol('Dosyaya: yazi imsiz UTF-8', Length(TFile.ReadAllBytes(Dosya)) = 4);
  finally
    Veri.Free;
  end;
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

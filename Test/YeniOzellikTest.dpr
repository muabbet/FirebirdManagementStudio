program YeniOzellikTest;

{ 7w-54..63 ozelliklerini gercek ana form uzerinde surec icinden dener. Gecici veritabani FBTEST_KLASOR icinde
  olusturulur (sunucu o klasore yazabilmeli); kayitli baglantilara dokunulmaz, veri klasoru de orasidir.
  Ortam: FBTEST_SUNUCU, FBTEST_PORT, FBTEST_KULLANICI, FBTEST_SIFRE, FBTEST_CIKTI, FBTEST_KLASOR. }

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, System.IOUtils, System.UITypes, System.RegularExpressions,
  Vcl.Forms, Vcl.Controls, Vcl.ComCtrls, Vcl.DBGrids, Vcl.Grids, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Clipbrd,
  Vcl.Graphics, Vcl.Themes, Vcl.Styles, Vcl.Imaging.pngimage, Data.DB, FireDAC.Comp.Client,
  uDil, uBaglanti, uSorguGecmisi, uUygulama, fSorguSekme, fTabloSekme, fBaglanti, fGecmis, fCsvAktar, fKayitKarti, fAna;

{$R ..\Kaynak\Paket.res}

type
  TGridAc = class(TDBGrid);

  { Modal pencereleri surer: onay/uyari kutusu gorulunce yazisini alir ve cevaplar; diger modal pencereler icin
    Isleyici bir kez cagrilir. }
  TBekci = class
    Zaman: TTimer;
    Isleyici: TProc<TForm>;
    Cevap: TModalResult;
    SonSoru: string;
    SoruSayisi: Integer;
    constructor Create;
    procedure Tik(Sender: TObject);
  end;

var
  Rapor: TStringList;
  Hata: Integer;
  Bekci: TBekci;
  Klasor: string;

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

constructor TBekci.Create;
begin
  Cevap := mrNo;
  Zaman := TTimer.Create(nil);
  Zaman.Interval := 200;
  Zaman.OnTimer := Tik;
end;

procedure TBekci.Tik(Sender: TObject);
var
  Pencere: TForm;
  Is_: TProc<TForm>;
  i: Integer;
begin
  Pencere := Screen.ActiveCustomForm as TForm;
  if (Pencere = nil) or not (fsModal in Pencere.FormState) or (Pencere.ModalResult <> mrNone) then
    Exit;
  if Pencere.ClassName = 'TMessageForm' then
  begin
    SonSoru := '';
    for i := 0 to Pencere.ComponentCount - 1 do
      if (Pencere.Components[i] is TLabel) then
        SonSoru := SonSoru + TLabel(Pencere.Components[i]).Caption;
    Inc(SoruSayisi);
    Pencere.ModalResult := Cevap;
  end
  else if Assigned(Isleyici) then
  begin
    Is_ := Isleyici;
    Isleyici := nil;
    try
      Is_(Pencere);
    except
      on E: Exception do
        Kontrol('Pencere isleyicisi', False, E.ClassName + ': ' + E.Message);
    end;
    Pencere.ModalResult := mrCancel;
  end;
end;

procedure Goruntu(Pencere: TForm; const Ad: string);
var
  Resim: TBitmap;
  Png: TPngImage;
begin
  Bekle(300);
  Resim := Pencere.GetFormImage;
  Png := TPngImage.Create;
  try
    Png.Assign(Resim);
    Png.SaveToFile(TPath.Combine(Klasor, Ad + '.png'));
  finally
    Png.Free;
    Resim.Free;
  end;
end;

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

function Cerceve(Sayfa: TTabSheet): TControl;
begin
  Result := Sayfa.Controls[0];
end;

{ Imleci gridde veri hucresine (Satir: 1'den) koyup sag tik menusunu hazirlatir. }
procedure HucreyeGel(Grid: TDBGrid; Kolon, Satir: Integer);
var
  R: TRect;
  N: TPoint;
begin
  R := TGridAc(Grid).CellRect(Kolon + 1, Satir);
  N := Grid.ClientToScreen(Point(R.Left + 4, R.Top + 4));
  SetCursorPos(N.X, N.Y);
  Bekle(200);
end;

procedure IkiSatirSec(Grid: TDBGrid; Adet: Integer);
var
  i: Integer;
  Veri: TDataSet;
begin
  Veri := Grid.DataSource.DataSet;
  Grid.SelectedRows.Clear;
  Veri.First;
  for i := 1 to Adet do
  begin
    Grid.SelectedRows.CurrentRowSelected := True;
    Veri.Next;
  end;
  Veri.First;
  Bekle(200);
end;

procedure Calistir;
var
  Tanim, Okunan: TBaglantiTanimi;
  Bag, Dal, Tablo: TTreeNode;
  Sorgu: TSorguSekme;
  TabloSekmesi: TTabloSekme;
  Acik: TAcikBaglanti;
  Ad, Secilen, Dosya, Yazi: string;
  Once: Integer;
  EskiImlec: TPoint;
  Sik: TArray<TSikSorgu>;
  R: TRect;
  N: TPoint;
  Resim: TBitmap;
  Kirmizi, x, y: Integer;
  Ekran: HDC;
  Png: TPngImage;
begin
  Tanim := Default(TBaglantiTanimi);
  Tanim.Ad := 'TEST';
  Tanim.Sunucu := GetEnvironmentVariable('FBTEST_SUNUCU');
  Tanim.Port := StrToInt(GetEnvironmentVariable('FBTEST_PORT'));
  Tanim.VeritabaniYolu := TPath.Combine(Klasor, 'yeni.fdb');
  Tanim.Kullanici := GetEnvironmentVariable('FBTEST_KULLANICI');
  Tanim.Sifre := GetEnvironmentVariable('FBTEST_SIFRE');
  Tanim.KarakterSeti := VARSAYILAN_KARAKTER_SETI;
  Tanim.SifreyiKaydet := True;
  FbVeritabaniOlustur(Tanim);
  Acik := FbGeciciBaglan(Tanim);
  try
    Acik.Baglanti.ExecSQL('create table DENEME (ID integer not null primary key, TUTAR numeric(15,2), AD varchar(20))');
    Acik.Baglanti.ExecSQL('insert into DENEME values (1, 10.25, ''bir'')');
    Acik.Baglanti.ExecSQL('insert into DENEME values (2, 0.10, null)');
    Acik.Baglanti.ExecSQL('insert into DENEME values (3, null, ''uc'')');
  finally
    Acik.Free;
  end;

  { 55: Canli alani eski dosyada yok, False okunur; kaydedilince korunur }
  BaglantiKaydet(Tanim);
  Kontrol('55 Canli kapali kayit', KayitliBaglantiBul('TEST', Okunan) and not Okunan.Canli);
  Dosya := '';
  for Ad in TDirectory.GetFiles(Klasor, '*.json') do
    if TFile.ReadAllText(Ad).Contains('"Canli"') then
      Dosya := Ad;
  if Dosya <> '' then
  begin
    Yazi := TFile.ReadAllText(Dosya);
    Yazi := TRegEx.Replace(Yazi, '"Canli"\s*:\s*false\s*,\s*', '');
    TFile.WriteAllText(Dosya, Yazi);
    Kontrol('55 Canli alani olmayan eski dosya okunur', not Yazi.Contains('"Canli"') and
      KayitliBaglantiBul('TEST', Okunan) and not Okunan.Canli and (Okunan.Sifre = Tanim.Sifre), Yazi);
  end
  else
    Kontrol('55 baglanti dosyasi bulundu', False);

  Application.CreateForm(TfrmAna, frmAna);
  frmAna.Show;
  Bekci := TBekci.Create;
  Bekle(1500);

  { 54, 60: baglanti penceresi }
  Bekci.Isleyici :=
    procedure(F: TForm)
    var
      P: TfrmBaglanti;
    begin
      P := F as TfrmBaglanti;
      Kontrol('60 kayitli sifre: goster kutusu kapali', not P.chkGoster.Enabled and (P.edtSifre.PasswordChar = '*'));
      P.edtSifre.Text := '';
      Kontrol('60 sifre silinince kutu acilir', P.chkGoster.Enabled);
      P.edtSifre.Text := GetEnvironmentVariable('FBTEST_SIFRE');
      P.chkGoster.Checked := True;
      Kontrol('60 yeni yazilan sifre gosterilir', P.edtSifre.PasswordChar = #0);
      P.chkGoster.Checked := False;
      Kontrol('60 isaret kalkinca gizlenir', P.edtSifre.PasswordChar = '*');
      P.chkCanli.Checked := True;
      Once := Bekci.SoruSayisi;
      P.btnSina.Click;
      Bekle(500);
      Goruntu(P, 'baglanti');
      Yazi := '';
      if Bekci.SoruSayisi = Once + 1 then
        Yazi := Bekci.SonSoru;
      Kontrol('54 Sina basarili: surum ve karakter seti yazar', Yazi.Contains('WIN1254') and Yazi.Contains('.'), Yazi);
      Rapor.Add('      sina: ' + Yazi);
      P.edtSifre.Text := 'yanlis_sifre';
      P.btnSina.Click;
      Bekle(500);
      Kontrol('54 Sina yanlis sifre: anlasilir hata', P.pnlHata.Visible and (P.lblHata.Caption <> Yazi), P.lblHata.Caption);
      Rapor.Add('      sina hata: ' + P.lblHata.Caption);
      Kontrol('54 Sina hicbir sey kaydetmez', KayitliBaglantiBul('TEST', Okunan) and not Okunan.Canli and
        (Okunan.Sifre = Tanim.Sifre));
    end;
  BaglantiPenceresiniGoster('TEST', '', Ad);

  { 55: canli isaretle, kayit korunur }
  frmAna.tvNesneler.Selected := frmAna.tvNesneler.Items.GetFirstNode;
  Bekci.Isleyici :=
    procedure(F: TForm)
    begin
      (F as TfrmBaglanti).chkCanli.Checked := True;
      TfrmBaglanti(F).btnKaydet.Click;
    end;
  frmAna.miDuzenleClick(nil);
  Kontrol('55 Canli pencereden kaydedilip okunur', KayitliBaglantiBul('TEST', Okunan) and Okunan.Canli);

  Bag := frmAna.tvNesneler.Items.GetFirstNode;
  frmAna.tvNesneler.Selected := Bag;
  frmAna.DugumuAc(Bag);
  Bekle(2000);
  Kontrol('Baglanti acildi', FbAcikBaglanti('TEST') <> nil);
  Kontrol('55 CanliUyarisi dolu', CanliUyarisi('TEST').Trim = T('ONAY_CANLI'));
  Goruntu(frmAna, 'ana');

  { 55: sorgu sekmesinde tehlikeli komut onayi }
  frmAna.tvNesneler.Selected := Bag;
  frmAna.tvNesneler.SetFocus;
  frmAna.btnYeniSorguClick(nil);
  Sorgu := Cerceve(frmAna.pcCalisma.ActivePage) as TSorguSekme;
  Kontrol('55 durum cubugu CANLI ile baslar', string(frmAna.stbDurum.Panels[0].Text).StartsWith(T('DURUM_CANLI')), frmAna.stbDurum.Panels[0].Text);
  { Baska dugum secilince canli baglanti adi agacta kirmizi cizilir }
  frmAna.tvNesneler.Selected := Bag.getFirstChild;
  Bekle(300);
  Kirmizi := 0;
  R := Rect(0, 0, 200, 80);
  frmAna.BringToFront;
  frmAna.tvNesneler.Repaint;
  Bekle(500);
  Resim := TBitmap.Create;
  Ekran := GetDC(0);
  try
    N := frmAna.tvNesneler.ClientToScreen(R.TopLeft);
    Resim.SetSize(R.Width, R.Height);
    BitBlt(Resim.Canvas.Handle, 0, 0, R.Width, R.Height, Ekran, N.X, N.Y, SRCCOPY);
    for x := 0 to R.Width - 1 do
      for y := 0 to R.Height - 1 do
        if (GetRValue(Resim.Canvas.Pixels[x, y]) > 180) and (GetGValue(Resim.Canvas.Pixels[x, y]) < 90) then
          Inc(Kirmizi);
    Png := TPngImage.Create;
    Png.Assign(Resim);
    Png.SaveToFile(TPath.Combine(Klasor, 'agac_dugum.png'));
    Png.Free;
  finally
    ReleaseDC(0, Ekran);
    Resim.Free;
  end;
  Rapor.Add('      tema: ' + TStyleManager.ActiveStyle.Name);
  Goruntu(frmAna, 'ana_canli');
  Kontrol('55 agacta baglanti adi kirmizi', Kirmizi > 5, IntToStr(Kirmizi));
  frmAna.tvNesneler.Selected := Bag;
  Once := Bekci.SoruSayisi;
  Sorgu.MetinYaz('delete from DENEME');
  Sorgu.Calistir;
  Bekle(800);
  Kontrol('55 sorgu onayinda canli uyarisi', (Bekci.SoruSayisi = Once + 1) and Bekci.SonSoru.StartsWith(T('ONAY_CANLI')),
    Bekci.SonSoru);

  { 57: dakikada bir oturum dosyasi (soru sorulmadigi icin zamanlayici baslamistir) }
  Sorgu.MetinYaz('select ''OTURUM_IZI'' from rdb$database');
  Bekle(63000);
  Yazi := '';
  for Ad in TDirectory.GetFiles(Klasor, 'oturum.json') do
    Yazi := TFile.ReadAllText(Ad);
  Kontrol('57 oturum dakikada bir yazilir', Yazi.Contains('OTURUM_IZI'), Yazi);

  { 62: sorgu sonucunda secim toplami; 56/61: kayit karti }
  Sorgu.MetinYaz('select ID, TUTAR, AD from DENEME order by ID');
  Sorgu.Calistir;
  Bekle(1500);
  Sorgu.gridSonuc.SetFocus;
  GetCursorPos(EskiImlec);
  IkiSatirSec(Sorgu.gridSonuc, 3);
  HucreyeGel(Sorgu.gridSonuc, 1, 1);
  Sorgu.pmSonucPopup(nil);
  Kontrol('62 sayi kolonunda toplam maddesi gorunur', Sorgu.miToplam.Visible);
  Sorgu.miToplam.Click;
  Bekle(300);
  Rapor.Add('      toplam: ' + Trim(Sorgu.memMesaj.Text));
  Kontrol('62 sorgu: 3 satir, 2 dolu, 10.35', string(Sorgu.memMesaj.Text).Contains('10' + FormatSettings.DecimalSeparator + '35')
    or string(Sorgu.memMesaj.Text).Contains('10.35'), Sorgu.memMesaj.Text);
  HucreyeGel(Sorgu.gridSonuc, 2, 1);
  Sorgu.pmSonucPopup(nil);
  Kontrol('62 metin kolonunda gorunmez', not Sorgu.miToplam.Visible);
  Sorgu.gridSonuc.SelectedRows.Clear;
  HucreyeGel(Sorgu.gridSonuc, 1, 1);
  Sorgu.pmSonucPopup(nil);
  Kontrol('62 secim yokken gorunmez', not Sorgu.miToplam.Visible);
  SetCursorPos(EskiImlec.X, EskiImlec.Y);

  Sorgu.dsSonuc.DataSet.First;
  Sorgu.dsSonuc.DataSet.Next;    { 2. kayit: AD bos }
  Bekci.Isleyici :=
    procedure(F: TForm)
    var
      P: TfrmKayitKarti;
    begin
      P := F as TfrmKayitKarti;
      Kontrol('56 kartta tum kolonlar', P.lvAlanlar.Items.Count = 3);
      Goruntu(P, 'kart');
      P.edtAra.Text := 'tut';
      Kontrol('56 arama kolonu suzer', (P.lvAlanlar.Items.Count = 1) and (P.lvAlanlar.Items[0].Caption = 'TUTAR'));
      P.btnTumunuKopyala.Click;
      Bekle(400);
      Kontrol('56 Tumunu kopyala aramaya bakmaz', Pano.Contains('ID') and Pano.Contains('AD' + #9), Pano);
      P.edtAra.Text := 'yok_boyle';
      Kontrol('56 eslesme yoksa bos liste', P.lvAlanlar.Items.Count = 0);
      P.edtAra.Text := '';
      P.chkBos.Checked := True;
      Kontrol('61 boslari gizle', P.lvAlanlar.Items.Count = 2);
      P.btnSonraki.Click;
      Kontrol('61 sonraki kayitta da uygulanir', (P.lvAlanlar.Items.Count = 2) and (P.lvAlanlar.Items[1].Caption = 'AD'));
      Goruntu(P, 'kart_bos');
      P.chkBos.Checked := False;
      Kontrol('61 isaret kalkinca hepsi', P.lvAlanlar.Items.Count = 3);
    end;
  Sorgu.miKayitKartiClick(nil);

  { 58: cokmeden calistigi (yanip sonme gozle gorulur) }
  ArkaPlandaysaUyar(GetTickCount64 - 10000);
  Kontrol('58 uyari cagrisi hatasiz', True);

  { 59: gecmis aramasi }
  GecmiseEkle('TEST', 'select 111 from rdb$database');
  GecmiseEkle('TEST', 'select 222 from rdb$database');
  SikSorguEkle('birinci', 'select 1 from rdb$database');
  SikSorguEkle('ikinci', 'select 2 from rdb$database');
  SikSorguEkle('ucuncu', 'select 3 from rdb$database');
  Bekci.Isleyici :=
    procedure(F: TForm)
    var
      P: TfrmGecmis;
    begin
      P := F as TfrmGecmis;
      P.edtAra.Text := '222';
      Kontrol('59 gecmis suzulur', P.lvGecmis.Items.Count = 1);
      P.edtAra.Text := 'ikinci';
      Kontrol('59 sik kullanilanlar suzulur', P.lvSik.Items.Count = 1);
      P.pgSekmeler.ActivePage := P.tsSik;
      P.pgSekmelerChange(nil);
      P.lvSik.Items[0].Selected := True;
      Bekle(200);
      Goruntu(P, 'gecmis');
      Bekci.Cevap := mrYes;
      P.btnSil.Click;
      Bekci.Cevap := mrNo;
      Sik := SikSorgulariOku;
      Kontrol('59 aramada silme dogru kaydi siler', (Length(Sik) = 2) and (Sik[0].Ad <> 'ikinci') and
        (Sik[1].Ad <> 'ikinci'), IntToStr(Length(Sik)));
      P.edtAra.Text := 'ucuncu';
      P.lvSik.Items[0].Selected := True;
      Bekle(200);
      P.btnEditore.Click;
    end;
  Secilen := '';
  GecmisPenceresiniGoster('', Secilen);
  Kontrol('59 aramada secilen dogru SQL', Secilen = 'select 3 from rdb$database', Secilen);

  { 63: disa aktarinca klasorde goster }
  Dosya := TPath.Combine(Klasor, 'aktarim.csv');
  Bekci.Isleyici :=
    procedure(F: TForm)
    var
      P: TfrmCsvAktar;
    begin
      P := F as TfrmCsvAktar;
      P.chkInsert.Visible := True;
      P.chkInsert.Checked := True;
      P.chkInsertClick(nil);
      Kontrol('63 INSERT secilince klasor kutusu kapali', not P.chkKlasor.Enabled);
      P.chkInsert.Checked := False;
      P.chkInsertClick(nil);
      Kontrol('63 CSV secilince acik', P.chkKlasor.Enabled);
      P.edtDosya.Text := Dosya;
      P.chkKlasor.Checked := True;
      Goruntu(P, 'aktar');
      P.btnBaslat.Click;
    end;
  CsvPenceresiniGoster(FbAcikBaglanti('TEST'), 'select * from DENEME', 'deneme', 'DENEME', Sorgu.memMesaj.Lines, nil);
  Kontrol('63 dosya yazildi', TFile.Exists(Dosya));

  { 62: tablo sekmesinde toplam; 55: Kaydet ve Tum kayitlari sil onaylari }
  Dal := Bag.getFirstChild;
  Dal.Expand(False);
  Tablo := Dal.getFirstChild;
  frmAna.tvNesneler.Selected := Tablo;
  frmAna.DugumuAc(Tablo);
  Bekle(2000);
  TabloSekmesi := Cerceve(frmAna.pcCalisma.ActivePage) as TTabloSekme;
  TabloSekmesi.gridVeri.SetFocus;
  GetCursorPos(EskiImlec);
  IkiSatirSec(TabloSekmesi.gridVeri, 2);
  HucreyeGel(TabloSekmesi.gridVeri, 1, 1);
  TabloSekmesi.pmVeriPopup(nil);
  Kontrol('62 tablo: toplam maddesi gorunur', TabloSekmesi.miToplam.Visible);
  if TabloSekmesi.miToplam.Visible then
    TabloSekmesi.miToplam.Click;
  Bekle(300);
  Yazi := frmAna.memSonuc.Text;
  Kontrol('62 tablo: toplam 10.35', Yazi.Contains('10.35') or Yazi.Contains('10,35'), Yazi);
  SetCursorPos(EskiImlec.X, EskiImlec.Y);
  TabloSekmesi.gridVeri.SelectedRows.Clear;

  TabloSekmesi.btnDuzenle.Click;
  Bekle(1500);
  TabloSekmesi.dsVeri.DataSet.First;
  TabloSekmesi.dsVeri.DataSet.Edit;
  TabloSekmesi.dsVeri.DataSet.FieldByName('AD').AsString := 'degisti';
  TabloSekmesi.dsVeri.DataSet.Post;
  Once := Bekci.SoruSayisi;
  TabloSekmesi.btnKaydetClick(nil);
  Kontrol('55 tablo Kaydet onayinda canli uyarisi', (Bekci.SoruSayisi = Once + 1) and
    Bekci.SonSoru.StartsWith(T('ONAY_CANLI')), Bekci.SonSoru);
  Bekci.Cevap := mrYes;
  TabloSekmesi.btnDuzenle.Click;    { bekleyeni at }
  Bekci.Cevap := mrNo;
  Bekle(1000);

  Once := Bekci.SoruSayisi;
  frmAna.tvNesneler.Selected := Tablo;
  frmAna.miTabloBosaltClick(nil);
  Kontrol('55 Tum kayitlari sil onayinda canli uyarisi', (Bekci.SoruSayisi = Once + 1) and
    Bekci.SonSoru.StartsWith(T('ONAY_CANLI')), Bekci.SonSoru);
  Kontrol('Hayir denince kayitlar duruyor', FbAcikBaglanti('TEST').Baglanti.ExecSQLScalar('select count(*) from DENEME') = 3);
end;

begin
  Rapor := TStringList.Create;
  Klasor := GetEnvironmentVariable('FBTEST_KLASOR');
  ForceDirectories(Klasor);
  VeriKlasoruAyarla(Klasor);
  Application.Initialize;
  if TStyleManager.IsValidStyle(GetEnvironmentVariable('FBTEST_TEMA')) then
  begin
    TStyleManager.LoadFromFile(GetEnvironmentVariable('FBTEST_TEMA'));
    TStyleManager.TrySetStyle('Windows10');
  end;
  try
    Calistir;
  except
    on E: Exception do
      Kontrol('BEKLENMEYEN HATA', False, E.ClassName + ': ' + E.Message);
  end;
  try
    if frmAna <> nil then
    begin
      Bekci.Cevap := mrNo;
      Kontrol('Kapanis: form kapanmayi kabul eder', frmAna.CloseQuery);
      FreeAndNil(frmAna);
      Bekle(500);
    end;
  except
    on E: Exception do
      Kontrol('Kapanis', False, E.ClassName + ': ' + E.Message);
  end;
  Rapor.Add('Hata sayisi: ' + IntToStr(Hata));
  Rapor.SaveToFile(GetEnvironmentVariable('FBTEST_CIKTI'), TEncoding.UTF8);
  Halt(Hata);
end.

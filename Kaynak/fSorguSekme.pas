{ fSorguSekme.pas - Bir sorgu sekmesinin icerigi: ustte SQL editoru, altta sonuc.
  Frame sadece arayuzu bilir; is uSorgu, uEditor ve uSonucGrid unit'lerindedir.

  Sekme, baglantiyi adiyla (BaglantiAd) hatirlar; calistirirken acik baglantiyi
  listeden alir. Baglanti kapanmissa komut calismaz ve bunu yazar. }
unit fSorguSekme;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, System.Generics.Collections, Data.DB, Vcl.Controls, Vcl.Forms, Vcl.ExtCtrls,
  Vcl.StdCtrls, Vcl.Grids, Vcl.DBGrids, Vcl.Dialogs, Vcl.Menus,
  FireDAC.Comp.Client,
  uDil, uPaket, uOnay, uBaglanti, uMetadata, uSorgu, uEditor, uSonucGrid, uCokluSorgu, uAktar, fCsvAktar, uKullanici, uUygulama, fIndeksOner, uSorguGecmisi, fGecmis, uFiltreSatiri, uSqlDosya, uParametre, fParametre, fKayitKarti, fBulDegistir, uFiltre, fSonucPencere;

type
  TSorguSekme = class(TFrame)
    pnlEditor: TPanel;
    Bolucu: TSplitter;
    pnlSonuc: TPanel;
    pnlSonucBaslik: TPanel;
    lblSonuc: TLabel;
    btnDisaAktar: TButton;
    BolucuMesaj: TSplitter;
    memMesaj: TMemo;
    gridSonuc: TDBGrid;
    dsSonuc: TDataSource;
    pmSonuc: TPopupMenu;
    miKopyala: TMenuItem;
    miBaslikliKopyala: TMenuItem;
    miTumunuKopyala: TMenuItem;
    miTumunuBaslikli: TMenuItem;
    miInListesi: TMenuItem;
    miKayitKarti: TMenuItem;
    miOzet: TMenuItem;
    miDagilim: TMenuItem;
    miKolonAdlari: TMenuItem;
    miJson: TMenuItem;
    miInsertKopyala: TMenuItem;
    miSqlDegeri: TMenuItem;
    miToplam: TMenuItem;
    procedure dsSonucDataChange(Sender: TObject; Field: TField);
    procedure btnDisaAktarClick(Sender: TObject);
    procedure pmSonucPopup(Sender: TObject);
    procedure miKopyalaClick(Sender: TObject);
    procedure miBaslikliKopyalaClick(Sender: TObject);
    procedure miInListesiClick(Sender: TObject);
    procedure miTumunuKopyalaClick(Sender: TObject);
    procedure miTumunuBaslikliClick(Sender: TObject);
    procedure miKayitKartiClick(Sender: TObject);
    procedure miOzetClick(Sender: TObject);
    procedure miDagilimClick(Sender: TObject);
    procedure miKolonAdlariClick(Sender: TObject);
    procedure miJsonClick(Sender: TObject);
    procedure miInsertKopyalaClick(Sender: TObject);
    procedure miSqlDegeriClick(Sender: TObject);
    procedure miToplamClick(Sender: TObject);
  private
    FEditor: TSqlEditor;
    FGrid: TSonucGrid;
    FSonuc: TSorguSonucu;
    FSatir: TFiltreSatiri;
    { Filtre satirinin dayandigi SELECT (kullanicinin calistirdigi, filtresiz hali) ve uygulanan kolon kosulu. }
    FTemelSql: string;
    FSatirKosulu: string;
    { Sag tik menusunun acildigi kolon (IN listesi icin); kolon ustunde degilse bos. }
    FMenuAlan: string;
    { Sag tik bir kolon basligindaysa o kolon (kolon ozeti icin); degilse bos. }
    FOzetAlan: string;
    { Birden fazla satir seciliyken sag tiklanan sayi kolonu (secim toplami icin); degilse bos. }
    FToplamAlan: string;
    { Sorgu parametrelerinin (:AD) son yazilan degerleri, "AD=deger"; bir sonraki calistirmada kutuya gelir. }
    FParametreler: TStringList;
    { Elle islem (seritte Islem baslat): aciksa komutlar bunun icinde calisir, Commit/Rollback'e kadar kalici olmaz.
      Kapaliyken (ya da hic baslatilmamissa) her komut eskisi gibi kendi isleminde hemen onaylanir. }
    FIslem: TFDTransaction;
    { Acik islemde CREATE/ALTER/DROP calisti: islem bitince agac yenilenir (onaylanmamis yapiyi agac goremez). }
    FIslemdeYapi: Boolean;
    { Kodla eklenen menu maddeleri ve "Bu degere gore suz" icin sag tiklanan hucrenin kolonu. }
    FMiDegereSuz, FMiPencere: TMenuItem;
    FSuzAlan: string;
    { Ctrl+R ile gizlenmeden onceki editor yuksekligi. }
    FEditorBoyu: Integer;
    { Son hatada sunucuyla baglanti kopmus: komut bitince "Yeniden baglanilsin mi?" sorulur. }
    FKoptu: Boolean;
    procedure DegereSuzClick(Sender: TObject);
    procedure PencereClick(Sender: TObject);
    function AktifIslem: TFDTransaction;
    procedure MetniCalistir(const Metin: string);
    procedure IslemBittiyse;
    procedure SonucuBirak;
    function ParametreleriDoldur(var Komutlar: TArray<string>; out Ozet: string): Boolean;
    procedure FiltreSatiriDegisti(Sender: TObject);
    procedure FiltreOnerisiIste(const AlanAdi, Yazi: string; Sonuc: TStrings);
    procedure SatirSayisiniYaz;
    procedure MesajYaz(const Metin: string);
    procedure YenidenBaglanSor;
    procedure HataYaz(Hata: Exception);
    function OnayAl(const Komutlar: TArray<string>): Boolean;
    procedure TekKomutCalistir(Bag: TAcikBaglanti; const Sql: string);
    function KayitSatiri(No: Integer; const Kayit: TKomutKaydi): string;
    procedure CokluKomutCalistir(Bag: TAcikBaglanti; const Komutlar: TArray<string>);
    procedure OneriHazirla;
    procedure KolonlariGetir(const Tablo: string; Kolonlar: TStrings);
  public
    BaglantiAd: string;
    No: Integer;
    { Disa aktarma ozeti buraya (ana pencerenin sonuc alani) yazilir; ana pencere atar. }
    AnaSonuc: TStrings;
    { Ana pencerenin alt durum cubugu icin son sorgunun suresi ve satir sayisi (yazi); degisince OnDurum cagrilir. }
    SonSure: string;
    SonSatir: string;
    OnDurum: TNotifyEvent;
    { Calisan komut veritabaninin yapisini degistirdi (CREATE, ALTER, DROP); ana pencere agaci yeniler. }
    OnYapiDegisti: TNotifyEvent;
    { Disa aktarmada INSERT script yeni sorgu sekmesinde acilir; ana pencere atar. }
    ScriptAc: TScriptAcici;
    { "Deger dagilimi": sorgu yeni sekmede acilip calistirilir; ana pencere atar. }
    SorguAc: TScriptAcici;
    { Sekmenin bagli oldugu .sql dosyasi (acilan ya da kaydedilen); bos ise henuz dosyasi yok. }
    Dosya: string;
    destructor Destroy; override;
    procedure Hazirla(SekmeNo: Integer; const Baglanti: string);
    procedure Calistir;
    procedure GecerliKomutuCalistir;
    procedure PlanGoster;
    procedure IndeksOner(SqlYaz: TSqlGoster);
    procedure GecmisiAc;
    { Ctrl+R: sonuc alanini gizler (editor butun yeri kaplar), ikinci kez geri getirir. }
    procedure SonucuGizleGoster;
    { Sonucun yuklenmis satirlarini ayri pencereye kopyalar (karsilastirma icin). Sonuc yoksa nil. }
    function SonucuAyriPencereyeAl: TForm;
    { Kolonun kutusuna Deger hucresine esit kosulu yazip filtreler. Filtre satiri yoksa False. }
    function DegereGoreSuz(const AlanAdi: string): Boolean;
    { Editordeki yaziyi (secim varsa secimi) duzenler: Bicimle dugmesi ve Ctrl+Shift+F. }
    procedure Bicimle;
    { Bul ve degistir penceresini bu sekmenin editoru icin acar (Ctrl+F / Ctrl+H ile ayni). }
    procedure BulDegistir;
    { Editordeki yaziyi .sql dosyasina yazar. Farkli ya da dosyasi yoksa once dosya adi sorulur.
      Yazildiysa True doner (ana pencere sekme basligini yeniler). }
    function SqlKaydet(Farkli: Boolean): Boolean;
    { Dosyasi olan ve kaydedilmemis degisikligi bulunan sekme (kapatirken sorulur). }
    function KaydedilmemisMi: Boolean;
    { Ilk yukleme sonrasi "degisti" isareti kalkar (dosya acilinca cagrilir). }
    procedure DegisimiSifirla;
    procedure EditoreOdaklan;
    procedure MetinYaz(const Metin: string);
    { Nesne adini imlecin yerine yazar ve editore odaklanir. }
    procedure ImleceEkle(const Metin: string);
    { Editordeki yazinin tamami (oturum kaydi icin). }
    function TumMetin: string;
    function Baslik: string;
    procedure YazilariYenile;
    { Elle islem acik mi (Commit ya da Rollback bekleniyor)? }
    function IslemAcik: Boolean;
    { Seritte "Islem baslat": bundan sonraki komutlar Commit/Rollback'e kadar onaylanmaz. }
    procedure IslemBaslat;
    { Seritte Commit (Onayla = True) ya da Rollback. Basarisiz olursa islem acik kalir (hata mesajda). }
    procedure IslemiBitir(Onayla: Boolean);
  end;

implementation

{$R *.dfm}

type
  { Row korumalidir; sag tiklanan satira gitmek icin tek amacli erisim. }
  TSorguGridErisim = class(TDBGrid);

destructor TSorguSekme.Destroy;
begin
  SonucuBirak;
  { Sekme acik islemle kapaniyorsa (soru ana pencerede sorulur; buraya gelmisse) hicbir sey sessizce onaylanmaz: geri alinir. }
  if IslemAcik then
    try
      FIslem.Rollback;
    except
      { Baglanti kopmus olabilir; sunucu islemi zaten geri alir. }
    end;
  FSatir.Free;
  FParametreler.Free;
  inherited;
end;

procedure TSorguSekme.Hazirla(SekmeNo: Integer; const Baglanti: string);
begin
  No := SekmeNo;
  BaglantiAd := Baglanti;
  FEditor := TSqlEditor.Create(pnlEditor);
  FGrid := TSonucGrid.Create(gridSonuc);
  FGrid.MenuEkle(pmSonuc);
  FMiDegereSuz := TMenuItem.Create(Self);
  FMiDegereSuz.OnClick := DegereSuzClick;
  pmSonuc.Items.Insert(0, FMiDegereSuz);
  FMiPencere := TMenuItem.Create(Self);
  FMiPencere.OnClick := PencereClick;
  pmSonuc.Items.Add(FMiPencere);
  FSatir := TFiltreSatiri.Create(gridSonuc, FiltreSatiriDegisti);
  FSatir.OnOneri := FiltreOnerisiIste;
  FEditor.KolonGetirici := KolonlariGetir;
  FParametreler := TStringList.Create;
  OneriHazirla;
  YazilariYenile;
end;

{ Ctrl+Bosluk listesi icin anahtar kelimeleri ve veritabani nesne adlarini editore verir. }
procedure TSorguSekme.OneriHazirla;
var
  Bag: TAcikBaglanti;
  Adlar, Gecici: TStringList;
begin
  Bag := FbAcikBaglanti(BaglantiAd);
  if Bag = nil then
    Exit;
  FEditor.AnahtarKelimeleriYukle(PaketKlasoru + '\anahtar_kelimeler.txt', Bag.Surum);
  Adlar := TStringList.Create;
  Gecici := TStringList.Create;
  try
    try
      TablolariGetir(Bag, Gecici);
      Adlar.AddStrings(Gecici);
      ViewlariGetir(Bag, Gecici);
      Adlar.AddStrings(Gecici);
      ProsedurleriGetir(Bag, Gecici);
      Adlar.AddStrings(Gecici);
      GeneratorleriGetir(Bag, Gecici);
      Adlar.AddStrings(Gecici);
    except
      { Nesne adlari alinamazsa sadece anahtar kelimeler onerilir; sekme yine acilir. }
    end;
    FEditor.NesneAdlariniVer(Adlar);
  finally
    Gecici.Free;
    Adlar.Free;
  end;
end;

{ "ad." yazilinca editor bunu cagirir: tablonun kolon adlarini verir, tablo yoksa bos birakir. }
procedure TSorguSekme.KolonlariGetir(const Tablo: string; Kolonlar: TStrings);
var
  Bag: TAcikBaglanti;
  Kolon: TFDMemTable;
begin
  Bag := FbAcikBaglanti(BaglantiAd);
  if Bag = nil then
    Exit;
  try
    Kolon := KolonTablosuOlustur(Bag, Tablo, nil);
    try
      while not Kolon.Eof do
      begin
        Kolonlar.Add(Kolon.FieldByName('AD').AsString);
        Kolon.Next;
      end;
    finally
      Kolon.Free;
    end;
  except
    { Tablo bulunamadi ya da okunamadi: kolon onerisi acilmaz, hata gosterilmez. }
  end;
end;

function TSorguSekme.Baslik: string;
begin
  if Dosya <> '' then
    Result := ExtractFileName(Dosya) + ' [' + BaglantiAd + ']'
  else
    Result := T('SEKME_SORGU') + ' ' + IntToStr(No) + ' [' + BaglantiAd + ']';
  if IslemAcik then
    Result := Result + T('SEKME_ISLEM_EKI');
end;

function TSorguSekme.IslemAcik: Boolean;
begin
  Result := (FIslem <> nil) and (FIslem.Connection <> nil) and FIslem.Active;
end;

{ Komutlarin calisacagi islem: elle islem aciksa o, degilse nil (komut kendi isleminde, otomatik onay). }
function TSorguSekme.AktifIslem: TFDTransaction;
begin
  Result := nil;
  if IslemAcik then
    Result := FIslem;
end;

procedure TSorguSekme.IslemBaslat;
var
  Bag: TAcikBaglanti;
begin
  if IslemAcik then
    Exit;
  Bag := FbAcikBaglanti(BaglantiAd);
  if Bag = nil then
  begin
    MesajYaz(TF('ERR_SORGU_BAGLANTI_YOK', [BaglantiAd]));
    Exit;
  end;
  { Baglanti kapanip yeniden acildiysa eski islem nesnesi eski baglantiya aittir: yenisi kurulur. }
  if (FIslem <> nil) and (FIslem.Connection <> Bag.Baglanti) then
  begin
    SonucuBirak;
    FreeAndNil(FIslem);
  end;
  if FIslem = nil then
    FIslem := ElleIslemOlustur(Bag, Self);
  try
    FIslem.StartTransaction;
  except
    on E: Exception do
    begin
      HataYaz(E);
      Exit;
    end;
  end;
  FIslemdeYapi := False;
  MesajYaz(T('MSG_ISLEM_BASLADI') + sLineBreak + sLineBreak + TF('MSG_ISLEM_SQL', [ELLE_ISLEM_SQL]));
  SatirSayisiniYaz;
end;

procedure TSorguSekme.IslemiBitir(Onayla: Boolean);
begin
  if not IslemAcik then
    Exit;
  try
    if Onayla then
      FIslem.Commit
    else
      FIslem.Rollback;
  except
    on E: Exception do
    begin
      { Islem acik kalir; kullanici Rollback'i deneyebilir. }
      HataYaz(E);
      SatirSayisiniYaz;
      Exit;
    end;
  end;
  if Onayla then
    MesajYaz(T('MSG_ISLEM_ONAYLANDI') + sLineBreak + sLineBreak + TF('MSG_ISLEM_SQL', ['COMMIT']))
  else
    MesajYaz(T('MSG_ISLEM_GERI_ALINDI') + sLineBreak + sLineBreak + TF('MSG_ISLEM_SQL', ['ROLLBACK']));
  IslemBittiyse;
  SatirSayisiniYaz;
end;

{ Islem bittiyse (dugmeyle ya da betikteki COMMIT/ROLLBACK ile) ve icinde yapi degistiyse agac yenilenir. }
procedure TSorguSekme.IslemBittiyse;
begin
  if IslemAcik or not FIslemdeYapi then
    Exit;
  FIslemdeYapi := False;
  if Assigned(OnYapiDegisti) then
    OnYapiDegisti(Self);
end;

{ Sorgu > Kaydet / Farkli kaydet. Var olan dosyanin ustune yazmadan once Windows'un kendi
  "uzerine yazilsin mi" sorusu cikar (ofOverwritePrompt); bilinen dosyaya Kaydet sormadan yazar. }
function TSorguSekme.SqlKaydet(Farkli: Boolean): Boolean;
var
  Pencere: TSaveDialog;
  Yol: string;
begin
  Result := False;
  Yol := Dosya;
  if Farkli or (Yol = '') then
  begin
    Pencere := TSaveDialog.Create(nil);
    try
      Pencere.Title := T('SQL_KAYDET_BASLIK');
      Pencere.Filter := T('SQL_FILTRE_SQL') + '|*.sql|' + T('SQL_FILTRE_HEPSI') + '|*.*';
      Pencere.DefaultExt := 'sql';
      Pencere.Options := Pencere.Options + [ofOverwritePrompt];
      if Dosya <> '' then
        Pencere.FileName := Dosya
      else
        Pencere.FileName := 'sorgu.sql';
      if not Pencere.Execute then
        Exit;
      Yol := Pencere.FileName;
    finally
      Pencere.Free;
    end;
  end;
  try
    SqlDosyasiniYaz(Yol, FEditor.TumMetin);
  except
    on E: Exception do
    begin
      MesajYaz(TF('ERR_SQL_YAZILAMADI', [Yol]) + sLineBreak + T('AYRINTI') + ': ' + E.Message);
      Exit;
    end;
  end;
  Dosya := Yol;
  FEditor.DegisimiSifirla;
  MesajYaz(TF('MSG_SQL_KAYDEDILDI', [Yol]));
  Result := True;
end;

function TSorguSekme.KaydedilmemisMi: Boolean;
begin
  Result := (Dosya <> '') and FEditor.Degisti;
end;

procedure TSorguSekme.DegisimiSifirla;
begin
  FEditor.DegisimiSifirla;
end;

procedure TSorguSekme.EditoreOdaklan;
begin
  FEditor.OdakVer;
end;

procedure TSorguSekme.ImleceEkle(const Metin: string);
begin
  FEditor.ImleceEkle(Metin);
  FEditor.OdakVer;
end;

procedure TSorguSekme.MetinYaz(const Metin: string);
begin
  FEditor.MetinYaz(Metin);
end;

function TSorguSekme.TumMetin: string;
begin
  Result := FEditor.TumMetin;
end;

procedure TSorguSekme.YazilariYenile;
begin
  btnDisaAktar.Caption := T('AKTAR_DUGME');
  DugmeyiYaziyaUydur(btnDisaAktar);
  if FSatir <> nil then
    FSatir.YazilariYenile;
  SatirSayisiniYaz;
end;

{ Onceki sonucu kapatir: once izgaranin baglantisi kopar, sonra sorgu serbest kalir. }
procedure TSorguSekme.SonucuBirak;
begin
  dsSonuc.DataSet := nil;
  FreeAndNil(FSonuc);
  FTemelSql := '';
  FSatirKosulu := '';
  { Sonuc yok: filtre kutulari kalkar (Esitle, veri seti yokken kutulari siler). }
  if FSatir <> nil then
    FSatir.Esitle;
end;

{ Kolon altindaki bir kutuya Enter basildi (ya da listeden deger secildi): ayni SELECT, kolon kosullariyla filtrelenmis
  olarak yeniden calisir (SELECT * FROM (sorgu) WHERE ...). Calismazsa onceki sonuc kalir, hata mesaj kutusuna yazilir. }
procedure TSorguSekme.FiltreSatiriDegisti(Sender: TObject);
var
  Bag: TAcikBaglanti;
  Yeni: TSorguSonucu;
  Kosul, Hata, Sql: string;
begin
  if FTemelSql = '' then
    Exit;
  Kosul := FSatir.Kosul(Hata);
  if (Hata <> '') or (Kosul = FSatirKosulu) then
    Exit;
  Bag := FbAcikBaglanti(BaglantiAd);
  if Bag = nil then
  begin
    MesajYaz(TF('ERR_SORGU_BAGLANTI_YOK', [BaglantiAd]));
    Exit;
  end;
  Sql := FiltreliSorguSql(FTemelSql, Kosul);
  try
    Yeni := SorguCalistir(Bag, Sql, AktifIslem);
  except
    on E: Exception do
    begin
      HataYaz(E);
      MesajYaz(T('ERR_SORGU_FILTRE') + sLineBreak + sLineBreak + memMesaj.Text + sLineBreak + sLineBreak + Sql);
      Exit;
    end;
  end;
  dsSonuc.DataSet := nil;
  FSonuc.Free;
  FSonuc := Yeni;
  dsSonuc.DataSet := FSonuc.Sorgu;
  FGrid.YeniSonuc;
  FSatirKosulu := Kosul;
  FSatir.Esitle;
  MesajYaz(TF('MSG_SORGU_FILTRELI', [FSonuc.Sure]) + sLineBreak + Sql);
  SatirSayisiniYaz;
end;

{ Kolon kutusuna yazarken: o kolonun sonuctaki degerlerinden en cok 10 tanesi (sonuc, SELECT'in kendisinden okunur). }
procedure TSorguSekme.FiltreOnerisiIste(const AlanAdi, Yazi: string; Sonuc: TStrings);
var
  Bag: TAcikBaglanti;
  Diger, Hata, Deger: string;
begin
  Bag := FbAcikBaglanti(BaglantiAd);
  if (Bag = nil) or (FTemelSql = '') then
    Exit;
  Diger := FSatir.Kosul(Hata, AlanAdi);
  if Hata <> '' then
    Exit;
  try
    for Deger in SonucAlanDegerleri(Bag, FTemelSql, AlanAdi, Yazi, Diger, ONERI_ADET) do
      Sonuc.Add(Deger);
  except
    { Oneri alinamazsa (sorgu turetilmis tablo olamiyor) liste bos kalir; hata Enter'da zaten yazilir. }
  end;
end;

procedure TSorguSekme.SatirSayisiniYaz;
var
  Sayi: Integer;
begin
  { Disa aktar dugmesi yalnizca satir donduren bir sonuc varken etkin. }
  btnDisaAktar.Enabled := (FSonuc <> nil) and FSonuc.SatirVar;
  SonSure := '';
  SonSatir := '';
  if FSonuc <> nil then
    SonSure := TF('DURUM_SURE', [FSonuc.Sure]);
  if (FSonuc = nil) or not FSonuc.SatirVar then
  begin
    lblSonuc.Caption := T('LBL_SONUC');
    if Assigned(OnDurum) then
      OnDurum(Self);
    Exit;
  end;
  Sayi := FSonuc.Sorgu.RecordCount;
  SonSatir := TF('DURUM_SATIR', [Sayi]);
  if Assigned(OnDurum) then
    OnDurum(Self);
  lblSonuc.Caption := TF('LBL_SATIR_YUKLENDI', [Sayi]);
  if (Sayi > 0) and (Sayi mod SATIR_PARCASI = 0) then
    lblSonuc.Caption := lblSonuc.Caption + ' ' + TF('LBL_SATIR_DEVAMI', [SATIR_PARCASI]);
end;

{ Kullanici asagi indikce yeni satirlar gelir; yazi her satirda guncellenir. }
procedure TSorguSekme.dsSonucDataChange(Sender: TObject; Field: TField);
begin
  SatirSayisiniYaz;
end;

{ Sag tik menusu: tiklanan hucre aktif hucre olur (Ctrl+tikla satir secimi yoksa); IN listesi o kolon icin. }
procedure TSorguSekme.pmSonucPopup(Sender: TObject);
var
  Nokta: TPoint;
  Koordinat: TGridCoord;
  Veri: TDataSet;
  SonucVar: Boolean;
begin
  FMenuAlan := '';
  FOzetAlan := '';
  FToplamAlan := '';
  FSuzAlan := '';
  FGrid.MenuHazirla;
  Veri := dsSonuc.DataSet;
  SonucVar := (Veri <> nil) and Veri.Active and not Veri.IsEmpty;
  Nokta := gridSonuc.ScreenToClient(Mouse.CursorPos);
  Koordinat := gridSonuc.MouseCoord(Nokta.X, Nokta.Y);
  if SonucVar and (Koordinat.X > 0) and (Koordinat.X <= gridSonuc.Columns.Count) then
  begin
    if (Koordinat.Y > 0) and (gridSonuc.SelectedRows.Count = 0) then
    begin
      Veri.MoveBy(Koordinat.Y - TSorguGridErisim(gridSonuc).Row);
      gridSonuc.SelectedIndex := Koordinat.X - 1;
    end;
    if (Koordinat.Y > 0) and (FTemelSql <> '') and FiltreyeUygunMu(gridSonuc.Columns[Koordinat.X - 1].Field) then
      FSuzAlan := gridSonuc.Columns[Koordinat.X - 1].FieldName;
    if InListesineUygunMu(gridSonuc.Columns[Koordinat.X - 1].Field) then
      FMenuAlan := gridSonuc.Columns[Koordinat.X - 1].FieldName;
    if (Koordinat.Y > 0) and (gridSonuc.SelectedRows.Count > 1) and
      (gridSonuc.Columns[Koordinat.X - 1].Field <> nil) and SayisalAlanMi(gridSonuc.Columns[Koordinat.X - 1].Field) then
      FToplamAlan := gridSonuc.Columns[Koordinat.X - 1].FieldName;
    { Ozet yalniz basliga sag tiklayinca ve yeniden okunabilen tek SELECT sonucunda. }
    if (Koordinat.Y = 0) and (FTemelSql <> '') and FiltreyeUygunMu(gridSonuc.Columns[Koordinat.X - 1].Field) then
      FOzetAlan := gridSonuc.Columns[Koordinat.X - 1].FieldName;
  end;
  FMiDegereSuz.Caption := T('MENU_DEGERE_SUZ');
  FMiDegereSuz.Visible := FSuzAlan <> '';
  FMiPencere.Caption := T('MENU_SONUC_PENCERE');
  FMiPencere.Enabled := SonucVar;
  miOzet.Caption := T('OZET_MENU');
  miOzet.Visible := FOzetAlan <> '';
  miDagilim.Caption := T('DAGILIM_MENU');
  miDagilim.Visible := FOzetAlan <> '';
  miKopyala.Caption := T('GRID_KOPYALA');
  miBaslikliKopyala.Caption := T('GRID_BASLIKLI_KOPYALA');
  if FMenuAlan <> '' then
    miInListesi.Caption := TF('GRID_IN_LISTESI', [FMenuAlan])
  else
    miInListesi.Caption := T('GRID_IN_LISTESI_KOLONSUZ');
  miTumunuKopyala.Caption := T('GRID_TUMUNU_KOPYALA');
  miTumunuBaslikli.Caption := T('GRID_TUMUNU_BASLIKLI');
  miTumunuKopyala.Enabled := SonucVar;
  miTumunuBaslikli.Enabled := SonucVar;
  miKopyala.Enabled := SonucVar;
  miBaslikliKopyala.Enabled := SonucVar;
  miInListesi.Enabled := FMenuAlan <> '';
  miKayitKarti.Caption := T('MENU_KAYIT_KARTI');
  miKayitKarti.Enabled := SonucVar;
  miKolonAdlari.Caption := T('MENU_KOLON_ADLARI');
  miKolonAdlari.Enabled := SonucVar;
  miJson.Caption := T('MENU_JSON_KOPYALA');
  miJson.Enabled := SonucVar;
  miInsertKopyala.Caption := T('MENU_INSERT_KOPYALA');
  miInsertKopyala.Enabled := SonucVar;
  miSqlDegeri.Caption := T('MENU_SQL_DEGERI');
  miSqlDegeri.Enabled := SonucVar;
  miToplam.Caption := T('MENU_SECIM_TOPLAM');
  miToplam.Visible := FToplamAlan <> '';
end;

{ Sag tik "Degeri SQL olarak kopyala": aktif hucre 'metin' / 12 / NULL gibi SQL degeri olarak panoya. }
procedure TSorguSekme.miToplamClick(Sender: TObject);
var
  Satir, Dolu: Integer;
  Toplam, Ortalama: string;
begin
  if FGrid.SecimToplami(FToplamAlan, Satir, Dolu, Toplam, Ortalama) then
    MesajYaz(TF('MSG_SECIM_TOPLAM', [Satir, FToplamAlan, Dolu, Toplam, Ortalama]));
end;

procedure TSorguSekme.miSqlDegeriClick(Sender: TObject);
begin
  if FGrid.HucreyiSqlKopyala then
    MesajYaz(T('MSG_SQL_DEGERI_KOPYALANDI'));
end;

{ Sag tik "Satiri INSERT olarak kopyala": secili satirlar INSERT INTO TABLO_ADI (...) VALUES (...); olarak panoya;
  hedef tablo adi sorgudan bilinmez, TABLO_ADI yazilir (kullanici degistirir). Hicbir sey calismaz. }
procedure TSorguSekme.miInsertKopyalaClick(Sender: TObject);
var
  Atlanacak: TStringList;
  Ikili, Mesaj: string;
  Sayi: Integer;
begin
  Atlanacak := TStringList.Create;
  try
    Sayi := FGrid.SecimiInsertKopyala('TABLO_ADI', Atlanacak, Ikili);
  finally
    Atlanacak.Free;
  end;
  if Sayi = 0 then
    Exit;
  Mesaj := TF('MSG_INSERT_KOPYALANDI', [Sayi, 'TABLO_ADI']);
  if Ikili <> '' then
    Mesaj := Mesaj + sLineBreak + TF('MSG_INSERT_IKILI_ATLANDI', [Ikili]);
  MesajYaz(Mesaj);
end;

{ Sag tik "Kolon adlarini kopyala": A, B, C olarak panoya. }
procedure TSorguSekme.miKolonAdlariClick(Sender: TObject);
begin
  MesajYaz(TF('MSG_KOLON_ADLARI_KOPYALANDI', [FGrid.KolonAdlariniKopyala]));
end;

{ Sag tik "JSON olarak kopyala": yuklenmis satirlar JSON dizisi olarak panoya. }
procedure TSorguSekme.miJsonClick(Sender: TObject);
begin
  MesajYaz(TF('MSG_TUMU_KOPYALANDI', [FGrid.TumunuJsonKopyala]));
end;

{ Sag tik "Kayit karti": imlecin bulundugu kaydin kolonlari alt alta, ayri pencerede (yalniz okur).
  Sonraki, yuklenmis satirlar bitince sunucudan devamini getirir (gridde asagi inmek gibi). }
procedure TSorguSekme.miKayitKartiClick(Sender: TObject);
begin
  KayitKartiGoster(Baslik, dsSonuc.DataSet);
end;

{ Kolon ozeti: hesap sunucuda, calistirilan SELECT'in tum satirlarinda (filtre satiri uygulanir). Yalniz okur. }
function TSorguSekme.DegereGoreSuz(const AlanAdi: string): Boolean;
var
  Alan: TField;
  Yazi: string;
begin
  Result := False;
  if (FTemelSql = '') or (dsSonuc.DataSet = nil) then
    Exit;
  Alan := dsSonuc.DataSet.FindField(AlanAdi);
  if (Alan = nil) or not FiltreyeUygunMu(Alan) then
    Exit;
  if Alan.IsNull then
    Yazi := '-'
  else
  begin
    Yazi := DegerYazisi(Alan);
    { Filtre kutusu tirnaksiz deger ister. }
    if (Length(Yazi) >= 2) and (Yazi[1] = '''') then
      Yazi := StringReplace(Copy(Yazi, 2, Length(Yazi) - 2), '''''', '''', [rfReplaceAll]);
    Yazi := '=' + Yazi;
  end;
  if (Pos(#10, Yazi) > 0) or not FSatir.DegerYaz(AlanAdi, Yazi) then
    Exit;
  FiltreSatiriDegisti(Self);
  Result := True;
end;

procedure TSorguSekme.DegereSuzClick(Sender: TObject);
begin
  if not DegereGoreSuz(FSuzAlan) then
    MesajYaz(T('MSG_SUZULEMEDI'));
end;

function TSorguSekme.SonucuAyriPencereyeAl: TForm;
begin
  Result := SonucPenceresiAc(dsSonuc.DataSet,
    Baslik + '  -  ' + FormatDateTime('hh:nn:ss', Now) + '  -  ' + SonSatir);
end;

procedure TSorguSekme.PencereClick(Sender: TObject);
begin
  SonucuAyriPencereyeAl;
end;

procedure TSorguSekme.SonucuGizleGoster;
begin
  if pnlSonuc.Visible then
  begin
    FEditorBoyu := pnlEditor.Height;
    pnlSonuc.Visible := False;
    Bolucu.Visible := False;
    pnlEditor.Align := alClient;
    EditoreOdaklan;
  end
  else
  begin
    pnlEditor.Align := alTop;
    pnlEditor.Height := FEditorBoyu;
    Bolucu.Visible := True;
    pnlSonuc.Visible := True;
    Bolucu.Top := pnlEditor.Height;
  end;
end;

procedure TSorguSekme.miOzetClick(Sender: TObject);
var
  Bag: TAcikBaglanti;
  Alan: TField;
  Kapsam: TOzetKapsami;
  Ozet: TKolonOzeti;
  Sql: string;
begin
  if (FOzetAlan = '') or (FTemelSql = '') or (dsSonuc.DataSet = nil) then
    Exit;
  Alan := dsSonuc.DataSet.FindField(FOzetAlan);
  if Alan = nil then
    Exit;
  Bag := FbAcikBaglanti(BaglantiAd);
  if Bag = nil then
  begin
    MesajYaz(TF('ERR_SORGU_BAGLANTI_YOK', [BaglantiAd]));
    Exit;
  end;
  Kapsam := OzetKapsami(Alan);
  Sql := SorguOzetiSql(FTemelSql, FOzetAlan, Kapsam, FSatirKosulu);
  try
    Ozet := SorguOzeti(Bag, FTemelSql, FOzetAlan, Kapsam, FSatirKosulu, AktifIslem);
  except
    on E: Exception do
    begin
      HataYaz(E);
      MesajYaz(memMesaj.Text + sLineBreak + sLineBreak + Sql);
      Exit;
    end;
  end;
  MesajYaz(OzetMetni(FOzetAlan, Kapsam, Ozet, FSatirKosulu <> '') + sLineBreak + sLineBreak + Sql);
end;

{ Kolon basligina sag tik "Deger dagilimi": calistirilan SELECT uzerinde, filtre satiriyla, yeni sorgu sekmesinde. }
procedure TSorguSekme.miDagilimClick(Sender: TObject);
begin
  if (FOzetAlan <> '') and (FTemelSql <> '') and Assigned(SorguAc) then
    SorguAc(BaglantiAd, SorguDagilimSql(FTemelSql, FOzetAlan, FSatirKosulu));
end;

procedure TSorguSekme.miKopyalaClick(Sender: TObject);
begin
  FGrid.SecimiKopyala(False);
end;

procedure TSorguSekme.miBaslikliKopyalaClick(Sender: TObject);
begin
  FGrid.SecimiKopyala(True);
end;

{ Yuklenmis satirlarin hepsi panoya (sunucudan yeni satir cekilmez); kac satir kopyalandigi mesaj alanina yazilir. }
procedure TSorguSekme.miTumunuKopyalaClick(Sender: TObject);
begin
  MesajYaz(TF('MSG_TUMU_KOPYALANDI', [FGrid.TumunuKopyala(False)]));
end;

procedure TSorguSekme.miTumunuBaslikliClick(Sender: TObject);
begin
  MesajYaz(TF('MSG_TUMU_KOPYALANDI', [FGrid.TumunuKopyala(True)]));
end;

{ Kolonun yuklenmis degerleri panoya: (1, 2, 3) ya da ('a', 'b'). Firebird sinirini asarsa uyarir. }
procedure TSorguSekme.miInListesiClick(Sender: TObject);
var
  Sayi: Integer;
  Metin: string;
begin
  if FMenuAlan = '' then
    Exit;
  Sayi := FGrid.KolonuInListesiKopyala(FMenuAlan);
  if Sayi = 0 then
  begin
    MesajYaz(TF('MSG_IN_LISTESI_BOS', [FMenuAlan]));
    Exit;
  end;
  Metin := TF('MSG_IN_LISTESI_KOPYALANDI', [Sayi, FMenuAlan]);
  if Sayi > IN_LISTESI_SINIRI then
    Metin := Metin + sLineBreak + TF('MSG_IN_LISTESI_SINIR', [IN_LISTESI_SINIRI]);
  MesajYaz(Metin);
end;

{ Dugme: ekrandaki sonucu uretan SELECT'i yeniden calistirip TUM satirlari CSV'ye yazar (bkz. uAktar). }
procedure TSorguSekme.btnDisaAktarClick(Sender: TObject);
var
  Bag: TAcikBaglanti;
begin
  Bag := FbAcikBaglanti(BaglantiAd);
  if Bag = nil then
  begin
    MesajYaz(TF('ERR_SORGU_BAGLANTI_YOK', [BaglantiAd]));
    Exit;
  end;
  CsvPenceresiniGoster(Bag, FSonuc.Sorgu.SQL.Text, T('AKTAR_AD_SORGU'), '', AnaSonuc, ScriptAc,
    FSatirKosulu <> '');
end;

{ Mesaj kutusuna yazar ve kutuyu en uste kaydirir (ilk satir, ornegin hata, gorunsun). }
procedure TSorguSekme.MesajYaz(const Metin: string);
begin
  memMesaj.Lines.Text := Metin;
  memMesaj.Perform(EM_LINESCROLL, 0, -memMesaj.Lines.Count);
end;

procedure TSorguSekme.HataYaz(Hata: Exception);
var
  Bag: TAcikBaglanti;
begin
  MesajYaz(HataMetniniCevir(Hata) + sLineBreak + T('AYRINTI') + ': ' + Hata.Message);
  Bag := FbAcikBaglanti(BaglantiAd);
  { Kopma hatadan da anlasilir: baglanti Ping ile hala acik gorunebiliyor (oturum sunucuda sonlandirilinca). }
  if (Bag <> nil) and ((HataMetniniCevir(Hata) = T('ERR_KOPTU')) or not Bag.Baglanti.Ping) then
    FKoptu := True;
end;

{ Baglanti kopmussa sorar; evet denirse ayni baglanti yeniden acilir. Komut kendiliginden tekrar calistirilmaz. }
procedure TSorguSekme.YenidenBaglanSor;
var
  Bag: TAcikBaglanti;
begin
  if not FKoptu then
    Exit;
  FKoptu := False;
  Bag := FbAcikBaglanti(BaglantiAd);
  if (Bag = nil) or not OnayIste(TF('ONAY_YENIDEN_BAGLAN', [BaglantiAd])) then
    Exit;
  { Eski sonuc ve elle islem kopan baglantiya aittir: birakilir. }
  SonucuBirak;
  FreeAndNil(FIslem);
  FIslemdeYapi := False;
  try
    FbYenidenBaglan(Bag);
    MesajYaz(TF('MSG_YENIDEN_BAGLANDI', [BaglantiAd]));
  except
    on E: Exception do
      MesajYaz(HataMetniniCevir(E) + sLineBreak + T('AYRINTI') + ': ' + E.Message);
  end;
  if Assigned(OnDurum) then
    OnDurum(Self);
end;

{ Tek komut: kullanici onayi (tehlikeliyse). Birden fazla: tek onay penceresi, tehlikeli
  komutlar (en fazla ilk 60 karakteri) acikca listelenir. Onay verilmezse hicbiri calismaz. }
function TSorguSekme.OnayAl(const Komutlar: TArray<string>): Boolean;
var
  i: Integer;
  Anahtar, Liste: string;
begin
  Result := True;
  if Length(Komutlar) = 1 then
  begin
    Anahtar := TehlikeliSorguUyarisi(Komutlar[0]);
    if Anahtar <> '' then
      Result := OnayIste(CanliUyarisi(BaglantiAd) + T(Anahtar));
    Exit;
  end;
  Liste := '';
  for i := 0 to High(Komutlar) do
  begin
    Anahtar := TehlikeliSorguUyarisi(Komutlar[i]);
    if Anahtar = 'ONAY_SORGU_DROP' then
      Liste := Liste + TF('ONAY_COKLU_SATIR', [i + 1, Copy(Trim(Komutlar[i]), 1, 60), T('ETIKET_DROP')]) + sLineBreak
    else if Anahtar <> '' then
      Liste := Liste + TF('ONAY_COKLU_SATIR', [i + 1, Copy(Trim(Komutlar[i]), 1, 60), T('ETIKET_WHERE_YOK')]) + sLineBreak;
  end;
  if Liste <> '' then
    Result := OnayIste(CanliUyarisi(BaglantiAd) + TF('ONAY_COKLU_KOMUT', [Length(Komutlar)]) + sLineBreak + sLineBreak + Liste +
      sLineBreak + T('ONAY_COKLU_SON'));
end;

{ Tek komut: sonuc izgarada, 500'er satir. }
procedure TSorguSekme.TekKomutCalistir(Bag: TAcikBaglanti; const Sql: string);
var
  Islemde: Boolean;
begin
  Islemde := IslemAcik;
  try
    FSonuc := SorguCalistir(Bag, Sql, AktifIslem);
  except
    on E: Exception do
    begin
      HataYaz(E);
      SatirSayisiniYaz;
      Exit;
    end;
  end;
  if FSonuc.SatirVar then
  begin
    dsSonuc.DataSet := FSonuc.Sorgu;
    FGrid.YeniSonuc;
    if Islemde then
      MesajYaz(TF('MSG_SORGU_SECIM_ISLEMDE', [FSonuc.Sure]))
    else
      MesajYaz(TF('MSG_SORGU_SECIM', [FSonuc.Sure]));
    { Filtre satiri yalniz SELECT sonucunda acilir (baska satir donduren komutlar filtre icin yeniden calistirilmaz). }
    FSatir.Temizle;
    FSatir.Esitle;
    if SecimSorgusuMu(Sql) then
      FTemelSql := Sql
    else
      FSatir.Etkin(False);
  end
  else if Islemde and (FSonuc.Etkilenen >= 0) then
    MesajYaz(TF('MSG_SORGU_DEGISTI_ISLEMDE', [FSonuc.Etkilenen, FSonuc.Sure]))
  else if Islemde then
    MesajYaz(TF('MSG_SORGU_TAMAM_ISLEMDE', [FSonuc.Sure]))
  else if FSonuc.Etkilenen >= 0 then
    MesajYaz(TF('MSG_SORGU_DEGISTI', [FSonuc.Etkilenen, FSonuc.Sure]))
  else
    MesajYaz(TF('MSG_SORGU_TAMAM', [FSonuc.Sure]));
  SatirSayisiniYaz;
  { Acik islemdeki yapi degisikligini agac henuz goremez: agac islem bitince yenilenir. }
  if YapiKomutuMu(Sql) and Islemde then
    FIslemdeYapi := True
  else if YapiKomutuMu(Sql) and Assigned(OnYapiDegisti) then
    OnYapiDegisti(Self);
end;

{ Bir komutun mesaj kutusundaki satiri. }
function TSorguSekme.KayitSatiri(No: Integer; const Kayit: TKomutKaydi): string;
begin
  Result := '';
  if Kayit.OncekiSonucKapandi then
    Result := TF('MSG_ONCEKI_SONUC_KAPANDI', [No]) + sLineBreak;
  case Kayit.Durum of
    kdAtlandi:
      if Kayit.Tur = ktCommit then
        Result := Result + TF('MSG_COMMIT_ATLANDI', [No])
      else
        Result := Result + TF('MSG_ISQL_ATLANDI', [No, Kayit.Komut]);
    kdDurdu:
      Result := Result + TF('ERR_ROLLBACK_YOK', [No]);
    kdHata:
      Result := Result + TF('ERR_KOMUT_HATASI', [No, Kayit.Hata]) + sLineBreak + T('AYRINTI') + ': ' + Kayit.Ayrinti;
  else
    if Kayit.Tur = ktCommit then
      Result := Result + TF('MSG_KOMUT_COMMIT', [No])
    else if Kayit.Tur = ktRollback then
      Result := Result + TF('MSG_KOMUT_ROLLBACK', [No])
    else if Kayit.SatirVar then
      Result := Result + TF('MSG_KOMUT_SATIRI_SECIM', [No, Kayit.Sure])
    else if Kayit.Etkilenen >= 0 then
      Result := Result + TF('MSG_KOMUT_SATIRI_DEGISTI', [No, Kayit.Etkilenen, Kayit.Sure])
    else
      Result := Result + TF('MSG_KOMUT_SATIRI_TAMAM', [No, Kayit.Sure]);
  end;
end;

{ Birden fazla komut: sirayla calisir, ilk hatada durur. Son SELECT'in sonucu izgarada kalir.
  Her komut ayri otomatik onaylandigi icin hata olursa onceki komutlar geri alinmaz; mesajda yazar. }
procedure TSorguSekme.CokluKomutCalistir(Bag: TAcikBaglanti; const Komutlar: TArray<string>);
var
  Kayitlar: TList<TKomutKaydi>;
  i: Integer;
  Metin: string;
  YapiDegisti, ElleVar: Boolean;
begin
  Kayitlar := TList<TKomutKaydi>.Create;
  YapiDegisti := False;
  ElleVar := False;
  try
    FSonuc := BetikCalistir(Bag, Komutlar, Kayitlar, AktifIslem);
    { Hata sonrasi durulsa bile oncesinde calisan CREATE/ALTER/DROP kalicidir (her komut ayri onaylanir).
      Elle islemde calistiysa islem bitince (COMMIT/ROLLBACK ya da dugme) agac yenilenir. }
    for i := 0 to Kayitlar.Count - 1 do
      if (Kayitlar[i].Durum = kdCalisti) and YapiKomutuMu(Kayitlar[i].Komut) then
      begin
        if Kayitlar[i].ElleIslem then
          FIslemdeYapi := True
        else
          YapiDegisti := True;
      end;
    for i := 0 to Kayitlar.Count - 1 do
      if Kayitlar[i].ElleIslem then
        ElleVar := True;
    Metin := '';
    { Hata varsa hata satiri (ve Ayrinti) kutunun en ustunde olur; sonra durma notu, sonra oncekiler. }
    if (Kayitlar.Count > 0) and (Kayitlar.Last.Durum = kdHata) then
      Metin := KayitSatiri(Kayitlar.Count, Kayitlar.Last) + sLineBreak +
        TF('MSG_KOMUT_DURDU', [Length(Komutlar) - Kayitlar.Count]) + sLineBreak;
    for i := 0 to Kayitlar.Count - 1 do
      if not ((i = Kayitlar.Count - 1) and (Kayitlar[i].Durum = kdHata)) then
        Metin := Metin + KayitSatiri(i + 1, Kayitlar[i]) + sLineBreak;
    if (Kayitlar.Count > 0) and (Kayitlar.Last.Durum = kdDurdu) then
      Metin := Metin + TF('MSG_KOMUT_DURDU', [Length(Komutlar) - Kayitlar.Count]) + sLineBreak;
    { Son not: islem aciksa onun durumu; betikteki COMMIT/ROLLBACK islemi bitirdiyse o satir zaten anlatir;
      hic elle islem yoksa eskisi gibi "her komut ayri onaylandi". }
    if IslemAcik then
      MesajYaz(Metin + T('MSG_ISLEM_ACIK_NOTU'))
    else if ElleVar then
      MesajYaz(TrimRight(Metin))
    else
      MesajYaz(Metin + T('MSG_COKLU_ONAY_NOTU'));
  finally
    Kayitlar.Free;
  end;
  if FSonuc <> nil then
  begin
    dsSonuc.DataSet := FSonuc.Sorgu;
    FGrid.YeniSonuc;
    { Birden fazla komutta filtre yok: hangi komutun sonucunu filtreleyecegi belirsiz. }
    FSatir.Temizle;
    FSatir.Esitle;
    FSatir.Etkin(False);
  end;
  SatirSayisiniYaz;
  if YapiDegisti and Assigned(OnYapiDegisti) then
    OnYapiDegisti(Self);
  { Betikteki COMMIT/ROLLBACK islemi bitirdiyse icinde degisen yapi icin agac yenilenir. }
  IslemBittiyse;
end;

{ Komutlarda :AD parametresi varsa degerleri pencerede sorar ve yazinin icine koyar (bkz. uParametre).
  Parametre yoksa hicbir sey sormaz, True doner. Iptal edilirse False. Ozet: degisen komutlarin son hali
  (mesaj alaninda gosterilir); parametre yoksa bos. }
function TSorguSekme.ParametreleriDoldur(var Komutlar: TArray<string>; out Ozet: string): Boolean;
var
  Adlar: TStringList;
  i: Integer;
  Yeni: string;
begin
  Ozet := '';
  Adlar := TStringList.Create;
  try
    for i := 0 to High(Komutlar) do
      ParametreleriBul(Komutlar[i], Adlar);
    if Adlar.Count = 0 then
      Exit(True);
    if not ParametreSor(Adlar, FParametreler) then
      Exit(False);
  finally
    Adlar.Free;
  end;
  for i := 0 to High(Komutlar) do
  begin
    Yeni := ParametreleriYerlestir(Komutlar[i], FParametreler);
    if Yeni <> Komutlar[i] then
      Ozet := Ozet + sLineBreak + Yeni;
    Komutlar[i] := Yeni;
  end;
  Ozet := T('MSG_PARAM_SQL') + Ozet;
  Result := True;
end;

{ F5 / Calistir dugmesi: secili yazi varsa onu, yoksa tum editoru calistirir.
  Birden fazla komut varsa hepsi sirayla calisir (bkz. CokluKomutCalistir). }
procedure TSorguSekme.Calistir;
begin
  MetniCalistir(FEditor.CalistirilacakMetin);
end;

{ Ctrl+Enter: secim varsa secimi, yoksa imlecin bulundugu komutu calistirir (F5 tum yaziyi calistirir). }
procedure TSorguSekme.GecerliKomutuCalistir;
begin
  MetniCalistir(FEditor.GecerliKomut);
end;

procedure TSorguSekme.MetniCalistir(const Metin: string);
var
  Komutlar: TArray<string>;
  Bag: TAcikBaglanti;
  ParamOzet: string;
  Baslangic: UInt64;
begin
  FKoptu := False;
  Komutlar := KomutlaraBol(Metin);
  if Length(Komutlar) = 0 then
  begin
    MesajYaz(T('ERR_SORGU_BOS'));
    Exit;
  end;
  Bag := FbAcikBaglanti(BaglantiAd);
  if Bag = nil then
  begin
    MesajYaz(TF('ERR_SORGU_BAGLANTI_YOK', [BaglantiAd]));
    Exit;
  end;
  if not ParametreleriDoldur(Komutlar, ParamOzet) then
  begin
    MesajYaz(T('MSG_SORGU_VAZGECILDI'));
    Exit;
  end;
  if not OnayAl(Komutlar) then
  begin
    MesajYaz(T('MSG_SORGU_VAZGECILDI'));
    Exit;
  end;
  { Onaylanan metin SQL gecmisine yazilir (sifre iceren komutlar yazilmaz, bkz. uSorguGecmisi). }
  try
    GecmiseEkle(BaglantiAd, Metin);
  except
    { Gecmis dosyasi yazilamazsa sorgu yine calisir. }
  end;
  SonucuBirak;
  { Sonuc alani gizliyken (Ctrl+R) calistirilirsa geri acilir. }
  if not pnlSonuc.Visible then
    SonucuGizleGoster;
  Baslangic := GetTickCount64;
  if (Length(Komutlar) = 1) and (KomutTuruBul(Komutlar[0]) = ktNormal) then
    TekKomutCalistir(Bag, Komutlar[0])
  else
    CokluKomutCalistir(Bag, Komutlar);
  ArkaPlandaysaUyar(Baslangic);
  { Parametreli komutun calisan (degerli) hali sonuc mesajinin altinda gorunur (hata olunca da). }
  if ParamOzet <> '' then
    MesajYaz(memMesaj.Text + sLineBreak + ParamOzet);
  YenidenBaglanSor;
end;

{ Index oner dugmesi: tek komutun planina bakar, index'siz taranan buyuk tablolar icin CREATE INDEX onerir (pencere). }
procedure TSorguSekme.IndeksOner(SqlYaz: TSqlGoster);
var
  Komutlar: TArray<string>;
  Bag: TAcikBaglanti;
  ParamOzet: string;
begin
  Komutlar := KomutlaraBol(FEditor.CalistirilacakMetin);
  if Length(Komutlar) = 0 then
  begin
    MesajYaz(T('ERR_SORGU_BOS'));
    Exit;
  end;
  if Length(Komutlar) > 1 then
  begin
    MesajYaz(T('ERR_PLAN_TEK_KOMUT'));
    Exit;
  end;
  Bag := FbAcikBaglanti(BaglantiAd);
  if Bag = nil then
  begin
    MesajYaz(TF('ERR_SORGU_BAGLANTI_YOK', [BaglantiAd]));
    Exit;
  end;
  if not ParametreleriDoldur(Komutlar, ParamOzet) then
    Exit;
  IndeksOnerPenceresiniGoster(Bag, Komutlar[0], SqlYaz, AnaSonuc);
end;

{ Gecmis dugmesi: SQL gecmisi / sik kullanilanlar penceresi; secilen sorgu editorun sonuna eklenir (mevcut yazi silinmez). }
procedure TSorguSekme.Bicimle;
begin
  FEditor.Bicimle;
  FEditor.OdakVer;
end;

procedure TSorguSekme.BulDegistir;
begin
  fBulDegistir.BulDegistirGoster(FEditor);
end;

procedure TSorguSekme.GecmisiAc;
var
  Secilen, Mevcut: string;
begin
  if not GecmisPenceresiniGoster(FEditor.TumMetin, Secilen) then
    Exit;
  Mevcut := FEditor.TumMetin;
  if Trim(Mevcut) = '' then
    FEditor.MetinYaz(Secilen)
  else
    FEditor.MetinYaz(Mevcut + sLineBreak + sLineBreak + Secilen);
  FEditor.OdakVer;
end;

{ Ctrl+L / Plan dugmesi: komutu calistirmadan planini mesaj kutusuna yazar. }
procedure TSorguSekme.PlanGoster;
var
  Komutlar: TArray<string>;
  Plan, ParamOzet: string;
  Bag: TAcikBaglanti;
begin
  Komutlar := KomutlaraBol(FEditor.CalistirilacakMetin);
  if Length(Komutlar) = 0 then
  begin
    MesajYaz(T('ERR_SORGU_BOS'));
    Exit;
  end;
  if Length(Komutlar) > 1 then
  begin
    MesajYaz(T('ERR_PLAN_TEK_KOMUT'));
    Exit;
  end;
  Bag := FbAcikBaglanti(BaglantiAd);
  if Bag = nil then
  begin
    MesajYaz(TF('ERR_SORGU_BAGLANTI_YOK', [BaglantiAd]));
    Exit;
  end;
  if not ParametreleriDoldur(Komutlar, ParamOzet) then
    Exit;
  try
    Plan := SorguPlaniAl(Bag, Komutlar[0]);
  except
    on E: Exception do
    begin
      MesajYaz(T('ERR_PLAN_ALINAMADI') + ' ' + HataMetniniCevir(E) + sLineBreak + T('AYRINTI') + ': ' + E.Message);
      Exit;
    end;
  end;
  if Plan = '' then
    MesajYaz(T('MSG_PLAN_YOK'))
  else
    MesajYaz(T('MSG_PLAN_BASLIK') + sLineBreak + Plan + sLineBreak + sLineBreak + T('MSG_PLAN_CALISTIRILMADI'));
end;

end.

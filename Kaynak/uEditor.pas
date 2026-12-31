{ uEditor.pas - SQL editorunun (SynEdit) arkasindaki sarmalayici.

  Formlar ve frame'ler SynEdit'i dogrudan bilmez; TSqlEditor'u kullanir.
  SynEdit, RAD Studio 12'ye GetIt/kurulum ile eklenmis olmalidir; editor kod
  icinde olusturulur (formda tasarim zamani bilesen yok), boylece .dfm dosyalari
  SynEdit paketine bagli kalmaz.
  SQL renklendirme SynEdit'in SQL renklendiricisinin Firebird (InterBase 6)
  ayariyla yapilir.

  Otomatik tamamlama (Ctrl+Bosluk): SynEdit'in TSynCompletionProposal bileseni.
  Oneriler uc yerden gelir:
    1. anahtar_kelimeler.txt (bagli sunucunun surumune gore),
    2. veritabaninin tablo/view/prosedur/generator adlari,
    3. "ad." yazilinca o tablonun kolonlari (ad bir takma ad da olabilir).
  Kolonlari editor kendisi sorgulamaz; KolonGetirici ile sekmeden ister ve saklar. }
unit uEditor;

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes, System.Generics.Collections, Vcl.Controls, Vcl.Graphics, Vcl.ExtCtrls,
  Vcl.Menus, SynEdit, SynEditTypes, SynEditSearch, SynHighlighterSQL, SynCompletionProposal,
  uDil, uSorgu, uMetadata, uBicimle;

const
  EDITOR_YAZI_VARSAYILAN = 11;
  EDITOR_YAZI_EN_KUCUK = 8;
  EDITOR_YAZI_EN_BUYUK = 28;

{ Butun SQL editorlerinin ortak yazi boyu. Veri klasorundeki editoryazi.txt'de saklanir; dosya yoksa ya da
  bozuksa varsayilan kullanilir. }
function EditorYaziBoyu: Integer;
{ Boyu sinirlar icine ceker, saklar ve acik butun editorlere uygular. }
procedure EditorYaziBoyunuAyarla(Boy: Integer);

{ Butun editorlerde uzun satirlarin alt satira kaymasi (sag tik menusunden); veri klasorunde saklanir. }
function SatirKaydirmaAcik: Boolean;
procedure SatirKaydirmayiAyarla(Acik: Boolean);

{ Ctrl+Shift+L icin: satirlari (ve sekmeleri) IN listesine cevirir: ('a', 'b'). Bos satirlar ve tekrarlar atilir.
  Hepsi sayiysa tirnaksiz yazilir (basinda 0 olan kod, ornegin 007, metin sayilir); degilse tirnakli (tek tirnak iki yazilir). }
function InListesineCevir(const Metin: string): string;

{ Ctrl+G icin: yazilan metni satir numarasina cevirir; gecersizse 0, EnFazla'dan buyukse EnFazla doner. }
function SatirNoCoz(const Metin: string; EnFazla: Integer): Integer;

{ Ctrl+/ icin: satirlarin hepsi (bos olanlar haric) "--" ile basliyorsa yorum kaldirilir ("-- " ya da "--"),
  degilse her dolu satirin basina "-- " eklenir. Bos satirlara dokunulmaz. }
function YorumDegistir(const Satirlar: TArray<string>): TArray<string>;

type
  { Tablo adini verir, kolon adlarini Kolonlar'a ekler. Tablo yoksa bos birakir. }
  TKolonGetirici = procedure(const Tablo: string; Kolonlar: TStrings) of object;
  TYildizSonucu = (yaTamam, yaYildizYok, yaBirdenCokTablo, yaKolonYok);

  { Sahibi (Ust) yok olunca editor de yok olur. }
  TSqlEditor = class(TComponent)
  private
    FEdit: TSynEdit;
    FSonAranan: string;
    FSonBuyukKucuk: Boolean;
    FSonTumKelime: Boolean;
    FRenk: TSynSQLSyn;
    FArama: TSynEditSearch;
    FOneri: TSynCompletionProposal;
    FAnahtarKelimeler: TStringList;
    FNesneAdlari: TStringList;
    FKolonlar: TObjectDictionary<string, TStringList>;
    FHataSatiri: Integer;
    FDurum: TPanel;
    FMenu: TPopupMenu;
    FMiGeriAl, FMiKes, FMiKopyala, FMiYapistir, FMiHepsi, FMiKaydir, FMiNesne, FMiYildiz: TMenuItem;
    procedure MenuAciliyor(Sender: TObject);
    procedure MenuTik(Sender: TObject);
    procedure MenuKur;
    procedure DurumDegisti(Sender: TObject; Changes: TSynStatusChanges);
    procedure HataSatiriRengi(Sender: TObject; Line: Integer; var Special: Boolean; var FG, BG: TColor);
    procedure MetinDegisti(Sender: TObject);
    procedure OneriHazirla(Kind: SynCompletionType; Sender: TObject; var CurrentInput: string;
      var x, y: Integer; var CanExecute: Boolean);
    procedure OneriSecildi(Sender: TObject; var Value: string; Shift: TShiftState; Index: Integer;
      EndToken: WideChar);
    function NoktadanOnceAd: string;
    function TabloKolonlari(const Tablo: string): TStringList;
    procedure UzerineSuruklendi(Sender, Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean);
    procedure Birakildi(Sender, Source: TObject; X, Y: Integer);
    procedure TusBasildi(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FareTekerlegi(Sender: TObject; Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint;
      var Handled: Boolean);
    procedure SecimSatirlari(out Bas, Son: Integer);
    procedure SatirlariYaz(Bas, Son: Integer; const Metin: string; YeniBas, YeniSon: Integer);
  public
    { Kolon onerisi icin gerekli; atanmazsa "ad." yazilinca liste acilmaz. }
    KolonGetirici: TKolonGetirici;
    constructor Create(Ust: TWinControl); reintroduce;
    destructor Destroy; override;
    { Secili yazi varsa sadece onu, yoksa editordeki tum yaziyi verir (F5 bunu calistirir). }
    function CalistirilacakMetin: string;
    { Editordeki tum yazi (secim olsa bile). Prosedur kaydetme bunu kullanir. }
    function TumMetin: string;
    { Imleci verilen satirin basina gogoturur ve gorunur yapar (1 tabanli). }
    procedure SatiraGit(Satir: Integer);
    { Hatali satiri koyu zeminle isaretler ve oraya gider (1 tabanli). Yazi degisince veya
      HataSatiriniTemizle ile isaret kalkar. }
    procedure HataSatiriniIsaretle(Satir: Integer);
    procedure HataSatiriniTemizle;
    procedure OdakVer;
    { Yazi son kaydetmeden (ya da DegisimiSifirla'dan) beri degisti mi? }
    function Degisti: Boolean;
    procedure DegisimiSifirla;
    { Editorun tum yazisini degistirir (calistirmaz). }
    procedure MetinYaz(const Metin: string);
    { Imlecin yerine (secim varsa onun yerine) yazar; Ctrl+Z ile geri alinir. }
    procedure ImleceEkle(const Metin: string);
    { Dosya: anahtar_kelimeler.txt yolu. Surum: sunucu surumu ("5.0.4"); bos ise tum kelimeler. }
    procedure AnahtarKelimeleriYukle(const Dosya, Surum: string);
    { Tablo, view, prosedur, generator adlarini oneri listesine koyar. }
    procedure NesneAdlariniVer(Liste: TStrings);
    { Secili satirlari (secim yoksa imlecin satirini) yorum yapar ya da yorumu kaldirir (Ctrl+/). Geri al ile donulur. }
    procedure YorumuDegistir;
    { Secili satirlari (secim yoksa imlecin satirini) altina cogaltir (Ctrl+D). Geri al ile donulur. }
    procedure SatiriCogalt;
    { Secili satirlari (secim yoksa imlecin satirini) bir satir yukari ya da asagi tasir (Alt+Yukari/Asagi). Geri al ile donulur. }
    procedure SatiriTasi(Yukari: Boolean);
    { Secili yaziyi buyuk ya da kucuk harf yapar (Ctrl+Shift+U buyuk, Ctrl+U kucuk); secim yoksa bir sey yapmaz.
      Harf donusumu dilden bagimsizdir (i hep I olur). Geri al ile donulur. }
    procedure HarfBuyuklugu(Buyuk: Boolean);
    { Secili satirlari (secim yoksa imlecin satirini) siler (Ctrl+Shift+K). Geri al ile donulur. }
    procedure SatiriSil;
    { Secili satirlari IN listesine cevirir (Ctrl+Shift+L); secim yoksa bir sey yapmaz. Geri al ile donulur. }
    procedure InListesineCevir;
    { Panodaki satirlari (Excel kolonu gibi) IN listesi olarak yapistirir (Ctrl+Shift+V); secim varsa onun yerine yazar. }
    procedure InListesiYapistir;
    { Ctrl+Enter icin: secim varsa secim, yoksa imlecin bulundugu komut (';' ile ayrilmis). }
    function GecerliKomut: string;
    { Yalniz gosterim (tablo sekmesi DDL alt sekmesi): yazilamaz. }
    procedure SaltOkunurYap;
    function ImlectekiAd: string;
    procedure ImlectekiNesneyiAc;
    function YildiziAc: TYildizSonucu;
    { Satir numarasini sorar, imleci oraya goturur (Ctrl+G). }
    procedure SatiraGitSor;
    { Secili yaziyi (secim yoksa tum yaziyi) SQL kurallarina gore duzenler (Ctrl+Shift+F). Geri al ile donulur. }
    procedure Bicimle;
    { Secili yazi (yoksa bos). }
    function SeciliMetin: string;
    { Aranani imlecten sonra bulup secer; sona gelince bastan devam eder. Bulunduysa True. }
    function Bul(const Aranan: string; BuyukKucuk, TumKelime: Boolean): Boolean;
    { F3 / Shift+F3: son aranan yaziyi sonraki / onceki yerde bulur (sona gelince bastan sarar). Henuz arama yoksa tek satirlik
      secili yaziyi arar, o da yoksa Bul penceresini acar. }
    procedure SonrakiniBul(Geri: Boolean);
    { Secili yazida ilk eslesmeyi Yeni ile degistirir, sonra siradakini bulur. Degistirildiyse True. }
    function Degistir(const Aranan, Yeni: string; BuyukKucuk, TumKelime: Boolean): Boolean;
    { Tum metinde (birden cok satir seciliyse yalniz secimde) degistirir; kac yer degistigini verir.
      Geri al (Ctrl+Z) hepsini tek adimda geri alir. }
    function TumunuDegistir(const Aranan, Yeni: string; BuyukKucuk, TumKelime: Boolean): Integer;
  end;

  { Bul ve degistir penceresini acan yordam; uygulama acilirken fBulDegistir.BulDegistirGoster atanir
    (editor formu bilmez). Atanmazsa Ctrl+F / Ctrl+H bir sey yapmaz. }
  TBulDegistirGoster = procedure(Editor: TSqlEditor);

var
  BulDegistirGoster: TBulDegistirGoster;

type
  TSurukleMetni = function(Kaynak: TObject): string of object;
  TNesneAcici = procedure(const Ad: string) of object;

var
  { F12 ve sag tik "Nesneyi ac": imlecteki adin nesnesini ana form acar. }
  NesneyiAc: TNesneAcici;
  { Editorun uzerine suruklenen nesnenin yazilacak adi; bos ise birakilamaz. Ana form atar (editor agaci bilmez). }
  SurukleMetni: TSurukleMetni;

implementation

uses
  System.IOUtils, System.RegularExpressions, Vcl.Dialogs, Vcl.Clipbrd;

var
  { 0 = henuz dosyadan okunmadi. }
  GYaziBoyu: Integer;
  { Acik editorler; yazi boyu degisince hepsi guncellenir. }
  GEditorler: TList<TSqlEditor>;

function KaydirmaDosyasi: string;
begin
  Result := TPath.Combine(UygulamaVeriKlasoru, 'satirkaydir.txt');
end;

function SatirKaydirmaAcik: Boolean;
begin
  Result := False;
  try
    if TFile.Exists(KaydirmaDosyasi) then
      Result := Trim(TFile.ReadAllText(KaydirmaDosyasi)) = '1';
  except
    { Okunamazsa kapali sayilir. }
  end;
end;

procedure SatirKaydirmayiAyarla(Acik: Boolean);
var
  Editor: TSqlEditor;
begin
  for Editor in GEditorler do
    Editor.FEdit.WordWrap := Acik;
  try
    TFile.WriteAllText(KaydirmaDosyasi, IntToStr(Ord(Acik)));
  except
    { Saklanamazsa yalniz bu oturumda gecerli olur. }
  end;
end;

function YaziBoyuDosyasi: string;
begin
  Result := TPath.Combine(UygulamaVeriKlasoru, 'editoryazi.txt');
end;

function SinirIcinde(Boy: Integer): Integer;
begin
  Result := Boy;
  if Result < EDITOR_YAZI_EN_KUCUK then
    Result := EDITOR_YAZI_EN_KUCUK;
  if Result > EDITOR_YAZI_EN_BUYUK then
    Result := EDITOR_YAZI_EN_BUYUK;
end;

function EditorYaziBoyu: Integer;
begin
  if GYaziBoyu = 0 then
  begin
    GYaziBoyu := EDITOR_YAZI_VARSAYILAN;
    try
      if TFile.Exists(YaziBoyuDosyasi) then
        GYaziBoyu := SinirIcinde(StrToIntDef(Trim(TFile.ReadAllText(YaziBoyuDosyasi)), EDITOR_YAZI_VARSAYILAN));
    except
      { Dosya okunamazsa varsayilan boyla devam edilir. }
    end;
  end;
  Result := GYaziBoyu;
end;

procedure EditorYaziBoyunuAyarla(Boy: Integer);
var
  Editor: TSqlEditor;
begin
  Boy := SinirIcinde(Boy);
  if Boy = EditorYaziBoyu then
    Exit;
  GYaziBoyu := Boy;
  for Editor in GEditorler do
    Editor.FEdit.Font.Size := Boy;
  try
    TFile.WriteAllText(YaziBoyuDosyasi, IntToStr(Boy));
  except
    { Saklanamazsa boy yalniz bu oturumda gecerli olur. }
  end;
end;

{ Basilan tus "+" mi? Sayi tuslarindaki arti her klavyede ayni; ana klavyede yeri dile gore degisir
  (Almanca ve ABD'de kendi tusu, Turkce'de Shift+4), bu yuzden etkin klavyeye sorulur. }
function ArtiTusuMu(Key: Word; Shift: TShiftState): Boolean;
var
  Tarama: SmallInt;
begin
  if (Key = VK_ADD) or (Key = VK_OEM_PLUS) then
    Exit(True);
  Tarama := VkKeyScan('+');
  Result := (Tarama <> -1) and (Key = Lo(Word(Tarama))) and ((ssShift in Shift) = (Hi(Word(Tarama)) and 1 <> 0));
end;

function YorumDegistir(const Satirlar: TArray<string>): TArray<string>;
var
  i: Integer;
  HepsiYorum: Boolean;
  Satir: string;
begin
  HepsiYorum := False;
  for i := 0 to High(Satirlar) do
    if Trim(Satirlar[i]) <> '' then
    begin
      HepsiYorum := True;
      Break;
    end;
  for i := 0 to High(Satirlar) do
    if (Trim(Satirlar[i]) <> '') and not TrimLeft(Satirlar[i]).StartsWith('--') then
      HepsiYorum := False;
  SetLength(Result, Length(Satirlar));
  for i := 0 to High(Satirlar) do
  begin
    Satir := Satirlar[i];
    if Trim(Satir) = '' then
      Result[i] := Satir
    else if HepsiYorum then
    begin
      { Girintiyi koru: ilk "--" (ve ardindaki tek bosluk) silinir. }
      Result[i] := Copy(Satir, 1, Pos('--', Satir) - 1);
      Satir := Copy(Satir, Pos('--', Satir) + 2, MaxInt);
      if Satir.StartsWith(' ') then
        Satir := Copy(Satir, 2, MaxInt);
      Result[i] := Result[i] + Satir;
    end
    else
      Result[i] := '-- ' + Satir;
  end;
end;

function SayiMi(const S: string): Boolean;
var
  i, Nokta: Integer;
begin
  Result := S <> '';
  Nokta := 0;
  for i := 1 to Length(S) do
    if (S[i] = '-') and (i = 1) and (Length(S) > 1) then
      Continue
    else if S[i] = '.' then
      Inc(Nokta)
    else if not CharInSet(S[i], ['0'..'9']) then
      Result := False;
  if Nokta > 1 then
    Result := False;
  if Result and (Length(S) > 1) and (S[1] = '0') and (S[2] <> '.') then
    Result := False;
  if Result and (S[Length(S)] = '.') then
    Result := False;
end;

function InListesineCevir(const Metin: string): string;
var
  Satirlar, Degerler: TStringList;
  i: Integer;
  Deger: string;
  Sayilar: Boolean;
begin
  Satirlar := TStringList.Create;
  Degerler := TStringList.Create;
  try
    Satirlar.Text := StringReplace(Metin, #9, sLineBreak, [rfReplaceAll]);
    Sayilar := True;
    for i := 0 to Satirlar.Count - 1 do
    begin
      Deger := Trim(Satirlar[i]);
      if (Deger = '') or (Degerler.IndexOf(Deger) >= 0) then
        Continue;
      Degerler.Add(Deger);
      if not SayiMi(Deger) then
        Sayilar := False;
    end;
    Result := '';
    for i := 0 to Degerler.Count - 1 do
    begin
      if i > 0 then
        Result := Result + ', ';
      if Sayilar then
        Result := Result + Degerler[i]
      else
        Result := Result + '''' + StringReplace(Degerler[i], '''', '''''', [rfReplaceAll]) + '''';
    end;
    if Degerler.Count > 0 then
      Result := '(' + Result + ')';
  finally
    Degerler.Free;
    Satirlar.Free;
  end;
end;

function SatirNoCoz(const Metin: string; EnFazla: Integer): Integer;
begin
  if not TryStrToInt(Trim(Metin), Result) or (Result < 1) then
    Result := 0
  else if Result > EnFazla then
    Result := EnFazla;
end;

function KimlikKarakteri(C: Char): Boolean;
begin
  Result := CharInSet(C, ['A'..'Z', 'a'..'z', '0'..'9', '_', '$']);
end;

constructor TSqlEditor.Create(Ust: TWinControl);
begin
  inherited Create(Ust);
  FAnahtarKelimeler := TStringList.Create;
  FAnahtarKelimeler.Sorted := True;
  FAnahtarKelimeler.Duplicates := dupIgnore;
  FNesneAdlari := TStringList.Create;
  FNesneAdlari.Sorted := True;
  FNesneAdlari.Duplicates := dupIgnore;
  FKolonlar := TObjectDictionary<string, TStringList>.Create([doOwnsValues]);
  FRenk := TSynSQLSyn.Create(Self);
  FRenk.SQLDialect := sqlInterbase6;
  FArama := TSynEditSearch.Create(Self);
  FEdit := TSynEdit.Create(Self);
  FEdit.SearchEngine := FArama;
  FEdit.Parent := Ust;
  FEdit.Align := alClient;
  FEdit.Font.Name := 'Consolas';
  FEdit.Font.Size := EditorYaziBoyu;
  FEdit.OnMouseWheel := FareTekerlegi;
  MenuKur;
  FEdit.WordWrap := SatirKaydirmaAcik;
  GEditorler.Add(Self);
  FEdit.Gutter.ShowLineNumbers := True;
  FEdit.Gutter.Color := TColor($F0F0F0);
  FEdit.Gutter.BorderColor := TColor($E0DCDA);
  FEdit.Gutter.Font.Color := clGrayText;
  FEdit.ActiveLineColor := TColor($FCF4EC);
  { Editorun altinda ince durum satiri: imlecin satiri ve kolonu. }
  FDurum := TPanel.Create(Self);
  FDurum.Parent := Ust;
  FDurum.Align := alBottom;
  FDurum.Height := 22;
  FDurum.BevelOuter := bvNone;
  FDurum.Alignment := taRightJustify;
  FDurum.ParentBackground := False;
  FDurum.Color := TColor($F0F0F0);
  FDurum.StyleElements := [seBorder];
  FDurum.Caption := TF('EDITOR_KONUM', [1, 1]) + '  ';
  FEdit.OnStatusChange := DurumDegisti;
  FEdit.Highlighter := FRenk;
  FEdit.OnSpecialLineColors := HataSatiriRengi;
  FEdit.OnChange := MetinDegisti;
  FEdit.OnKeyDown := TusBasildi;
  FEdit.OnDragOver := UzerineSuruklendi;
  FEdit.OnDragDrop := Birakildi;
  FOneri := TSynCompletionProposal.Create(Self);
  { Ctrl+Bosluk bilesenin varsayilan kisayoludur. '.' yazilinca da kisa beklemeden liste acilir. }
  FOneri.Options := FOneri.Options + [scoUseBuiltInTimer];
  FOneri.TimerInterval := 50;
  FOneri.TriggerChars := '.';
  FOneri.OnExecute := OneriHazirla;
  FOneri.OnCodeCompletion := OneriSecildi;
  FOneri.AddEditor(FEdit);
end;

destructor TSqlEditor.Destroy;
begin
  if GEditorler <> nil then
    GEditorler.Remove(Self);
  FKolonlar.Free;
  FNesneAdlari.Free;
  FAnahtarKelimeler.Free;
  inherited;
end;

function TSqlEditor.CalistirilacakMetin: string;
begin
  if FEdit.SelAvail then
    Result := FEdit.SelText
  else
    Result := FEdit.Text;
end;

function TSqlEditor.TumMetin: string;
begin
  Result := FEdit.Text;
end;

procedure TSqlEditor.SatiraGit(Satir: Integer);
begin
  if Satir > FEdit.Lines.Count then
    Satir := FEdit.Lines.Count;
  if Satir < 1 then
    Exit;
  FEdit.CaretY := Satir;
  FEdit.CaretX := 1;
  FEdit.EnsureCursorPosVisible;
  if FEdit.Showing then
    OdakVer;
end;

procedure TSqlEditor.HataSatiriniIsaretle(Satir: Integer);
begin
  FHataSatiri := Satir;
  FEdit.Invalidate;
  SatiraGit(Satir);
end;

procedure TSqlEditor.HataSatiriniTemizle;
begin
  if FHataSatiri = 0 then
    Exit;
  FHataSatiri := 0;
  FEdit.Invalidate;
end;

procedure TSqlEditor.HataSatiriRengi(Sender: TObject; Line: Integer; var Special: Boolean;
  var FG, BG: TColor);
begin
  if (FHataSatiri > 0) and (Line = FHataSatiri) then
  begin
    Special := True;
    FG := clWhite;
    BG := $3C3CC8;
  end;
end;

procedure TSqlEditor.DurumDegisti(Sender: TObject; Changes: TSynStatusChanges);
begin
  if (scCaretX in Changes) or (scCaretY in Changes) then
    FDurum.Caption := TF('EDITOR_KONUM', [FEdit.CaretY, FEdit.CaretX]) + '  ';
end;

procedure TSqlEditor.MetinDegisti(Sender: TObject);
begin
  HataSatiriniTemizle;
end;

procedure TSqlEditor.OdakVer;
begin
  if FEdit.CanFocus then
    FEdit.SetFocus;
end;

function TSqlEditor.Degisti: Boolean;
begin
  Result := FEdit.Modified;
end;

procedure TSqlEditor.DegisimiSifirla;
begin
  FEdit.Modified := False;
end;

procedure TSqlEditor.AnahtarKelimeleriYukle(const Dosya, Surum: string);
begin
  AnahtarKelimeleriOku(Dosya, Surum, FAnahtarKelimeler);
end;

procedure TSqlEditor.MenuKur;

  function Ekle: TMenuItem;
  begin
    Result := TMenuItem.Create(FMenu);
    Result.OnClick := MenuTik;
    FMenu.Items.Add(Result);
  end;

begin
  FMenu := TPopupMenu.Create(Self);
  FMenu.OnPopup := MenuAciliyor;
  FMiGeriAl := Ekle;
  FMiKes := Ekle;
  FMiKopyala := Ekle;
  FMiYapistir := Ekle;
  FMiHepsi := Ekle;
  FMiKaydir := Ekle;
  FMiNesne := Ekle;
  FMiYildiz := Ekle;
  FEdit.PopupMenu := FMenu;
end;

procedure TSqlEditor.MenuAciliyor(Sender: TObject);
begin
  FMiGeriAl.Caption := T('MENU_GERI_AL');
  FMiKes.Caption := T('MENU_KES_METIN');
  FMiKopyala.Caption := T('MENU_KOPYALA');
  FMiYapistir.Caption := T('MENU_YAPISTIR');
  FMiHepsi.Caption := T('MENU_TUMUNU_SEC');
  FMiKaydir.Caption := T('MENU_SATIR_KAYDIR');
  FMiGeriAl.Enabled := FEdit.CanUndo;
  FMiKes.Enabled := FEdit.SelAvail and not FEdit.ReadOnly;
  FMiKopyala.Enabled := FEdit.SelAvail;
  FMiYapistir.Enabled := FEdit.CanPaste;
  FMiKaydir.Checked := FEdit.WordWrap;
  FMiNesne.Caption := T('MENU_NESNE_AC') + #9 + 'F12';
  FMiNesne.Enabled := Assigned(NesneyiAc) and (ImlectekiAd <> '');
  FMiYildiz.Caption := T('MENU_YILDIZ_AC');
  { Yalniz kolon adlarini verebilen (baglantili) editorde. }
  FMiYildiz.Visible := Assigned(KolonGetirici);
  FMiYildiz.Enabled := Pos('*', FEdit.LineText) > 0;
end;

procedure TSqlEditor.MenuTik(Sender: TObject);
begin
  if Sender = FMiGeriAl then
    FEdit.Undo
  else if Sender = FMiKes then
    FEdit.CutToClipboard
  else if Sender = FMiKopyala then
    FEdit.CopyToClipboard
  else if Sender = FMiYapistir then
    FEdit.PasteFromClipboard
  else if Sender = FMiHepsi then
    FEdit.SelectAll
  else if Sender = FMiKaydir then
    SatirKaydirmayiAyarla(not FEdit.WordWrap)
  else if Sender = FMiNesne then
    ImlectekiNesneyiAc
  else if Sender = FMiYildiz then
    case YildiziAc of
      yaYildizYok: ShowMessage(T('BILGI_YILDIZ_YOK'));
      yaBirdenCokTablo: ShowMessage(T('BILGI_YILDIZ_JOIN'));
      yaKolonYok: ShowMessage(T('BILGI_YILDIZ_KOLON'));
    end;
end;

{ Imlecin ustunde ya da hemen yaninda duran ad (cift tirnakli ad tirnaklariyla); yoksa bos. }
function TSqlEditor.ImlectekiAd: string;
var
  Satir: string;
  Bas, Son: Integer;
begin
  Result := '';
  if FEdit.SelAvail then
    Exit(Trim(FEdit.SelText));
  Satir := FEdit.LineText;
  { Cift tirnakli ad: imlec bir tirnak ciftinin icindeyse. }
  Bas := 1;
  while Bas <= Length(Satir) do
  begin
    if Satir[Bas] = '"' then
    begin
      Son := Bas + 1;
      while (Son <= Length(Satir)) and (Satir[Son] <> '"') do
        Inc(Son);
      if (FEdit.CaretX >= Bas) and (FEdit.CaretX <= Son + 1) then
        Exit(Copy(Satir, Bas, Son - Bas + 1));
      Bas := Son;
    end;
    Inc(Bas);
  end;
  Bas := FEdit.CaretX;
  if Bas > Length(Satir) + 1 then
    Exit;
  while (Bas > 1) and KimlikKarakteri(Satir[Bas - 1]) do
    Dec(Bas);
  Son := Bas;
  while (Son <= Length(Satir)) and KimlikKarakteri(Satir[Son]) do
    Inc(Son);
  Result := Copy(Satir, Bas, Son - Bas);
end;

procedure TSqlEditor.ImlectekiNesneyiAc;
var
  Ad: string;
begin
  Ad := ImlectekiAd;
  if (Ad <> '') and Assigned(NesneyiAc) then
    NesneyiAc(Ad);
end;

{ SELECT listesindeki * (ya da takma.*) yerine tablonun kolon adlarini yazar. Imlec yildizin yanindaysa o,
  degilse satirdaki tek yildiz. Carpma isareti (A * B) yildiz sayilmaz. Ctrl+Z ile geri alinir. }
function TSqlEditor.YildiziAc: TYildizSonucu;
var
  Satir, Once, Takma, Tablo, Komut, Metin, Ad: string;
  Yer, Bas, i: Integer;
  Kolonlar: TStringList;
  Eslesme: TMatch;
begin
  Satir := FEdit.LineText;
  Yer := 0;
  if (FEdit.CaretX <= Length(Satir)) and (Satir[FEdit.CaretX] = '*') then
    Yer := FEdit.CaretX
  else if (FEdit.CaretX > 1) and (FEdit.CaretX - 1 <= Length(Satir)) and (Satir[FEdit.CaretX - 1] = '*') then
    Yer := FEdit.CaretX - 1
  else if (Pos('*', Satir) > 0) and (Pos('*', Satir, Pos('*', Satir) + 1) = 0) then
    Yer := Pos('*', Satir);
  if Yer = 0 then
    Exit(yaYildizYok);

  Bas := Yer;
  Takma := '';
  if (Bas > 1) and (Satir[Bas - 1] = '.') then
  begin
    i := Bas - 1;
    while (i > 1) and (KimlikKarakteri(Satir[i - 1]) or (Satir[i - 1] = '"')) do
      Dec(i);
    Takma := Copy(Satir, i, Bas - 1 - i);
    Bas := i;
  end;
  Once := UpperCase(TrimRight(Copy(Satir, 1, Bas - 1)));
  if not ((Once = '') or Once.EndsWith(',') or TRegEx.IsMatch(Once, '(\bSELECT|\bDISTINCT|\bFIRST\s+\d+|\bSKIP\s+\d+)$')) then
    Exit(yaYildizYok);

  Komut := GecerliKomut;
  if Takma <> '' then
    Tablo := TabloAdiniBul(Komut, Takma)
  else
  begin
    { Takmasiz *: birlesimde hangi tablonun kolonlari oldugu belli degil. }
    if TRegEx.IsMatch(Komut, '\bJOIN\b|\bFROM\s+("[^"]+"|[\w$]+)(\s+(AS\s+)?\w+)?\s*,', [roIgnoreCase]) then
      Exit(yaBirdenCokTablo);
    Eslesme := TRegEx.Match(Komut, '\bFROM\s+("[^"]+"|[A-Za-z_][\w$]*)', [roIgnoreCase]);
    if not Eslesme.Success then
      Exit(yaKolonYok);
    Tablo := Eslesme.Groups[1].Value;
    if Tablo.StartsWith('"') then
      Tablo := Copy(Tablo, 2, Length(Tablo) - 2)
    else
      Tablo := UpperCase(Tablo);
  end;

  Kolonlar := TabloKolonlari(Tablo);
  if Kolonlar.Count = 0 then
    Exit(yaKolonYok);
  Metin := '';
  for Ad in Kolonlar do
  begin
    if Metin <> '' then
      Metin := Metin + ', ';
    if Takma <> '' then
      Metin := Metin + Takma + '.';
    { Buyuk harfli sade ad oldugu gibi; digerleri ve anahtar sozcukler cift tirnakla. }
    if TRegEx.IsMatch(Ad, '^[A-Z][A-Z0-9_$]*$') and (FAnahtarKelimeler.IndexOf(Ad) < 0) then
      Metin := Metin + Ad
    else
      Metin := Metin + TirnakliAd(Ad);
  end;
  FEdit.BlockBegin := BufferCoord(Bas, FEdit.CaretY);
  FEdit.BlockEnd := BufferCoord(Yer + 1, FEdit.CaretY);
  FEdit.SelText := Metin;
  Result := yaTamam;
end;

procedure TSqlEditor.ImleceEkle(const Metin: string);
begin
  FEdit.SelText := Metin;
end;

procedure TSqlEditor.MetinYaz(const Metin: string);
begin
  FEdit.Text := Metin;
end;

procedure TSqlEditor.UzerineSuruklendi(Sender, Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean);
begin
  Accept := Assigned(SurukleMetni) and (SurukleMetni(Source) <> '') and not FEdit.ReadOnly;
end;

{ Ad, birakilan yere yazilir. }
procedure TSqlEditor.Birakildi(Sender, Source: TObject; X, Y: Integer);
var
  Ad: string;
begin
  if not Assigned(SurukleMetni) then
    Exit;
  Ad := SurukleMetni(Source);
  if Ad = '' then
    Exit;
  FEdit.CaretXY := FEdit.DisplayToBufferPos(FEdit.PixelsToRowColumn(X, Y));
  FEdit.SelText := Ad;
  OdakVer;
end;

procedure TSqlEditor.SaltOkunurYap;
begin
  FEdit.ReadOnly := True;
end;

{ Ctrl basiliyken fare tekerlegi yazi boyunu degistirir (yukari buyutur). }
procedure TSqlEditor.FareTekerlegi(Sender: TObject; Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint;
  var Handled: Boolean);
begin
  { Tekerlek mesajinda Ctrl bilgisi gelmezse diye Ctrl tusunun kendisine de bakilir. }
  if not (ssCtrl in Shift) and (GetAsyncKeyState(VK_CONTROL) >= 0) then
    Exit;
  Handled := True;
  if WheelDelta > 0 then
    EditorYaziBoyunuAyarla(EditorYaziBoyu + 1)
  else if WheelDelta < 0 then
    EditorYaziBoyunuAyarla(EditorYaziBoyu - 1);
end;

{ Ctrl+/ (ABD klavyesi), Ctrl+Shift+7 (Turkce ve Almanca klavyede "/" Shift+7'dir) ya da Ctrl + sayi tusu "/".
  Ctrl+Shift+7 SynEdit'te 7. yer imini koyardi; burada yorum isine verildi. }
procedure TSqlEditor.TusBasildi(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  { F3: sonraki bul, Shift+F3: onceki bul. }
  if (Key = VK_F3) and ((Shift = []) or (Shift = [ssShift])) then
  begin
    SonrakiniBul(ssShift in Shift);
    Key := 0;
    Exit;
  end;
  { Alt+Yukari / Alt+Asagi: satiri (ya da secili satirlari) tasir. }
  if (Shift = [ssAlt]) and ((Key = VK_UP) or (Key = VK_DOWN)) then
  begin
    SatiriTasi(Key = VK_UP);
    Key := 0;
    Exit;
  end;
  { F12: imlecteki adin nesnesini acar. }
  if (Key = VK_F12) and (Shift = []) then
  begin
    ImlectekiNesneyiAc;
    Key := 0;
    Exit;
  end;
  if not (ssCtrl in Shift) or (ssAlt in Shift) then
    Exit;
  { Ctrl+arti / Ctrl+eksi: yazi boyu; Ctrl+0: varsayilan boy. }
  if ArtiTusuMu(Key, Shift) then
  begin
    EditorYaziBoyunuAyarla(EditorYaziBoyu + 1);
    Key := 0;
    Exit;
  end;
  if (Key = VK_SUBTRACT) or (Key = VK_OEM_MINUS) then
  begin
    EditorYaziBoyunuAyarla(EditorYaziBoyu - 1);
    Key := 0;
    Exit;
  end;
  if ((Key = Ord('0')) or (Key = VK_NUMPAD0)) and (Shift = [ssCtrl]) then
  begin
    EditorYaziBoyunuAyarla(EDITOR_YAZI_VARSAYILAN);
    Key := 0;
    Exit;
  end;
  { Ctrl+D: satiri (ya da secili satirlari) altina cogaltir. }
  if (Key = Ord('D')) and (Shift = [ssCtrl]) then
  begin
    SatiriCogalt;
    Key := 0;
    Exit;
  end;
  { Ctrl+U kucuk harf, Ctrl+Shift+U buyuk harf. }
  if Key = Ord('U') then
  begin
    HarfBuyuklugu(ssShift in Shift);
    Key := 0;
    Exit;
  end;
  { Ctrl+Shift+K: satiri siler. }
  if (Key = Ord('K')) and (Shift = [ssCtrl, ssShift]) then
  begin
    SatiriSil;
    Key := 0;
    Exit;
  end;
  { Ctrl+Shift+V: panodaki satirlari IN listesi olarak yapistirir. }
  if (Shift = [ssCtrl, ssShift]) and (Key = Ord('V')) then
  begin
    InListesiYapistir;
    Key := 0;
    Exit;
  end;
  { Ctrl+Shift+L: secili satirlari IN listesi yapar. }
  if (Key = Ord('L')) and (Shift = [ssCtrl, ssShift]) then
  begin
    InListesineCevir;
    Key := 0;
    Exit;
  end;
  { Ctrl+G: satira git. }
  if (Key = Ord('G')) and (Shift = [ssCtrl]) then
  begin
    SatiraGitSor;
    Key := 0;
    Exit;
  end;
  if (Key = Ord('F')) and (ssShift in Shift) then
  begin
    Bicimle;
    Key := 0;
    Exit;
  end;
  { Ctrl+F (bul) ve Ctrl+H (degistir) ayni pencereyi acar. }
  if ((Key = Ord('F')) or (Key = Ord('H'))) and not (ssShift in Shift) and Assigned(BulDegistirGoster) then
  begin
    BulDegistirGoster(Self);
    Key := 0;
    Exit;
  end;
  if (Key = VK_OEM_2) or (Key = VK_DIVIDE) or ((Key = Ord('7')) and (ssShift in Shift)) then
  begin
    YorumuDegistir;
    Key := 0;
  end;
end;

{ Secili satirlarin araligi; secim yoksa imlecin satiri. Secim bir sonraki satirin basinda bitiyorsa o satir dahil edilmez. }
procedure TSqlEditor.SecimSatirlari(out Bas, Son: Integer);
begin
  if FEdit.SelAvail then
  begin
    Bas := FEdit.BlockBegin.Line;
    Son := FEdit.BlockEnd.Line;
    if (FEdit.BlockEnd.Char = 1) and (Son > Bas) then
      Dec(Son);
  end
  else
  begin
    Bas := FEdit.CaretY;
    Son := Bas;
  end;
  if Son > FEdit.Lines.Count then
    Son := FEdit.Lines.Count;
end;

{ Bas..Son satirlarini Metin ile degistirir (secip yerine yazar; Geri al tek adimda doner). Sonra Yeni satir araligi secili kalir. }
procedure TSqlEditor.SatirlariYaz(Bas, Son: Integer; const Metin: string; YeniBas, YeniSon: Integer);
begin
  FEdit.BlockBegin := BufferCoord(1, Bas);
  FEdit.BlockEnd := BufferCoord(Length(FEdit.Lines[Son - 1]) + 1, Son);
  FEdit.SelText := Metin;
  FEdit.BlockBegin := BufferCoord(1, YeniBas);
  FEdit.BlockEnd := BufferCoord(Length(FEdit.Lines[YeniSon - 1]) + 1, YeniSon);
end;

procedure TSqlEditor.SatiriCogalt;
var
  Bas, Son, i, X: Integer;
  Secimli: Boolean;
  Metin: string;
begin
  if FEdit.ReadOnly or (FEdit.Lines.Count = 0) then
    Exit;
  Secimli := FEdit.SelAvail;
  X := FEdit.CaretX;
  SecimSatirlari(Bas, Son);
  Metin := '';
  for i := Bas to Son do
    Metin := Metin + sLineBreak + FEdit.Lines[i - 1];
  { Son satirin altina eklenir: Metin zaten satir sonuyla basliyor. Secim yokken SynEdit yaziyi imlece koyar;
    bu yuzden once imlec satir sonuna alinir. }
  FEdit.CaretXY := BufferCoord(Length(FEdit.Lines[Son - 1]) + 1, Son);
  FEdit.BlockBegin := FEdit.CaretXY;
  FEdit.BlockEnd := FEdit.BlockBegin;
  FEdit.SelText := Metin;
  if Secimli then
  begin
    FEdit.BlockBegin := BufferCoord(1, Son + 1);
    FEdit.BlockEnd := BufferCoord(Length(FEdit.Lines[Son + Son - Bas]) + 1, Son + Son - Bas + 1);
  end
  else
  begin
    FEdit.BlockBegin := BufferCoord(X, Son + 1);
    FEdit.BlockEnd := FEdit.BlockBegin;
    FEdit.CaretXY := BufferCoord(X, Son + 1);
  end;
end;

procedure TSqlEditor.SatiriTasi(Yukari: Boolean);
var
  Bas, Son, X: Integer;
  Secimli: Boolean;
  Komsu, Blok: string;
  i: Integer;
begin
  if FEdit.ReadOnly or (FEdit.Lines.Count = 0) then
    Exit;
  Secimli := FEdit.SelAvail;
  X := FEdit.CaretX;
  SecimSatirlari(Bas, Son);
  if (Yukari and (Bas <= 1)) or (not Yukari and (Son >= FEdit.Lines.Count)) then
    Exit;
  Blok := '';
  for i := Bas to Son do
  begin
    if i > Bas then
      Blok := Blok + sLineBreak;
    Blok := Blok + FEdit.Lines[i - 1];
  end;
  if Yukari then
  begin
    Komsu := FEdit.Lines[Bas - 2];
    SatirlariYaz(Bas - 1, Son, Blok + sLineBreak + Komsu, Bas - 1, Son - 1);
  end
  else
  begin
    Komsu := FEdit.Lines[Son];
    SatirlariYaz(Bas, Son + 1, Komsu + sLineBreak + Blok, Bas + 1, Son + 1);
  end;
  if not Secimli then
  begin
    FEdit.BlockBegin := BufferCoord(X, FEdit.BlockBegin.Line);
    FEdit.BlockEnd := FEdit.BlockBegin;
    FEdit.CaretXY := BufferCoord(X, FEdit.BlockBegin.Line);
  end;
end;

procedure TSqlEditor.YorumuDegistir;
var
  Bas, Son, i: Integer;
  Satirlar, Yeni: TArray<string>;
  Metin: string;
begin
  if FEdit.ReadOnly or (FEdit.Lines.Count = 0) then
    Exit;
  if FEdit.SelAvail then
  begin
    Bas := FEdit.BlockBegin.Line;
    Son := FEdit.BlockEnd.Line;
    { Secim bir sonraki satirin basinda bitiyorsa o satir dahil edilmez. }
    if (FEdit.BlockEnd.Char = 1) and (Son > Bas) then
      Dec(Son);
  end
  else
  begin
    Bas := FEdit.CaretY;
    Son := Bas;
  end;
  if Son > FEdit.Lines.Count then
    Son := FEdit.Lines.Count;
  SetLength(Satirlar, Son - Bas + 1);
  for i := Bas to Son do
    Satirlar[i - Bas] := FEdit.Lines[i - 1];
  Yeni := YorumDegistir(Satirlar);
  Metin := string.Join(sLineBreak, Yeni);
  { Satirlari secip yerine yazmak Geri al (Ctrl+Z) ile tek adimda donulebilir kalir. }
  FEdit.BlockBegin := BufferCoord(1, Bas);
  FEdit.BlockEnd := BufferCoord(Length(FEdit.Lines[Son - 1]) + 1, Son);
  FEdit.SelText := Metin;
  FEdit.BlockBegin := BufferCoord(1, Bas);
  FEdit.BlockEnd := BufferCoord(Length(Yeni[High(Yeni)]) + 1, Son);
end;

procedure TSqlEditor.HarfBuyuklugu(Buyuk: Boolean);
var
  Bas, Son: TBufferCoord;
  Yeni: string;
begin
  if FEdit.ReadOnly or not FEdit.SelAvail then
    Exit;
  Bas := FEdit.BlockBegin;
  Son := FEdit.BlockEnd;
  if Buyuk then
    Yeni := FEdit.SelText.ToUpperInvariant
  else
    Yeni := FEdit.SelText.ToLowerInvariant;
  if Yeni = FEdit.SelText then
    Exit;
  FEdit.SelText := Yeni;
  FEdit.BlockBegin := Bas;
  FEdit.BlockEnd := Son;
end;

procedure TSqlEditor.InListesiYapistir;
var
  Yeni: string;
begin
  if FEdit.ReadOnly or not Clipboard.HasFormat(CF_TEXT) and not Clipboard.HasFormat(CF_UNICODETEXT) then
    Exit;
  Yeni := uEditor.InListesineCevir(Clipboard.AsText);
  if Yeni <> '' then
    FEdit.SelText := Yeni;
end;

procedure TSqlEditor.InListesineCevir;
var
  Bas, Son: TBufferCoord;
  Yeni: string;
begin
  if FEdit.ReadOnly or not FEdit.SelAvail then
    Exit;
  Bas := FEdit.BlockBegin;
  Yeni := uEditor.InListesineCevir(FEdit.SelText);
  if Yeni = '' then
    Exit;
  FEdit.SelText := Yeni;
  Son := BufferCoord(Bas.Char + Length(Yeni), Bas.Line);
  FEdit.BlockBegin := Bas;
  FEdit.BlockEnd := Son;
  FEdit.CaretXY := Son;
end;

function TSqlEditor.GecerliKomut: string;
var
  Konum, i: Integer;
begin
  if FEdit.SelAvail then
  begin
    Result := FEdit.SelText;
    Exit;
  end;
  Konum := FEdit.CaretX;
  for i := 0 to FEdit.CaretY - 2 do
    Inc(Konum, Length(FEdit.Lines[i]) + Length(sLineBreak));
  Result := KomutKonumda(FEdit.Text, Konum);
end;

procedure TSqlEditor.SatiriSil;
var
  Bas, Son, X: Integer;
begin
  if FEdit.ReadOnly or (FEdit.Lines.Count = 0) then
    Exit;
  X := FEdit.CaretX;
  SecimSatirlari(Bas, Son);
  if Son < FEdit.Lines.Count then
  begin
    { Son satir degilse bir sonraki satirin basina kadar secilip silinir. }
    FEdit.BlockBegin := BufferCoord(1, Bas);
    FEdit.BlockEnd := BufferCoord(1, Son + 1);
  end
  else if Bas > 1 then
  begin
    { Son satirlar siliniyorsa onceki satirin sonundan baslanir, bos satir kalmaz. }
    FEdit.BlockBegin := BufferCoord(Length(FEdit.Lines[Bas - 2]) + 1, Bas - 1);
    FEdit.BlockEnd := BufferCoord(Length(FEdit.Lines[Son - 1]) + 1, Son);
  end
  else
  begin
    FEdit.BlockBegin := BufferCoord(1, 1);
    FEdit.BlockEnd := BufferCoord(Length(FEdit.Lines[Son - 1]) + 1, Son);
  end;
  FEdit.SelText := '';
  if X > Length(FEdit.LineText) + 1 then
    X := Length(FEdit.LineText) + 1;
  FEdit.CaretXY := BufferCoord(X, FEdit.CaretY);
  FEdit.BlockBegin := FEdit.CaretXY;
  FEdit.BlockEnd := FEdit.CaretXY;
end;

procedure TSqlEditor.SatiraGitSor;
var
  Metin: string;
  No: Integer;
begin
  Metin := IntToStr(FEdit.CaretY);
  if not InputQuery(T('EDITOR_SATIRA_GIT_BASLIK'), TF('EDITOR_SATIRA_GIT_SORU', [FEdit.Lines.Count]), Metin) then
    Exit;
  No := SatirNoCoz(Metin, FEdit.Lines.Count);
  if No > 0 then
    SatiraGit(No);
end;

procedure TSqlEditor.Bicimle;
var
  Eski, Yeni: string;
  Son: Integer;
begin
  if FEdit.ReadOnly or (Trim(FEdit.Text) = '') then
    Exit;
  if FEdit.SelAvail then
    Eski := FEdit.SelText
  else
    Eski := FEdit.Text;
  Yeni := SqlBicimle(Eski, FAnahtarKelimeler);
  { Secim satir sonuyla bitiyorsa o satir sonu korunur (sonraki satirla birlesmesin). }
  if Eski.EndsWith(#10) then
    Yeni := Yeni + sLineBreak;
  if Yeni = Eski then
    Exit;
  if not FEdit.SelAvail then
  begin
    Son := FEdit.Lines.Count;
    FEdit.BlockBegin := BufferCoord(1, 1);
    FEdit.BlockEnd := BufferCoord(Length(FEdit.Lines[Son - 1]) + 1, Son);
  end;
  FEdit.SelText := Yeni;
end;

function AramaSecenekleri(BuyukKucuk, TumKelime: Boolean): TSynSearchOptions;
begin
  Result := [];
  if BuyukKucuk then
    Include(Result, ssoMatchCase);
  if TumKelime then
    Include(Result, ssoWholeWord);
end;

function TSqlEditor.SeciliMetin: string;
begin
  Result := FEdit.SelText;
end;

function TSqlEditor.Bul(const Aranan: string; BuyukKucuk, TumKelime: Boolean): Boolean;
var
  Secenek: TSynSearchOptions;
begin
  FSonAranan := Aranan;
  FSonBuyukKucuk := BuyukKucuk;
  FSonTumKelime := TumKelime;
  Secenek := AramaSecenekleri(BuyukKucuk, TumKelime);
  Result := FEdit.SearchReplace(Aranan, '', Secenek) > 0;
  { Sona kadar bulunamadiysa bastan bir kez daha bakilir. }
  if not Result then
    Result := FEdit.SearchReplace(Aranan, '', Secenek + [ssoEntireScope]) > 0;
end;

procedure TSqlEditor.SonrakiniBul(Geri: Boolean);
var
  Secenek: TSynSearchOptions;
begin
  if FSonAranan = '' then
  begin
    if FEdit.SelAvail and (Pos(#10, FEdit.SelText) = 0) then
    begin
      FSonAranan := FEdit.SelText;
      FSonBuyukKucuk := False;
      FSonTumKelime := False;
    end
    else
    begin
      if Assigned(BulDegistirGoster) then
        BulDegistirGoster(Self);
      Exit;
    end;
  end;
  Secenek := AramaSecenekleri(FSonBuyukKucuk, FSonTumKelime);
  if Geri then
  begin
    Include(Secenek, ssoBackwards);
    { Geri aramada imlec secili eslesmenin basina alinir; yoksa ayni eslesme tekrar bulunur. }
    if FEdit.SelAvail then
    begin
      FEdit.CaretXY := FEdit.BlockBegin;
      FEdit.BlockEnd := FEdit.BlockBegin;
    end;
  end;
  if FEdit.SearchReplace(FSonAranan, '', Secenek) = 0 then
    FEdit.SearchReplace(FSonAranan, '', Secenek + [ssoEntireScope]);
end;

function TSqlEditor.Degistir(const Aranan, Yeni: string; BuyukKucuk, TumKelime: Boolean): Boolean;
begin
  Result := False;
  if FEdit.ReadOnly then
    Exit;
  if FEdit.SelAvail then
    Result := FEdit.SearchReplace(Aranan, Yeni,
      AramaSecenekleri(BuyukKucuk, TumKelime) + [ssoReplace, ssoSelectedOnly, ssoEntireScope]) > 0;
  Bul(Aranan, BuyukKucuk, TumKelime);
end;

function TSqlEditor.TumunuDegistir(const Aranan, Yeni: string; BuyukKucuk, TumKelime: Boolean): Integer;
var
  Secenek: TSynSearchOptions;
begin
  Result := 0;
  if FEdit.ReadOnly then
    Exit;
  Secenek := AramaSecenekleri(BuyukKucuk, TumKelime) + [ssoReplace, ssoReplaceAll, ssoEntireScope];
  if FEdit.SelAvail and (FEdit.BlockBegin.Line <> FEdit.BlockEnd.Line) then
    Include(Secenek, ssoSelectedOnly);
  Result := FEdit.SearchReplace(Aranan, Yeni, Secenek);
end;

procedure TSqlEditor.NesneAdlariniVer(Liste: TStrings);
begin
  FNesneAdlari.Clear;
  FNesneAdlari.AddStrings(Liste);
end;

{ Imlecin hemen onundeki "ad." icindeki ad'i verir (imlecle nokta arasindaki yarim yazi atlanir).
  Nokta yoksa bos doner. }
function TSqlEditor.NoktadanOnceAd: string;
var
  Satir: string;
  Sira, Bitis: Integer;
begin
  Result := '';
  Satir := FEdit.LineText;
  Sira := FEdit.CaretX - 1;
  if Sira > Length(Satir) then
    Sira := Length(Satir);
  while (Sira >= 1) and KimlikKarakteri(Satir[Sira]) do
    Dec(Sira);
  if (Sira < 2) or (Satir[Sira] <> '.') then
    Exit;
  Dec(Sira);
  Bitis := Sira;
  while (Sira >= 1) and KimlikKarakteri(Satir[Sira]) do
    Dec(Sira);
  Result := Copy(Satir, Sira + 1, Bitis - Sira);
end;

{ Tablonun kolonlarini bir kez ister, sonra saklar (bulunamayan tablo icin bos liste saklanir). }
function TSqlEditor.TabloKolonlari(const Tablo: string): TStringList;
begin
  if not FKolonlar.TryGetValue(Tablo, Result) then
  begin
    Result := TStringList.Create;
    if Assigned(KolonGetirici) then
      KolonGetirici(Tablo, Result);
    FKolonlar.Add(Tablo, Result);
  end;
end;

{ Liste acilmadan hemen once: "ad." varsa kolonlar, yoksa anahtar kelimeler ve nesne adlari. }
procedure TSqlEditor.OneriHazirla(Kind: SynCompletionType; Sender: TObject; var CurrentInput: string;
  var x, y: Integer; var CanExecute: Boolean);
var
  Ad: string;
  Kolonlar: TStringList;
begin
  FOneri.ItemList.Clear;
  Ad := NoktadanOnceAd;
  if Ad <> '' then
  begin
    if not CharInSet(Ad[1], ['A'..'Z', 'a'..'z', '_']) then
    begin
      CanExecute := False;
      Exit;
    end;
    Kolonlar := TabloKolonlari(TabloAdiniBul(FEdit.Text, Ad));
    FOneri.ItemList.AddStrings(Kolonlar);
  end
  else
  begin
    FOneri.ItemList.AddStrings(FAnahtarKelimeler);
    FOneri.ItemList.AddStrings(FNesneAdlari);
  end;
  CanExecute := FOneri.ItemList.Count > 0;
end;

{ Anahtar kelime secilince buyuk harfle yazilir; nesne ve kolon adlari oldugu gibi kalir. }
procedure TSqlEditor.OneriSecildi(Sender: TObject; var Value: string; Shift: TShiftState; Index: Integer;
  EndToken: WideChar);
begin
  if (NoktadanOnceAd = '') and (FNesneAdlari.IndexOf(Value) < 0) and (FAnahtarKelimeler.IndexOf(Value) >= 0) then
    Value := UpperCase(Value);
end;

initialization
  GEditorler := TList<TSqlEditor>.Create;
finalization
  FreeAndNil(GEditorler);
end.

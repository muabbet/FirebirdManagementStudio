{ uSonucGrid.pas - Sonuc izgarasinin davranislari (standart TDBGrid uzerine).

  Alti ozellik, bu unit'teki TSonucGrid ile bir TDBGrid'e eklenir:
    1. Baslika tiklayinca siralama (tekrar tiklayinca ters siralama)
    2. Satirlarda bir acik, bir koyu renk (zebra)
    3. NULL degerler gri ve egik yazi ile
    4. Kolon genisligi icerige gore (ilk satirlara bakar)
    5. Ctrl+C: Ctrl+tikla secilen satirlar, secim yoksa aktif hucre kopyalanir
       (sekmeyle ayrili, Excel'e yapistirilabilir); basliklarla kopyalama ve
       kolonu IN listesi olarak kopyalama (sorgu sekmesinin sag tik menusu)
    6. Uzun yazi ve BLOB kisaltilir, cift tiklayinca tamami acilir

  Kullanim: TSonucGrid.Create(Grid) bir kez; her yeni sonuc verisetine
  baglandiktan sonra YeniSonuc cagrilir. }
unit uSonucGrid;

interface

uses
  System.SysUtils, System.Classes, System.Types, System.Math, System.Variants, System.Generics.Collections, Data.DB,
  Winapi.Windows, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Grids, Vcl.DBGrids,
  Vcl.Clipbrd, Vcl.Menus, Vcl.Dialogs, System.StrUtils,
  FireDAC.Stan.Option, FireDAC.Comp.DataSet,
  uDil, fMetinGoster;

type
  { Baslik tiklaninca sirayi sunucuya yaptirmak icin: Alan kolon adi, Azalan ise Z-A. }
  TSunucuSirala = procedure(const Alan: string; Azalan: Boolean) of object;

  { Grid sahibidir: grid yok olunca bu nesne de yok olur. }
  TSonucGrid = class(TComponent)
  private
    FGrid: TDBGrid;
    FSiraAlan: string;
    FAzalan: Boolean;
    FDuzenleme: Boolean;
    FMiMarkdown, FMiKolonaGit, FMiKaydaGit, FMiCsv, FMiBul: TMenuItem;
    FAranan: string;
    FMiGizle, FMiGoster: TMenuItem;
    { Sag tik menusu acildiginda farenin ustundeki kolon (yoksa nil). }
    FMenuSutunu: TColumn;
    procedure GizleTik(Sender: TObject);
    procedure GosterTik(Sender: TObject);
    function GorunenSutunlar: TArray<TColumn>;
    procedure MarkdownTik(Sender: TObject);
    procedure KolonaGitTik(Sender: TObject);
    procedure KaydaGitTik(Sender: TObject);
    procedure CsvTik(Sender: TObject);
    procedure BulTik(Sender: TObject);
    procedure BaslikTik(Column: TColumn);
    procedure HucreCiz(Sender: TObject; const Rect: TRect; DataCol: Integer;
      Column: TColumn; State: TGridDrawState);
    procedure TusBas(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure CiftTik(Sender: TObject);
    procedure BasliklariYaz;
    procedure KolonGenisliginiAyarla;
  public
    { Doluysa baslik tiklayinca (duzenleme kapaliyken) siralama bu olaya birakilir: sonucu sunucuda
      siralayip YeniSonuc(Alan, Azalan) ile geri verir. Bos ise yuklenen satirlar grid icinde siralanir. }
    OnSunucuSirala: TSunucuSirala;
    constructor Create(Grid: TDBGrid); reintroduce;
    { Sag tik menusune "Markdown olarak kopyala", "Kolona git" ve "Kayda git" ekler (bir kez). }
    procedure MenuEkle(Menu: TPopupMenu);
    { Menu acilirken: yazilar secili dilde, veri yoksa pasif. }
    procedure MenuHazirla;
    { Kendi menusu olmayan pencereler icin OnPopup olayi: MenuHazirla'yi cagirir. }
    procedure MenuAcilirken(Sender: TObject);
    { Kolonu gizler (son gorunen kolon gizlenmez). Gizli kolon kopyalamalara girmez; yeni sonucta geri gelir. }
    function KolonuGizle(Sutun: TColumn): Boolean;
    { Gizlenen kolonlarin hepsini geri getirir; geri gelen sayisini doner. }
    function GizliKolonlariGoster: Integer;
    { Secili satirlar (secim yoksa yuklenmis hepsi) Markdown tablosu olarak panoya; satir sayisi doner. }
    function MarkdownKopyala: Integer;
    { Adinda Yazi gecen sonraki kolona gecer (sonda basa doner). Bulunamazsa False. }
    function KolonaGit(const Yazi: string): Boolean;
    { No. siradaki kayda gider (1'den baslar; son kayittan buyukse sona). }
    procedure KaydaGit(No: Integer);
    { Yuklenmis satirlar (secim yoksa hepsi) Windows liste ayiracli CSV olarak panoya; satir sayisi doner. }
    function CsvKopyala: Integer;
    { Aktif hucreden sonraki, icinde Yazi gecen hucreye gider (yuklenmis satirlarda; sonda basa doner). }
    function SonuctaBul(const Yazi: string): Boolean;
    { SiraAlan: sonuc zaten o kolona gore sirali geldiyse basliga ok koymak icin. }
    procedure YeniSonuc(const SiraAlan: string = ''; Azalan: Boolean = False);
    { Kayit duzeltme kipi (Asama 4d, bkz. uKayitDuzelt): hucre yazilabilir, degisen hucreler sari. }
    procedure Duzenle(Ac: Boolean);
    { Ctrl+C ve sag tik "Kopyala": Ctrl+tikla secilen satirlar, secim yoksa aktif hucre panoya.
      Basliklarla ise ilk satira kolon adlari yazilir. }
    procedure SecimiKopyala(Basliklarla: Boolean = False);
    { Sag tik "Kolonu IN listesi olarak kopyala": kolonun YUKLENMIS satirlardaki degerleri, tekrarsiz,
      ('a', 'b') ya da (1, 2) bicimiyle panoya. NULL alinmaz, yeni satir cekilmez. Kopyalanan deger sayisi doner. }
    function KolonuInListesiKopyala(const AlanAdi: string): Integer;
    { Sag tik "Tumunu kopyala": YUKLENMIS satirlarin hepsi (secim aranmaz), sekmeyle ayrili; Basliklarla ise ilk satirda
      kolon adlari. Sunucudan yeni satir cekilmez. Kopyalanan satir sayisi doner. }
    function TumunuKopyala(Basliklarla: Boolean): Integer;
    { Tablo sekmesi sag tik "Satiri INSERT olarak kopyala": Ctrl+tikla secilen satirlar (secim yoksa aktif satir) birer
      INSERT INTO "Tablo" (...) VALUES (...); satiri olarak panoya. Atlanacak (hesaplanan, GENERATED ALWAYS) ve ikili BLOB
      kolonlari yazilmaz; ikili BLOB adlari AtlananIkili ile doner. Kopyalanan satir sayisi doner. }
    function SecimiInsertKopyala(const Tablo: string; Atlanacak: TStrings; out AtlananIkili: string): Integer;
    { Sag tik "Kolon adlarini kopyala": gridin gorunen kolon adlari A, B, C olarak panoya; Tablo verilirse
      SELECT A, B, C FROM TABLO olarak. Kopyalanan kolon sayisi doner. }
    function KolonAdlariniKopyala(const Tablo: string = ''): Integer;
    { Sag tik "Degeri SQL olarak kopyala": aktif hucrenin degeri SQL degeri olarak panoya ('metin', 12, NULL, 'tarih');
      ikili BLOB'da NULL yazilir. Kopyalandiysa True doner. }
    function HucreyiSqlKopyala: Boolean;
    { Sag tik "Secili satirlarin toplami": Ctrl+tikla secilen satirlarda sayi kolonunun dolu adedi, toplami ve ortalamasi.
      Yalniz ekrandaki veriden hesaplanir. False: secim yok ya da kolon bulunamadi. }
    function SecimToplami(const AlanAdi: string; out Satir, Dolu: Integer; out Toplam, Ortalama: string): Boolean;
    { Sag tik "JSON olarak kopyala": YUKLENMIS satirlarin hepsi JSON dizisi (her satir bir nesne) olarak panoya.
      Sayilar sayi, tarihler ISO yazi, NULL null, ikili BLOB null. Sunucudan yeni satir cekilmez. Satir sayisi doner. }
    function TumunuJsonKopyala: Integer;
  end;

{ Degerler (zaten SQL degeri: 'metin' ya da 12) virgulle ayrilip parantez icine alinir. Bos listede ''. }
function InListesiMetni(Degerler: TStrings): string;

{ Alan IN listesine konabilir mi (ikili BLOB konamaz). }
function InListesineUygunMu(Alan: TField): Boolean;

{ Kolon adi SQL'de oldugu gibi yazilabiliyorsa (BUYUK HARF, rakam, _ ve $) aynen, degilse cift tirnakla. }
function KolonAdiYaz(const Ad: string): string;

{ Adlar virgulle: A, B, C. Tablo verilirse "SELECT A, B, C" + satir sonu + "FROM TABLO" olur. }
function KolonAdlariMetni(Adlar: TStrings; const Tablo: string): string;

const
  { Firebird bir IN listesinde en cok bu kadar deger kabul eder (5.0 oncesi). }
  IN_LISTESI_SINIRI = 1500;

{ Gridin butun satirlarini basliklariyla (sekme ayrili) panoya kopyalar: tablo yapisi listeleri icin. }
procedure GridListesiniKopyala(Grid: TDBGrid);

implementation

uses
  uAktar, uSorgu, Data.FmtBcd;

type
  { DefaultRowHeight korumalidir; satir yuksekligini ayarlamak icin tek amacli erisim. }
  TGridErisim = class(TDBGrid);
  { FetchOptions TFDDataSet'te korumalidir; IN listesi dolasirken yeni satir cekilmesin diye tek amacli erisim. }
  TVeriErisim = class(TFDDataSet);

const
  KISA_UZUNLUK = 100;
  OTO_GENISLIK_SATIR = 50;
  EN_AZ_GENISLIK = 60;
  EN_COK_GENISLIK = 400;
  YUKARI_OK = #$25B2;
  ASAGI_OK = #$25BC;
  { Gorunum (SSMS gibi). Sayilari saga dayamak icin SAYI_SAGA'yi True yapmak yeter. }
  SAYI_SAGA = False;
  RENK_CIZGI = $E0DCDA;
  RENK_BASLIK = $F0F0F0;
  RENK_ZEBRA = $FCF9F7;
  RENK_SECIM = $F7E4CC;
  RENK_DEGISTI = $B3F0FF;
  RENK_YENI = $CCF0CC;

function MemoMu(Alan: TField): Boolean;
begin
  Result := Alan.DataType in [ftMemo, ftWideMemo, ftFmtMemo];
end;

function TekSatir(const Metin: string): string;
begin
  Result := StringReplace(Metin, #13#10, ' ', [rfReplaceAll]);
  Result := StringReplace(Result, #10, ' ', [rfReplaceAll]);
  Result := StringReplace(Result, #13, ' ', [rfReplaceAll]);
end;

{ Hucrede gorunen kisa yazi (NULL olmayan alan icin). }
function HucreMetni(Alan: TField): string;
begin
  if Alan.IsBlob and not MemoMu(Alan) then
  begin
    Result := TF('GRID_BLOB', [TBlobField(Alan).BlobSize]);
    Exit;
  end;
  if Alan.IsBlob then
    Result := Alan.AsString
  else
    Result := Alan.DisplayText;
  Result := TekSatir(Result);
  if Length(Result) > KISA_UZUNLUK then
    Result := Copy(Result, 1, KISA_UZUNLUK) + '...';
end;

{ Cift tiklayinca acilan pencerenin yazisi: kisaltilmamis tam deger.
  Ikili BLOB icin ilk 1024 bayt onaltilik yazilir. }
function HucreTamMetni(Alan: TField): string;
var
  Bayt: TBytes;
  i, Boy: Integer;
begin
  if Alan.IsNull then
    Exit('NULL');
  if Alan.IsBlob and not MemoMu(Alan) then
  begin
    Bayt := TBlobField(Alan).AsBytes;
    Boy := Min(Length(Bayt), 1024);
    Result := TF('GRID_BLOB', [Length(Bayt)]) + #13#10;
    for i := 0 to Boy - 1 do
      Result := Result + IntToHex(Bayt[i], 2) + ' ';
    if Length(Bayt) > Boy then
      Result := Result + #13#10 + TF('GRID_BLOB_ILK', [Boy]);
  end
  else if Alan.IsBlob then
    Result := Alan.AsString
  else
    Result := Alan.DisplayText;
end;

{ Excel'e yapistirilacak tek hucre: NULL bos, sekme/satir sonu/tirnak varsa tirnaga alinir. }
function KopyaMetni(Alan: TField): string;
begin
  if (Alan = nil) or Alan.IsNull then
    Exit('');
  if Alan.IsBlob and not MemoMu(Alan) then
    Exit(HucreMetni(Alan));
  Result := Alan.AsString;
  if (Pos(#9, Result) > 0) or (Pos(#10, Result) > 0) or (Pos(#13, Result) > 0) or
    (Pos('"', Result) > 0) then
    Result := '"' + StringReplace(Result, '"', '""', [rfReplaceAll]) + '"';
end;

constructor TSonucGrid.Create(Grid: TDBGrid);
begin
  inherited Create(Grid);
  FGrid := Grid;
  FGrid.ReadOnly := True;
  FGrid.DefaultDrawing := False;
  FGrid.Options := FGrid.Options + [dgTitles, dgTitleClick, dgIndicator, dgMultiSelect] - [dgRowLines, dgColLines];
  { Cizgileri ve renkleri biz ciziyoruz; VCL Style hucre zeminini ezmesin. }
  FGrid.StyleElements := [seBorder];
  FGrid.Font.Name := 'Segoe UI';
  FGrid.Font.Size := 9;
  FGrid.TitleFont.Assign(FGrid.Font);
  FGrid.FixedColor := RENK_BASLIK;
  FGrid.Canvas.Font.Assign(FGrid.Font);
  TGridErisim(FGrid).DefaultRowHeight := FGrid.Canvas.TextHeight('Wg') + 6;
  FGrid.OnTitleClick := BaslikTik;
  FGrid.OnDrawColumnCell := HucreCiz;
  FGrid.OnKeyDown := TusBas;
  FGrid.OnDblClick := CiftTik;
end;

{ Yeni sonuc verisetine baglandiktan sonra cagrilir: kolonlar yeniden kurulur. }
procedure TSonucGrid.YeniSonuc(const SiraAlan: string; Azalan: Boolean);
begin
  FSiraAlan := SiraAlan;
  FAzalan := Azalan;
  FGrid.Columns.State := csDefault;
  { Onceki sonucta gizlenen kolonlar yeni sonuca tasinmaz. }
  GizliKolonlariGoster;
  BasliklariYaz;
  KolonGenisliginiAyarla;
end;

procedure TSonucGrid.Duzenle(Ac: Boolean);
begin
  FDuzenleme := Ac;
  FGrid.ReadOnly := not Ac;
  if Ac then
    FGrid.Options := FGrid.Options + [dgEditing]
  else
    FGrid.Options := FGrid.Options - [dgEditing];
  FGrid.Invalidate;
end;

{ ---------- 1. Siralama ---------- }

procedure TSonucGrid.BasliklariYaz;
var
  i: Integer;
  Kolon: TColumn;
  Yazi: string;
begin
  for i := 0 to FGrid.Columns.Count - 1 do
  begin
    Kolon := FGrid.Columns[i];
    Yazi := Kolon.FieldName;
    if Kolon.Field <> nil then
      Yazi := Kolon.Field.DisplayLabel;
    Kolon.Title.Caption := Yazi;
    Kolon.Title.Color := RENK_BASLIK;
    Kolon.Title.Font.Assign(FGrid.Font);
    Kolon.Title.Font.Color := clWindowText;
    Kolon.Title.Font.Style := [];
    if SameText(Kolon.FieldName, FSiraAlan) then
    begin
      if FAzalan then
        Kolon.Title.Caption := Yazi + ' ' + ASAGI_OK
      else
        Kolon.Title.Caption := Yazi + ' ' + YUKARI_OK;
    end;
  end;
end;

{ Siralama, simdiye kadar yuklenen satirlar uzerinde yapilir; sonradan gelen
  satirlar da sirali yere girer. }
procedure TSonucGrid.BaslikTik(Column: TColumn);
var
  Veri: TFDDataSet;
  Alan: TField;
  Yeni: string;
  Z: Boolean;
begin
  if (FGrid.DataSource = nil) or not (FGrid.DataSource.DataSet is TFDDataSet) then
    Exit;
  Veri := TFDDataSet(FGrid.DataSource.DataSet);
  Alan := Column.Field;
  if (Alan = nil) or Alan.IsBlob or (Alan.FieldKind <> fkData) then
    Exit;
  if SameText(FSiraAlan, Alan.FieldName) then
    FAzalan := not FAzalan
  else
  begin
    FSiraAlan := Alan.FieldName;
    FAzalan := False;
  end;
  if Assigned(OnSunucuSirala) and not FDuzenleme then
  begin
    { Sonuc degisecek, bu tiklama olayi bitmeden grid kolonlari yikilmasin: is sirada bekletilir. }
    Yeni := Alan.FieldName;
    Z := FAzalan;
    TThread.ForceQueue(nil,
      procedure
      begin
        OnSunucuSirala(Yeni, Z);
      end);
    Exit;
  end;
  if FAzalan then
    Veri.IndexFieldNames := Alan.FieldName + ':D'
  else
    Veri.IndexFieldNames := Alan.FieldName;
  BasliklariYaz;
end;

{ ---------- 2, 3, 6. Hucre cizimi: zebra, NULL, kisaltma ---------- }

procedure TSonucGrid.HucreCiz(Sender: TObject; const Rect: TRect; DataCol: Integer;
  Column: TColumn; State: TGridDrawState);
var
  Alan: TField;
  Alani: TRect;
  Metin: string;
  Bicim: TTextFormat;
  Secili: Boolean;
begin
  Alan := Column.Field;
  if Alan = nil then
    Exit;
  { Sonuc bos: DBGrid yine de bir satir cizer, bunu bos ve beyaz birak (sahte "NULL" satiri olmasin). }
  if Alan.DataSet.IsEmpty then
  begin
    FGrid.Canvas.Brush.Color := clWindow;
    FGrid.Canvas.FillRect(Rect);
    Exit;
  end;
  Secili :=(gdSelected in State) or FGrid.SelectedRows.CurrentRowSelected;
  FGrid.Canvas.Font.Color := clWindowText;
  if Secili then
    FGrid.Canvas.Brush.Color := RENK_SECIM
  else if FDuzenleme and (FGrid.DataSource.DataSet is TFDDataSet) and
    (TFDDataSet(FGrid.DataSource.DataSet).UpdateStatus = usInserted) then
    FGrid.Canvas.Brush.Color := RENK_YENI
  else if FDuzenleme and (FGrid.DataSource.DataSet is TFDDataSet) and
    (TFDDataSet(FGrid.DataSource.DataSet).UpdateStatus = usModified) and
    not VarSameValue(Alan.OldValue, Alan.Value) then
    FGrid.Canvas.Brush.Color := RENK_DEGISTI
  else if Odd(FGrid.DataSource.DataSet.RecNo) then
    FGrid.Canvas.Brush.Color := clWindow
  else
    FGrid.Canvas.Brush.Color := RENK_ZEBRA;
  FGrid.Canvas.Font.Style := [];
  if Alan.IsNull then
  begin
    Metin := 'NULL';
    FGrid.Canvas.Font.Style := [fsItalic];
    if not Secili then
      FGrid.Canvas.Font.Color := clGrayText;
    Bicim := [tfLeft, tfSingleLine, tfVerticalCenter, tfNoPrefix];
  end
  else
  begin
    Metin := HucreMetni(Alan);
    Bicim := [tfSingleLine, tfVerticalCenter, tfEndEllipsis, tfNoPrefix];
    if SAYI_SAGA and (Column.Alignment = taRightJustify) then
      Include(Bicim, tfRight)
    else
      Include(Bicim, tfLeft);
  end;
  FGrid.Canvas.FillRect(Rect);
  Alani := Rect;
  InflateRect(Alani, -4, 0);
  FGrid.Canvas.TextRect(Alani, Metin, Bicim);
  { Ince hucre cizgileri: sag ve alt kenar. }
  FGrid.Canvas.Pen.Color := RENK_CIZGI;
  FGrid.Canvas.MoveTo(Rect.Right - 1, Rect.Top);
  FGrid.Canvas.LineTo(Rect.Right - 1, Rect.Bottom - 1);
  FGrid.Canvas.LineTo(Rect.Left - 1, Rect.Bottom - 1);
  if gdFocused in State then
    FGrid.Canvas.DrawFocusRect(Rect);
end;

procedure TSonucGrid.CiftTik(Sender: TObject);
var
  Nokta: TPoint;
  Hucre: TGridCoord;
  Alan: TField;
begin
  { Duzeltme kipinde cift tik hucreyi yazmaya acar (DBGrid kendisi yapar), tam metin penceresi acilmaz. }
  if FDuzenleme then
    Exit;
  if (FGrid.DataSource = nil) or (FGrid.DataSource.DataSet = nil) or
    not FGrid.DataSource.DataSet.Active then
    Exit;
  Nokta := FGrid.ScreenToClient(Mouse.CursorPos);
  Hucre := FGrid.MouseCoord(Nokta.X, Nokta.Y);
  { Baslik satiri ve sol gosterge sutunu hucre degildir. }
  if (Hucre.X < 1) or (Hucre.Y < 1) then
    Exit;
  Alan := FGrid.SelectedField;
  if Alan = nil then
    Exit;
  MetinGoster(Alan.FieldName, HucreTamMetni(Alan));
end;

{ ---------- 4. Otomatik kolon genisligi ---------- }

procedure TSonucGrid.KolonGenisliginiAyarla;
var
  Veri: TDataSet;
  Yer: TBookmark;
  Genislik: array of Integer;
  i, Sayac: Integer;
begin
  Veri := FGrid.DataSource.DataSet;
  if (Veri = nil) or not Veri.Active then
    Exit;
  FGrid.Canvas.Font.Assign(FGrid.Font);
  SetLength(Genislik, FGrid.Columns.Count);
  for i := 0 to FGrid.Columns.Count - 1 do
    Genislik[i] := FGrid.Canvas.TextWidth(FGrid.Columns[i].Title.Caption) + 24;
  if not Veri.IsEmpty then
  begin
    Veri.DisableControls;
    Yer := Veri.GetBookmark;
    try
      Veri.First;
      Sayac := 0;
      while (not Veri.Eof) and (Sayac < OTO_GENISLIK_SATIR) do
      begin
        for i := 0 to FGrid.Columns.Count - 1 do
          if (FGrid.Columns[i].Field <> nil) and not FGrid.Columns[i].Field.IsNull then
            Genislik[i] := Max(Genislik[i],
              FGrid.Canvas.TextWidth(HucreMetni(FGrid.Columns[i].Field)) + 12);
        Veri.Next;
        Inc(Sayac);
      end;
      Veri.GotoBookmark(Yer);
    finally
      Veri.FreeBookmark(Yer);
      Veri.EnableControls;
    end;
  end;
  for i := 0 to FGrid.Columns.Count - 1 do
    FGrid.Columns[i].Width := Min(Max(Genislik[i], EN_AZ_GENISLIK), EN_COK_GENISLIK);
end;

{ ---------- 5. Ctrl+C ---------- }

procedure TSonucGrid.TusBas(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  { F3: son aranani tekrar bulur. }
  if (Key = VK_F3) and (FAranan <> '') then
  begin
    SonuctaBul(FAranan);
    Key := 0;
  end;
  if (Key = Ord('C')) and (ssCtrl in Shift) then
  begin
    SecimiKopyala;
    Key := 0;
  end;
end;

procedure TSonucGrid.SecimiKopyala(Basliklarla: Boolean);
var
  Sutunlar: TArray<TColumn>;
  Veri: TDataSet;
  Yer: TBookmark;
  Metin, Satir: string;
  i, j: Integer;
begin
  Sutunlar := GorunenSutunlar;
  if (FGrid.DataSource = nil) or (FGrid.DataSource.DataSet = nil) or
    not FGrid.DataSource.DataSet.Active then
    Exit;
  Veri := FGrid.DataSource.DataSet;
  Metin := '';
  if FGrid.SelectedRows.Count = 0 then
  begin
    Metin := KopyaMetni(FGrid.SelectedField);
    if Basliklarla and (FGrid.SelectedField <> nil) then
      Metin := FGrid.SelectedField.FieldName + #13#10 + Metin;
  end
  else
  begin
    if Basliklarla then
    begin
      for j := 0 to Length(Sutunlar) - 1 do
      begin
        if j > 0 then
          Metin := Metin + #9;
        Metin := Metin + Sutunlar[j].FieldName;
      end;
      Metin := Metin + #13#10;
    end;
    Veri.DisableControls;
    Yer := Veri.GetBookmark;
    try
      for i := 0 to FGrid.SelectedRows.Count - 1 do
      begin
        Veri.GotoBookmark(FGrid.SelectedRows[i]);
        Satir := '';
        for j := 0 to Length(Sutunlar) - 1 do
        begin
          if j > 0 then
            Satir := Satir + #9;
          Satir := Satir + KopyaMetni(Sutunlar[j].Field);
        end;
        Metin := Metin + Satir + #13#10;
      end;
      Veri.GotoBookmark(Yer);
    finally
      Veri.FreeBookmark(Yer);
      Veri.EnableControls;
    end;
  end;
  Clipboard.AsText := Metin;
end;

function TSonucGrid.TumunuKopyala(Basliklarla: Boolean): Integer;
var
  Sutunlar: TArray<TColumn>;
  Veri: TDataSet;
  Yer: TBookmark;
  Metin, Satir: string;
  j: Integer;
  EskiKip: TFDFetchMode;
begin
  Sutunlar := GorunenSutunlar;
  Result := 0;
  if (FGrid.DataSource = nil) or (FGrid.DataSource.DataSet = nil) or
    not FGrid.DataSource.DataSet.Active then
    Exit;
  Veri := FGrid.DataSource.DataSet;
  Metin := '';
  if Basliklarla then
  begin
    for j := 0 to Length(Sutunlar) - 1 do
    begin
      if j > 0 then
        Metin := Metin + #9;
      Metin := Metin + Sutunlar[j].FieldName;
    end;
    Metin := Metin + #13#10;
  end;
  { Yalniz yuklenmis satirlar: dolasirken sunucudan yeni satir cekilmesin. }
  EskiKip := fmAll;
  if Veri is TFDDataSet then
  begin
    EskiKip := TVeriErisim(Veri).FetchOptions.Mode;
    TVeriErisim(Veri).FetchOptions.Mode := fmManual;
  end;
  Veri.DisableControls;
  Yer := Veri.GetBookmark;
  try
    Veri.First;
    while not Veri.Eof do
    begin
      Satir := '';
      for j := 0 to Length(Sutunlar) - 1 do
      begin
        if j > 0 then
          Satir := Satir + #9;
        Satir := Satir + KopyaMetni(Sutunlar[j].Field);
      end;
      Metin := Metin + Satir + #13#10;
      Inc(Result);
      Veri.Next;
    end;
    Veri.GotoBookmark(Yer);
  finally
    Veri.FreeBookmark(Yer);
    Veri.EnableControls;
    if Veri is TFDDataSet then
      TVeriErisim(Veri).FetchOptions.Mode := EskiKip;
  end;
  if Result > 0 then
    Clipboard.AsText := Metin;
end;

{ ---------- Sag tik: Markdown, kolona git, kayda git ---------- }

procedure TSonucGrid.MenuEkle(Menu: TPopupMenu);

  function Ekle(Tik: TNotifyEvent): TMenuItem;
  begin
    Result := TMenuItem.Create(Menu);
    Result.OnClick := Tik;
    Menu.Items.Add(Result);
  end;

begin
  FMiMarkdown := Ekle(MarkdownTik);
  FMiKolonaGit := Ekle(KolonaGitTik);
  FMiKaydaGit := Ekle(KaydaGitTik);
  FMiCsv := Ekle(CsvTik);
  FMiBul := Ekle(BulTik);
  FMiGizle := Ekle(GizleTik);
  FMiGoster := Ekle(GosterTik);
end;

function TSonucGrid.GorunenSutunlar: TArray<TColumn>;
var
  i: Integer;
begin
  Result := nil;
  for i := 0 to FGrid.Columns.Count - 1 do
    if FGrid.Columns[i].Visible then
      Result := Result + [FGrid.Columns[i]];
end;

function TSonucGrid.KolonuGizle(Sutun: TColumn): Boolean;
var
  i: Integer;
begin
  Result := (Sutun <> nil) and Sutun.Visible and (Length(GorunenSutunlar) > 1);
  if not Result then
    Exit;
  { Aktif hucre gizlenen kolonda kalmasin. }
  if FGrid.SelectedIndex = Sutun.Index then
    for i := 0 to FGrid.Columns.Count - 1 do
      if FGrid.Columns[i].Visible and (i <> Sutun.Index) then
      begin
        FGrid.SelectedIndex := i;
        Break;
      end;
  Sutun.Visible := False;
end;

function TSonucGrid.GizliKolonlariGoster: Integer;
var
  i: Integer;
begin
  Result := 0;
  for i := 0 to FGrid.Columns.Count - 1 do
    if not FGrid.Columns[i].Visible then
    begin
      FGrid.Columns[i].Visible := True;
      Inc(Result);
    end;
end;

procedure TSonucGrid.GizleTik(Sender: TObject);
begin
  KolonuGizle(FMenuSutunu);
end;

procedure TSonucGrid.GosterTik(Sender: TObject);
begin
  GizliKolonlariGoster;
end;

procedure TSonucGrid.MenuAcilirken(Sender: TObject);
begin
  MenuHazirla;
end;

procedure TSonucGrid.CsvTik(Sender: TObject);
begin
  CsvKopyala;
end;

procedure TSonucGrid.BulTik(Sender: TObject);
var
  Yazi: string;
begin
  Yazi := FAranan;
  if not InputQuery(T('SONUCTA_BUL_BASLIK'), T('SONUCTA_BUL_SORU'), Yazi) or (Yazi = '') then
    Exit;
  FAranan := Yazi;
  if not SonuctaBul(Yazi) then
    ShowMessage(T('BILGI_BULUNAMADI'));
end;

function TSonucGrid.CsvKopyala: Integer;
var
  Sutunlar: TArray<TColumn>;
  Veri: TDataSet;
  Yer: TBookmark;
  Metin: TStringBuilder;
  EskiKip: TFDFetchMode;
  Ayrac: Char;
  i, j: Integer;

  procedure SatirEkle;
  var
    k: Integer;
    Alan: TField;
    Deger: string;
  begin
    for k := 0 to Length(Sutunlar) - 1 do
    begin
      Alan := Sutunlar[k].Field;
      Deger := '';
      if (Alan <> nil) and not Alan.IsNull then
        if Alan.IsBlob and not MemoMu(Alan) then
          Deger := HucreMetni(Alan)
        else
          Deger := Alan.AsString;
      if k > 0 then
        Metin.Append(Ayrac);
      Metin.Append(CsvAlani(Deger, Ayrac));
    end;
    Metin.Append(#13#10);
    Inc(Result);
  end;

begin
  Sutunlar := GorunenSutunlar;
  Result := 0;
  if (FGrid.DataSource = nil) or (FGrid.DataSource.DataSet = nil) or not FGrid.DataSource.DataSet.Active then
    Exit;
  Veri := FGrid.DataSource.DataSet;
  Ayrac := FormatSettings.ListSeparator;
  Metin := TStringBuilder.Create;
  try
    for j := 0 to Length(Sutunlar) - 1 do
    begin
      if j > 0 then
        Metin.Append(Ayrac);
      Metin.Append(CsvAlani(Sutunlar[j].FieldName, Ayrac));
    end;
    Metin.Append(#13#10);
    EskiKip := fmAll;
    if Veri is TFDDataSet then
    begin
      EskiKip := TVeriErisim(Veri).FetchOptions.Mode;
      TVeriErisim(Veri).FetchOptions.Mode := fmManual;
    end;
    Veri.DisableControls;
    Yer := Veri.GetBookmark;
    try
      if FGrid.SelectedRows.Count > 0 then
        for i := 0 to FGrid.SelectedRows.Count - 1 do
        begin
          Veri.Bookmark := FGrid.SelectedRows[i];
          SatirEkle;
        end
      else
      begin
        Veri.First;
        while not Veri.Eof do
        begin
          SatirEkle;
          Veri.Next;
        end;
      end;
      Veri.GotoBookmark(Yer);
    finally
      Veri.FreeBookmark(Yer);
      Veri.EnableControls;
      if Veri is TFDDataSet then
        TVeriErisim(Veri).FetchOptions.Mode := EskiKip;
    end;
    if Result > 0 then
      Clipboard.AsText := Metin.ToString;
  finally
    Metin.Free;
  end;
end;

function TSonucGrid.SonuctaBul(const Yazi: string): Boolean;
var
  Veri: TDataSet;
  Yer: TBookmark;
  EskiKip: TFDFetchMode;
  Kolon, Satir, IlkKolon: Integer;
  Alan: TField;
begin
  Result := False;
  if (Yazi = '') or (FGrid.Columns.Count = 0) or (FGrid.DataSource = nil) or (FGrid.DataSource.DataSet = nil) or
    not FGrid.DataSource.DataSet.Active or FGrid.DataSource.DataSet.IsEmpty then
    Exit;
  Veri := FGrid.DataSource.DataSet;
  EskiKip := fmAll;
  if Veri is TFDDataSet then
  begin
    EskiKip := TVeriErisim(Veri).FetchOptions.Mode;
    TVeriErisim(Veri).FetchOptions.Mode := fmManual;
  end;
  Veri.DisableControls;
  Yer := Veri.GetBookmark;
  try
    IlkKolon := FGrid.SelectedIndex + 1;
    { Kayit sayisi + 1 tur: basladigi satirin onceki kolonlari da aranir. }
    for Satir := 0 to Veri.RecordCount do
    begin
      for Kolon := IlkKolon to FGrid.Columns.Count - 1 do
      begin
        Alan := FGrid.Columns[Kolon].Field;
        if (Alan <> nil) and not Alan.IsNull and (not Alan.IsBlob or MemoMu(Alan)) and
          ContainsText(Alan.AsString, Yazi) then
        begin
          FGrid.SelectedIndex := Kolon;
          Exit(True);
        end;
      end;
      IlkKolon := 0;
      Veri.Next;
      if Veri.Eof then
        Veri.First;
    end;
    Veri.GotoBookmark(Yer);
  finally
    Veri.FreeBookmark(Yer);
    Veri.EnableControls;
    if Veri is TFDDataSet then
      TVeriErisim(Veri).FetchOptions.Mode := EskiKip;
  end;
end;

procedure GridListesiniKopyala(Grid: TDBGrid);
var
  Veri: TDataSet;
  Yer: TBookmark;
  Metin, Satir: string;
  j: Integer;
begin
  if (Grid.DataSource = nil) or (Grid.DataSource.DataSet = nil) or not Grid.DataSource.DataSet.Active then
    Exit;
  Veri := Grid.DataSource.DataSet;
  Metin := '';
  for j := 0 to Grid.Columns.Count - 1 do
  begin
    if j > 0 then
      Metin := Metin + #9;
    Metin := Metin + Grid.Columns[j].Title.Caption;
  end;
  Metin := Metin + #13#10;
  Veri.DisableControls;
  Yer := Veri.GetBookmark;
  try
    Veri.First;
    while not Veri.Eof do
    begin
      Satir := '';
      for j := 0 to Grid.Columns.Count - 1 do
      begin
        if j > 0 then
          Satir := Satir + #9;
        if Grid.Columns[j].Field <> nil then
          Satir := Satir + Grid.Columns[j].Field.DisplayText;
      end;
      Metin := Metin + Satir + #13#10;
      Veri.Next;
    end;
    Veri.GotoBookmark(Yer);
  finally
    Veri.FreeBookmark(Yer);
    Veri.EnableControls;
  end;
  Clipboard.AsText := Metin;
end;

procedure TSonucGrid.MenuHazirla;
var
  Var_: Boolean;
  Nokta: TPoint;
  Koordinat: TGridCoord;
  Sira: Integer;
begin
  if FMiMarkdown = nil then
    Exit;
  Var_ := (FGrid.DataSource <> nil) and (FGrid.DataSource.DataSet <> nil) and FGrid.DataSource.DataSet.Active and
    not FGrid.DataSource.DataSet.IsEmpty;
  FMiMarkdown.Caption := T('MENU_MARKDOWN');
  FMiKolonaGit.Caption := T('MENU_KOLONA_GIT');
  FMiKaydaGit.Caption := T('MENU_KAYDA_GIT');
  FMiMarkdown.Enabled := Var_;
  FMiKolonaGit.Enabled := Var_;
  FMiKaydaGit.Enabled := Var_;
  FMiCsv.Caption := T('MENU_CSV_KOPYALA');
  FMiBul.Caption := T('MENU_SONUCTA_BUL');
  FMiCsv.Enabled := Var_;
  FMiBul.Enabled := Var_;
  FMenuSutunu := nil;
  Nokta := FGrid.ScreenToClient(Mouse.CursorPos);
  Koordinat := TGridErisim(FGrid).MouseCoord(Nokta.X, Nokta.Y);
  Sira := Koordinat.X - Ord(dgIndicator in FGrid.Options);
  if (Sira >= 0) and (Sira < FGrid.Columns.Count) and PtInRect(FGrid.ClientRect, Nokta) then
    FMenuSutunu := FGrid.Columns[Sira];
  FMiGizle.Caption := T('MENU_KOLON_GIZLE');
  FMiGoster.Caption := T('MENU_KOLON_GOSTER');
  FMiGizle.Enabled := (FMenuSutunu <> nil) and (Length(GorunenSutunlar) > 1);
  FMiGoster.Visible := Length(GorunenSutunlar) < FGrid.Columns.Count;
end;

{ Markdown hucresi: satir sonlari bosluk, | kacisli. }
function MarkdownHucre(const Metin: string): string;
begin
  Result := StringReplace(Metin, #13#10, ' ', [rfReplaceAll]);
  Result := StringReplace(Result, #10, ' ', [rfReplaceAll]);
  Result := StringReplace(Result, #13, ' ', [rfReplaceAll]);
  Result := StringReplace(Result, #9, ' ', [rfReplaceAll]);
  Result := StringReplace(Result, '|', '\|', [rfReplaceAll]);
end;

function TSonucGrid.MarkdownKopyala: Integer;
var
  Sutunlar: TArray<TColumn>;
  Veri: TDataSet;
  Yer: TBookmark;
  Metin: TStringBuilder;
  EskiKip: TFDFetchMode;
  j, i: Integer;

  procedure SatirEkle;
  var
    k: Integer;
    Alan: TField;
    Deger: string;
  begin
    Metin.Append('|');
    for k := 0 to Length(Sutunlar) - 1 do
    begin
      Alan := Sutunlar[k].Field;
      Deger := '';
      if (Alan <> nil) and not Alan.IsNull then
        if Alan.IsBlob and not MemoMu(Alan) then
          Deger := HucreMetni(Alan)
        else
          Deger := Alan.AsString;
      Metin.Append(' ').Append(MarkdownHucre(Deger)).Append(' |');
    end;
    Metin.Append(#13#10);
    Inc(Result);
  end;

begin
  Sutunlar := GorunenSutunlar;
  Result := 0;
  if (FGrid.DataSource = nil) or (FGrid.DataSource.DataSet = nil) or not FGrid.DataSource.DataSet.Active then
    Exit;
  Veri := FGrid.DataSource.DataSet;
  Metin := TStringBuilder.Create;
  try
    Metin.Append('|');
    for j := 0 to Length(Sutunlar) - 1 do
      Metin.Append(' ').Append(MarkdownHucre(Sutunlar[j].FieldName)).Append(' |');
    Metin.Append(#13#10).Append('|');
    for j := 0 to Length(Sutunlar) - 1 do
      Metin.Append(' --- |');
    Metin.Append(#13#10);
    { Yalniz yuklenmis satirlar: dolasirken sunucudan yeni satir cekilmesin. }
    EskiKip := fmAll;
    if Veri is TFDDataSet then
    begin
      EskiKip := TVeriErisim(Veri).FetchOptions.Mode;
      TVeriErisim(Veri).FetchOptions.Mode := fmManual;
    end;
    Veri.DisableControls;
    Yer := Veri.GetBookmark;
    try
      if FGrid.SelectedRows.Count > 0 then
        for i := 0 to FGrid.SelectedRows.Count - 1 do
        begin
          Veri.Bookmark := FGrid.SelectedRows[i];
          SatirEkle;
        end
      else
      begin
        Veri.First;
        while not Veri.Eof do
        begin
          SatirEkle;
          Veri.Next;
        end;
      end;
      Veri.GotoBookmark(Yer);
    finally
      Veri.FreeBookmark(Yer);
      Veri.EnableControls;
      if Veri is TFDDataSet then
        TVeriErisim(Veri).FetchOptions.Mode := EskiKip;
    end;
    if Result > 0 then
      Clipboard.AsText := Metin.ToString;
  finally
    Metin.Free;
  end;
end;

function TSonucGrid.KolonaGit(const Yazi: string): Boolean;
var
  i, Sira: Integer;
begin
  Result := False;
  if (Trim(Yazi) = '') or (FGrid.Columns.Count = 0) then
    Exit;
  for i := 1 to FGrid.Columns.Count do
  begin
    Sira := (FGrid.SelectedIndex + i) mod FGrid.Columns.Count;
    if ContainsText(FGrid.Columns[Sira].FieldName, Trim(Yazi)) then
    begin
      FGrid.SelectedIndex := Sira;
      Exit(True);
    end;
  end;
end;

procedure TSonucGrid.KaydaGit(No: Integer);
var
  Veri: TDataSet;
begin
  if (FGrid.DataSource = nil) or (FGrid.DataSource.DataSet = nil) or not FGrid.DataSource.DataSet.Active then
    Exit;
  Veri := FGrid.DataSource.DataSet;
  if No < 1 then
    No := 1;
  Veri.DisableControls;
  try
    Veri.First;
    Veri.MoveBy(No - 1);
  finally
    Veri.EnableControls;
  end;
end;

procedure TSonucGrid.MarkdownTik(Sender: TObject);
begin
  MarkdownKopyala;
end;

procedure TSonucGrid.KolonaGitTik(Sender: TObject);
var
  Yazi: string;
begin
  Yazi := '';
  if InputQuery(T('KOLONA_GIT_BASLIK'), T('KOLONA_GIT_SORU'), Yazi) and (Trim(Yazi) <> '') then
    if not KolonaGit(Yazi) then
      ShowMessage(TF('BILGI_KOLON_YOK', [Trim(Yazi)]));
end;

procedure TSonucGrid.KaydaGitTik(Sender: TObject);
var
  Yazi: string;
  No: Integer;
begin
  Yazi := '';
  if InputQuery(T('KAYDA_GIT_BASLIK'), T('KAYDA_GIT_SORU'), Yazi) and TryStrToInt(Trim(Yazi), No) then
    KaydaGit(No);
end;

{ ---------- Sag tik: kolon adlari ve JSON ---------- }

function KolonAdiYaz(const Ad: string): string;
var
  i: Integer;
  Duz: Boolean;
begin
  Duz := (Ad <> '') and CharInSet(Ad[1], ['A'..'Z', '_']);
  for i := 1 to Length(Ad) do
    if not CharInSet(Ad[i], ['A'..'Z', '0'..'9', '_', '$']) then
      Duz := False;
  if Duz then
    Result := Ad
  else
    Result := TirnakliAd(Ad);
end;

function KolonAdlariMetni(Adlar: TStrings; const Tablo: string): string;
var
  i: Integer;
begin
  Result := '';
  for i := 0 to Adlar.Count - 1 do
  begin
    if i > 0 then
      Result := Result + ', ';
    Result := Result + KolonAdiYaz(Adlar[i]);
  end;
  if (Tablo <> '') and (Adlar.Count > 0) then
    Result := 'SELECT ' + Result + sLineBreak + 'FROM ' + KolonAdiYaz(Tablo);
end;

function TSonucGrid.HucreyiSqlKopyala: Boolean;
begin
  Result := (FGrid.SelectedField <> nil) and (FGrid.DataSource <> nil) and (FGrid.DataSource.DataSet <> nil) and
    FGrid.DataSource.DataSet.Active and not FGrid.DataSource.DataSet.IsEmpty;
  if Result then
    Clipboard.AsText := AlanSqlDegeri(FGrid.SelectedField);
end;

function TSonucGrid.SecimToplami(const AlanAdi: string; out Satir, Dolu: Integer; out Toplam, Ortalama: string): Boolean;
var
  Veri: TDataSet;
  Alan: TField;
  Yer: TBookmark;
  Bcd: TBcd;
  Kesirli: Double;
  KayanNokta: Boolean;
  i: Integer;
begin
  Result := False;
  Satir := 0;
  Dolu := 0;
  Toplam := '';
  Ortalama := '';
  if (FGrid.DataSource = nil) or (FGrid.DataSource.DataSet = nil) or
    not FGrid.DataSource.DataSet.Active or (FGrid.SelectedRows.Count = 0) then
    Exit;
  Veri := FGrid.DataSource.DataSet;
  Alan := Veri.FindField(AlanAdi);
  if Alan = nil then
    Exit;
  { Ondalik (NUMERIC/DECIMAL) ve tam sayilar BCD ile toplanir: kurus kaybolmasin. }
  KayanNokta := Alan.DataType in [ftFloat, ftSingle, ftExtended];
  Bcd := IntegerToBcd(0);
  Kesirli := 0;
  Veri.DisableControls;
  Yer := Veri.GetBookmark;
  try
    for i := 0 to FGrid.SelectedRows.Count - 1 do
    begin
      Veri.GotoBookmark(FGrid.SelectedRows[i]);
      Inc(Satir);
      if Alan.IsNull then
        Continue;
      Inc(Dolu);
      if KayanNokta then
        Kesirli := Kesirli + Alan.AsFloat
      else
        BcdAdd(Bcd, Alan.AsBCD, Bcd);
    end;
    Veri.GotoBookmark(Yer);
  finally
    Veri.FreeBookmark(Yer);
    Veri.EnableControls;
  end;
  if not KayanNokta then
    Kesirli := BcdToDouble(Bcd);
  if KayanNokta then
    Toplam := FormatFloat('0.######', Kesirli)
  else
    Toplam := BcdToStr(Bcd);
  if Dolu > 0 then
    Ortalama := FormatFloat('0.######', Kesirli / Dolu)
  else
    Ortalama := '-';
  Result := True;
end;

function TSonucGrid.KolonAdlariniKopyala(const Tablo: string): Integer;
var
  Adlar: TStringList;
  j: Integer;
begin
  Adlar := TStringList.Create;
  try
    for j := 0 to FGrid.Columns.Count - 1 do
      if FGrid.Columns[j].Visible then
        Adlar.Add(FGrid.Columns[j].FieldName);
    Result := Adlar.Count;
    if Result > 0 then
      Clipboard.AsText := KolonAdlariMetni(Adlar, Tablo);
  finally
    Adlar.Free;
  end;
end;

function TSonucGrid.TumunuJsonKopyala: Integer;
var
  Sutunlar: TArray<TColumn>;
  Veri: TDataSet;
  Yer: TBookmark;
  Metin, Satir: string;
  j: Integer;
  EskiKip: TFDFetchMode;
begin
  Sutunlar := GorunenSutunlar;
  Result := 0;
  if (FGrid.DataSource = nil) or (FGrid.DataSource.DataSet = nil) or
    not FGrid.DataSource.DataSet.Active then
    Exit;
  Veri := FGrid.DataSource.DataSet;
  Metin := '';
  EskiKip := fmAll;
  if Veri is TFDDataSet then
  begin
    EskiKip := TVeriErisim(Veri).FetchOptions.Mode;
    TVeriErisim(Veri).FetchOptions.Mode := fmManual;
  end;
  Veri.DisableControls;
  Yer := Veri.GetBookmark;
  try
    Veri.First;
    while not Veri.Eof do
    begin
      Satir := '';
      for j := 0 to Length(Sutunlar) - 1 do
      begin
        if Sutunlar[j].Field = nil then
          Continue;
        if Satir <> '' then
          Satir := Satir + ', ';
        Satir := Satir + JsonYazisi(Sutunlar[j].FieldName) + ': ' + JsonAlanDegeri(Sutunlar[j].Field);
      end;
      if Result > 0 then
        Metin := Metin + ',' + sLineBreak;
      Metin := Metin + '  {' + Satir + '}';
      Inc(Result);
      Veri.Next;
    end;
    Veri.GotoBookmark(Yer);
  finally
    Veri.FreeBookmark(Yer);
    Veri.EnableControls;
    if Veri is TFDDataSet then
      TVeriErisim(Veri).FetchOptions.Mode := EskiKip;
  end;
  if Result > 0 then
    Clipboard.AsText := '[' + sLineBreak + Metin + sLineBreak + ']';
end;

{ ---------- Sag tik: kolonu IN listesi olarak kopyala ---------- }

function InListesiMetni(Degerler: TStrings): string;
var
  i: Integer;
begin
  Result := '';
  if Degerler.Count = 0 then
    Exit;
  for i := 0 to Degerler.Count - 1 do
  begin
    if i > 0 then
      Result := Result + ', ';
    Result := Result + Degerler[i];
  end;
  Result := '(' + Result + ')';
end;

function InListesineUygunMu(Alan: TField): Boolean;
begin
  Result := (Alan <> nil) and (Alan.FieldKind = fkData) and not AlanIkiliMi(Alan);
end;

function TSonucGrid.KolonuInListesiKopyala(const AlanAdi: string): Integer;
var
  Veri: TDataSet;
  Alan: TField;
  Yer: TBookmark;
  Degerler, Gorulen: TStringList;
  Deger: string;
  EskiKip: TFDFetchMode;
begin
  Result := 0;
  if (FGrid.DataSource = nil) or (FGrid.DataSource.DataSet = nil) or
    not FGrid.DataSource.DataSet.Active then
    Exit;
  Veri := FGrid.DataSource.DataSet;
  Alan := Veri.FindField(AlanAdi);
  if not InListesineUygunMu(Alan) then
    Exit;
  Degerler := TStringList.Create;
  { Tekrar denetimi: sirali liste hizli arar; Degerler ise gridde gorunen sirayi korur. }
  Gorulen := TStringList.Create;
  Gorulen.Sorted := True;
  Gorulen.CaseSensitive := True;
  { Yalniz yuklenmis satirlar: dolasirken sunucudan yeni satir cekilmesin. }
  EskiKip := fmAll;
  if Veri is TFDDataSet then
  begin
    EskiKip := TVeriErisim(Veri).FetchOptions.Mode;
    TVeriErisim(Veri).FetchOptions.Mode := fmManual;
  end;
  try
    Veri.DisableControls;
    Yer := Veri.GetBookmark;
    try
      Veri.First;
      while not Veri.Eof do
      begin
        if not Alan.IsNull then
        begin
          Deger := AlanSqlDegeri(Alan);
          if Gorulen.IndexOf(Deger) < 0 then
          begin
            Gorulen.Add(Deger);
            Degerler.Add(Deger);
          end;
        end;
        Veri.Next;
      end;
      Veri.GotoBookmark(Yer);
    finally
      Veri.FreeBookmark(Yer);
      Veri.EnableControls;
      if Veri is TFDDataSet then
        TVeriErisim(Veri).FetchOptions.Mode := EskiKip;
    end;
    Result := Degerler.Count;
    if Result > 0 then
      Clipboard.AsText := InListesiMetni(Degerler);
  finally
    Degerler.Free;
    Gorulen.Free;
  end;
end;


{ ---------- Tablo sekmesi sag tik: satiri INSERT olarak kopyala ---------- }

function TSonucGrid.SecimiInsertKopyala(const Tablo: string; Atlanacak: TStrings; out AtlananIkili: string): Integer;
var
  Sutunlar: TArray<TColumn>;
  Veri: TDataSet;
  Yer: TBookmark;
  Alanlar: TList<TField>;
  Alan: TField;
  Baslangic, Degerler, Metin: string;
  i: Integer;

  function SatirKomutu: string;
  var
    j: Integer;
  begin
    Degerler := '';
    for j := 0 to Alanlar.Count - 1 do
    begin
      if j > 0 then
        Degerler := Degerler + ', ';
      Degerler := Degerler + AlanSqlDegeri(Alanlar[j]);
    end;
    Result := Baslangic + Degerler + ');' + #13#10;
  end;

begin
  Sutunlar := GorunenSutunlar;
  Result := 0;
  AtlananIkili := '';
  if (FGrid.DataSource = nil) or (FGrid.DataSource.DataSet = nil) or
    not FGrid.DataSource.DataSet.Active or FGrid.DataSource.DataSet.IsEmpty then
    Exit;
  Veri := FGrid.DataSource.DataSet;
  Alanlar := TList<TField>.Create;
  try
    { Kolonlar gridde gorunen sirayla; hesaplanan/GENERATED ALWAYS (Atlanacak) ve ikili BLOB yazilmaz. }
    for i := 0 to Length(Sutunlar) - 1 do
    begin
      Alan := Sutunlar[i].Field;
      if (Alan = nil) or (Alan.FieldKind <> fkData) or (Atlanacak.IndexOf(Alan.FieldName) >= 0) then
        Continue;
      if AlanIkiliMi(Alan) then
      begin
        if AtlananIkili <> '' then
          AtlananIkili := AtlananIkili + ', ';
        AtlananIkili := AtlananIkili + Alan.FieldName;
        Continue;
      end;
      Alanlar.Add(Alan);
    end;
    if Alanlar.Count = 0 then
      Exit;
    Baslangic := 'INSERT INTO ' + TirnakliAd(Tablo) + ' (';
    for i := 0 to Alanlar.Count - 1 do
    begin
      if i > 0 then
        Baslangic := Baslangic + ', ';
      Baslangic := Baslangic + TirnakliAd(Alanlar[i].FieldName);
    end;
    Baslangic := Baslangic + ') VALUES (';
    Metin := '';
    if FGrid.SelectedRows.Count = 0 then
    begin
      Metin := SatirKomutu;
      Result := 1;
    end
    else
    begin
      Veri.DisableControls;
      Yer := Veri.GetBookmark;
      try
        for i := 0 to FGrid.SelectedRows.Count - 1 do
        begin
          Veri.GotoBookmark(FGrid.SelectedRows[i]);
          Metin := Metin + SatirKomutu;
        end;
        Veri.GotoBookmark(Yer);
      finally
        Veri.FreeBookmark(Yer);
        Veri.EnableControls;
      end;
      Result := FGrid.SelectedRows.Count;
    end;
    Clipboard.AsText := Metin;
  finally
    Alanlar.Free;
  end;
end;

end.

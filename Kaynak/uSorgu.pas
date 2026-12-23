{ uSorgu.pas - SQL calistirma.

  Tablo sekmesi: bir tablonun ilk satirlarini getirir (salt okunur).
  Sorgu sekmesi: yazilan komutu (birden fazlaysa sirayla, bkz. BetikCalistir) calistirir. SELECT ise sonuc
  SATIR_PARCASI'ser satir cekilir, kullanici asagi indikce devami gelir (FireDAC
  fmOnDemand). Komut baska bir sey ise (INSERT, UPDATE, DDL ...) etkilenen satir
  sayisi doner.

  Islem davranisi aciktir: her sorgu sekmesinin kendi islemi vardir ve
  OTOMATIK ONAY (autocommit) kullanilir; komut bitince commit olur. Boylece
  bir sekmede acik kalan sonuc, baska sekmenin komutundan etkilenmez.
  Tehlikeli komutlar (DROP, WHERE'siz DELETE/UPDATE) icin TehlikeliSorguUyarisi
  ile onay anahtari alinir; onayi isteyen yer arayuzdur. }
unit uSorgu;

interface

uses
  System.SysUtils, System.Classes, System.StrUtils, System.Diagnostics, System.RegularExpressions,
  System.Generics.Collections, Data.DB,
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Param, FireDAC.Stan.Error,
  FireDAC.DatS, FireDAC.Phys.Intf, FireDAC.DApt.Intf, FireDAC.Comp.DataSet,
  FireDAC.Comp.Client, FireDAC.Phys.IBBase, FireDAC.Phys.IBWrapper,
  uBaglanti;

const
  ILK_SATIR_SAYISI = 100;
  SATIR_PARCASI = 500;
  { Elle islemin SQL karsiligi (FireDAC'in varsayilani: READ COMMITTED, kilitte beklemez); mesaj alaninda gosterilir. }
  ELLE_ISLEM_SQL = 'SET TRANSACTION READ WRITE NO WAIT ISOLATION LEVEL READ COMMITTED RECORD_VERSION';

type
  { Bir sorgu sekmesinin son sonucu. Sekme sonucu serbest birakinca sorgu kapanir. }
  TSorguSonucu = class
  public
    Sorgu: TFDQuery;
    Islem: TFDTransaction;
    SatirVar: Boolean;
    Etkilenen: Integer;
    Sure: Int64;
    destructor Destroy; override;
  end;

type
  TKomutTuru = (ktNormal, ktCommit, ktRollback, ktIsql);
  TKomutDurumu = (kdCalisti, kdAtlandi, kdDurdu, kdHata);

  { Betikteki bir komutun ne oldugu. Metinleri arayuz (dil dosyasi) yazar. }
  TKomutKaydi = record
    Tur: TKomutTuru;
    Durum: TKomutDurumu;
    Komut: string;
    SatirVar: Boolean;
    Etkilenen: Integer;
    Sure: Int64;
    Hata: string;
    Ayrinti: string;
    OncekiSonucKapandi: Boolean;
    { Komut elle acilan islemin icinde calisti (COMMIT/ROLLBACK ise o islemi bitirdi). }
    ElleIslem: Boolean;
  end;

{ Tablonun TUM satirlarini okuyan komut (CSV disa aktarma bunu yeniden calistirir). Filtre doluysa yalniz kosula uyan
  satirlar, SiraAlan doluysa o kolona gore sirali gelir; yani ekranda gordugunuz (filtreli, sirali) tablonun tamami. }
function TabloTumSatirlarSorgusu(const Tablo: string; const Filtre: string = ''; const SiraAlan: string = '';
  Azalan: Boolean = False): string;

{ Kullanicinin yazdigi filtre (ornek: TUTAR > 100) icin " WHERE (...)" parcasi; bos filtre bos doner.
  Basindaki "WHERE" ve sondaki ';' atilir. Kosul parantez icine alinir, boylece OR kullanimi siralamayi bozmaz. }
function FiltreKosulu(const Filtre: string): string;

{ Tablo verisini okuyan komutun yazisi (TabloVerisiSorgusu bunu calistirir; arayuz ayni yaziyi SQL karsiligi olarak gosterir). }
function TabloVerisiSql(const Tablo: string; SatirSayisi: Integer; const SiraAlan: string; Azalan: Boolean;
  const Filtre: string): string;

{ Filtre doluysa yalniz kosula uyan satirlar gelir (sunucuda, WHERE).
  SiraAlan doluysa satirlar sunucuda o kolona gore siralanir (ORDER BY); boylece ilk SatirSayisi satir
  tablonun tamamindan secilir, yalniz yuklenenlerden degil. }
function TabloVerisiSorgusu(Bag: TAcikBaglanti; const Tablo: string; SatirSayisi: Integer;
  Sahip: TComponent; const SiraAlan: string = ''; Azalan: Boolean = False; const Filtre: string = ''): TFDQuery;

{ Filtre kutusundaki oneri listesi: Alan kolonunda Yazi'yi iceren (buyuk kucuk harf fark etmez) birbirinden farkli en cok Adet
  deger, alfabetik. Diger doluysa (baska kolonlarin filtresi) yalniz o satirlardaki degerler gelir. Hata olursa istisna firlar. }
function AlanDegerleri(Bag: TAcikBaglanti; const Tablo, Alan, Yazi, Diger: string; Adet: Integer): TArray<string>;

{ Sorgu sonucu icin ayni oneri: Sql, sonucu ureten SELECT'tir (filtresiz hali); degerler onun sonucundan gelir. }
function SonucAlanDegerleri(Bag: TAcikBaglanti; const Sql, Alan, Yazi, Diger: string; Adet: Integer): TArray<string>;

{ Sorgu sonucuna filtre uygulamak icin SELECT'i turetilmis tablo yapar: SELECT * FROM (sorgu) WHERE (filtre).
  Filtre bossa sorgu aynen (sondaki ';' atilmis) doner. Calismazsa (ayni adli iki kolon, adsiz ifade, WITH gibi) sunucu hata verir. }
function FiltreliSorguSql(const Sql, Filtre: string): string;

{ Filtreye uyan kayit sayisi (SELECT COUNT(*) ... WHERE); filtre bossa tablonun tamami. Hata olursa istisna firlar. }
function KayitSayisi(Bag: TAcikBaglanti; const Tablo, Filtre: string): Int64;
{ KayitSayisi'nin calistirdigi SQL (SELECT COUNT(*) FROM tablo WHERE filtre); alt alanda gosterilir. }
function KayitSayisiSql(const Tablo, Filtre: string): string;

type
  { Ne hesaplanacagi: yalniz sayim / + en kucuk, en buyuk / + toplam, ortalama (sayi kolonlari). }
  TOzetKapsami = (okSade, okAralik, okSayisal);

  TKolonOzeti = record
    Kayit: Int64;
    Dolu: Int64;
    EnKucuk: string;
    EnBuyuk: string;
    Toplam: string;
    Ortalama: string;
  end;

{ Kolon ozetinin SQL'i (SELECT COUNT(*), COUNT(kolon), ... FROM tablo WHERE filtre); alt alanda gosterilir. }
function KolonOzetiSql(const Tablo, Alan: string; Kapsam: TOzetKapsami; const Filtre: string): string;

{ Filtreye uyan satirlarda kolonun ozeti, hesap sunucuda yapilir. Hata olursa istisna firlar. }
function KolonOzeti(Bag: TAcikBaglanti; const Tablo, Alan: string; Kapsam: TOzetKapsami; const Filtre: string): TKolonOzeti;

{ Sorgu sonucu icin kolon ozeti: kaynak tablo yerine SELECT'in kendisi (turetilmis tablo). Islem verilirse
  (sekmenin elle islemi) onun icinde okunur. Filtre, sonuc filtre satirinin kosuludur. }
function SorguOzetiSql(const Sql, Alan: string; Kapsam: TOzetKapsami; const Filtre: string): string;
function SorguOzeti(Bag: TAcikBaglanti; const Sql, Alan: string; Kapsam: TOzetKapsami; const Filtre: string;
  Islem: TFDTransaction = nil): TKolonOzeti;
{ Alanin turune gore neyin hesaplanacagi. }
function OzetKapsami(Alan: TField): TOzetKapsami;
{ "Deger dagilimi" sorgusu: kolondaki her deger kac satirda geciyor, coktan aza. Calistirmaz, yalniz metin uretir. }
function DagilimSql(const Tablo, Alan, Filtre: string): string;
function SorguDagilimSql(const Sql, Alan, Filtre: string): string;
{ Ozetin kullaniciya gosterilen tek satiri; Ad kolonun gorunen adidir. }
function OzetMetni(const Ad: string; Kapsam: TOzetKapsami; const Ozet: TKolonOzeti; Filtreli: Boolean): string;

var
  { Uzun surebilecek komutu calistiran yordam (Durdur dugmeli bekleme, bkz. fBekle); arayuz atar. Atanmamissa
    (testler) komut dogrudan calisir. }
  SorguBekleyici: procedure(const Isi, Durdur: TProc);

{ Yazilan komutu calistirir. Hata olursa istisna firlar, cagiran HataMetniniCevir ile gosterir.
  Islem verilmezse komut kendi isleminde calisir ve hemen onaylanir (otomatik). Islem verilirse (sorgu sekmesinin
  elle acilan islemi) komut onun icinde calisir, onaylanmaz; Commit ya da Rollback'i sekme yapar. }
function SorguCalistir(Bag: TAcikBaglanti; const Sql: string; Islem: TFDTransaction = nil): TSorguSonucu;

{ Sorgu sekmesinin elle islemi: otomatik onaylamaz, kendiliginden baslamaz ve bitmez. Baslatilmamis doner. }
function ElleIslemOlustur(Bag: TAcikBaglanti; Sahip: TComponent): TFDTransaction;

{ Komut tehlikeliyse dil anahtarini ('ONAY_SORGU_...') verir, degilse bos doner. }
function TehlikeliSorguUyarisi(const Sql: string): string;

{ Yaziyi komutlara boler. Ayirici ';' dir; "SET TERM ^ ;" ile degisir (isql gibi), boylece
  prosedur govdesindeki ';' komutu bolmez. Tirnak ve yorum icindeki ayirici bolmez.
  Bos komutlar atilir. Ayirici sonuca dahil edilmez. }
function KomutlaraBol(const Metin: string): TArray<string>;

{ Imlecin bulundugu komut (Ctrl+Enter). Konum, imlecin onundeki karakter sayisi + 1'dir (1 = yazinin basi).
  Imlec iki komut arasindaki bosluktaysa: ayni satirdaysa onceki, sonraki satirdaysa sonraki komut. Komut yoksa ''. }
function KomutKonumda(const Metin: string; Konum: Integer): string;

{ Komut COMMIT, ROLLBACK, isql'e ozgu bir komut (SET SQL DIALECT, CONNECT ...) ya da normal mi? }
function KomutTuruBul(const Komut: string): TKomutTuru;

{ Komutlari sirayla calistirir, ilk hatada durur. Her komut icin Kayitlar'a bir satir eklenir.
  COMMIT ve isql komutlari atlanir, ROLLBACK'te durulur. Islem verilmis ve aciksa (elle islem) COMMIT onu onaylar,
  ROLLBACK geri alir (isql gibi); ondan sonraki komutlar yine otomatik onaylanir. Donen deger son SELECT'in sonucudur
  (SELECT yoksa nil); onu cagiran serbest birakir. DDL komutundan (ALTER, DROP, RECREATE) once
  tutulan SELECT sonucu kapatilir (nesne kullanimda kalmasin) ve kayda yazilir; DML'de tutulur.
  Hata istisna olarak firlamaz, kayda yazilir. }
function BetikCalistir(Bag: TAcikBaglanti; const Komutlar: TArray<string>;
  Kayitlar: TList<TKomutKaydi>; Islem: TFDTransaction = nil): TSorguSonucu;

{ Yazi tek bir komut mu? }
function TekKomutMu(const Sql: string): Boolean;

{ Komutu CALISTIRMADAN, sadece hazirlayarak (prepare) Firebird sorgu planini verir.
  Hata olursa istisna firlar, cagiran HataMetniniCevir ile gosterir. }
function SorguPlaniAl(Bag: TAcikBaglanti; const Sql: string): string;

{ "m." yazilirken m'nin hangi tablo oldugunu bulur: metinde FROM/JOIN sonrasi "tablo [AS] takma_ad"
  kaliplarina bakar. Takma ad bulunamazsa Ad'in kendisi tablo adi sayilir. Tirnaksiz ad buyuk harfe cevrilir. }
function TabloAdiniBul(const Metin, Ad: string): string;

{ Ad cift tirnaga alinir (tirnak icindeki " iki yazilir); tablo/kolon adi SQL metnine konurken kullanilir. }
function TirnakliAd(const Ad: string): string;

implementation

uses
  uDil, uFiltre;

function TirnakliAd(const Ad: string): string;
begin
  Result := '"' + StringReplace(Ad, '"', '""', [rfReplaceAll]) + '"';
end;

function KomutKonumda(const Metin: string; Konum: Integer): string;
var
  Tum, Onceki: TArray<string>;
  Once, Bos: string;
  Sira: Integer;
begin
  Result := '';
  Tum := KomutlaraBol(Metin);
  if Length(Tum) = 0 then
    Exit;
  Once := Copy(Metin, 1, Konum - 1);
  Onceki := KomutlaraBol(Once);
  { Imlecin onundeki yazi da komutlara bolunur: sonuncusu imlecin icinde oldugu (ya da az once bitmis) komuttur. }
  Sira := Length(Onceki) - 1;
  Bos := TrimRight(Once);
  if (Bos <> '') and CharInSet(Bos[Length(Bos)], [';', '^']) and (Pos(#10, Copy(Once, Length(Bos) + 1, MaxInt)) > 0) then
    Sira := Length(Onceki);
  if Sira < 0 then
    Sira := 0;
  if Sira > High(Tum) then
    Sira := High(Tum);
  Result := Tum[Sira];
end;

destructor TSorguSonucu.Destroy;
begin
  Sorgu.Free;
  Islem.Free;
  inherited;
end;

{ Sondaki bosluk ve noktali virgulleri atar (Firebird komutun sonundaki ';' i kabul etmez). }
function SonNoktaliVirgulleriAt(const Sql: string): string;
begin
  Result := Trim(Sql);
  while (Result <> '') and (Result[Length(Result)] = ';') do
    Result := Trim(Copy(Result, 1, Length(Result) - 1));
end;

{ Yorumlari ve tirnak icindeki yazilari bosluga cevirir. Boylece 'DROP' kelimesi
  bir yazinin icinde gecince yanlis uyari cikmaz. }
function YorumlariVeYazilariAt(const Sql: string): string;
var
  i, Boy: Integer;
  Tirnak: Char;
begin
  Result := '';
  Boy := Length(Sql);
  i := 1;
  while i <= Boy do
  begin
    if (Sql[i] = '-') and (i < Boy) and (Sql[i + 1] = '-') then
    begin
      while (i <= Boy) and (Sql[i] <> #10) do
        Inc(i);
    end
    else if (Sql[i] = '/') and (i < Boy) and (Sql[i + 1] = '*') then
    begin
      Inc(i, 2);
      while (i < Boy) and not ((Sql[i] = '*') and (Sql[i + 1] = '/')) do
        Inc(i);
      Inc(i, 2);
      Result := Result + ' ';
    end
    else if (Sql[i] = '''') or (Sql[i] = '"') then
    begin
      Tirnak := Sql[i];
      Inc(i);
      while (i <= Boy) and (Sql[i] <> Tirnak) do
        Inc(i);
      Inc(i);
      Result := Result + ' ';
    end
    else
    begin
      Result := Result + Sql[i];
      Inc(i);
    end;
  end;
end;

function TehlikeliSorguUyarisi(const Sql: string): string;
var
  Yalin: string;
begin
  Result := '';
  Yalin := YorumlariVeYazilariAt(Sql);
  if TRegEx.IsMatch(Yalin, '\bDROP\b', [roIgnoreCase]) then
    Result := 'ONAY_SORGU_DROP'
  else if TRegEx.IsMatch(Yalin, '^\s*(DELETE|UPDATE)\b', [roIgnoreCase]) and
    not TRegEx.IsMatch(Yalin, '^\s*UPDATE\s+OR\b', [roIgnoreCase]) and
    not TRegEx.IsMatch(Yalin, '\bWHERE\b', [roIgnoreCase]) then
    Result := 'ONAY_SORGU_WHERE_YOK';
end;

function KomutlaraBol(const Metin: string): TArray<string>;
var
  Liste: TList<string>;
  Komut: TStringBuilder;
  Ayirici, Bas: string;
  i, Boy, Son: Integer;
  Tirnak: Char;
  KodVar: Boolean;
  SetTerm: TMatch;

  procedure KomutuBitir;
  begin
    if KodVar then
      Liste.Add(Trim(Komut.ToString));
    Komut.Clear;
    KodVar := False;
  end;

begin
  Liste := TList<string>.Create;
  Komut := TStringBuilder.Create;
  try
    Ayirici := ';';
    KodVar := False;
    Boy := Length(Metin);
    i := 1;
    while i <= Boy do
    begin
      if (Metin[i] = '-') and (i < Boy) and (Metin[i + 1] = '-') then
      begin
        while (i <= Boy) and (Metin[i] <> #10) do
        begin
          Komut.Append(Metin[i]);
          Inc(i);
        end;
      end
      else if (Metin[i] = '/') and (i < Boy) and (Metin[i + 1] = '*') then
      begin
        Son := PosEx('*/', Metin, i + 2);
        if Son = 0 then
          Son := Boy
        else
          Inc(Son);
        Komut.Append(Copy(Metin, i, Son - i + 1));
        i := Son + 1;
      end
      else if (Metin[i] = '''') or (Metin[i] = '"') then
      begin
        Tirnak := Metin[i];
        Son := PosEx(Tirnak, Metin, i + 1);
        if Son = 0 then
          Son := Boy;
        Komut.Append(Copy(Metin, i, Son - i + 1));
        KodVar := True;
        i := Son + 1;
      end
      else if Copy(Metin, i, Length(Ayirici)) = Ayirici then
      begin
        KomutuBitir;
        Inc(i, Length(Ayirici));
      end
      else
      begin
        { Komutun basinda "SET TERM yeni eski" varsa ayirici degisir, komut sayilmaz. }
        if not KodVar and CharInSet(Metin[i], ['S', 's']) then
        begin
          SetTerm := TRegEx.Match(Copy(Metin, i, 200), '^SET\s+TERM\s+', [roIgnoreCase]);
          if SetTerm.Success then
          begin
            Bas := '';
            Son := PosEx(Ayirici, Metin, i + SetTerm.Length);
            if Son = 0 then
              Son := Boy + 1;
            Bas := Trim(Copy(Metin, i + SetTerm.Length, Son - i - SetTerm.Length));
            if (Bas <> '') and (Pos(' ', Bas) = 0) then
              Ayirici := Bas;
            i := Son + 1;
            Continue;
          end;
        end;
        if not CharInSet(Metin[i], [' ', #9, #10, #13]) then
          KodVar := True;
        Komut.Append(Metin[i]);
        Inc(i);
      end;
    end;
    KomutuBitir;
    Result := Liste.ToArray;
  finally
    Komut.Free;
    Liste.Free;
  end;
end;

function KomutTuruBul(const Komut: string): TKomutTuru;
const
  ISQL_KOMUTLARI = '^\s*(SET\s+(SQL\s+DIALECT|NAMES|AUTODDL|AUTO|BAIL|BLOB|COUNT|ECHO|HEADING|LIST|' +
    'PLAN|PLANONLY|ROWCOUNT|SQLDA_DISPLAY|STATS|TIME|WARNINGS|WNG|MAXROWS)|CONNECT|SHOW|INPUT|OUTPUT|' +
    'QUIT|EXIT|EDIT|HELP|SHELL|BLOBDUMP|BLOBVIEW)\b';
var
  Yalin: string;
begin
  Yalin := YorumlariVeYazilariAt(Komut);
  if TRegEx.IsMatch(Yalin, '^\s*COMMIT\b', [roIgnoreCase]) then
    Result := ktCommit
  else if TRegEx.IsMatch(Yalin, '^\s*ROLLBACK\b', [roIgnoreCase]) then
    Result := ktRollback
  else if TRegEx.IsMatch(Yalin, ISQL_KOMUTLARI, [roIgnoreCase]) then
    Result := ktIsql
  else
    Result := ktNormal;
end;

function TekKomutMu(const Sql: string): Boolean;
begin
  Result := Length(KomutlaraBol(Sql)) <= 1;
end;

function TirnaksizAd(const Ad: string): string;
begin
  if (Length(Ad) >= 2) and (Ad[1] = '"') then
    Result := StringReplace(Copy(Ad, 2, Length(Ad) - 2), '""', '"', [rfReplaceAll])
  else
    Result := UpperCase(Ad);
end;

function TabloAdiniBul(const Metin, Ad: string): string;
const
  ADKALIBI = '("[^"]+"|[A-Za-z_][A-Za-z0-9_$]*)';
  { Takma ad gibi gorunen ama aslinda sonraki SQL sozcugu olanlar. }
  SOZCUKLER = ',WHERE,JOIN,LEFT,RIGHT,INNER,OUTER,FULL,CROSS,NATURAL,ON,ORDER,GROUP,HAVING,' +
    'UNION,PLAN,ROWS,WITH,FOR,INTO,AS,SELECT,';
var
  Eslesme: TMatch;
  Tablo, Takma: string;
begin
  Result := TirnaksizAd(Ad);
  for Eslesme in TRegEx.Matches(Metin, '\b(?:FROM|JOIN)\s+' + ADKALIBI + '(?:\s+(?:AS\s+)?' + ADKALIBI + ')?',
    [roIgnoreCase]) do
  begin
    Tablo := Eslesme.Groups[1].Value;
    Takma := '';
    if (Eslesme.Groups.Count > 2) and Eslesme.Groups[2].Success then
      Takma := Eslesme.Groups[2].Value;
    if (Takma <> '') and (Pos(',' + UpperCase(Takma) + ',', SOZCUKLER) = 0) and
      (TirnaksizAd(Takma) = TirnaksizAd(Ad)) then
      Exit(TirnaksizAd(Tablo));
  end;
end;

type
  { FireDAC'in Firebird komutundaki korunmus alana (FStmt) ulasmak icin. Baska is yapmaz. }
  TFbKomutErisim = class(TFDPhysIBCommandBase);

function SorguPlaniAl(Bag: TAcikBaglanti; const Sql: string): string;
var
  Islem: TFDTransaction;
  Sorgu: TFDQuery;
  Komut: TFbKomutErisim;
begin
  Islem := TFDTransaction.Create(nil);
  Sorgu := TFDQuery.Create(nil);
  try
    Islem.Connection := Bag.Baglanti;
    Sorgu.Connection := Bag.Baglanti;
    Sorgu.Transaction := Islem;
    Sorgu.ResourceOptions.ParamCreate := False;
    Sorgu.ResourceOptions.MacroCreate := False;
    Sorgu.ResourceOptions.MacroExpand := False;
    Sorgu.ResourceOptions.EscapeExpand := False;
    Sorgu.SQL.Text := SonNoktaliVirgulleriAt(Sql);
    Sorgu.Prepare;
    { CREATE/ALTER/DROP gibi komutlarin plani yoktur (FireDAC bunlari hazirlamadan gonderir). }
    if Sorgu.Command.CommandKind in [skStartTransaction, skCommit, skRollback, skCreate,
      skAlter, skDrop, skSet, skSetSchema, skOther] then
      Exit('');
    Komut := TFbKomutErisim(Sorgu.Command.CommandIntf as TFDPhysIBCommandBase);
    { Firebird 3 ve sonrasi ayrintili plani da verir; 2.5'te yalnizca kisa plan var. }
    Result := '';
    if StrToIntDef(Copy(Bag.Surum, 1, Pos('.', Bag.Surum) - 1), 0) >= 3 then
      Result := Komut.FStmt.sql_explain_plan;
    if Result = '' then
      Result := Komut.FStmt.sql_get_plan;
    Result := Trim(Result);
  finally
    Sorgu.Free;
    Islem.Free;
  end;
end;

function ElleIslemOlustur(Bag: TAcikBaglanti; Sahip: TComponent): TFDTransaction;
begin
  Result := TFDTransaction.Create(Sahip);
  Result.Connection := Bag.Baglanti;
  Result.Options.AutoCommit := False;
  Result.Options.AutoStart := False;
  Result.Options.AutoStop := False;
end;

function SorguCalistir(Bag: TAcikBaglanti; const Sql: string; Islem: TFDTransaction = nil): TSorguSonucu;
var
  Saat: TStopwatch;
  Sorgu: TFDQuery;
begin
  Result := TSorguSonucu.Create;
  try
    Result.Sorgu := TFDQuery.Create(nil);
    Result.Sorgu.Connection := Bag.Baglanti;
    if Islem <> nil then
      { Elle islem: sonuc islemi sahiplenmez (Result.Islem bos kalir), sekme tutar. }
      Result.Sorgu.Transaction := Islem
    else
    begin
      Result.Islem := TFDTransaction.Create(nil);
      Result.Islem.Connection := Bag.Baglanti;
      Result.Islem.Options.AutoCommit := True;
      Result.Sorgu.Transaction := Result.Islem;
    end;
    { Yazilan komut oldugu gibi gitsin: ':ad' parametre, '!ad' makro sayilmasin. }
    Result.Sorgu.ResourceOptions.ParamCreate := False;
    Result.Sorgu.ResourceOptions.MacroCreate := False;
    Result.Sorgu.ResourceOptions.MacroExpand := False;
    Result.Sorgu.ResourceOptions.EscapeExpand := False;
    Result.Sorgu.FetchOptions.Mode := fmOnDemand;
    Result.Sorgu.FetchOptions.RowsetSize := SATIR_PARCASI;
    Result.Sorgu.SQL.Text := SonNoktaliVirgulleriAt(Sql);
    Saat := TStopwatch.StartNew;
    Sorgu := Result.Sorgu;
    if Assigned(SorguBekleyici) then
      SorguBekleyici(
        procedure
        begin
          Sorgu.OpenOrExecute;
        end,
        procedure
        begin
          { TFDQuery.AbortJob degistiren komutlarda istegi sunucuya gondermedi (olculdu); iptal dogrudan
            baglantiya gonderilir (fb_cancel_operation). }
          TIBDatabase(Bag.Baglanti.CliObj).Cancel;
        end)
    else
      Sorgu.OpenOrExecute;
    Result.Sure := Saat.ElapsedMilliseconds;
    Result.SatirVar := Result.Sorgu.Active;
    if Result.SatirVar then
      Result.Etkilenen := 0
    else
      Result.Etkilenen := Result.Sorgu.RowsAffected;
  except
    Result.Free;
    raise;
  end;
end;

{ DDL (nesneyi degistiren/silen) komut mu? Acik bir SELECT sonucu nesneyi kullanimda tuttugu icin
  bu komutlardan once sonuc birakilir (bkz. BetikCalistir). Olcum: Firebird 5.0.4'te DROP takiliyor. }
function KomutDDLMi(const Komut: string): Boolean;
begin
  Result := TRegEx.IsMatch(YorumlariVeYazilariAt(Komut), '^\s*(ALTER|DROP|RECREATE|CREATE\s+OR\s+ALTER)\b',
    [roIgnoreCase]);
end;

function BetikCalistir(Bag: TAcikBaglanti; const Komutlar: TArray<string>;
  Kayitlar: TList<TKomutKaydi>; Islem: TFDTransaction = nil): TSorguSonucu;
var
  Kayit: TKomutKaydi;
  Sonuc: TSorguSonucu;
  Komut: string;
  Acik: TFDTransaction;
begin
  Result := nil;
  for Komut in Komutlar do
  begin
    Kayit := Default(TKomutKaydi);
    Kayit.Komut := Copy(Trim(Komut), 1, 60);
    Kayit.Tur := KomutTuruBul(Komut);
    { Elle islem acik mi? (Betikteki onceki bir COMMIT/ROLLBACK kapatmis olabilir.) }
    Acik := nil;
    if (Islem <> nil) and Islem.Active then
      Acik := Islem;
    case Kayit.Tur of
      ktCommit, ktRollback:
        if Acik = nil then
        begin
          if Kayit.Tur = ktCommit then
            Kayit.Durum := kdAtlandi
          else
            Kayit.Durum := kdDurdu;
        end
        else
          try
            Kayit.ElleIslem := True;
            if Kayit.Tur = ktCommit then
              Acik.Commit
            else
              Acik.Rollback;
            Kayit.Durum := kdCalisti;
          except
            on E: Exception do
            begin
              Kayit.Durum := kdHata;
              Kayit.Hata := HataMetniniCevir(E);
              Kayit.Ayrinti := E.Message;
            end;
          end;
      ktIsql:
        Kayit.Durum := kdAtlandi;
      ktNormal:
        try
          if (Result <> nil) and KomutDDLMi(Komut) then
          begin
            FreeAndNil(Result);
            Kayit.OncekiSonucKapandi := True;
          end;
          Sonuc := SorguCalistir(Bag, Komut, Acik);
          Kayit.Durum := kdCalisti;
          Kayit.ElleIslem := Acik <> nil;
          Kayit.SatirVar := Sonuc.SatirVar;
          Kayit.Etkilenen := Sonuc.Etkilenen;
          Kayit.Sure := Sonuc.Sure;
          if Sonuc.SatirVar then
          begin
            Result.Free;
            Result := Sonuc;
          end
          else
            Sonuc.Free;
        except
          on E: Exception do
          begin
            Kayit.Durum := kdHata;
            Kayit.Hata := HataMetniniCevir(E);
            Kayit.Ayrinti := E.Message;
          end;
        end;
    end;
    Kayitlar.Add(Kayit);
    if Kayit.Durum in [kdDurdu, kdHata] then
      Break;
  end;
end;

function TabloTumSatirlarSorgusu(const Tablo: string; const Filtre: string = ''; const SiraAlan: string = '';
  Azalan: Boolean = False): string;
begin
  Result := 'SELECT * FROM ' + TirnakliAd(Tablo) + FiltreKosulu(Filtre);
  if SiraAlan <> '' then
  begin
    Result := Result + ' ORDER BY ' + TirnakliAd(SiraAlan);
    if Azalan then
      Result := Result + ' DESC';
  end;
end;

function FiltreKosulu(const Filtre: string): string;
var
  Metin: string;
begin
  Metin := Trim(Filtre);
  if SameText(Metin, 'where') then
    Metin := ''
  else if StartsText('where ', Metin) then
    Metin := Trim(Copy(Metin, 7, MaxInt));
  while (Metin <> '') and (Metin[Length(Metin)] = ';') do
    Metin := Trim(Copy(Metin, 1, Length(Metin) - 1));
  if Metin = '' then
    Result := ''
  else
    Result := ' WHERE (' + Metin + sLineBreak + ')';
end;

{ Ortak is: Kaynak, FROM'dan sonra gelen yazidir (tirnakli tablo adi ya da "(sorgu) takma_ad"). }
function KaynaktanAlanDegerleri(Bag: TAcikBaglanti; const Kaynak, Alan, Yazi, Diger: string; Adet: Integer): TArray<string>;
var
  Sorgu: TFDQuery;
  Liste: TList<string>;
  Kolon, Ek: string;
begin
  Kolon := TirnakliAd(Alan);
  Ek := '';
  if Trim(Diger) <> '' then
    Ek := ' AND (' + Diger + sLineBreak + ')';
  Liste := TList<string>.Create;
  Sorgu := TFDQuery.Create(nil);
  try
    Sorgu.Connection := Bag.Baglanti;
    Sorgu.UpdateOptions.ReadOnly := True;
    Sorgu.FetchOptions.Mode := fmAll;
    Sorgu.SQL.Text := 'SELECT FIRST ' + IntToStr(Adet) + ' DISTINCT ' + Kolon + ' FROM ' + Kaynak +
      ' WHERE ' + Kolon + ' IS NOT NULL AND ' + Kolon + ' CONTAINING :YAZI' + Ek + ' ORDER BY ' + Kolon;
    Sorgu.ParamByName('YAZI').AsString := Yazi;
    Sorgu.Open;
    while not Sorgu.Eof do
    begin
      Liste.Add(TrimRight(Sorgu.Fields[0].AsString));
      Sorgu.Next;
    end;
    Result := Liste.ToArray;
  finally
    Sorgu.Free;
    Liste.Free;
  end;
end;

function AlanDegerleri(Bag: TAcikBaglanti; const Tablo, Alan, Yazi, Diger: string; Adet: Integer): TArray<string>;
begin
  Result := KaynaktanAlanDegerleri(Bag, TirnakliAd(Tablo), Alan, Yazi, Diger, Adet);
end;

function FiltreliSorguSql(const Sql, Filtre: string): string;
var
  Govde: string;
begin
  Govde := Trim(Sql);
  while (Govde <> '') and (Govde[Length(Govde)] = ';') do
    Govde := Trim(Copy(Govde, 1, Length(Govde) - 1));
  if Trim(Filtre) = '' then
    Exit(Govde);
  { Sorgunun son satiri "--" yorumuysa kapanis parantezi yorumun icinde kalmasin diye alt satira konur. }
  Result := 'SELECT * FROM (' + sLineBreak + Govde + sLineBreak + ') FILTRELI_SONUC' + FiltreKosulu(Filtre);
end;

function SonucAlanDegerleri(Bag: TAcikBaglanti; const Sql, Alan, Yazi, Diger: string; Adet: Integer): TArray<string>;
begin
  Result := KaynaktanAlanDegerleri(Bag, '(' + sLineBreak + FiltreliSorguSql(Sql, '') + sLineBreak + ') FILTRELI_SONUC', Alan, Yazi, Diger, Adet);
end;

function KayitSayisi(Bag: TAcikBaglanti; const Tablo, Filtre: string): Int64;
var
  Sorgu: TFDQuery;
begin
  Sorgu := TFDQuery.Create(nil);
  try
    Sorgu.Connection := Bag.Baglanti;
    Sorgu.UpdateOptions.ReadOnly := True;
    Sorgu.FetchOptions.Mode := fmAll;
    Sorgu.SQL.Text := KayitSayisiSql(Tablo, Filtre);
    Sorgu.Open;
    Result := Sorgu.Fields[0].AsLargeInt;
  finally
    Sorgu.Free;
  end;
end;

function KayitSayisiSql(const Tablo, Filtre: string): string;
begin
  Result := 'SELECT COUNT(*) FROM ' + TirnakliAd(Tablo) + FiltreKosulu(Filtre);
end;

{ Kaynak: FROM sonrasina yazilacak metin (tirnakli tablo adi ya da parantezli SELECT). }
function OzetSql(const Kaynak, Alan: string; Kapsam: TOzetKapsami; const Filtre: string): string;
var
  Kolon: string;
begin
  Kolon := TirnakliAd(Alan);
  Result := 'SELECT COUNT(*), COUNT(' + Kolon + ')';
  if Kapsam in [okAralik, okSayisal] then
    Result := Result + ', MIN(' + Kolon + '), MAX(' + Kolon + ')';
  if Kapsam = okSayisal then
    Result := Result + ', SUM(' + Kolon + '), AVG(CAST(' + Kolon + ' AS DOUBLE PRECISION))';
  Result := Result + ' FROM ' + Kaynak + FiltreKosulu(Filtre);
end;

function OzetOku(Bag: TAcikBaglanti; const Sql: string; Kapsam: TOzetKapsami; Islem: TFDTransaction): TKolonOzeti;
var
  Sorgu: TFDQuery;
begin
  Result := Default(TKolonOzeti);
  Sorgu := TFDQuery.Create(nil);
  try
    Sorgu.Connection := Bag.Baglanti;
    if Islem <> nil then
      Sorgu.Transaction := Islem;
    Sorgu.UpdateOptions.ReadOnly := True;
    Sorgu.FetchOptions.Mode := fmAll;
    { Yazilan SQL oldugu gibi gider: FireDAC ':' ve '&' karakterlerini kendi isareti saymasin. }
    Sorgu.ResourceOptions.ParamCreate := False;
    Sorgu.ResourceOptions.MacroCreate := False;
    Sorgu.ResourceOptions.ParamExpand := False;
    Sorgu.ResourceOptions.MacroExpand := False;
    Sorgu.SQL.Text := Sql;
    Sorgu.Open;
    Result.Kayit := Sorgu.Fields[0].AsLargeInt;
    Result.Dolu := Sorgu.Fields[1].AsLargeInt;
    if Kapsam in [okAralik, okSayisal] then
    begin
      if not Sorgu.Fields[2].IsNull then
        Result.EnKucuk := TrimRight(Sorgu.Fields[2].AsString);
      if not Sorgu.Fields[3].IsNull then
        Result.EnBuyuk := TrimRight(Sorgu.Fields[3].AsString);
    end;
    if Kapsam = okSayisal then
    begin
      if not Sorgu.Fields[4].IsNull then
        Result.Toplam := Sorgu.Fields[4].AsString;
      if not Sorgu.Fields[5].IsNull then
        Result.Ortalama := FormatFloat('0.####', Sorgu.Fields[5].AsFloat);
    end;
  finally
    Sorgu.Free;
  end;
end;

function DagilimMetni(const Kaynak, Alan, Filtre: string): string;
begin
  Result := 'SELECT ' + TirnakliAd(Alan) + ', COUNT(*) AS "ADET"' + sLineBreak +
    'FROM ' + Kaynak + FiltreKosulu(Filtre) + sLineBreak +
    'GROUP BY ' + TirnakliAd(Alan) + sLineBreak +
    'ORDER BY 2 DESC, 1';
end;

function DagilimSql(const Tablo, Alan, Filtre: string): string;
begin
  Result := DagilimMetni(TirnakliAd(Tablo), Alan, Filtre);
end;

function SorguDagilimSql(const Sql, Alan, Filtre: string): string;
begin
  Result := DagilimMetni('(' + sLineBreak + FiltreliSorguSql(Sql, '') + sLineBreak + ') FILTRELI_SONUC', Alan, Filtre);
end;

function KolonOzetiSql(const Tablo, Alan: string; Kapsam: TOzetKapsami; const Filtre: string): string;
begin
  Result := OzetSql(TirnakliAd(Tablo), Alan, Kapsam, Filtre);
end;

function KolonOzeti(Bag: TAcikBaglanti; const Tablo, Alan: string; Kapsam: TOzetKapsami; const Filtre: string): TKolonOzeti;
begin
  Result := OzetOku(Bag, KolonOzetiSql(Tablo, Alan, Kapsam, Filtre), Kapsam, nil);
end;

function SorguOzetiSql(const Sql, Alan: string; Kapsam: TOzetKapsami; const Filtre: string): string;
begin
  { FiltreliSorguSql bos filtreyle yalniz sondaki ';' isaretini atar. }
  Result := OzetSql('(' + sLineBreak + FiltreliSorguSql(Sql, '') + sLineBreak + ') FILTRELI_SONUC', Alan, Kapsam, Filtre);
end;

function SorguOzeti(Bag: TAcikBaglanti; const Sql, Alan: string; Kapsam: TOzetKapsami; const Filtre: string;
  Islem: TFDTransaction): TKolonOzeti;
begin
  Result := OzetOku(Bag, SorguOzetiSql(Sql, Alan, Kapsam, Filtre), Kapsam, Islem);
end;

function OzetKapsami(Alan: TField): TOzetKapsami;
begin
  if SayisalAlanMi(Alan) then
    Result := okSayisal
  else if SiralanabilirMi(Alan) or MetinAlaniMi(Alan) then
    Result := okAralik
  else
    Result := okSade;
end;

function OzetMetni(const Ad: string; Kapsam: TOzetKapsami; const Ozet: TKolonOzeti; Filtreli: Boolean): string;
begin
  Result := Ad + ': ' + TF('OZET_SATIR', [Ozet.Kayit, Ozet.Dolu, Ozet.Kayit - Ozet.Dolu]);
  if Kapsam in [okAralik, okSayisal] then
    Result := Result + ' ' + TF('OZET_ARALIK', [Ozet.EnKucuk, Ozet.EnBuyuk]);
  if Kapsam = okSayisal then
    Result := Result + ' ' + TF('OZET_SAYISAL', [Ozet.Toplam, Ozet.Ortalama]);
  if Filtreli then
    Result := Result + ' (' + T('LBL_FILTRELI') + ')';
end;

function TabloVerisiSql(const Tablo: string; SatirSayisi: Integer; const SiraAlan: string; Azalan: Boolean;
  const Filtre: string): string;
begin
  Result := 'SELECT FIRST ' + IntToStr(SatirSayisi) + ' * FROM ' + TirnakliAd(Tablo) + FiltreKosulu(Filtre);
  if SiraAlan <> '' then
  begin
    Result := Result + ' ORDER BY ' + TirnakliAd(SiraAlan);
    if Azalan then
      Result := Result + ' DESC';
  end;
end;

{ Sorgu, Sahip ile birlikte yok olur. Sorgu salt okunurdur. }
function TabloVerisiSorgusu(Bag: TAcikBaglanti; const Tablo: string; SatirSayisi: Integer;
  Sahip: TComponent; const SiraAlan: string = ''; Azalan: Boolean = False; const Filtre: string = ''): TFDQuery;
begin
  Result := TFDQuery.Create(Sahip);
  try
    Result.Connection := Bag.Baglanti;
    Result.UpdateOptions.ReadOnly := True;
    { En fazla 100 satir hepsi birden cekilir. Boylece okuma isleminin sunucuda
      acik kalmasi onlenir (sorgu sekmesi parca parca ceker, bkz. SorguCalistir). }
    Result.FetchOptions.Mode := fmAll;
    Result.SQL.Text := TabloVerisiSql(Tablo, SatirSayisi, SiraAlan, Azalan, Filtre);
    Result.Open;
  except
    Result.Free;
    raise;
  end;
end;

end.

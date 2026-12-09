program IliskiTest;

{ Iliskili kayitlara git testi (uIliski, uMetadata.KisitaBagliYabanciKolonlar, uSorgu.KayitSayisi) ve kolon ozeti (uSorgu.KolonOzeti).
  Gercek veriye dokunulmaz: kendi gecici veritabanini kurar (musteri, siparis, kalem, ...), dosya silinmez.
  Ortam degiskenleri: FBTEST_SUNUCU (bos = yerel), FBTEST_PORT, FBTEST_KLASOR, FBTEST_KULLANICI, FBTEST_SIFRE,
  FBTEST_CIKTI. Cikis kodu: hata sayisi (0 = hepsi gecti). }

{$APPTYPE CONSOLE}

uses
  System.SysUtils, System.Classes, System.IOUtils, Data.DB,
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Error, FireDAC.Comp.Client, FireDAC.Phys.FB,
  FireDAC.ConsoleUI.Wait,
  uDil, uBaglanti, uSorgu, uMetadata, uIliski, uDDL, uAra, uCokluSorgu, uKapatilan;

var
  Cikti: TStringList;
  Hatalar: Integer;
  Bag: TAcikBaglanti;

function Ortam(const Ad, Varsayilan: string): string;
begin
  Result := GetEnvironmentVariable(Ad);
  if Result = '' then
    Result := Varsayilan;
end;

procedure Kontrol(const Ad: string; Sonuc: Boolean);
begin
  if Sonuc then
    Cikti.Add('OK    ' + Ad)
  else
  begin
    Cikti.Add('HATA  ' + Ad);
    Inc(Hatalar);
  end;
end;

procedure Calistir(const Sql: string);
begin
  SorguCalistir(Bag, Sql).Free;
end;

{ Tablonun belirtilen satirini (ID kolonu = Id) acik veri seti olarak verir. }
function Satir(const Tablo, Kolon: string; Deger: Integer): TFDQuery;
begin
  Result := TabloVerisiSorgusu(Bag, Tablo, 100, nil, '', False, TirnakliAd(Kolon) + ' = ' + IntToStr(Deger));
end;

procedure Kur;
begin
  Calistir('CREATE TABLE MUSTERI (ID INTEGER NOT NULL PRIMARY KEY, AD VARCHAR(30))');
  Calistir('CREATE TABLE SIPARIS (ID INTEGER NOT NULL PRIMARY KEY, MUSTERI_ID INTEGER, ' +
    'CONSTRAINT FK_SIPARIS_MUSTERI FOREIGN KEY (MUSTERI_ID) REFERENCES MUSTERI (ID))');
  Calistir('CREATE TABLE KALEM (SIPARIS_ID INTEGER NOT NULL, SATIR_NO INTEGER NOT NULL, ' +
    'PRIMARY KEY (SIPARIS_ID, SATIR_NO), FOREIGN KEY (SIPARIS_ID) REFERENCES SIPARIS (ID))');
  Calistir('CREATE TABLE KALEM_NOT (ID INTEGER NOT NULL PRIMARY KEY, SIPARIS_ID INTEGER, SATIR_NO INTEGER, ' +
    'FOREIGN KEY (SIPARIS_ID, SATIR_NO) REFERENCES KALEM (SIPARIS_ID, SATIR_NO))');
  Calistir('CREATE TABLE KOD (K VARCHAR(10) NOT NULL PRIMARY KEY)');
  Calistir('CREATE TABLE URUN (ID INTEGER NOT NULL PRIMARY KEY, KOD VARCHAR(10), ' +
    'FOREIGN KEY (KOD) REFERENCES KOD (K))');
  Calistir('INSERT INTO MUSTERI VALUES (1, ''Ali'')');
  Calistir('INSERT INTO MUSTERI VALUES (2, ''Veli'')');
  Calistir('INSERT INTO MUSTERI VALUES (3, ''Kimse'')');
  Calistir('INSERT INTO SIPARIS VALUES (10, 1)');
  Calistir('INSERT INTO SIPARIS VALUES (11, 1)');
  Calistir('INSERT INTO SIPARIS VALUES (12, NULL)');
  Calistir('INSERT INTO KALEM VALUES (10, 1)');
  Calistir('INSERT INTO KALEM VALUES (10, 2)');
  Calistir('INSERT INTO KALEM_NOT VALUES (1, 10, 2)');
  Calistir('INSERT INTO KOD VALUES (''O''''K'')');
  Calistir('INSERT INTO URUN VALUES (1, ''O''''K'')');
  { Arama testi icin view, exception, prosedur ve trigger }
  Calistir('CREATE VIEW V_SIPARIS_OZET AS SELECT MUSTERI_ID, COUNT(*) AS ADET FROM SIPARIS GROUP BY MUSTERI_ID');
  Calistir('CREATE EXCEPTION E_MUSTERI_YOK ''Musteri yok''');
  Calistir('CREATE PROCEDURE P_MUSTERI_SIL AS BEGIN DELETE FROM MUSTERI WHERE ID = 999; END');
  Calistir('CREATE TRIGGER TR_SIPARIS_BI FOR SIPARIS ACTIVE BEFORE INSERT POSITION 0 AS BEGIN IF (NEW.ID IS NULL) THEN NEW.ID = 1; END');
end;

{ Sonucta bu tur, ad ve yerde bir kayit var mi (Ayrinti bos degilse onu da icermeli). }
function Var_(const Liste: TArray<TAramaSonucu>; Tur: TNesneTuru; const Ad: string; Yer: TAramaYeri; const Ayrinti: string = ''): Boolean;
var
  S: TAramaSonucu;
begin
  Result := False;
  for S in Liste do
    if (S.Tur = Tur) and SameText(S.Ad, Ad) and (S.Yer = Yer) and ((Ayrinti = '') or (Pos(UpperCase(Ayrinti), UpperCase(S.Ayrinti)) > 0)) then
      Exit(True);
end;


{ Tablo icin ornek SELECT / INSERT / UPDATE / DELETE (7p). Uretilen komutlar gercekten calisir; UPDATE ve DELETE
  doldurulmadan hicbir satira dokunmaz. }
procedure ScriptDene;
var
  S: string;
  Komutlar: TArray<string>;
  Sonuc: TSorguSonucu;
  Once, Sonra: Int64;
begin
  Calistir('CREATE TABLE T_HESAPLI (A INTEGER NOT NULL PRIMARY KEY, B INTEGER, C COMPUTED BY (A + B))');
  Calistir('CREATE TABLE T_ANAHTARSIZ (X INTEGER, Y VARCHAR(10))');
  Calistir('INSERT INTO T_HESAPLI (A, B) VALUES (1, 2)');
  Calistir('INSERT INTO T_ANAHTARSIZ VALUES (1, ''a'')');

  S := TabloKomutScripti(Bag, 'MUSTERI', tkSelect);
  Cikti.Add('--- SELECT ---' + sLineBreak + S);
  Kontrol('Script SELECT: tum kolonlar ve FROM', (Pos('    ID,', S) > 0) and (Pos('    AD' + sLineBreak, S) > 0) and (Pos('FROM MUSTERI;', S) > 0));
  S := TabloKomutScripti(Bag, 'MUSTERI', tkInsert);
  Cikti.Add('--- INSERT ---' + sLineBreak + S);
  Kontrol('Script INSERT: kolon listesi ve NULL degerler', (Pos('INSERT INTO MUSTERI (', S) > 0) and (Pos('NULL, -- ID (NOT NULL)', S) > 0) and
    (Pos('NULL -- AD', S) > 0));
  S := TabloKomutScripti(Bag, 'MUSTERI', tkUpdate);
  Cikti.Add('--- UPDATE ---' + sLineBreak + S);
  Kontrol('Script UPDATE: SET yalniz anahtar olmayan kolon, WHERE anahtardan', (Pos('UPDATE MUSTERI SET', S) > 0) and
    (Pos('    AD = NULL', S) > 0) and (Pos('ID = NULL' + sLineBreak, S) = 0) and (Pos('WHERE ID = NULL', S) > 0));
  S := TabloKomutScripti(Bag, 'KALEM', tkDelete);
  Cikti.Add('--- DELETE (birlesik anahtar) ---' + sLineBreak + S);
  Kontrol('Script DELETE: birlesik anahtarda iki kosul AND ile', (Pos('DELETE FROM KALEM', S) > 0) and
    (Pos('WHERE SIPARIS_ID = NULL', S) > 0) and (Pos('AND SATIR_NO = NULL', S) > 0));
  S := TabloKomutScripti(Bag, 'T_HESAPLI', tkInsert);
  Kontrol('Script INSERT: hesaplanan kolon girmez', (Pos(' C,', S) = 0) and (Pos('-- C', S) = 0) and (Pos('-- B', S) > 0));
  S := TabloKomutScripti(Bag, 'T_HESAPLI', tkSelect);
  Kontrol('Script SELECT: hesaplanan kolon da okunur', Pos('    C' + sLineBreak, S) > 0);
  S := TabloKomutScripti(Bag, 'T_ANAHTARSIZ', tkDelete);
  Cikti.Add('--- DELETE (anahtarsiz) ---' + sLineBreak + S);
  Kontrol('Script DELETE: anahtar yoksa WHERE 1 = 0', Pos('WHERE 1 = 0', S) > 0);
  S := TabloKomutScripti(Bag, 'T_ANAHTARSIZ', tkUpdate);
  Kontrol('Script UPDATE: anahtar yoksa tum kolonlar SET, WHERE 1 = 0', (Pos('    X = NULL,', S) > 0) and (Pos('    Y = NULL' + sLineBreak, S) > 0) and
    (Pos('WHERE 1 = 0', S) > 0));

  { Uretilen komutlar editorle ayni yoldan (KomutlaraBol) calisir ve hicbir satira dokunmaz. }
  Once := KayitSayisi(Bag, 'T_HESAPLI', '');
  for S in [TabloKomutScripti(Bag, 'T_HESAPLI', tkSelect), TabloKomutScripti(Bag, 'T_HESAPLI', tkUpdate),
    TabloKomutScripti(Bag, 'T_HESAPLI', tkDelete), TabloKomutScripti(Bag, 'T_ANAHTARSIZ', tkUpdate),
    TabloKomutScripti(Bag, 'T_ANAHTARSIZ', tkDelete)] do
  begin
    Komutlar := KomutlaraBol(S);
    Sonuc := SorguCalistir(Bag, Komutlar[0]);
    Sonuc.Free;
  end;
  Sonra := KayitSayisi(Bag, 'T_HESAPLI', '');
  Kontrol('Script: SELECT/UPDATE/DELETE komutlari gecerli SQL ve doldurulmadan satira dokunmaz',
    (Once = 1) and (Sonra = 1) and (KayitSayisi(Bag, 'T_ANAHTARSIZ', '') = 1));
end;

{ Prosedur cagri komutu (sag tik > Calistirma komutu) ve kayit sayisi SQL'i. }
procedure CagriDene;
var
  S: string;
  Komutlar: TArray<string>;
  Sonuc: TSorguSonucu;
begin
  Calistir('CREATE PROCEDURE P_SEC (A INTEGER, B VARCHAR(10)) RETURNS (C INTEGER) AS BEGIN C = 1; SUSPEND; END');
  Calistir('CREATE PROCEDURE P_CAL (A INTEGER) AS BEGIN END');
  Calistir('CREATE PROCEDURE P_BOS AS BEGIN END');

  S := ProsedurCagriScripti(Bag, 'P_SEC');
  Cikti.Add('--- P_SEC ---' + sLineBreak + S);
  Kontrol('Cagri: satir donduren prosedur SELECT * FROM, iki NULL, ad ve tip', (Pos('SELECT * FROM P_SEC(', S) > 0) and
    (Pos('NULL, -- A INTEGER', S) > 0) and (Pos('NULL -- B VARCHAR(10)', S) > 0) and (Pos(');', S) > 0));
  S := ProsedurCagriScripti(Bag, 'P_CAL');
  Cikti.Add('--- P_CAL ---' + sLineBreak + S);
  Kontrol('Cagri: digerinde EXECUTE PROCEDURE', (Pos('EXECUTE PROCEDURE P_CAL(', S) > 0) and (Pos('NULL -- A INTEGER', S) > 0));
  S := ProsedurCagriScripti(Bag, 'P_BOS');
  Kontrol('Cagri: parametresiz prosedurde parantez yok', S = 'EXECUTE PROCEDURE P_BOS;' + sLineBreak);

  { Uretilen komutlar oldugu gibi (NULL ile) gecerli SQL. }
  for S in [ProsedurCagriScripti(Bag, 'P_SEC'), ProsedurCagriScripti(Bag, 'P_CAL'), ProsedurCagriScripti(Bag, 'P_BOS')] do
  begin
    Komutlar := KomutlaraBol(S);
    Sonuc := SorguCalistir(Bag, Komutlar[0]);
    Sonuc.Free;
  end;
  Kontrol('Cagri: uc komut da hatasiz calisti', True);

  try
    ProsedurCagriScripti(Bag, 'YOK_BOYLE');
    Kontrol('Cagri: olmayan prosedurde hata', False);
  except
    on E: EMetadataHatasi do
      Kontrol('Cagri: olmayan prosedurde hata', True);
  end;

  { View'a cift tik: SELECT FIRST 100, ad gerekiyorsa tirnakli, gecerli SQL. }
  Calistir('CREATE VIEW V_MUSTERI AS SELECT ID, AD FROM MUSTERI');
  Calistir('CREATE VIEW "kucuk_view" AS SELECT ID FROM MUSTERI');
  Kontrol('View SQL: FIRST 100', ViewVeriSql(Bag, 'V_MUSTERI') = 'SELECT FIRST 100 * FROM V_MUSTERI;');
  Kontrol('View SQL: kucuk harfli ad tirnakli', ViewVeriSql(Bag, 'kucuk_view') = 'SELECT FIRST 100 * FROM "kucuk_view";');
  Sonuc := SorguCalistir(Bag, KomutlaraBol(ViewVeriSql(Bag, 'V_MUSTERI'))[0]);
  Sonuc.Free;
  Sonuc := SorguCalistir(Bag, KomutlaraBol(ViewVeriSql(Bag, 'kucuk_view'))[0]);
  Sonuc.Free;
  Kontrol('View SQL: iki komut da calisti', True);

  S := KayitSayisiSql('MUSTERI', 'ID > 0');
  Cikti.Add('Kayit say SQL: ' + S);
  Kontrol('Kayit say SQL: COUNT ve filtre', (Pos('SELECT COUNT(*) FROM ', S) = 1) and (Pos('MUSTERI', S) > 0) and
    (Pos('ID > 0', S) > 0));
  Kontrol('Kayit say: filtreli sayi dogru', KayitSayisi(Bag, 'MUSTERI', 'ID > 0') = KayitSayisi(Bag, 'MUSTERI', ''));
  Kontrol('Kayit say SQL filtresiz WHERE yok', Pos('WHERE', KayitSayisiSql('MUSTERI', '')) = 0);
end;

{ Veritabaninda arama (7l): ad, kolon ve kaynak metni. }
procedure AraDene;
var
  S: TArray<TAramaSonucu>;
  Kesildi: Boolean;
  K: TAramaSonucu;
  KaynakVar: Boolean;
begin
  S := MetadataAra(Bag, 'musteri', False, Kesildi);
  Kontrol('Ara ad: tablo MUSTERI bulunur', Var_(S, ntTablo, 'MUSTERI', ayAd));
  Kontrol('Ara ad: exception bulunur', Var_(S, ntIstisna, 'E_MUSTERI_YOK', ayAd));
  Kontrol('Ara ad: prosedur bulunur', Var_(S, ntProsedur, 'P_MUSTERI_SIL', ayAd));
  Kontrol('Ara kolon: SIPARIS.MUSTERI_ID tablo kolonu', Var_(S, ntTablo, 'SIPARIS', ayKolon, 'MUSTERI_ID'));
  Kontrol('Ara kolon: view kolonu view olarak gelir', Var_(S, ntView, 'V_SIPARIS_OZET', ayKolon, 'MUSTERI_ID'));
  KaynakVar := False;
  for K in S do
    if K.Yer = ayKaynak then
      KaynakVar := True;
  Kontrol('Ara: kaynak aramasi kapaliyken kaynak sonucu yok', not KaynakVar);
  Kontrol('Ara: kesilmedi', not Kesildi);

  S := MetadataAra(Bag, 'MuSteRi', False, Kesildi);
  Kontrol('Ara: buyuk kucuk harf fark etmez', Var_(S, ntTablo, 'MUSTERI', ayAd));

  S := MetadataAra(Bag, 'm', False, Kesildi);
  Kontrol('Ara: cok kisa yazi aranmaz', Length(S) = 0);

  S := MetadataAra(Bag, 'musteri', True, Kesildi);
  Kontrol('Ara kaynak: prosedur govdesi (DELETE FROM MUSTERI satiri)', Var_(S, ntProsedur, 'P_MUSTERI_SIL', ayKaynak, 'DELETE FROM MUSTERI'));
  Kontrol('Ara kaynak: view kaynagi', Var_(S, ntView, 'V_SIPARIS_OZET', ayKaynak, 'MUSTERI_ID'));
  S := MetadataAra(Bag, 'new.id', True, Kesildi);
  Kontrol('Ara kaynak: trigger govdesi', Var_(S, ntTetikleyici, 'TR_SIPARIS_BI', ayKaynak, 'NEW.ID'));

  S := MetadataAra(Bag, 'siparis_bi', False, Kesildi);
  Kontrol('Ara ad: trigger adi bulunur', Var_(S, ntTetikleyici, 'TR_SIPARIS_BI', ayAd));

  S := MetadataAra(Bag, 'zzzyok', True, Kesildi);
  Kontrol('Ara: olmayan yazi bos doner', Length(S) = 0);
  S := MetadataAra(Bag, 'rdb$', True, Kesildi);
  Kontrol('Ara: sistem nesneleri aranmaz', Length(S) = 0);
end;

procedure Dene;
var
  V: TFDQuery;
  Kayit: TIliskiliKayit;
  Liste: TArray<TIliskiliKayit>;
  Kisitlar: TArray<TKisitBilgisi>;
  Gelen: TArray<TYabanciKolonlar>;
  Kisit: TKisitBilgisi;
  Birincil: string;
begin
  { Giden: yabanci anahtar hucresinden ana kayda }
  V := Satir('SIPARIS', 'ID', 10);
  Kisitlar := KisitlariOku(Bag, 'SIPARIS');
  Kontrol('Giden: FK kolonunda bagli kayit bulunur', BagliKayitBul(Kisitlar, 'MUSTERI_ID', V, Kayit));
  Kontrol('Giden: hedef tablo MUSTERI', Kayit.Tablo = 'MUSTERI');
  Kontrol('Giden: kosul "ID" = 1', Kayit.Filtre = '"ID" = 1');
  Kontrol('Giden: kolon adi buyuk kucuk fark etmez', BagliKayitBul(Kisitlar, 'musteri_id', V, Kayit));
  Kontrol('Giden: FK olmayan kolonda yok', not BagliKayitBul(Kisitlar, 'ID', V, Kayit));
  Kontrol('Giden: bagli kayit gercekten acilir (1 kayit)', KayitSayisi(Bag, 'MUSTERI', '"ID" = 1') = 1);
  V.Free;

  V := Satir('SIPARIS', 'ID', 12);
  Kontrol('Giden: FK degeri NULL ise yok', not BagliKayitBul(Kisitlar, 'MUSTERI_ID', V, Kayit));
  V.Free;

  { Birlesik anahtar }
  V := Satir('KALEM_NOT', 'ID', 1);
  Kisitlar := KisitlariOku(Bag, 'KALEM_NOT');
  Kontrol('Giden birlesik: bulunur', BagliKayitBul(Kisitlar, 'SATIR_NO', V, Kayit));
  Kontrol('Giden birlesik: tablo KALEM', Kayit.Tablo = 'KALEM');
  Kontrol('Giden birlesik: iki kosul VE ile', Kayit.Filtre = '"SIPARIS_ID" = 10 AND "SATIR_NO" = 2');
  Kontrol('Giden birlesik: tek kayit', KayitSayisi(Bag, Kayit.Tablo, Kayit.Filtre) = 1);
  V.Free;

  { Tirnakli yazi degeri }
  V := TabloVerisiSorgusu(Bag, 'URUN', 100, nil, '', False, '"ID" = 1');
  Kisitlar := KisitlariOku(Bag, 'URUN');
  Kontrol('Giden yazi: bulunur', BagliKayitBul(Kisitlar, 'KOD', V, Kayit));
  Kontrol('Giden yazi: tirnak ikilenir', Kayit.Filtre = '"K" = ''O''''K''');
  Kontrol('Giden yazi: kayit sayisi 1', KayitSayisi(Bag, 'KOD', Kayit.Filtre) = 1);
  V.Free;

  { Gelen: bu kaydi kullananlar }
  V := Satir('MUSTERI', 'ID', 1);
  Kisitlar := KisitlariOku(Bag, 'MUSTERI');
  Liste := KullananKayitlariBul(Bag, Kisitlar, V);
  Kontrol('Gelen: musteri 1 icin tek tablo (SIPARIS)', (Length(Liste) = 1) and (Liste[0].Tablo = 'SIPARIS'));
  Kontrol('Gelen: SIPARIS 2 kayit', (Length(Liste) = 1) and (Liste[0].Adet = 2));
  Kontrol('Gelen: kosul "MUSTERI_ID" = 1', (Length(Liste) = 1) and (Liste[0].Filtre = '"MUSTERI_ID" = 1'));
  V.Free;

  V := Satir('MUSTERI', 'ID', 3);
  Liste := KullananKayitlariBul(Bag, Kisitlar, V);
  Kontrol('Gelen: kullanilmayan musteri icin bos liste', Length(Liste) = 0);
  V.Free;

  V := Satir('SIPARIS', 'ID', 10);
  Kisitlar := KisitlariOku(Bag, 'SIPARIS');
  Liste := KullananKayitlariBul(Bag, Kisitlar, V);
  Kontrol('Gelen: siparis 10 kalemlerde 2 kayit', (Length(Liste) = 1) and (Liste[0].Tablo = 'KALEM') and (Liste[0].Adet = 2));
  V.Free;

  { Gelen birlesik anahtar: KALEM (10,2) KALEM_NOT'ta }
  V := TabloVerisiSorgusu(Bag, 'KALEM', 100, nil, '', False, '"SIPARIS_ID" = 10 AND "SATIR_NO" = 2');
  Kisitlar := KisitlariOku(Bag, 'KALEM');
  Liste := KullananKayitlariBul(Bag, Kisitlar, V);
  Kontrol('Gelen birlesik: KALEM_NOT 1 kayit', (Length(Liste) = 1) and (Liste[0].Tablo = 'KALEM_NOT') and (Liste[0].Adet = 1));
  Kontrol('Gelen birlesik: kolon adlari gosterimde', (Length(Liste) = 1) and (Liste[0].Kolonlar = 'SIPARIS_ID, SATIR_NO'));
  V.Free;
  V := TabloVerisiSorgusu(Bag, 'KALEM', 100, nil, '', False, '"SIPARIS_ID" = 10 AND "SATIR_NO" = 1');
  Liste := KullananKayitlariBul(Bag, Kisitlar, V);
  Kontrol('Gelen birlesik: baska kalem kullanilmiyor', Length(Liste) = 0);
  V.Free;

  { Metadata: kisita bagli yabanci kolonlar }
  Birincil := '';
  for Kisit in KisitlariOku(Bag, 'MUSTERI') do
    if Kisit.Tur = ktBirincil then
      Birincil := Kisit.GercekAd;
  Gelen := KisitaBagliYabanciKolonlar(Bag, Birincil);
  Kontrol('Metadata: MUSTERI anahtarini SIPARIS.MUSTERI_ID kullanir',
    (Length(Gelen) = 1) and (Gelen[0].Tablo = 'SIPARIS') and (Length(Gelen[0].Kolonlar) = 1) and (Gelen[0].Kolonlar[0] = 'MUSTERI_ID'));
  Kontrol('KayitSayisi: filtresiz tum tablo', KayitSayisi(Bag, 'SIPARIS', '') = 3);
  Kontrol('KayitSayisi: filtreli', KayitSayisi(Bag, 'SIPARIS', '"MUSTERI_ID" = 1') = 2);
end;

{ Kolon ozeti (7k): sayi, yazi ve bos degerli kolonlar, filtreli ve filtresiz. }
procedure OzetDene;
var
  O: TKolonOzeti;
begin
  { SIPARIS: ID 10, 11, 12; MUSTERI_ID 1, 1, NULL }
  O := KolonOzeti(Bag, 'SIPARIS', 'ID', okSayisal, '');
  Kontrol('Ozet sayi: 3 kayit, 3 dolu', (O.Kayit = 3) and (O.Dolu = 3));
  Kontrol('Ozet sayi: toplam 33', O.Toplam = '33');
  Kontrol('Ozet sayi: ortalama 11', O.Ortalama = '11');
  Kontrol('Ozet sayi: en kucuk 10, en buyuk 12', (O.EnKucuk = '10') and (O.EnBuyuk = '12'));
  O := KolonOzeti(Bag, 'SIPARIS', 'MUSTERI_ID', okSayisal, '');
  Kontrol('Ozet bos deger: 3 kayit, 2 dolu', (O.Kayit = 3) and (O.Dolu = 2));
  Kontrol('Ozet bos deger: toplam 2, ortalama 1', (O.Toplam = '2') and (O.Ortalama = '1'));
  O := KolonOzeti(Bag, 'SIPARIS', 'ID', okSayisal, '"ID" > 10');
  Kontrol('Ozet filtreli: 2 kayit, toplam 23, ortalama 11,5',
    (O.Kayit = 2) and (O.Toplam = '23') and (O.Ortalama = FormatFloat('0.####', 11.5)));
  O := KolonOzeti(Bag, 'SIPARIS', 'ID', okSayisal, '"ID" > 1000');
  Kontrol('Ozet filtre hic kayit getirmez: 0 kayit, toplam bos', (O.Kayit = 0) and (O.Toplam = '') and (O.EnKucuk = ''));
  O := KolonOzeti(Bag, 'MUSTERI', 'AD', okAralik, '');
  Kontrol('Ozet yazi: en kucuk Ali, en buyuk Veli', (O.EnKucuk = 'Ali') and (O.EnBuyuk = 'Veli') and (O.Toplam = ''));
  O := KolonOzeti(Bag, 'MUSTERI', 'AD', okSade, '');
  Kontrol('Ozet sade: yalniz sayim', (O.Kayit = 3) and (O.Dolu = 3) and (O.EnKucuk = ''));
  Kontrol('Ozet SQL: filtre WHERE olarak girer',
    Pos('WHERE ("ID" > 10', KolonOzetiSql('SIPARIS', 'ID', okSayisal, '"ID" > 10')) > 0);
  Kontrol('Ozet SQL: sade ozette SUM yok', Pos('SUM(', KolonOzetiSql('SIPARIS', 'ID', okSade, '')) = 0);
end;

{ Deger dagilimi SQL'i gercek sunucuda ve kapatilan sekme listesi. }
procedure DagilimDene;
var
  Sonuc: TSorguSonucu;
  Sekme: TKapatilanSekme;
  i: Integer;
begin
  Sonuc := SorguCalistir(Bag, DagilimSql('SIPARIS', 'MUSTERI_ID', ''));
  try
    Kontrol('Dagilim: ADET kolonu var, en cok gecen once', (Sonuc.Sorgu.FindField('ADET') <> nil) and
      (Sonuc.Sorgu.FieldByName('ADET').AsInteger >= 1));
  finally
    Sonuc.Free;
  end;
  Sonuc := SorguCalistir(Bag, DagilimSql('SIPARIS', 'ID', '"ID" > 10'));
  try
    Sonuc.Sorgu.FetchAll;
    Kontrol('Dagilim filtreli: 2 farkli deger', Sonuc.Sorgu.RecordCount = 2);
  finally
    Sonuc.Free;
  end;
  Sonuc := SorguCalistir(Bag, SorguDagilimSql('SELECT ID, 1 AS BIR FROM SIPARIS; ', 'BIR', ''));
  try
    Kontrol('Sorgu dagilimi: tek deger, 3 kez', Sonuc.Sorgu.FieldByName('ADET').AsInteger = 3);
  finally
    Sonuc.Free;
  end;

  Kontrol('Kapatilan: baslangicta bos', not KapatilanSonuncu(Sekme) and (KapatilanSayisi = 0));
  KapatilaniSakla('a', '   ', '');
  Kontrol('Kapatilan: bos yazi saklanmaz', KapatilanSayisi = 0);
  for i := 1 to KAPATILAN_EN_COK + 2 do
    KapatilaniSakla('a', 'SELECT ' + IntToStr(i), '');
  Kontrol('Kapatilan: en cok 10 sekme', KapatilanSayisi = KAPATILAN_EN_COK);
  Kontrol('Kapatilan: son kapatilan once', KapatilanSonuncu(Sekme) and (Sekme.Metin = 'SELECT 12'));
  KapatilanSonuncuyuCikar;
  Kontrol('Kapatilan: cikarinca bir oncekine gecer', KapatilanSonuncu(Sekme) and (Sekme.Metin = 'SELECT 11'));
end;

{ Sorgu sonucunda kolon ozeti: kaynak SELECT'in kendisi (turetilmis tablo). }
procedure SorguOzetiDene;
const
  SECIM = 'SELECT S.ID AS NUMARA, M.AD FROM SIPARIS S LEFT JOIN MUSTERI M ON M.ID = S.MUSTERI_ID ORDER BY 1;';
var
  O: TKolonOzeti;
  Islem: TFDTransaction;
  Sonuc: TSorguSonucu;
begin
  O := SorguOzeti(Bag, SECIM, 'NUMARA', okSayisal, '');
  Kontrol('Sorgu ozeti sayi: 3 kayit, toplam 33', (O.Kayit = 3) and (O.Dolu = 3) and (O.Toplam = '33'));
  O := SorguOzeti(Bag, SECIM, 'AD', okAralik, '');
  Kontrol('Sorgu ozeti bos deger: 3 kayit, 2 dolu', (O.Kayit = 3) and (O.Dolu = 2) and (O.EnKucuk <> ''));
  O := SorguOzeti(Bag, SECIM, 'NUMARA', okSayisal, '"NUMARA" > 10');
  Kontrol('Sorgu ozeti filtreli: 2 kayit, toplam 23', (O.Kayit = 2) and (O.Toplam = '23'));
  O := SorguOzeti(Bag, 'SELECT ID FROM SIPARIS -- son yorum', 'ID', okSayisal, '');
  Kontrol('Sorgu ozeti: sonda yorum satiri', O.Toplam = '33');
  O := SorguOzeti(Bag, 'SELECT FIRST 2 ID FROM SIPARIS ORDER BY ID', 'ID', okSayisal, '');
  Kontrol('Sorgu ozeti: FIRST sinirina uyar', (O.Kayit = 2) and (O.Toplam = '21'));
  O := SorguOzeti(Bag, 'SELECT ''a:b&c'' AS X FROM RDB$DATABASE', 'X', okAralik, '');
  Kontrol('Sorgu ozeti: tirnak icinde : ve & aynen', O.EnKucuk = 'a:b&c');
  Kontrol('Sorgu ozeti SQL: turetilmis tablo', Pos('FILTRELI_SONUC', SorguOzetiSql(SECIM, 'NUMARA', okSade, '')) > 0);
  Islem := ElleIslemOlustur(Bag, nil);
  try
    Islem.StartTransaction;
    Sonuc := SorguCalistir(Bag, 'INSERT INTO SIPARIS (ID, MUSTERI_ID) VALUES (99, NULL)', Islem);
    Sonuc.Free;
    O := SorguOzeti(Bag, 'SELECT ID FROM SIPARIS', 'ID', okSayisal, '', Islem);
    Kontrol('Sorgu ozeti acik islemde: onaylanmamis kayit sayilir', (O.Kayit = 4) and (O.Toplam = '132'));
    O := SorguOzeti(Bag, 'SELECT ID FROM SIPARIS', 'ID', okSayisal, '');
    Kontrol('Sorgu ozeti islem disinda: onaylanmamis kayit sayilmaz', O.Kayit = 3);
    Islem.Rollback;
  finally
    Islem.Free;
  end;
  Kontrol('Ozet metni: filtreli eki', Pos(T('LBL_FILTRELI'), OzetMetni('X', okSayisal, O, True)) > 0);
end;

var
  Tanim: TBaglantiTanimi;
  Klasor, Yol, CiktiYolu: string;
  Gomulu: Boolean;
begin
  Cikti := TStringList.Create;
  Hatalar := 0;
  Bag := nil;
  try
    try
      DilYukle('tr');
      Gomulu := Ortam('FBTEST_SUNUCU', '') = '';
      Klasor := Ortam('FBTEST_KLASOR', TPath.Combine(GetEnvironmentVariable('TEMP'), 'iliskitest'));
      if Gomulu then
        ForceDirectories(Klasor);
      Yol := IncludeTrailingPathDelimiter(Klasor) + 'iliski_' + FormatDateTime('yyyymmdd_hhnnss', Now) + '.fdb';
      Tanim := Default(TBaglantiTanimi);
      Tanim.Ad := 'iliskitest';
      Tanim.Sunucu := Ortam('FBTEST_SUNUCU', '');
      Tanim.Port := StrToInt(Ortam('FBTEST_PORT', '3050'));
      Tanim.VeritabaniYolu := Yol;
      Tanim.Kullanici := Ortam('FBTEST_KULLANICI', 'SYSDBA');
      Tanim.Sifre := Ortam('FBTEST_SIFRE', '');
      Tanim.KarakterSeti := VARSAYILAN_KARAKTER_SETI;
      FbVeritabaniOlustur(Tanim);
      Cikti.Add('Gecici veritabani: ' + Yol);
      Bag := FbBaglan(Tanim);
      Cikti.Add('Baglandi. Surum: ' + Bag.Surum);
      Kur;
      Dene;
      OzetDene;
      SorguOzetiDene;
      DagilimDene;
      AraDene;
      ScriptDene;
      CagriDene;
    except
      on E: Exception do
      begin
        Cikti.Add('BEKLENMEYEN HATA: ' + E.Message);
        Inc(Hatalar);
      end;
    end;
  finally
    if Bag <> nil then
      FbBaglantiyiKes(Bag);
  end;
  Cikti.Add('Hata sayisi: ' + IntToStr(Hatalar));
  CiktiYolu := Ortam('FBTEST_CIKTI', '');
  if CiktiYolu <> '' then
    Cikti.SaveToFile(CiktiYolu, TEncoding.UTF8)
  else
    Writeln(Cikti.Text);
  Cikti.Free;
  ExitCode := Hatalar;
end.

program BoyutTest;

{ Veritabani boyutu testi (uBoyut): bayt metni, dosya boyutu, tablo basina kayit/kolon/index sayisi, siralama,
  view'in listede olmamasi, 3 dil anahtari. Gercek veriye dokunulmaz: kendi gecici veritabanini kurar, dosya silinmez.
  Ortam: FBTEST_SUNUCU (bos = yerel), FBTEST_PORT, FBTEST_KLASOR, FBTEST_KULLANICI, FBTEST_SIFRE, FBTEST_CIKTI.
  Cikis kodu: hata sayisi. }

{$APPTYPE CONSOLE}

uses
  System.SysUtils, System.Classes, System.IOUtils, Data.DB,
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Error, FireDAC.Comp.Client, FireDAC.Phys.FB,
  FireDAC.ConsoleUI.Wait,
  uDil, uBaglanti, uSorgu, uBoyut;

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

procedure Komut(const Sql: string);
begin
  SorguCalistir(Bag, Sql).Free;
end;

function Bul(const Rapor: TBoyutRaporu; const Ad: string; out Satir: TTabloBoyutu): Boolean;
var
  S: TTabloBoyutu;
begin
  Result := False;
  Satir := Default(TTabloBoyutu);
  for S in Rapor.Tablolar do
    if S.Ad = Ad then
    begin
      Satir := S;
      Exit(True);
    end;
end;

procedure Dene;
const
  Anahtarlar: array[0..9] of string = ('BTN_BOYUT', 'BOYUT_BASLIK', 'BOYUT_KOL_TABLO', 'BOYUT_KOL_KAYIT',
    'BOYUT_KOL_KOLON', 'BOYUT_KOL_INDEX', 'BOYUT_NOT', 'BOYUT_DOSYA', 'BOYUT_DOSYA_YOK', 'BOYUT_TOPLAM');
var
  R: TBoyutRaporu;
  S: TTabloBoyutu;
  i: Integer;
  Dil, Anahtar, Eksik: string;
  Ayrac: Char;
begin
  Ayrac := FormatSettings.DecimalSeparator;
  Kontrol('BaytMetni bayt', BaytMetni(512) = '512 B');
  Kontrol('BaytMetni KB', BaytMetni(1536) = '1' + Ayrac + '5 KB');
  Kontrol('BaytMetni MB', BaytMetni(5 * 1024 * 1024) = '5' + Ayrac + '0 MB');
  Kontrol('BaytMetni GB', BaytMetni(Int64(3) * 1024 * 1024 * 1024) = '3' + Ayrac + '00 GB');

  R := BoyutRaporuOku(Bag);
  Kontrol('Bos veritabaninda tablo yok, dosya boyutu dolu', (Length(R.Tablolar) = 0) and (R.DosyaBayt > 0));

  Komut('CREATE TABLE T_AZ (ID INTEGER NOT NULL PRIMARY KEY, AD VARCHAR(20))');
  Komut('CREATE TABLE T_COK (ID INTEGER NOT NULL PRIMARY KEY, A INTEGER, B INTEGER)');
  Komut('CREATE INDEX IX_COK_A ON T_COK (A)');
  Komut('CREATE TABLE T_BOS (X INTEGER)');
  Komut('CREATE TABLE "Kucuk Harfli" (X INTEGER)');
  Komut('CREATE VIEW V_AZ AS SELECT ID FROM T_AZ');
  Komut('INSERT INTO T_AZ VALUES (1, ''a'')');
  for i := 1 to 5 do
    Komut(Format('INSERT INTO T_COK VALUES (%d, %d, %d)', [i, i, i]));
  Komut('INSERT INTO "Kucuk Harfli" VALUES (1)');
  Komut('INSERT INTO "Kucuk Harfli" VALUES (2)');

  R := BoyutRaporuOku(Bag);
  for S in R.Tablolar do
    Cikti.Add(Format('      %s kayit=%d kolon=%d index=%d', [S.Ad, S.Kayit, S.KolonSayisi, S.IndexSayisi]));
  Cikti.Add('      dosya=' + BaytMetni(R.DosyaBayt));
  Kontrol('4 tablo, view listede yok', (Length(R.Tablolar) = 4) and not Bul(R, 'V_AZ', S));
  Kontrol('Kayit sayisina gore buyukten kucuge', (Length(R.Tablolar) = 4) and (R.Tablolar[0].Ad = 'T_COK') and
    (R.Tablolar[1].Ad = 'Kucuk Harfli') and (R.Tablolar[2].Ad = 'T_AZ') and (R.Tablolar[3].Ad = 'T_BOS'));
  Kontrol('T_COK: 5 kayit, 3 kolon, 2 index', Bul(R, 'T_COK', S) and (S.Kayit = 5) and (S.KolonSayisi = 3) and (S.IndexSayisi = 2));
  Kontrol('T_AZ: 1 kayit, 2 kolon, 1 index', Bul(R, 'T_AZ', S) and (S.Kayit = 1) and (S.KolonSayisi = 2) and (S.IndexSayisi = 1));
  Kontrol('T_BOS: 0 kayit, 0 index', Bul(R, 'T_BOS', S) and (S.Kayit = 0) and (S.IndexSayisi = 0));
  Kontrol('Tirnakli ad sayilir', Bul(R, 'Kucuk Harfli', S) and (S.Kayit = 2));
  Kontrol('Dosya boyutu en az 100 KB', R.DosyaBayt > 100 * 1024);

  for Dil in ['tr', 'en', 'de'] do
  begin
    DilYukle(Dil);
    Eksik := '';
    for Anahtar in Anahtarlar do
      if T(Anahtar) = Anahtar then
        Eksik := Eksik + ' ' + Anahtar;
    Kontrol('dil ' + Dil + ': boyut anahtarlari tam' + Eksik, Eksik = '');
  end;
  DilYukle('tr');
end;

var
  Tanim: TBaglantiTanimi;
  Klasor, Yol, CiktiYolu: string;
begin
  Cikti := TStringList.Create;
  Hatalar := 0;
  Bag := nil;
  try
    try
      DilYukle('tr');
      Klasor := Ortam('FBTEST_KLASOR', TPath.Combine(GetEnvironmentVariable('TEMP'), 'boyuttest'));
      if Ortam('FBTEST_SUNUCU', '') = '' then
        ForceDirectories(Klasor);
      Yol := IncludeTrailingPathDelimiter(Klasor) + 'boyut_' + FormatDateTime('yyyymmdd_hhnnss', Now) + '.fdb';
      Tanim := Default(TBaglantiTanimi);
      Tanim.Ad := 'boyut';
      Tanim.Sunucu := Ortam('FBTEST_SUNUCU', '');
      Tanim.Port := StrToInt(Ortam('FBTEST_PORT', '3050'));
      Tanim.VeritabaniYolu := Yol;
      Tanim.Kullanici := Ortam('FBTEST_KULLANICI', 'SYSDBA');
      Tanim.Sifre := Ortam('FBTEST_SIFRE', '');
      Tanim.KarakterSeti := VARSAYILAN_KARAKTER_SETI;
      FbVeritabaniOlustur(Tanim);
      Bag := FbBaglan(Tanim);
      Cikti.Add('Gecici veritabani: ' + Yol + ' | Surum: ' + Bag.Surum);
      Dene;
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

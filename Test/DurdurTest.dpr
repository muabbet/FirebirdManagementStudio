program DurdurTest;

{ Sorguyu durdur (fBekle + uSorgu.SorguBekleyici): uzun bir sorgu baslatilir, bekleme penceresi cikinca
  "Sorguyu durdur" dugmesine basilir. Gercek sunucu gerekir: FBTEST_SUNUCU, FBTEST_PORT, FBTEST_YOL,
  FBTEST_KULLANICI, FBTEST_SIFRE. Yalniz sistem tablolarini okur; gecici DURDUR_TEST tablosu kurulup silinir.
  FBTEST_CIKTI: sonuc dosyasi. Cikis kodu: hata sayisi. }

{$APPTYPE CONSOLE}

uses
  Winapi.Windows, System.SysUtils, System.Classes, System.Diagnostics, Vcl.Forms, Vcl.ExtCtrls,
  uDil, uBaglanti, uSorgu, fBekle;

const
  { Sistem tablosunun kendisiyle dortlu carpimi: dakikalarca surer. }
  UZUN = 'SELECT COUNT(*) FROM RDB$FIELDS A, RDB$FIELDS B, RDB$FIELDS C, RDB$FIELDS D';

type
  TBasici = class
    Sayac, Basildi: Integer;
    procedure Vur(Sender: TObject);
  end;

var
  Cikti: TStringList;
  Hatalar: Integer;
  Basici: TBasici;

procedure TBasici.Vur(Sender: TObject);
var
  i: Integer;
begin
  for i := 0 to Screen.FormCount - 1 do
    if (Screen.Forms[i] is TfrmBekle) and Screen.Forms[i].Visible then
    begin
      Inc(Sayac);
      { Pencere bir saniye kadar gorundukten sonra basilir. }
      if Sayac >= 5 then
      begin
        Inc(Basildi);
        TfrmBekle(Screen.Forms[i]).btnDurdur.Click;
        Sayac := 0;
      end;
    end;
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
  Cikti.SaveToFile(GetEnvironmentVariable('FBTEST_CIKTI'), TEncoding.UTF8);
end;

{ Komutu calistirir; hata olursa anlasilir cumlesini doner. }
function Dene(Bag: TAcikBaglanti; const Sql: string; out Sure: Int64): string;
var
  Saat: TStopwatch;
begin
  Result := '';
  Basici.Basildi := 0;
  Saat := TStopwatch.StartNew;
  try
    SorguCalistir(Bag, Sql).Free;
  except
    on E: Exception do
    begin
      Result := HataMetniniCevir(E);
      Cikti.Add('      ham: ' + E.Message);
    end;
  end;
  Sure := Saat.ElapsedMilliseconds;
end;

procedure Calistir;
var
  Tanim: TBaglantiTanimi;
  Bag: TAcikBaglanti;
  Zaman: TTimer;
  Hata: string;
  Sure: Int64;
  i: Integer;
  S: TSorguSonucu;
begin
  Tanim := Default(TBaglantiTanimi);
  Tanim.Ad := 'durdur';
  Tanim.Sunucu := GetEnvironmentVariable('FBTEST_SUNUCU');
  Tanim.Port := StrToIntDef(GetEnvironmentVariable('FBTEST_PORT'), 3052);
  if (Tanim.Port <> 3052) and (Tanim.Port <> 3053) and (Tanim.Port <> 3054) then
    raise Exception.Create('Yalniz test sunuculari (3052, 3053, 3054)');
  Tanim.VeritabaniYolu := GetEnvironmentVariable('FBTEST_YOL');
  Tanim.Kullanici := GetEnvironmentVariable('FBTEST_KULLANICI');
  Tanim.Sifre := GetEnvironmentVariable('FBTEST_SIFRE');
  Tanim.KarakterSeti := VARSAYILAN_KARAKTER_SETI;
  { FBTEST_YOL yeni bir dosya olmali; yoksa olusturulur. }
  if not FileExists(Tanim.VeritabaniYolu) then
    FbVeritabaniOlustur(Tanim);
  Bag := FbBaglan(Tanim);
  Cikti.Add('Baglandi. Surum: ' + Bag.Surum);

  SorguBekleyici := BekleyerekCalistir;
  Zaman := TTimer.Create(nil);
  Zaman.Interval := 200;
  Zaman.OnTimer := Basici.Vur;
  try
    { Uc kez ust uste: durdurulan baglanti tekrar kullanilabilmeli. }
    for i := 1 to 3 do
    begin
      Hata := Dene(Bag, UZUN, Sure);
      Kontrol(Format('%d. durdurma: "%s" (%d ms, %d basis)', [i, Hata, Sure, Basici.Basildi]),
        (Hata = T('ERR_SORGU_DURDURULDU')) and (Sure < 10000) and (Basici.Basildi = 1));
      S := SorguCalistir(Bag, 'SELECT 1 FROM RDB$DATABASE');
      try
        Kontrol('durdurmadan sonra baglanti calisiyor', S.Sorgu.Fields[0].AsInteger = 1);
      finally
        S.Free;
      end;
    end;

    { Degistiren komut durdurulunca hicbir satir kalmaz. }
    Kontrol('tablo kurulacak', True);
    SorguCalistir(Bag, 'RECREATE TABLE DURDUR_TEST (N BIGINT)').Free;
    Kontrol('tablo kuruldu', True);
    Hata := Dene(Bag, 'EXECUTE BLOCK AS DECLARE N BIGINT; BEGIN INSERT INTO DURDUR_TEST VALUES (1); ' +
      'SELECT COUNT(*) FROM RDB$FIELDS A, RDB$FIELDS B, RDB$FIELDS C, RDB$FIELDS D INTO :N; END', Sure);
    Kontrol(Format('INSERT durduruldu (%d ms)', [Sure]), Hata = T('ERR_SORGU_DURDURULDU'));
    Kontrol('INSERT dondu', True);
    { Sayim durdurulmasin. }
    Zaman.Enabled := False;
    S := SorguCalistir(Bag, 'SELECT COUNT(*) FROM DURDUR_TEST');
    try
      Kontrol('yarim INSERT geri alindi', S.Sorgu.Fields[0].AsLargeInt = 0);
    finally
      S.Free;
    end;
    SorguCalistir(Bag, 'DROP TABLE DURDUR_TEST').Free;
    Zaman.Enabled := True;

    { Kisa sorguda pencere cikmaz; hatali sorgunun hatasi yine gelir. }
    Hata := Dene(Bag, 'SELECT 1 FROM RDB$DATABASE', Sure);
    Kontrol('kisa sorgu', (Hata = '') and (Basici.Basildi = 0));
    Hata := Dene(Bag, 'SELECT * FROM YOK_BOYLE_TABLO', Sure);
    Kontrol('hatali sorgu hata verir', Hata <> '');
  finally
    Zaman.Free;
  end;
end;

begin
  Cikti := TStringList.Create;
  Basici := TBasici.Create;
  try
    try
      Application.Initialize;
      DilYukle('tr');
      Calistir;
    except
      on E: Exception do
        Kontrol('beklenmeyen hata: ' + E.Message, False);
    end;
    Cikti.Add('Hata sayisi: ' + IntToStr(Hatalar));
    Cikti.SaveToFile(GetEnvironmentVariable('FBTEST_CIKTI'), TEncoding.UTF8);
    ExitCode := Hatalar;
  finally
    Basici.Free;
    Cikti.Free;
  end;
end.

program ElleIslemTest;

{ 7w-10: sorgu sekmesinde elle islem (uSorgu.ElleIslemOlustur, SorguCalistir ve BetikCalistir'in Islem parametresi).
  Gercek sunucu gerekir: FBTEST_SUNUCU, FBTEST_PORT, FBTEST_YOL, FBTEST_KULLANICI, FBTEST_SIFRE.
  Gecici ELLE_ISLEM_TEST tablosu kurulur ve sonda silinir. FBTEST_CIKTI: sonuc dosyasi. Cikis kodu: hata sayisi. }

{$APPTYPE CONSOLE}

uses
  System.SysUtils, System.Classes, System.Diagnostics, System.Generics.Collections,
  FireDAC.Comp.Client,
  uDil, uBaglanti, uSorgu;

var
  Cikti: TStringList;
  Hatalar: Integer;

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

function Baglan(const Ad: string): TAcikBaglanti;
var
  Tanim: TBaglantiTanimi;
begin
  Tanim := Default(TBaglantiTanimi);
  Tanim.Ad := Ad;
  Tanim.Sunucu := GetEnvironmentVariable('FBTEST_SUNUCU');
  Tanim.Port := StrToIntDef(GetEnvironmentVariable('FBTEST_PORT'), 3050);
  Tanim.VeritabaniYolu := GetEnvironmentVariable('FBTEST_YOL');
  Tanim.Kullanici := GetEnvironmentVariable('FBTEST_KULLANICI');
  Tanim.Sifre := GetEnvironmentVariable('FBTEST_SIFRE');
  Tanim.KarakterSeti := VARSAYILAN_KARAKTER_SETI;
  Result := FbBaglan(Tanim);
end;

procedure Calistir(Bag: TAcikBaglanti; const Sql: string; Islem: TFDTransaction = nil);
begin
  SorguCalistir(Bag, Sql, Islem).Free;
end;

function Say(Bag: TAcikBaglanti): Integer;
var
  S: TSorguSonucu;
begin
  S := SorguCalistir(Bag, 'SELECT COUNT(*) FROM ELLE_ISLEM_TEST');
  try
    Result := S.Sorgu.Fields[0].AsInteger;
  finally
    S.Free;
  end;
end;

procedure Dene;
var
  Bag, Diger: TAcikBaglanti;
  Islem: TFDTransaction;
  S: TSorguSonucu;
  Kayitlar: TList<TKomutKaydi>;
  Saat: TStopwatch;
  Hata: string;
begin
  Bag := Baglan('elleislem1');
  Diger := Baglan('elleislem2');
  Kayitlar := TList<TKomutKaydi>.Create;
  Islem := ElleIslemOlustur(Bag, nil);
  try
    Cikti.Add('Baglandi. Surum: ' + Bag.Surum);
    Calistir(Bag, 'RECREATE TABLE ELLE_ISLEM_TEST (ID INTEGER NOT NULL PRIMARY KEY, AD VARCHAR(20))');
    Kontrol('Olusan islem kapali', not Islem.Active);

    { 1. Onaylanmamis kayit baska baglantida gorunmez; Rollback geri alir. }
    Islem.StartTransaction;
    S := SorguCalistir(Bag, 'INSERT INTO ELLE_ISLEM_TEST VALUES (1, ''bir'')', Islem);
    Kontrol('Islemde INSERT 1 satir', S.Etkilenen = 1);
    Kontrol('Sonuc islemi sahiplenmez', S.Islem = nil);
    S.Free;
    Kontrol('Islem hala acik (AutoStop yok)', Islem.Active);
    Kontrol('Diger baglanti onaylanmamisi gormez', Say(Diger) = 0);
    S := SorguCalistir(Bag, 'SELECT * FROM ELLE_ISLEM_TEST', Islem);
    Kontrol('Ayni islemde SELECT kendi kaydini gorur', S.SatirVar and (S.Sorgu.RecordCount = 1));
    Islem.Rollback;
    Kontrol('Rollback sonrasi islem kapali', not Islem.Active);
    Kontrol('Rollback sonrasi acik sonuc okunur', S.Sorgu.Active and (S.Sorgu.FieldByName('ID').AsInteger = 1));
    S.Free;
    Kontrol('Rollback geri aldi', Say(Diger) = 0);

    { 2. Commit kalici yapar; acik sonuc okunmaya devam eder. }
    Islem.StartTransaction;
    Calistir(Bag, 'INSERT INTO ELLE_ISLEM_TEST VALUES (2, ''iki'')', Islem);
    S := SorguCalistir(Bag, 'SELECT * FROM ELLE_ISLEM_TEST', Islem);
    Islem.Commit;
    Kontrol('Commit sonrasi acik sonuc okunur', S.Sorgu.Active and (S.Sorgu.FieldByName('ID').AsInteger = 2));
    S.Free;
    Kontrol('Commit kalici yapti', Say(Diger) = 1);

    { 3. Betikte yazili COMMIT acik islemi onaylar; sonraki komut otomatik onaylanir. }
    Islem.StartTransaction;
    Kayitlar.Clear;
    BetikCalistir(Bag, ['INSERT INTO ELLE_ISLEM_TEST VALUES (3, ''uc'')', 'COMMIT',
      'INSERT INTO ELLE_ISLEM_TEST VALUES (4, ''dort'')'], Kayitlar, Islem).Free;
    Kontrol('Betik 3 komut', Kayitlar.Count = 3);
    if Kayitlar.Count = 3 then
    begin
      Kontrol('1. komut islemde', (Kayitlar[0].Durum = kdCalisti) and Kayitlar[0].ElleIslem);
      Kontrol('COMMIT calisti', (Kayitlar[1].Tur = ktCommit) and (Kayitlar[1].Durum = kdCalisti) and Kayitlar[1].ElleIslem);
      Kontrol('3. komut otomatik', (Kayitlar[2].Durum = kdCalisti) and not Kayitlar[2].ElleIslem);
    end;
    Kontrol('COMMIT islemi kapatti', not Islem.Active);
    Kontrol('Uc kayit kalici', Say(Diger) = 3);

    { 4. Yazili ROLLBACK geri alir, betik durmaz. }
    Islem.StartTransaction;
    Kayitlar.Clear;
    BetikCalistir(Bag, ['INSERT INTO ELLE_ISLEM_TEST VALUES (5, ''bes'')', 'ROLLBACK', 'SELECT 1 FROM RDB$DATABASE'],
      Kayitlar, Islem).Free;
    Kontrol('ROLLBACK calisti, betik surdu', (Kayitlar.Count = 3) and (Kayitlar[1].Durum = kdCalisti) and
      (Kayitlar[2].Durum = kdCalisti));
    Kontrol('ROLLBACK geri aldi', Say(Diger) = 3);

    { 5. Islem kapaliyken eski davranis: COMMIT atlanir, ROLLBACK'te durulur. }
    Kayitlar.Clear;
    BetikCalistir(Bag, ['COMMIT', 'ROLLBACK', 'SELECT 1 FROM RDB$DATABASE'], Kayitlar, Islem).Free;
    Kontrol('Kapali: COMMIT atlandi', (Kayitlar.Count >= 1) and (Kayitlar[0].Durum = kdAtlandi));
    Kontrol('Kapali: ROLLBACK durdurdu', (Kayitlar.Count = 2) and (Kayitlar[1].Durum = kdDurdu));
    Kayitlar.Clear;
    BetikCalistir(Bag, ['COMMIT'], Kayitlar).Free;
    Kontrol('Islemsiz: COMMIT atlandi', (Kayitlar.Count = 1) and (Kayitlar[0].Durum = kdAtlandi));

    { 6. Kilit: islemde degisen kayda baska islemden yazmak beklemeden hata verir (program donmaz). }
    Islem.StartTransaction;
    Calistir(Bag, 'UPDATE ELLE_ISLEM_TEST SET AD = ''x'' WHERE ID = 2', Islem);
    Hata := '';
    Saat := TStopwatch.StartNew;
    try
      Calistir(Diger, 'UPDATE ELLE_ISLEM_TEST SET AD = ''y'' WHERE ID = 2');
    except
      on E: Exception do
        Hata := HataMetniniCevir(E) + ' | ' + E.Message;
    end;
    Cikti.Add('      kilit hatasi (' + IntToStr(Saat.ElapsedMilliseconds) + ' ms): ' + Hata);
    Kontrol('Kilit cakismasi hata verdi', Hata <> '');
    Kontrol('Kilit beklemedi (< 5 sn)', Saat.ElapsedMilliseconds < 5000);
    Islem.Rollback;
  finally
    if Islem.Active then
      Islem.Rollback;
    Islem.Free;
    Kayitlar.Free;
    { Tablo, onu kullanmis baska baglanti acikken silinemez ("in use"); once o kapanir. }
    FbBaglantiyiKes(Diger);
    FbBaglantiyiKes(Bag);
    Bag := Baglan('elleislem3');
    try
      Calistir(Bag, 'DROP TABLE ELLE_ISLEM_TEST');
      Cikti.Add('      gecici tablo silindi');
    except
      on E: Exception do
        Cikti.Add('(tablo silinemedi: ' + E.Message + ')');
    end;
    FbBaglantiyiKes(Bag);
  end;
end;

var
  CiktiYolu: string;
begin
  Cikti := TStringList.Create;
  Hatalar := 0;
  try
    try
      Dene;
    except
      on E: Exception do
      begin
        Cikti.Add('HATA  Beklenmeyen: ' + E.Message);
        Inc(Hatalar);
      end;
    end;
    Cikti.Add(Format('Toplam hata: %d', [Hatalar]));
    CiktiYolu := GetEnvironmentVariable('FBTEST_CIKTI');
    if CiktiYolu <> '' then
      Cikti.SaveToFile(CiktiYolu, TEncoding.UTF8)
    else
      Writeln(Cikti.Text);
  finally
    Cikti.Free;
  end;
  ExitCode := Hatalar;
end.

program OturumTest;

{ 7w-8: uOturum testi (komut satiri, veritabani gerekmez). Gecici bir dosyada calisir.
  Ortam: FBTEST_CIKTI (sonuc dosyasi, bos ise ekrana). Cikis kodu: hata sayisi. }

{$APPTYPE CONSOLE}

uses
  System.SysUtils, System.Classes, System.IOUtils,
  uOturum;

const
  { Cok satirli, Turkce harfli yazi: select * / from "Musteri" / where ad = 'Cagri' (Turkce harflerle). }
  TURKCE_SQL = 'select *'#13#10'from "M'#252#351'teri"'#13#10'where ad = '''#199'a'#287'r'#305'''';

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

function SekmeYap(const Tur, Baglanti, Tablo, Dosya, Metin: string; Aktif: Boolean): TOturumSekmesi;
begin
  Result.Tur := Tur;
  Result.Baglanti := Baglanti;
  Result.Tablo := Tablo;
  Result.Dosya := Dosya;
  Result.Metin := Metin;
  Result.Aktif := Aktif;
end;

var
  Klasor, Yol, CiktiYolu, Icerik: string;
  Yaz, Oku: TOturum;
  Bozuklar: TArray<string>;
begin
  Cikti := TStringList.Create;
  Hatalar := 0;
  Klasor := TPath.Combine(TPath.GetTempPath, 'oturumtest_' + FormatDateTime('hhnnsszzz', Now));
  ForceDirectories(Klasor);
  Yol := TPath.Combine(Klasor, 'oturum.json');
  OturumDosyasiOzel := Yol;
  try
    Kontrol('Dosya yok: False', not OturumuOku(Oku));
    Kontrol('Dosya yok: bos', (Length(Oku.Baglantilar) = 0) and (Length(Oku.Sekmeler) = 0));

    { Yazilir mi kurali }
    Kontrol('Dosyali sorgu yazilir', SorguSekmesiYazilir('C:\a.sql', ''));
    Kontrol('Bos yazi yazilmaz', not SorguSekmesiYazilir('', '   '));
    Kontrol('Sifreli yazi yazilmaz', not SorguSekmesiYazilir('', 'create user x password ''gizli'''));
    Kontrol('Normal yazi yazilir', SorguSekmesiYazilir('', 'select 1 from rdb$database'));

    { Yaz / oku }
    Yaz.Baglantilar := ['Yerel 3.0', 'Uzak "4.0"'];
    Yaz.Sekmeler := [
      SekmeYap(OTURUM_TABLO, 'Yerel 3.0', 'MUSTERI', '', '', False),
      SekmeYap(OTURUM_SORGU, 'Yerel 3.0', '', '', TURKCE_SQL, True),
      SekmeYap(OTURUM_SORGU, 'Uzak "4.0"', '', 'C:\sql\rapor.sql', 'dosyadaki yazi yazilmaz', False)];
    OturumuYaz(Yaz);
    Kontrol('Okundu', OturumuOku(Oku));
    Kontrol('2 baglanti', (Length(Oku.Baglantilar) = 2) and (Oku.Baglantilar[1] = 'Uzak "4.0"'));
    Kontrol('3 sekme', Length(Oku.Sekmeler) = 3);
    if Length(Oku.Sekmeler) = 3 then
    begin
      Kontrol('Tablo sekmesi', (Oku.Sekmeler[0].Tur = OTURUM_TABLO) and (Oku.Sekmeler[0].Tablo = 'MUSTERI') and
        (Oku.Sekmeler[0].Baglanti = 'Yerel 3.0') and not Oku.Sekmeler[0].Aktif);
      Kontrol('Cok satirli Turkce yazi korunur', Oku.Sekmeler[1].Metin = TURKCE_SQL);
      Kontrol('Aktif sekme', Oku.Sekmeler[1].Aktif and not Oku.Sekmeler[2].Aktif);
      Kontrol('Dosyali sekme: yol var, yazi yok', (Oku.Sekmeler[2].Dosya = 'C:\sql\rapor.sql') and (Oku.Sekmeler[2].Metin = ''));
    end;
    Icerik := TFile.ReadAllText(Yol, TEncoding.UTF8);
    Kontrol('Dosyadaki yazi diske gitmedi', Pos('dosyadaki yazi', Icerik) = 0);

    { Ikinci yazim oncekinin yerine gecer; baglantisiz oturum sorulmaz }
    Yaz.Baglantilar := nil;
    Yaz.Sekmeler := nil;
    OturumuYaz(Yaz);
    Kontrol('Baglantisiz oturum: False', not OturumuOku(Oku));

    { Eksik ve bilinmeyen satirlar yok sayilir }
    TFile.WriteAllText(Yol, '{"baglantilar":["A",""],"sekmeler":[' +
      '{"tur":"tablo","baglanti":"A"},' +
      '{"tur":"sorgu","baglanti":"A","metin":"  "},' +
      '{"tur":"prosedur","baglanti":"A","tablo":"P"},' +
      '{"tur":"sorgu","metin":"select 1"},' +
      '5,' +
      '{"tur":"sorgu","baglanti":"A","metin":"select 2","aktif":true}]}', TEncoding.UTF8);
    Kontrol('Elle yazilmis dosya okundu', OturumuOku(Oku));
    Kontrol('Bos baglanti adi atlandi', Length(Oku.Baglantilar) = 1);
    Kontrol('Yalniz gecerli sekme kaldi', (Length(Oku.Sekmeler) = 1) and (Oku.Sekmeler[0].Metin = 'select 2') and Oku.Sekmeler[0].Aktif);

    { Bozuk dosya silinmez, yanina tasinir }
    TFile.WriteAllText(Yol, 'bu json degil {', TEncoding.UTF8);
    Kontrol('Bozuk dosya: False', not OturumuOku(Oku));
    Bozuklar := TDirectory.GetFiles(Klasor, 'oturum.json.bozuk-*');
    Kontrol('Bozuk dosya yanina tasindi', (Length(Bozuklar) = 1) and not TFile.Exists(Yol));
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
  Cikti.Free;
  ExitCode := Hatalar;
end.

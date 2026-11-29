program KayitKartiTest;

{ 7w-9: uKayitKarti testi (komut satiri, veritabani gerekmez; bellekte tablo).
  Ortam: FBTEST_CIKTI (sonuc dosyasi, bos ise ekrana). Cikis kodu: hata sayisi. }

{$APPTYPE CONSOLE}

uses
  System.SysUtils, System.Classes, System.StrUtils, Data.DB,
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Comp.Client, FireDAC.Comp.DataSet,
  uKayitKarti;

const
  { Turkce harfli, iki satirli yazi: "Cagri" (Turkce harflerle) + satir sonu + "ikinci satir". }
  UZUN_YAZI = #199'a'#287'r'#305#13#10'ikinci satir';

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

var
  Veri: TFDMemTable;
  Satirlar: TArray<TKartSatiri>;
  Metin, CiktiYolu: string;
begin
  Cikti := TStringList.Create;
  Hatalar := 0;
  Veri := TFDMemTable.Create(nil);
  try
    try
      Kontrol('Kapali veri: bos', Length(KartSatirlari(Veri)) = 0);
      Kontrol('nil veri: bos', Length(KartSatirlari(nil)) = 0);

      Veri.FieldDefs.Add('ID', ftInteger);
      Veri.FieldDefs.Add('AD', ftWideString, 50);
      Veri.FieldDefs.Add('NOT_', ftWideMemo);
      Veri.FieldDefs.Add('RESIM', ftBlob);
      Veri.FieldDefs.Add('GIZLI', ftInteger);
      Veri.CreateDataSet;
      Veri.FieldByName('GIZLI').Visible := False;
      Kontrol('Bos veri: bos', Length(KartSatirlari(Veri)) = 0);

      Veri.Append;
      Veri.FieldByName('ID').AsInteger := 7;
      Veri.FieldByName('AD').AsString := UZUN_YAZI;
      Veri.FieldByName('RESIM').AsBytes := TBytes.Create(1, 2, 3, 4, 5);
      Veri.FieldByName('GIZLI').AsInteger := 1;
      Veri.Post;
      Veri.Append;
      Veri.FieldByName('ID').AsInteger := 8;
      Veri.Post;
      Veri.First;

      Satirlar := KartSatirlari(Veri);
      Kontrol('4 gorunen alan (gizli atlandi)', Length(Satirlar) = 4);
      if Length(Satirlar) = 4 then
      begin
        Kontrol('Sira ve ad', (Satirlar[0].Ad = 'ID') and (Satirlar[1].Ad = 'AD') and (Satirlar[2].Ad = 'NOT_') and
          (Satirlar[3].Ad = 'RESIM'));
        Kontrol('Sayi degeri', (Satirlar[0].Deger = '7') and not Satirlar[0].Bos);
        Kontrol('Uzun yazi tam', Satirlar[1].Deger = UZUN_YAZI);
        Kontrol('NULL', Satirlar[2].Bos and (Satirlar[2].Deger = ''));
        Kontrol('Ikili BLOB boyutu', Satirlar[3].Ikili and (Satirlar[3].Boyut = 5) and (Satirlar[3].Deger = ''));
        Metin := KartMetni(Satirlar, 'NULL', '(ikili %d)');
        Kontrol('Tumunu kopyala metni', StartsText('ID'#9'7'#13#10'AD'#9 + UZUN_YAZI + #13#10, Metin) and
          (Pos('NOT_'#9'NULL'#13#10, Metin) > 0) and (Pos('RESIM'#9'(ikili 5)'#13#10, Metin) > 0));
      end;

      Veri.Next;
      Satirlar := KartSatirlari(Veri);
      Kontrol('Ikinci kayit', (Length(Satirlar) = 4) and (Satirlar[0].Deger = '8') and Satirlar[1].Bos and
        Satirlar[3].Bos);

      Kontrol('Tek satir: satir sonu bosluk', TekSatir(UZUN_YAZI) = #199'a'#287'r'#305' ikinci satir');
      Kontrol('Tek satir: sekme bosluk', TekSatir('a'#9'b') = 'a b');
      Kontrol('Tek satir: uzun kisaltilir', TekSatir(StringOfChar('x', 300)) = StringOfChar('x', KART_KISA_UZUNLUK) + '...');
      Kontrol('Tek satir: kisa aynen', TekSatir('kisa') = 'kisa');
    except
      on E: Exception do
      begin
        Cikti.Add('HATA  Beklenmeyen: ' + E.Message);
        Inc(Hatalar);
      end;
    end;
  finally
    Veri.Free;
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

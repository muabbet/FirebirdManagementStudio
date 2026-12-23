program SonucGridTest;

{ Sorgu sonucu gridinin sag tik kopyalama yordamlari (uSonucGrid): Kopyala, Basliklarla kopyala,
  Kolonu IN listesi olarak kopyala. Veritabani gerekmez: bellekte tablo (TFDMemTable) gizli bir gride baglanir.
  Ortam: FBTEST_CIKTI (bos ise ekrana yazar). Cikis kodu: hata sayisi. }

{$APPTYPE CONSOLE}

uses
  Winapi.Windows, System.SysUtils, System.Classes, System.Variants, Data.DB, Vcl.Forms, Vcl.DBGrids, Vcl.Clipbrd,
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Comp.DataSet, FireDAC.Comp.Client,
  uSonucGrid, uAra, uAktar;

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

{ Pano baska bir program (pano izleyici) tarafindan kisa sure tutulabilir: pano islemleri birkac kez denenir. }
const
  DENEME = 40;

function Pano: string;
var
  i: Integer;
begin
  for i := 1 to DENEME do
    try
      Exit(Clipboard.AsText);
    except
      Sleep(50);
    end;
  Result := Clipboard.AsText;
end;

procedure PanoYaz(const Metin: string);
var
  i: Integer;
begin
  for i := 1 to DENEME do
    try
      Clipboard.AsText := Metin;
      Exit;
    except
      Sleep(50);
    end;
  Clipboard.AsText := Metin;
end;

function InKopyala(Sonuc: TSonucGrid; const Alan: string): Integer;
var
  i: Integer;
begin
  for i := 1 to DENEME do
    try
      Exit(Sonuc.KolonuInListesiKopyala(Alan));
    except
      Sleep(50);
    end;
  Result := Sonuc.KolonuInListesiKopyala(Alan);
end;

function InsertKopyala(Sonuc: TSonucGrid; const Tablo: string; Atlanacak: TStrings; out Ikili: string): Integer;
var
  i: Integer;
begin
  for i := 1 to DENEME do
    try
      Exit(Sonuc.SecimiInsertKopyala(Tablo, Atlanacak, Ikili));
    except
      Sleep(50);
    end;
  Result := Sonuc.SecimiInsertKopyala(Tablo, Atlanacak, Ikili);
end;

procedure Kopyala(Sonuc: TSonucGrid; Basliklarla: Boolean);
var
  i: Integer;
begin
  for i := 1 to DENEME do
    try
      Sonuc.SecimiKopyala(Basliklarla);
      Exit;
    except
      Sleep(50);
    end;
  Sonuc.SecimiKopyala(Basliklarla);
end;

function TumuKopyala(Sonuc: TSonucGrid; Basliklarla: Boolean): Integer;
var
  i: Integer;
begin
  for i := 1 to DENEME do
    try
      Exit(Sonuc.TumunuKopyala(Basliklarla));
    except
      Sleep(50);
    end;
  Result := Sonuc.TumunuKopyala(Basliklarla);
end;

procedure SatirEkle(Tablo: TFDMemTable; Id: Variant; const Ad: Variant; Tarih: Variant);
begin
  Tablo.Append;
  Tablo.FieldByName('ID').Value := Id;
  Tablo.FieldByName('AD').Value := Ad;
  Tablo.FieldByName('TARIH').Value := Tarih;
  Tablo.Post;
end;

procedure Dene;
var
  Form: TForm;
  Grid: TDBGrid;
  Kaynak: TDataSource;
  Tablo: TFDMemTable;
  Sonuc: TSonucGrid;
  Liste: TStringList;
  Sayi: Integer;
  Atla: TStringList;
  Ikili: string;
begin
  Liste := TStringList.Create;
  try
    Kontrol('Bos liste bos metin', InListesiMetni(Liste) = '');
    Liste.Add('1');
    Kontrol('Tek deger parantezli', InListesiMetni(Liste) = '(1)');
    Liste.Add('''a''');
    Kontrol('Iki deger virgulle', InListesiMetni(Liste) = '(1, ''a'')');
  finally
    Liste.Free;
  end;

  Form := TForm.CreateNew(nil);
  Tablo := TFDMemTable.Create(Form);
  Kaynak := TDataSource.Create(Form);
  try
    Tablo.FieldDefs.Add('ID', ftInteger);
    Tablo.FieldDefs.Add('AD', ftString, 30);
    Tablo.FieldDefs.Add('TARIH', ftDate);
    Tablo.FieldDefs.Add('VERI', ftBlob);
    Tablo.CreateDataSet;
    SatirEkle(Tablo, 1, 'Ali', EncodeDate(2026, 11, 26));
    SatirEkle(Tablo, 2, 'O''Brien', Null);
    SatirEkle(Tablo, 2, 'Ali', EncodeDate(2026, 11, 26));
    SatirEkle(Tablo, 3, Null, EncodeDate(2025, 1, 2));
    Kaynak.DataSet := Tablo;
    Grid := TDBGrid.Create(Form);
    Grid.Parent := Form;
    Grid.DataSource := Kaynak;
    Sonuc := TSonucGrid.Create(Grid);
    Sonuc.YeniSonuc;
    Kontrol('Grid dort kolon', Grid.Columns.Count = 4);

    Kontrol('Ikili BLOB IN listesine uygun degil', not InListesineUygunMu(Tablo.FieldByName('VERI')));
    Kontrol('Sayi IN listesine uygun', InListesineUygunMu(Tablo.FieldByName('ID')));
    Kontrol('nil uygun degil', not InListesineUygunMu(nil));

    Tablo.RecNo := 2;
    PanoYaz('X');
    Sayi := InKopyala(Sonuc, 'ID');
    Kontrol('ID: 3 farkli deger', Sayi = 3);
    Kontrol('ID: (1, 2, 3)', Pano = '(1, 2, 3)');
    Kontrol('Imlec yerinde kalir', Tablo.RecNo = 2);

    Sayi := InKopyala(Sonuc, 'AD');
    Kontrol('AD: NULL alinmaz, tekrar yok', Sayi = 2);
    Kontrol('AD: tirnak ikiye katlanir', Pano = '(''Ali'', ''O''''Brien'')');

    Sayi := InKopyala(Sonuc, 'TARIH');
    Kontrol('TARIH: 2 farkli tarih', Sayi = 2);
    Kontrol('TARIH: tarih SQL bicimi', Pano = '(''2026-11-26'', ''2025-01-02'')');
    if Pano <> '(''2026-11-26'', ''2025-01-02'')' then
      Cikti.Add('      pano: ' + Pano);

    PanoYaz('X');
    Kontrol('BLOB kolonu kopyalanmaz', InKopyala(Sonuc, 'VERI') = 0);
    Kontrol('Olmayan kolon kopyalanmaz', InKopyala(Sonuc, 'YOK') = 0);
    Kontrol('Pano degismedi', Pano = 'X');

    { Secili satir yokken aktif hucre: 2. satir, ilk kolon (ID). }
    Tablo.RecNo := 2;
    Grid.SelectedIndex := 1;
    Kopyala(Sonuc, False);
    Kontrol('Kopyala: aktif hucre', Pano = 'O''Brien');
    Kopyala(Sonuc, True);
    Kontrol('Basliklarla: kolon adi + deger', Pano = 'AD' + #13#10 + 'O''Brien');

    { Secili satirlar: basliklar sekmeyle ayrili ilk satirda. }
    Grid.SelectedRows.CurrentRowSelected := True;
    Kopyala(Sonuc, True);
    Kontrol('Basliklarla secili satir',
      Pano = 'ID'#9'AD'#9'TARIH'#9'VERI'#13#10 + '2'#9'O''Brien'#9#9#13#10);
    if Pano <> 'ID'#9'AD'#9'TARIH'#9'VERI'#13#10 + '2'#9'O''Brien'#9#9#13#10 then
      Cikti.Add('      pano: ' + StringReplace(Pano, #9, '<TAB>', [rfReplaceAll]));
    Kopyala(Sonuc, False);
    Kontrol('Basliksiz secili satir', Pano = '2'#9'O''Brien'#9#9#13#10);

    { Satiri INSERT olarak kopyala: secili satir (2.), TARIH atlanacak, VERI ikili BLOB oldugu icin yazilmaz. }
    Atla := TStringList.Create;
    try
      Atla.Add('tarih');
      Sayi := InsertKopyala(Sonuc, 'MUSTERI', Atla, Ikili);
      Kontrol('INSERT: secili 1 satir', Sayi = 1);
      Kontrol('INSERT: komut metni', Pano = 'INSERT INTO "MUSTERI" ("ID", "AD") VALUES (2, ''O''''Brien'');'#13#10);
      if Pano <> 'INSERT INTO "MUSTERI" ("ID", "AD") VALUES (2, ''O''''Brien'');'#13#10 then
        Cikti.Add('      pano: ' + Pano);
      Kontrol('INSERT: ikili BLOB adi doner', Ikili = 'VERI');
      Atla.Clear;
      Grid.SelectedRows.Clear;
      Tablo.RecNo := 4;
      Sayi := InsertKopyala(Sonuc, 'MUSTERI', Atla, Ikili);
      Kontrol('INSERT: secim yoksa aktif satir, NULL ve tarih', (Sayi = 1) and
        (Pano = 'INSERT INTO "MUSTERI" ("ID", "AD", "TARIH") VALUES (3, NULL, ''2025-01-02'');'#13#10));
      Tablo.RecNo := 1;
      Grid.SelectedRows.CurrentRowSelected := True;
      Tablo.RecNo := 3;
      Grid.SelectedRows.CurrentRowSelected := True;
      Sayi := InsertKopyala(Sonuc, 'MUSTERI', Atla, Ikili);
      Kontrol('INSERT: iki secili satir iki komut', (Sayi = 2) and (Length(Pano.Split([#13#10], TStringSplitOptions.ExcludeEmpty)) = 2));
    finally
      Atla.Free;
    end;

    { Tumunu kopyala: secim aranmaz, butun satirlar; imlec yerinde kalir. }
    Tablo.RecNo := 2;
    Sayi := TumuKopyala(Sonuc, False);
    Kontrol('Tumunu kopyala: 4 satir (secim olsa da)', (Sayi = 4) and
      (Length(Pano.Split([#13#10], TStringSplitOptions.ExcludeEmpty)) = 4));
    Kontrol('Tumunu kopyala: ilk satir sekmeyle ayrili', Pano.StartsWith('1'#9'Ali'#9));
    Kontrol('Tumunu kopyala: imlec yerinde', Tablo.RecNo = 2);
    Sayi := TumuKopyala(Sonuc, True);
    Kontrol('Tumunu basliklarla: baslik + 4 satir', (Sayi = 4) and Pano.StartsWith('ID'#9'AD'#9'TARIH'#9'VERI'#13#10'1'#9) and
      (Length(Pano.Split([#13#10], TStringSplitOptions.ExcludeEmpty)) = 5));
    { Kolon adlari ve JSON }
    Kontrol('KolonAdiYaz: duz ad aynen', KolonAdiYaz('MUSTERI_NO') = 'MUSTERI_NO');
    Kontrol('KolonAdiYaz: kucuk harf ve bosluk tirnakli', (KolonAdiYaz('Ad Soyad') = '"Ad Soyad"') and (KolonAdiYaz('ad') = '"ad"'));
    Kontrol('JsonYazisi: kacirir', JsonYazisi('a"b\c'#10) = '"a\"b\\c\n"');
    Sayi := Sonuc.KolonAdlariniKopyala;
    Kontrol('Kolon adlari: virgullu', (Sayi = 4) and (Pano = 'ID, AD, TARIH, VERI'));
    Sayi := Sonuc.KolonAdlariniKopyala('MUSTERI');
    Kontrol('Kolon adlari: SELECT', Pano = 'SELECT ID, AD, TARIH, VERI'#13#10'FROM MUSTERI');
    Tablo.RecNo := 2;
    Sayi := Sonuc.TumunuJsonKopyala;
    Kontrol('JSON: 4 satir, imlec yerinde', (Sayi = 4) and (Tablo.RecNo = 2));
    Kontrol('JSON: dizi ve sayi', Pano.StartsWith('[' + sLineBreak + '  {"ID": 1, "AD": "Ali", "TARIH": "2026-11-26", "VERI": null}'));
    Kontrol('JSON: NULL null, tirnak kalir', (Pos('"AD": "O''Brien", "TARIH": null', Pano) > 0) and (Pos('"AD": null', Pano) > 0));
    Kontrol('JSON: dizi kapanir', Pano.EndsWith(sLineBreak + ']'));
    Tablo.RecNo := 2;
    Grid.SelectedIndex := 1;
    Kontrol('SQL degeri: metin tirnakli, kesme ikilenir', Sonuc.HucreyiSqlKopyala and (Pano = '''O''''Brien'''));
    Grid.SelectedIndex := 0;
    Kontrol('SQL degeri: sayi tirnaksiz', Sonuc.HucreyiSqlKopyala and (Pano = '2'));
    Grid.SelectedIndex := 2;
    Kontrol('SQL degeri: NULL', Sonuc.HucreyiSqlKopyala and (Pano = 'NULL'));
    Tablo.EmptyDataSet;
    PanoYaz('X');
    Kontrol('JSON: bos sonucta pano degismez', (Sonuc.TumunuJsonKopyala = 0) and (Pano = 'X'));
    Kontrol('Bos sonucta pano degismez', (TumuKopyala(Sonuc, True) = 0) and (Pano = 'X'));

    Kontrol('Suzgec: bos her seye uyar', AgacAdiUyar('STOK', '  '));
    Kontrol('Suzgec: kucuk harf bulur', AgacAdiUyar('CARI_STOK', 'stok'));
    Kontrol('Suzgec: uymayan', not AgacAdiUyar('CARI', 'stok'));
    Kontrol('Suzgec: tetikleyicide tablo adi', AgacAdiUyar('TR_X_BI (STOK)', 'stok'));
  finally
    Form.Free;
  end;
end;

procedure MarkdownDene;
var
  Form: TForm;
  Grid: TDBGrid;
  Kaynak: TDataSource;
  Veri: TFDMemTable;
  Sonuc: TSonucGrid;
begin
  Form := TForm.CreateNew(nil);
  try
    Veri := TFDMemTable.Create(Form);
    Veri.FieldDefs.Add('ID', ftInteger);
    Veri.FieldDefs.Add('AD', ftString, 20);
    Veri.CreateDataSet;
    Veri.AppendRecord([1, 'a|b']);
    Veri.AppendRecord([2, Null]);
    Veri.First;
    Kaynak := TDataSource.Create(Form);
    Kaynak.DataSet := Veri;
    Grid := TDBGrid.Create(Form);
    Grid.Parent := Form;
    Grid.DataSource := Kaynak;
    Sonuc := TSonucGrid.Create(Grid);
    Sonuc.YeniSonuc;
    Kontrol('Markdown satir sayisi', Sonuc.MarkdownKopyala = 2);
    Kontrol('Markdown metni', Pano = '| ID | AD |'#13#10'| --- | --- |'#13#10'| 1 | a\|b |'#13#10'| 2 |  |'#13#10);
    Kontrol('Kolona git', Sonuc.KolonaGit('ad') and (Grid.SelectedIndex = 1));
    Kontrol('Kolona git: yok', not Sonuc.KolonaGit('zzz'));
    Sonuc.KaydaGit(2);
    Kontrol('Kayda git', Veri.FieldByName('ID').AsInteger = 2);
    Sonuc.KaydaGit(99);
    Kontrol('Kayda git: sondan buyuk', Veri.FieldByName('ID').AsInteger = 2);
  finally
    Form.Free;
  end;
end;

var
  CiktiYolu: string;
begin
  Cikti := TStringList.Create;
  Hatalar := 0;
  try
    Dene;
    MarkdownDene;
  except
    on E: Exception do
    begin
      Cikti.Add('BEKLENMEYEN HATA: ' + E.Message);
      Inc(Hatalar);
    end;
  end;
  Cikti.Add('Hata sayisi: ' + IntToStr(Hatalar));
  CiktiYolu := GetEnvironmentVariable('FBTEST_CIKTI');
  if CiktiYolu <> '' then
    Cikti.SaveToFile(CiktiYolu, TEncoding.UTF8)
  else
    Writeln(Cikti.Text);
  Cikti.Free;
  ExitCode := Hatalar;
end.

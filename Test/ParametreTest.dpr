program ParametreTest;

{ Sorgu parametreleri (uParametre): :AD bulma, deger yazisi, yerine koyma; tirnak, yorum ve prosedur govdesi
  icindeki ':' parametre sayilmaz. Veritabani gerekmez.
  Ortam: FBTEST_CIKTI (bos ise ekrana yazar). Cikis kodu: hata sayisi. }

{$APPTYPE CONSOLE}

uses
  System.SysUtils, System.Classes,
  uDil, uBaglanti, uSorgu, uParametre;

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

function Bul(const Komut: string): string;
var
  Adlar: TStringList;
begin
  Adlar := TStringList.Create;
  try
    ParametreleriBul(Komut, Adlar);
    Adlar.Delimiter := ',';
    Result := Adlar.DelimitedText;
  finally
    Adlar.Free;
  end;
end;

procedure Dene;
var
  Degerler: TStringList;
begin
  { Bulma }
  Kontrol('tek parametre', Bul('SELECT * FROM T WHERE ID = :ID') = 'ID');
  Kontrol('kucuk harf buyuge, tekrar bir kez', Bul('SELECT * FROM T WHERE A = :ad OR B = :AD') = 'AD');
  Kontrol('sira korunur', Bul('SELECT * FROM T WHERE B = :BAS AND A = :ALT') = 'BAS,ALT');
  Kontrol('alt cizgi ve rakam', Bul('SELECT * FROM T WHERE A = :P_1') = 'P_1');
  Kontrol('tirnak icinde yok', Bul('SELECT * FROM T WHERE S = ''10:30'' AND X = '':Y''') = '');
  Kontrol('cift tirnakli ad icinde yok', Bul('SELECT "A:B" FROM T') = '');
  Kontrol('satir yorumu icinde yok', Bul('SELECT 1 FROM T -- :YOK' + sLineBreak + 'WHERE A = :VAR') = 'VAR');
  Kontrol('blok yorumu icinde yok', Bul('SELECT /* :YOK */ 1 FROM T') = '');
  Kontrol('dizi dilimi (rakam) yok', Bul('SELECT ARR[1:2] FROM T') = '');
  Kontrol('parametresiz', Bul('SELECT * FROM T') = '');
  Kontrol('EXECUTE BLOCK aranmaz', Bul('EXECUTE BLOCK AS DECLARE X INT; BEGIN X = :X; END') = '');
  Kontrol('CREATE PROCEDURE aranmaz', Bul('CREATE PROCEDURE P AS BEGIN SUSPEND; END') = '');
  Kontrol('yorumdan sonra ALTER aranmaz', Bul('-- not' + sLineBreak + 'ALTER TRIGGER T AS BEGIN NEW.A = :B; END') = '');
  Kontrol('UPDATE aranir', Bul('UPDATE T SET A = :YENI WHERE ID = :ID') = 'YENI,ID');

  { Deger yazisi }
  Kontrol('tam sayi', ParametreDegeriSql('12') = '12');
  Kontrol('eksi ve kesir', ParametreDegeriSql('-4.5') = '-4.5');
  Kontrol('sifirla baslayan metin', ParametreDegeriSql('0012') = '''0012''');
  Kontrol('NULL', ParametreDegeriSql('null') = 'NULL');
  Kontrol('metin', ParametreDegeriSql('Ali') = '''Ali''');
  Kontrol('tek tirnak iki yazilir', ParametreDegeriSql('O''Brien') = '''O''''Brien''');
  Kontrol('bos metin', ParametreDegeriSql('') = '''''');
  Kontrol('tarih metin', ParametreDegeriSql('2026-11-29') = '''2026-11-29''');

  { Yerine koyma }
  Degerler := TStringList.Create;
  try
    Degerler.Add('ID=5');
    Degerler.Add('AD=Ali');
    Kontrol('yerine koyma',
      ParametreleriYerlestir('SELECT * FROM T WHERE ID = :id AND AD = :AD AND S = '':ID''', Degerler) =
      'SELECT * FROM T WHERE ID = 5 AND AD = ''Ali'' AND S = '':ID''');
    Kontrol('degeri olmayan kalir', ParametreleriYerlestir('SELECT :X FROM T', Degerler) = 'SELECT :X FROM T');
    Kontrol('EXECUTE BLOCK degismez',
      ParametreleriYerlestir('EXECUTE BLOCK AS BEGIN :ID = 1; END', Degerler) = 'EXECUTE BLOCK AS BEGIN :ID = 1; END');
    Degerler.Add('BOS=');
    Kontrol('bos deger bos metin', ParametreleriYerlestir('SELECT * FROM T WHERE A = :BOS', Degerler) =
      'SELECT * FROM T WHERE A = ''''');
    Degerler.Add('E=a=b');
    Kontrol('esittir iceren deger yazilir', ParametreleriYerlestir('SELECT :E FROM T', Degerler) = 'SELECT ''a=b'' FROM T');
  finally
    Degerler.Free;
  end;
end;

{ FBTEST_YOL verilmisse: degerleri konmus komut gercek sunucuda calisir (yalniz RDB$DATABASE okunur, hicbir sey yazilmaz). }
procedure SunucudaDene;
var
  Tanim: TBaglantiTanimi;
  Bag: TAcikBaglanti;
  Degerler: TStringList;
  Sql: string;
  Sonuc: TSorguSonucu;
begin
  if GetEnvironmentVariable('FBTEST_YOL') = '' then
  begin
    Cikti.Add('(FBTEST_YOL yok: sunucu denemesi atlandi)');
    Exit;
  end;
  DilYukle('tr');
  Tanim := Default(TBaglantiTanimi);
  Tanim.Ad := 'parametretest';
  Tanim.Sunucu := GetEnvironmentVariable('FBTEST_SUNUCU');
  Tanim.Port := StrToIntDef(GetEnvironmentVariable('FBTEST_PORT'), 3050);
  Tanim.VeritabaniYolu := GetEnvironmentVariable('FBTEST_YOL');
  Tanim.Kullanici := GetEnvironmentVariable('FBTEST_KULLANICI');
  Tanim.Sifre := GetEnvironmentVariable('FBTEST_SIFRE');
  Tanim.KarakterSeti := VARSAYILAN_KARAKTER_SETI;
  Bag := FbBaglan(Tanim);
  Degerler := TStringList.Create;
  try
    Cikti.Add('Baglandi. Surum: ' + Bag.Surum);
    Degerler.Add('N=41');
    Degerler.Add('T=O''Brien');
    Degerler.Add('D=null');
    Sql := ParametreleriYerlestir('SELECT CAST(:N AS INTEGER) + 1 AS S, :T || ''!'' AS M, ' +
      'CAST(:D AS VARCHAR(5)) AS B, ''a:b'' AS K FROM RDB$DATABASE', Degerler);
    Sonuc := SorguCalistir(Bag, Sql);
    try
      Kontrol('sunucu: sayi', Sonuc.Sorgu.FieldByName('S').AsInteger = 42);
      Kontrol('sunucu: tirnakli metin', Sonuc.Sorgu.FieldByName('M').AsString = 'O''Brien!');
      Kontrol('sunucu: NULL', Sonuc.Sorgu.FieldByName('B').IsNull);
      Kontrol('sunucu: tirnak icindeki : dokunulmadi', Sonuc.Sorgu.FieldByName('K').AsString = 'a:b');
    finally
      Sonuc.Free;
    end;
    { Filtre satiri ayni (degerli) yaziyi turetilmis tablo yapar. }
    Sonuc := SorguCalistir(Bag, FiltreliSorguSql(Sql, '"S" = 42'));
    try
      Kontrol('sunucu: filtreli sorgu calisti', not Sonuc.Sorgu.IsEmpty);
    finally
      Sonuc.Free;
    end;
  finally
    Degerler.Free;
    FbBaglantiyiKes(Bag);
  end;
end;

var
  CiktiYolu: string;
begin
  Cikti := TStringList.Create;
  Hatalar := 0;
  try
    Dene;
    SunucudaDene;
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

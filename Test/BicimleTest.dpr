program BicimleTest;

{ SQL bicimlendirme (uBicimle.SqlBicimle) testi. Veritabani ve SynEdit gerekmez.
  Ortam: FBTEST_CIKTI (bos ise ekrana yazar). Cikis kodu: hata sayisi. }

{$APPTYPE CONSOLE}

uses
  System.SysUtils, System.Classes,
  uBicimle;

var
  Cikti: TStringList;
  Anahtar: TStringList;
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

{ Beklenen satirlari sLineBreak ile birlestirip karsilastirir; uymazsa gercek sonucu da yazar. }
procedure Dene(const Ad, Girdi: string; const Beklenen: array of string);
var
  Bek, Sonuc: string;
  i: Integer;
begin
  Bek := '';
  for i := 0 to High(Beklenen) do
  begin
    if i > 0 then
      Bek := Bek + sLineBreak;
    Bek := Bek + Beklenen[i];
  end;
  Sonuc := SqlBicimle(Girdi, Anahtar);
  Kontrol(Ad, Sonuc = Bek);
  if Sonuc <> Bek then
    Cikti.Add('      gercek:' + sLineBreak + Sonuc);
end;

{ Bicimlenmis metin bir daha bicimlenince degismemeli. }
procedure Kararli(const Ad, Girdi: string);
var
  Bir, Iki: string;
begin
  Bir := SqlBicimle(Girdi, Anahtar);
  Iki := SqlBicimle(Bir, Anahtar);
  Kontrol(Ad, Bir = Iki);
  if Bir <> Iki then
    Cikti.Add('      1:' + sLineBreak + Bir + sLineBreak + '      2:' + sLineBreak + Iki);
end;

{ Bosluklar atilinca iki metin ayni olmali: bicimleme yalniz bosluk degistirir (buyuk harf farki yok sayilir). }
procedure AnlamAyni(const Ad, Girdi: string);
var
  A, B: string;
begin
  A := UpperCase(StringReplace(StringReplace(StringReplace(Girdi, ' ', '', [rfReplaceAll]), #13, '', [rfReplaceAll]),
    #10, '', [rfReplaceAll]));
  B := UpperCase(StringReplace(StringReplace(StringReplace(SqlBicimle(Girdi, Anahtar), ' ', '', [rfReplaceAll]),
    #13, '', [rfReplaceAll]), #10, '', [rfReplaceAll]));
  Kontrol(Ad, A = B);
end;

procedure Hepsi;
const
  Uzun = 'select a.id, a.name, count(*) from tablo a left join diger d on d.id = a.id and d.x = 1 ' +
    'where a.id > 5 and a.name like ''%x;y%'' or a.z between 1 and 2 group by a.id, a.name order by a.id desc';
begin
  Anahtar := TStringList.Create;
  Anahtar.Text := 'SELECT' + sLineBreak + 'FROM' + sLineBreak + 'WHERE' + sLineBreak + 'AND' + sLineBreak + 'OR'
    + sLineBreak + 'LEFT' + sLineBreak + 'JOIN' + sLineBreak + 'ON' + sLineBreak + 'GROUP' + sLineBreak + 'BY'
    + sLineBreak + 'ORDER' + sLineBreak + 'DESC' + sLineBreak + 'COUNT' + sLineBreak + 'LIKE' + sLineBreak
    + 'BETWEEN' + sLineBreak + 'INSERT' + sLineBreak + 'INTO' + sLineBreak + 'VALUES' + sLineBreak + 'UPDATE'
    + sLineBreak + 'SET' + sLineBreak + 'DELETE' + sLineBreak + 'DATE' + sLineBreak + 'UNION' + sLineBreak + 'ALL'
    + sLineBreak + 'CREATE' + sLineBreak + 'VIEW' + sLineBreak + 'AS' + sLineBreak + 'NULL' + sLineBreak + 'IN'
    + sLineBreak + 'DOUBLE PRECISION';
  try
    Dene('Tek satirlik uzun sorgu', Uzun, [
      'SELECT a.id,',
      '       a.name,',
      '       COUNT(*)',
      'FROM tablo a',
      'LEFT JOIN diger d ON d.id = a.id',
      '  AND d.x = 1',
      'WHERE a.id > 5',
      '  AND a.name LIKE ''%x;y%''',
      '  OR a.z BETWEEN 1 AND 2',
      'GROUP BY a.id,',
      '         a.name',
      'ORDER BY a.id DESC']);
    Dene('Bos metin', '   ', ['']);
    Dene('Kisa sorgu', 'select 1 from rdb$database', ['SELECT 1', 'FROM rdb$database']);
    Dene('Alt sorgu tek satirda kalir', 'select * from (select a, b from t where x = 1) q',
      ['SELECT *', 'FROM (SELECT a, b FROM t WHERE x = 1) q']);
    Dene('Islev icindeki virgul bolunmez', 'select coalesce(a, b, c), d from t',
      ['SELECT coalesce(a, b, c),', '       d', 'FROM t']);
    Dene('LEFT islevi JOIN sayilmaz', 'select left(name, 3) from t', ['SELECT LEFT(name, 3)', 'FROM t']);
    Dene('Parametre adi buyuk harf olmaz', 'select * from t where d = :date',
      ['SELECT *', 'FROM t', 'WHERE d = :date']);
    Dene('Tirnakli yazi ve ad oldugu gibi', 'select "select", ''a  and  b'' from t',
      ['SELECT "select",', '       ''a  and  b''', 'FROM t']);
    Dene('Cift tirnak kacisi', 'select ''it''''s'' from t', ['SELECT ''it''''s''', 'FROM t']);
    Dene('INSERT', 'insert into t (a, b) values (1, ''x'');',
      ['INSERT INTO t (a, b)', 'VALUES (1, ''x'');']);
    Dene('UPDATE SET virgulu', 'update t set a = 1, b = 2 where id = 3',
      ['UPDATE t', 'SET a = 1,', '    b = 2', 'WHERE id = 3']);
    Dene('DELETE FROM bolunmez', 'delete from t where id = 3', ['DELETE FROM t', 'WHERE id = 3']);
    Dene('Cok komut ve bos satir', 'select 1 from a;select 2 from b;' + sLineBreak + sLineBreak + 'select 3 from c;',
      ['SELECT 1', 'FROM a;', 'SELECT 2', 'FROM b;', '', 'SELECT 3', 'FROM c;']);
    Dene('UNION ALL', 'select a from t union all select a from u',
      ['SELECT a', 'FROM t', 'UNION ALL', 'SELECT a', 'FROM u']);
    Dene('Satir yorumu yerinde kalir', 'select a, -- ilk' + sLineBreak + 'b from t',
      ['SELECT a, -- ilk', '       b', 'FROM t']);
    Dene('Satir yorumundan sonra yeni satir', 'select a -- ilk' + sLineBreak + 'from t',
      ['SELECT a -- ilk', 'FROM t']);
    Dene('Blok yorum', 'select /* x  y */ a from t', ['SELECT /* x  y */ a', 'FROM t']);
    Dene('DDL bolunmez', 'create table t (a integer not null, b varchar(10))',
      ['CREATE table t (a integer not NULL, b varchar(10))']);
    Dene('CREATE VIEW icinde SELECT', 'create view v as select a from t',
      ['CREATE VIEW v AS', 'SELECT a', 'FROM t']);
    Dene('Sondaki bosluk ve satirlar atilir', 'select 1' + sLineBreak + sLineBreak, ['SELECT 1']);
    Kontrol('Anahtar listesi yoksa buyuk harf yapilmaz', SqlBicimle('select 1 from t', nil) = 'select 1' + sLineBreak + 'from t');
    Kararli('Ikinci bicimleme ayni', Uzun);
    Kararli('Ikinci bicimleme (komutlar)', 'select 1 from a;select 2 from b;' + sLineBreak + sLineBreak + 'select 3');
    AnlamAyni('Yalniz bosluk degisir', Uzun);
    AnlamAyni('Yalniz bosluk degisir (yorum, tirnak)',
      'select a, -- x' + sLineBreak + ' "B  c", ''d  e'' /* y  z */ from t where a<>1;insert into t values(1,2)');
  finally
    Anahtar.Free;
  end;
end;

var
  CiktiYolu: string;
begin
  Cikti := TStringList.Create;
  Hatalar := 0;
  try
    Hepsi;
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

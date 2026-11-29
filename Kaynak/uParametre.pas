{ uParametre.pas - Sorgudaki ":AD" parametreleri.

  Sorgu sekmesinde "SELECT * FROM MUSTERI WHERE ID = :ID" yazilip calistirilinca once ID'nin degeri sorulur,
  sonra :ID yazinin icinde degerle degistirilir ve komut oyle calisir. Boylece calisan SQL acikca gorulur
  (mesaj alanina yazilir); filtre satiri, disa aktarma ve plan ayni yaziyla calisir.

  Deger nasil yazilir: sayi (12, -3, 4.5) oldugu gibi; NULL yazilirsa NULL; geri kalan her sey tirnakli metin
  ('Ali', '2026-11-29'). Metnin icindeki tek tirnak iki yazilir.

  Tirnak, cift tirnakli ad ve yorum icindeki ':' parametre sayilmaz. CREATE / ALTER / RECREATE ve EXECUTE BLOCK
  komutlarinda hic aranmaz: orada ":ad" prosedur degiskenidir. }
unit uParametre;

interface

uses
  System.SysUtils, System.Classes, System.RegularExpressions;

{ Bu komutta parametre aranir mi? (CREATE, ALTER, RECREATE, EXECUTE BLOCK: hayir.) }
function ParametreAranirMi(const Komut: string): Boolean;

{ Komuttaki parametre adlarini (buyuk harfle, iki nokta olmadan) Adlar'a ekler; zaten varsa eklemez. }
procedure ParametreleriBul(const Komut: string; Adlar: TStrings);

{ Kullanicinin yazdigi degerin SQL yazisi: sayi aynen, NULL, ya da tirnakli metin. }
function ParametreDegeriSql(const Deger: string): string;

{ Komuttaki her :AD, Degerler'deki "AD=deger" satirinin SQL yazisiyla degisir. Degeri olmayan parametre oldugu gibi kalir. }
function ParametreleriYerlestir(const Komut: string; Degerler: TStrings): string;

implementation

function ParametreAranirMi(const Komut: string): Boolean;
begin
  Result := not TRegEx.IsMatch(Komut,
    '^\s*((--[^\n]*\n|/\*.*?\*/)\s*)*(CREATE|ALTER|RECREATE|EXECUTE\s+BLOCK)\b', [roIgnoreCase, roSingleLine]);
end;

function AdHarfi(C: Char; IlkHarf: Boolean): Boolean;
begin
  Result := CharInSet(C, ['A'..'Z', 'a'..'z', '_']) or (not IlkHarf and CharInSet(C, ['0'..'9', '$']));
end;

{ Ortak tarama: yorum ve tirnaklari atlar, her :AD icin Adlar'a ekler; Degerler verilmisse yerine degeri yazar. }
function Tara(const Komut: string; Adlar, Degerler: TStrings): string;
var
  i, Son, Boy, Sira: Integer;
  Tirnak: Char;
  Ad: string;
begin
  Result := '';
  Boy := Length(Komut);
  i := 1;
  while i <= Boy do
  begin
    if (Komut[i] = '-') and (i < Boy) and (Komut[i + 1] = '-') then
    begin
      Son := i;
      while (Son <= Boy) and (Komut[Son] <> #10) do
        Inc(Son);
      Result := Result + Copy(Komut, i, Son - i);
      i := Son;
    end
    else if (Komut[i] = '/') and (i < Boy) and (Komut[i + 1] = '*') then
    begin
      Son := Pos('*/', Komut, i + 2);
      if Son = 0 then
        Son := Boy
      else
        Inc(Son);
      Result := Result + Copy(Komut, i, Son - i + 1);
      i := Son + 1;
    end
    else if (Komut[i] = '''') or (Komut[i] = '"') then
    begin
      Tirnak := Komut[i];
      Son := Pos(Tirnak, Komut, i + 1);
      if Son = 0 then
        Son := Boy;
      Result := Result + Copy(Komut, i, Son - i + 1);
      i := Son + 1;
    end
    else if (Komut[i] = ':') and (i < Boy) and AdHarfi(Komut[i + 1], True) and
      ((i = 1) or not (AdHarfi(Komut[i - 1], False) or (Komut[i - 1] = ':'))) then
    begin
      Son := i + 1;
      while (Son <= Boy) and AdHarfi(Komut[Son], False) do
        Inc(Son);
      Ad := UpperCase(Copy(Komut, i + 1, Son - i - 1));
      if (Adlar <> nil) and (Adlar.IndexOf(Ad) < 0) then
        Adlar.Add(Ad);
      Sira := -1;
      if Degerler <> nil then
        Sira := Degerler.IndexOfName(Ad);
      if Sira >= 0 then
        Result := Result + ParametreDegeriSql(Degerler.ValueFromIndex[Sira])
      else
        Result := Result + Copy(Komut, i, Son - i);
      i := Son;
    end
    else
    begin
      Result := Result + Komut[i];
      Inc(i);
    end;
  end;
end;

procedure ParametreleriBul(const Komut: string; Adlar: TStrings);
begin
  if ParametreAranirMi(Komut) then
    Tara(Komut, Adlar, nil);
end;

function ParametreDegeriSql(const Deger: string): string;
begin
  if SameText(Trim(Deger), 'NULL') then
    Result := 'NULL'
  else if TRegEx.IsMatch(Deger, '^-?(0|[1-9][0-9]*)(\.[0-9]+)?$') then
    Result := Deger
  else
    Result := '''' + StringReplace(Deger, '''', '''''', [rfReplaceAll]) + '''';
end;

function ParametreleriYerlestir(const Komut: string; Degerler: TStrings): string;
begin
  if ParametreAranirMi(Komut) then
    Result := Tara(Komut, nil, Degerler)
  else
    Result := Komut;
end;

end.

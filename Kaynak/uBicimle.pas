{ uBicimle.pas - SQL bicimlendirme (Ctrl+Shift+F).

  Yalniz bosluk ve satir sonlarini degistirir; metin, tirnakli ad, yorum ve sayilara dokunmaz.
  Tek degisiklik: anahtar kelimeler (anahtar_kelimeler.txt) buyuk harf olur. Firebird'de tirnaksiz
  adlar buyuk/kucuk harfe duyarsiz oldugundan anlam degismez.

  Kurallar (hepsi basit ve sabit):
  - SELECT, FROM, WHERE, GROUP BY, ORDER BY, HAVING, UNION, JOIN (LEFT/RIGHT/INNER...), ROWS, PLAN,
    RETURNING her biri yeni satirda baslar; INSERT'te VALUES, UPDATE'te SET de.
  - WHERE/HAVING/JOIN icinde AND ve OR yeni satirda, iki bosluk girintili (BETWEEN ... AND bolunmez).
  - SELECT, FROM, GROUP BY, ORDER BY listelerinde ve UPDATE SET'te virgulden sonra yeni satir,
    alttaki oge ilkiyle hizali.
  - ";" sonrasi yeni satir (araya bos satir konmussa korunur).
  - Parantez icindeki hicbir sey bolunmez (alt sorgu tek satirda kalir).
  - Yorumlar oldugu yerde kalir; "--" yorumundan sonra yeni satir baslar.
  - Bosluk olmayan yere bosluk konmaz; virgulden sonra bosluk konur.

  Test edilen Firebird surumleri: 2.5, 3.0, 4.0, 5.0 (metin sunucuya gitmez, surumden bagimsiz). }
unit uBicimle;

interface

uses
  System.SysUtils, System.Classes;

{ Metni bicimlendirir. Anahtarlar: anahtar kelime listesi (nil olabilir; o zaman buyuk harf yapilmaz).
  Sonuca bos satir ya da satir sonu eklenmez. }
function SqlBicimle(const Metin: string; Anahtarlar: TStrings): string;

implementation

uses
  System.Character, System.Generics.Collections;

type
  TTur = (tKelime, tMetin, tYorumSatir, tYorumBlok, tIsaret);

  TParca = record
    Tur: TTur;
    Yazi: string;
    { Oncesinde bosluk var mi, kac yeni satir var. }
    Bosluk: Boolean;
    SatirSayisi: Integer;
  end;

  TBicimleyici = class
  private
    Parcalar: TList<TParca>;
    Kelimeler: THashSet<string>;
    Cikti: TStringBuilder;
    Onceki: TParca;
    OncekiKelime: string;
    IlkKelime: string;
    Klozur: string;
    SatirBasi: Boolean;
    ZorlaYeni: Boolean;
    SemiSonrasi: Boolean;
    DeyimBasi: Boolean;
    SelectGordu: Boolean;
    Between: Boolean;
    Derinlik: Integer;
    Girinti: Integer;
    Devam: Integer;
    DevamSonra: Integer;
    function BosluguGerekli(const P: TParca): Boolean;
    function DmlKipi: Boolean;
    function SonrakiKelime(Sira: Integer): string;
    procedure Parcala(const Metin: string);
    procedure Yaz(const P: TParca; const Yazi: string);
    procedure YeniSatir(Bosluk: Integer);
    procedure SatirBasiniKur(const P: TParca; Yorum: Boolean);
    procedure Baslat(const Ad: string; Hiza: Integer);
    procedure KlozurBelirle(Sira: Integer; const U: string);
    procedure Isle(Sira: Integer);
    procedure IsaretSonrasi(const Yazi: string);
  public
    constructor Create(const Metin: string; Anahtarlar: TStrings);
    destructor Destroy; override;
    function Calistir: string;
  end;

function SqlBicimle(const Metin: string; Anahtarlar: TStrings): string;
var
  B: TBicimleyici;
begin
  B := TBicimleyici.Create(Metin, Anahtarlar);
  try
    Result := B.Calistir;
  finally
    B.Free;
  end;
end;

function JoinOnEki(const Kelime: string): Boolean;
begin
  Result := (Kelime = 'INNER') or (Kelime = 'LEFT') or (Kelime = 'RIGHT') or (Kelime = 'FULL')
    or (Kelime = 'CROSS') or (Kelime = 'NATURAL') or (Kelime = 'OUTER');
end;

constructor TBicimleyici.Create(const Metin: string; Anahtarlar: TStrings);
var
  i: Integer;
  Kelime: string;
begin
  inherited Create;
  Parcalar := TList<TParca>.Create;
  Kelimeler := THashSet<string>.Create;
  Cikti := TStringBuilder.Create;
  if Anahtarlar <> nil then
    for i := 0 to Anahtarlar.Count - 1 do
    begin
      Kelime := UpperCase(Trim(Anahtarlar[i]));
      if (Kelime <> '') and (Pos(' ', Kelime) = 0) then
        Kelimeler.Add(Kelime);
    end;
  Parcala(Metin);
end;

destructor TBicimleyici.Destroy;
begin
  Cikti.Free;
  Kelimeler.Free;
  Parcalar.Free;
  inherited;
end;

{ Metni kelime, tirnakli yazi, yorum ve isaret parcalarina boler; aradaki bosluklari not eder. }
procedure TBicimleyici.Parcala(const Metin: string);
var
  i, n, Bas: Integer;
  C: Char;
  P: TParca;
begin
  n := Length(Metin);
  i := 1;
  while i <= n do
  begin
    P.Bosluk := False;
    P.SatirSayisi := 0;
    while (i <= n) and (Metin[i] <= ' ') do
    begin
      P.Bosluk := True;
      if Metin[i] = #10 then
        Inc(P.SatirSayisi);
      Inc(i);
    end;
    if i > n then
      Break;
    Bas := i;
    C := Metin[i];
    if (C = '-') and (i < n) and (Metin[i + 1] = '-') then
    begin
      while (i <= n) and (Metin[i] <> #13) and (Metin[i] <> #10) do
        Inc(i);
      P.Tur := tYorumSatir;
    end
    else if (C = '/') and (i < n) and (Metin[i + 1] = '*') then
    begin
      Inc(i, 2);
      while (i <= n) and not ((Metin[i] = '*') and (i < n) and (Metin[i + 1] = '/')) do
        Inc(i);
      if i <= n then
        Inc(i, 2);
      P.Tur := tYorumBlok;
    end
    else if (C = '''') or (C = '"') then
    begin
      Inc(i);
      while i <= n do
      begin
        if Metin[i] <> C then
          Inc(i)
        else if (i < n) and (Metin[i + 1] = C) then
          Inc(i, 2)
        else
        begin
          Inc(i);
          Break;
        end;
      end;
      P.Tur := tMetin;
    end
    else if C.IsLetterOrDigit or (C = '_') or (C = '$') then
    begin
      while (i <= n) and (Metin[i].IsLetterOrDigit or (Metin[i] = '_') or (Metin[i] = '$')) do
        Inc(i);
      P.Tur := tKelime;
    end
    else
    begin
      Inc(i);
      P.Tur := tIsaret;
    end;
    P.Yazi := Copy(Metin, Bas, i - Bas);
    Parcalar.Add(P);
  end;
end;

{ Satirin sagindaki bosluklari atip yeni satir acar, Bosluk kadar girinti koyar. }
procedure TBicimleyici.YeniSatir(Bosluk: Integer);
begin
  while (Cikti.Length > 0) and (Cikti.Chars[Cikti.Length - 1] = ' ') do
    Cikti.Length := Cikti.Length - 1;
  if (Cikti.Length > 0) and not SatirBasi then
    Cikti.Append(sLineBreak);
  Cikti.Append(StringOfChar(' ', Bosluk));
  SatirBasi := True;
end;

function TBicimleyici.BosluguGerekli(const P: TParca): Boolean;
begin
  if (Onceki.Tur = tIsaret) and ((Onceki.Yazi = '(') or (Onceki.Yazi = '.')) then
    Exit(False);
  if (P.Tur = tIsaret) and ((P.Yazi = ')') or (P.Yazi = ',') or (P.Yazi = ';') or (P.Yazi = '.')) then
    Exit(False);
  if (Onceki.Tur = tIsaret) and (Onceki.Yazi = ',') then
    Exit(True);
  Result := P.Bosluk;
end;

procedure TBicimleyici.Yaz(const P: TParca; const Yazi: string);
begin
  if not SatirBasi and BosluguGerekli(P) then
    Cikti.Append(' ');
  Cikti.Append(Yazi);
  SatirBasi := False;
  Onceki := P;
  if P.Tur = tKelime then
    OncekiKelime := UpperCase(P.Yazi)
  else
    OncekiKelime := '';
end;

{ Bekleyen yeni satir isteklerini (";" sonrasi, virgul, yeni bolum) yerine getirir. Yorum ayni satirda
  yazildiysa oldugu yerde kalir. }
procedure TBicimleyici.SatirBasiniKur(const P: TParca; Yorum: Boolean);
begin
  if Yorum and (P.SatirSayisi = 0) then
    Exit;
  if SemiSonrasi then
  begin
    YeniSatir(0);
    if P.SatirSayisi >= 2 then
      Cikti.Append(sLineBreak);
    SemiSonrasi := False;
    ZorlaYeni := False;
  end
  else if ZorlaYeni then
  begin
    YeniSatir(Devam);
    ZorlaYeni := False;
  end
  else if Yorum and not SatirBasi then
    YeniSatir(Devam);
end;

{ Yeni bolum (SELECT, FROM...) yeni satirda baslar; sonraki satirlar Hiza kadar girintili olur. }
procedure TBicimleyici.Baslat(const Ad: string; Hiza: Integer);
begin
  Klozur := Ad;
  Girinti := Hiza;
  ZorlaYeni := True;
  Devam := 0;
  DevamSonra := Hiza;
  Between := False;
end;

function TBicimleyici.DmlKipi: Boolean;
begin
  Result := SelectGordu or (IlkKelime = 'SELECT') or (IlkKelime = 'WITH') or (IlkKelime = 'INSERT')
    or (IlkKelime = 'UPDATE') or (IlkKelime = 'DELETE');
end;

function TBicimleyici.SonrakiKelime(Sira: Integer): string;
begin
  Result := '';
  if (Sira + 1 < Parcalar.Count) and (Parcalar[Sira + 1].Tur = tKelime) then
    Result := UpperCase(Parcalar[Sira + 1].Yazi);
end;

{ Parantez disindaki bir kelime yeni bolum baslatiyor mu? Baslatiyorsa Baslat'i cagirir. }
procedure TBicimleyici.KlozurBelirle(Sira: Integer; const U: string);
begin
  if U = 'SELECT' then
  begin
    SelectGordu := True;
    Baslat('SELECT', 7);
  end
  else if U = 'BETWEEN' then
    Between := True
  else if not DmlKipi then
    Exit
  else if (U = 'FROM') and (OncekiKelime <> 'DELETE') then
    Baslat('FROM', 5)
  else if U = 'WHERE' then
    Baslat('WHERE', 0)
  else if (U = 'GROUP') or (U = 'ORDER') then
    Baslat(U, 9)
  else if U = 'HAVING' then
    Baslat('HAVING', 0)
  else if (U = 'UNION') or (U = 'ROWS') or (U = 'PLAN') or (U = 'RETURNING') then
    Baslat('', 0)
  else if (U = 'VALUES') and (IlkKelime = 'INSERT') then
    Baslat('', 0)
  else if (U = 'SET') and (IlkKelime = 'UPDATE') then
    Baslat('SET', 4)
  else if U = 'JOIN' then
  begin
    if JoinOnEki(OncekiKelime) then
      Klozur := 'JOIN'
    else
      Baslat('JOIN', 0);
  end
  else if JoinOnEki(U) and (U <> 'OUTER') then
  begin
    { LEFT(...) gibi islevleri ayirmak icin ardindan JOIN ya da OUTER gelmeli. }
    if ((SonrakiKelime(Sira) = 'JOIN') or JoinOnEki(SonrakiKelime(Sira))) and not JoinOnEki(OncekiKelime) then
      Baslat('JOIN', 0);
  end
  else if ((U = 'AND') or (U = 'OR')) and ((Klozur = 'WHERE') or (Klozur = 'HAVING') or (Klozur = 'JOIN')) then
  begin
    if (U = 'AND') and Between then
      Between := False
    else
    begin
      ZorlaYeni := True;
      Devam := 2;
      DevamSonra := 2;
    end;
  end
  else if (U = 'INTO') and (IlkKelime <> 'INSERT') then
    Klozur := 'INTO';
end;

procedure TBicimleyici.IsaretSonrasi(const Yazi: string);
begin
  if Yazi = '(' then
    Inc(Derinlik)
  else if Yazi = ')' then
  begin
    if Derinlik > 0 then
      Dec(Derinlik);
  end
  else if Yazi = ',' then
  begin
    if (Derinlik = 0) and ((Klozur = 'SELECT') or (Klozur = 'FROM') or (Klozur = 'GROUP') or (Klozur = 'ORDER')
      or (Klozur = 'SET')) then
    begin
      ZorlaYeni := True;
      Devam := Girinti;
      DevamSonra := Girinti;
    end;
  end
  else if Yazi = ';' then
  begin
    SemiSonrasi := True;
    ZorlaYeni := False;
    DeyimBasi := True;
    SelectGordu := False;
    Between := False;
    Derinlik := 0;
    Klozur := '';
    IlkKelime := '';
    Girinti := 0;
    Devam := 0;
    DevamSonra := 0;
  end;
end;

procedure TBicimleyici.Isle(Sira: Integer);
var
  P: TParca;
  U, Yazi: string;
begin
  P := Parcalar[Sira];
  if (P.Tur = tYorumSatir) or (P.Tur = tYorumBlok) then
  begin
    SatirBasiniKur(P, True);
    Yaz(P, P.Yazi);
    if P.Tur = tYorumSatir then
      ZorlaYeni := True;
    Exit;
  end;
  U := '';
  if P.Tur = tKelime then
    U := UpperCase(P.Yazi);
  if DeyimBasi then
  begin
    IlkKelime := U;
    DeyimBasi := False;
  end;
  if (P.Tur = tKelime) and (Derinlik = 0) then
    KlozurBelirle(Sira, U);
  SatirBasiniKur(P, False);
  Yazi := P.Yazi;
  { Parametre adi (":ad") oldugu gibi kalir. }
  if (P.Tur = tKelime) and Kelimeler.Contains(U)
    and not ((Onceki.Tur = tIsaret) and (Onceki.Yazi = ':') and not P.Bosluk) then
    Yazi := U;
  Yaz(P, Yazi);
  Devam := DevamSonra;
  if P.Tur = tIsaret then
    IsaretSonrasi(P.Yazi);
end;

function TBicimleyici.Calistir: string;
var
  i: Integer;
begin
  SatirBasi := True;
  DeyimBasi := True;
  for i := 0 to Parcalar.Count - 1 do
    Isle(i);
  Result := TrimRight(Cikti.ToString);
end;

end.

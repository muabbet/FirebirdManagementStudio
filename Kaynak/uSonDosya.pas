unit uSonDosya;

{ Son acilan / kaydedilen .sql dosyalari: veri klasorundeki sondosyalar.txt, en yeni ustte, en cok 10 yol.
  Yalniz yollar saklanir; liste dosyalara dokunmaz. }

interface

procedure SonDosyaEkle(const Yol: string);
{ Diskte hala duran dosyalar. }
function SonDosyalar: TArray<string>;

implementation

uses
  System.SysUtils, System.IOUtils, uDil;

const
  EN_COK = 10;

function ListeDosyasi: string;
begin
  Result := TPath.Combine(UygulamaVeriKlasoru, 'sondosyalar.txt');
end;

procedure SonDosyaEkle(const Yol: string);
var
  Liste: TArray<string>;
  Eski: string;
begin
  Liste := [ExpandFileName(Yol)];
  try
    if TFile.Exists(ListeDosyasi) then
      for Eski in TFile.ReadAllLines(ListeDosyasi, TEncoding.UTF8) do
        if (Eski <> '') and not SameText(Eski, Liste[0]) and (Length(Liste) < EN_COK) then
          Liste := Liste + [Eski];
    TFile.WriteAllLines(ListeDosyasi, Liste, TEncoding.UTF8);
  except
    { Liste yazilamazsa dosya acma yine calisir. }
  end;
end;

function SonDosyalar: TArray<string>;
var
  Yol: string;
begin
  Result := nil;
  try
    if TFile.Exists(ListeDosyasi) then
      for Yol in TFile.ReadAllLines(ListeDosyasi, TEncoding.UTF8) do
        if (Yol <> '') and TFile.Exists(Yol) then
          Result := Result + [Yol];
  except
    Result := nil;
  end;
end;

end.

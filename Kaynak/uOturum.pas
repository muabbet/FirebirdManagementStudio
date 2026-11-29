{ uOturum.pas - Son oturumu kaydetme ve okuma (7w-8).
  Program kapanirken acik baglantilar ve sekmeler (sorgu ve tablo veri sekmeleri) oturum.json dosyasina
  yazilir; program acilinca kullaniciya sorulur, evet derse ana pencere geri getirir.
  Kurallar:
    - Dosyasi olan sorgu sekmesinde yalniz dosya yolu yazilir (acilista dosyadan okunur).
    - Dosyasi olmayan sorgu sekmesinin yazisi dosyaya yazilir; bos yazi ve sifre iceren yazi (PASSWORD) yazilmaz.
    - Hicbir sorgu kendiliginden calistirilmaz (bu unit yalniz dosyayi okur/yazar).
    - Dosya bozuksa silinmez, yanina tasinir. }
unit uOturum;

interface

type
  TOturumSekmesi = record
    Tur: string;       { 'sorgu' ya da 'tablo' }
    Baglanti: string;
    Tablo: string;     { tablo sekmesi icin }
    Dosya: string;     { sorgu sekmesinin .sql dosyasi (varsa) }
    Metin: string;     { dosyasi olmayan sorgu sekmesinin yazisi }
    Aktif: Boolean;    { program kapanirken one olan sekme }
  end;

  TOturum = record
    Baglantilar: TArray<string>;
    Sekmeler: TArray<TOturumSekmesi>;
  end;

const
  OTURUM_SORGU = 'sorgu';
  OTURUM_TABLO = 'tablo';

var
  { Bos degilse oturum bu dosyaya yazilir (testler icin). Bos ise uygulama veri klasoru kullanilir. }
  OturumDosyasiOzel: string;

{ Sorgu sekmesi oturuma yazilabilir mi: dosyasi varsa her zaman; yoksa yazi bos degil ve sifre icermiyorsa. }
function SorguSekmesiYazilir(const Dosya, Metin: string): Boolean;
{ Oturumu dosyaya yazar (onceki oturumun yerine gecer). }
procedure OturumuYaz(const Oturum: TOturum);
{ Kayitli oturumu okur. Dosya yoksa, bozuksa ya da icinde baglanti yoksa False doner. }
function OturumuOku(out Oturum: TOturum): Boolean;

implementation

uses
  System.SysUtils, System.Classes, System.Generics.Collections, System.IOUtils, System.JSON, System.StrUtils, uDil;

function DosyaYolu: string;
begin
  if OturumDosyasiOzel <> '' then
    Result := OturumDosyasiOzel
  else
    Result := TPath.Combine(UygulamaVeriKlasoru, 'oturum.json');
end;

function SorguSekmesiYazilir(const Dosya, Metin: string): Boolean;
begin
  if Dosya <> '' then
    Exit(True);
  Result := (Trim(Metin) <> '') and not ContainsText(Metin, 'PASSWORD');
end;

procedure OturumuYaz(const Oturum: TOturum);
var
  Kok, Nesne: TJSONObject;
  Dizi: TJSONArray;
  Ad, Gecici: string;
  Sekme: TOturumSekmesi;
begin
  Kok := TJSONObject.Create;
  try
    Dizi := TJSONArray.Create;
    Kok.AddPair('baglantilar', Dizi);
    for Ad in Oturum.Baglantilar do
      Dizi.Add(Ad);
    Dizi := TJSONArray.Create;
    Kok.AddPair('sekmeler', Dizi);
    for Sekme in Oturum.Sekmeler do
    begin
      Nesne := TJSONObject.Create;
      Nesne.AddPair('tur', Sekme.Tur);
      Nesne.AddPair('baglanti', Sekme.Baglanti);
      if Sekme.Tur = OTURUM_TABLO then
        Nesne.AddPair('tablo', Sekme.Tablo)
      else if Sekme.Dosya <> '' then
        Nesne.AddPair('dosya', Sekme.Dosya)
      else
        Nesne.AddPair('metin', Sekme.Metin);
      if Sekme.Aktif then
        Nesne.AddPair('aktif', TJSONBool.Create(True));
      Dizi.AddElement(Nesne);
    end;
    ForceDirectories(ExtractFilePath(DosyaYolu));
    Gecici := DosyaYolu + '.tmp';
    TFile.WriteAllText(Gecici, Kok.Format(2), TEncoding.UTF8);
    if TFile.Exists(DosyaYolu) then
      TFile.Delete(DosyaYolu);
    TFile.Move(Gecici, DosyaYolu);
  finally
    Kok.Free;
  end;
end;

function Metin(Nesne: TJSONObject; const Ad: string): string;
begin
  Result := '';
  if Nesne.GetValue(Ad) <> nil then
    Result := Nesne.GetValue(Ad).Value;
end;

function OturumuOku(out Oturum: TOturum): Boolean;
var
  Deger: TJSONValue;
  Kok, Nesne: TJSONObject;
  Dizi: TJSONArray;
  i: Integer;
  Sekme: TOturumSekmesi;
begin
  Oturum.Baglantilar := nil;
  Oturum.Sekmeler := nil;
  Result := False;
  if not TFile.Exists(DosyaYolu) then
    Exit;
  Deger := TJSONObject.ParseJSONValue(TFile.ReadAllText(DosyaYolu, TEncoding.UTF8));
  if not (Deger is TJSONObject) then
  begin
    Deger.Free;
    TFile.Move(DosyaYolu, DosyaYolu + '.bozuk-' + FormatDateTime('yyyymmdd-hhnnss', Now));
    Exit;
  end;
  Kok := TJSONObject(Deger);
  try
    if Kok.GetValue('baglantilar') is TJSONArray then
    begin
      Dizi := TJSONArray(Kok.GetValue('baglantilar'));
      for i := 0 to Dizi.Count - 1 do
        if Trim(Dizi.Items[i].Value) <> '' then
          Oturum.Baglantilar := Oturum.Baglantilar + [Dizi.Items[i].Value];
    end;
    if Kok.GetValue('sekmeler') is TJSONArray then
    begin
      Dizi := TJSONArray(Kok.GetValue('sekmeler'));
      for i := 0 to Dizi.Count - 1 do
      begin
        if not (Dizi.Items[i] is TJSONObject) then
          Continue;
        Nesne := TJSONObject(Dizi.Items[i]);
        Sekme.Tur := Metin(Nesne, 'tur');
        Sekme.Baglanti := Metin(Nesne, 'baglanti');
        Sekme.Tablo := Metin(Nesne, 'tablo');
        Sekme.Dosya := Metin(Nesne, 'dosya');
        Sekme.Metin := Metin(Nesne, 'metin');
        Sekme.Aktif := Nesne.GetValue('aktif') is TJSONTrue;
        { Bilinmeyen tur ya da eksik bilgili satir yok sayilir. }
        if Sekme.Baglanti = '' then
          Continue;
        if (Sekme.Tur = OTURUM_TABLO) and (Sekme.Tablo = '') then
          Continue;
        if (Sekme.Tur = OTURUM_SORGU) and not SorguSekmesiYazilir(Sekme.Dosya, Sekme.Metin) then
          Continue;
        if (Sekme.Tur <> OTURUM_TABLO) and (Sekme.Tur <> OTURUM_SORGU) then
          Continue;
        Oturum.Sekmeler := Oturum.Sekmeler + [Sekme];
      end;
    end;
  finally
    Kok.Free;
  end;
  Result := Length(Oturum.Baglantilar) > 0;
end;

end.

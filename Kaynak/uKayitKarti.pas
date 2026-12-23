{ uKayitKarti.pas - Kayit karti (7w-9): gridde secili tek kaydin kolonlarini alt alta gosterilecek satirlara cevirir.
  Yalniz okur; veri kumesinin imleci disinda hicbir seye dokunmaz. Pencere: fKayitKarti. }
unit uKayitKarti;

interface

uses
  Data.DB;

type
  TKartSatiri = record
    Ad: string;
    Deger: string;     { tam deger (NULL ise bos) }
    Bos: Boolean;      { NULL }
    Ikili: Boolean;    { ikili BLOB: Deger yerine boyut yazisi gosterilir }
    Boyut: Integer;    { ikili BLOB'un bayt sayisi }
  end;

const
  { Listede tek satira sigacak en uzun yazi; tamami alttaki kutuda gorunur. }
  KART_KISA_UZUNLUK = 200;

{ Veri kumesinin bulundugu kaydin her alani icin bir satir (gorunen alanlar, sirasiyla). }
function KartSatirlari(Veri: TDataSet): TArray<TKartSatiri>;
{ Listede gosterilecek tek satirlik yazi: satir sonlari bosluk olur, uzunsa kisaltilir ("..." eklenir). }
function TekSatir(const Metin: string): string;
{ Kolon adinda Yazi gecen satirlar (buyuk kucuk harf fark etmez; Yazi bos ise hepsi). BosGizle: NULL olanlar atlanir. }
function KartSuz(const Satirlar: TArray<TKartSatiri>; const Yazi: string; BosGizle: Boolean = False): TArray<TKartSatiri>;
{ "Tumunu kopyala": her alan bir satir, "AD<sekme>deger" (NULL yazisi verilir). Satir sonlari deger icinde kalir. }
function KartMetni(const Satirlar: TArray<TKartSatiri>; const NullYazisi, IkiliYazisi: string): string;

{ Alanin degerini dosyaya yazar: ikili BLOB bayt bayt, digerleri imsiz UTF-8 yazi. NULL ise bos dosya. }
procedure DegeriDosyayaYaz(Alan: TField; const Yol: string);

implementation

uses
  System.SysUtils, System.StrUtils, System.IOUtils, uAktar;

procedure DegeriDosyayaYaz(Alan: TField; const Yol: string);
begin
  if Alan.IsNull then
    TFile.WriteAllBytes(Yol, nil)
  else if AlanIkiliMi(Alan) then
    TFile.WriteAllBytes(Yol, Alan.AsBytes)
  else
    TFile.WriteAllBytes(Yol, TEncoding.UTF8.GetBytes(Alan.AsString));
end;

function KartSatirlari(Veri: TDataSet): TArray<TKartSatiri>;
var
  i: Integer;
  Alan: TField;
  Satir: TKartSatiri;
begin
  Result := nil;
  if (Veri = nil) or not Veri.Active or Veri.IsEmpty then
    Exit;
  for i := 0 to Veri.FieldCount - 1 do
  begin
    Alan := Veri.Fields[i];
    if not Alan.Visible then
      Continue;
    Satir := Default(TKartSatiri);
    Satir.Ad := Alan.FieldName;
    Satir.Bos := Alan.IsNull;
    Satir.Ikili := AlanIkiliMi(Alan);
    if not Satir.Bos then
    begin
      if Satir.Ikili then
        Satir.Boyut := Length(Alan.AsBytes)
      else
        Satir.Deger := Alan.AsString;
    end;
    Result := Result + [Satir];
  end;
end;

function KartSuz(const Satirlar: TArray<TKartSatiri>; const Yazi: string; BosGizle: Boolean): TArray<TKartSatiri>;
var
  Satir: TKartSatiri;
begin
  Result := nil;
  for Satir in Satirlar do
    if ((Yazi = '') or ContainsText(Satir.Ad, Yazi)) and not (BosGizle and Satir.Bos) then
      Result := Result + [Satir];
end;

function TekSatir(const Metin: string): string;
begin
  Result := StringReplace(Metin, #13#10, ' ', [rfReplaceAll]);
  Result := StringReplace(Result, #10, ' ', [rfReplaceAll]);
  Result := StringReplace(Result, #13, ' ', [rfReplaceAll]);
  Result := StringReplace(Result, #9, ' ', [rfReplaceAll]);
  if Length(Result) > KART_KISA_UZUNLUK then
    Result := Copy(Result, 1, KART_KISA_UZUNLUK) + '...';
end;

function KartMetni(const Satirlar: TArray<TKartSatiri>; const NullYazisi, IkiliYazisi: string): string;
var
  Satir: TKartSatiri;
  Deger: string;
begin
  Result := '';
  for Satir in Satirlar do
  begin
    if Satir.Bos then
      Deger := NullYazisi
    else if Satir.Ikili then
      Deger := Format(IkiliYazisi, [Satir.Boyut])
    else
      Deger := Satir.Deger;
    Result := Result + Satir.Ad + #9 + Deger + #13#10;
  end;
end;

end.

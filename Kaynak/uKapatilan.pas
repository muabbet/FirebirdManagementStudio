{ uKapatilan.pas - Kapatilan sorgu sekmelerinin bellekteki listesi (Ctrl+Shift+T ile geri acma).

  Yalniz bellekte durur, diske yazilmaz; program kapaninca gider. En cok KAPATILAN_EN_COK sekme tutulur,
  en son kapatilan ilk geri gelir. Bos yazili sekme saklanmaz. }
unit uKapatilan;

interface

const
  KAPATILAN_EN_COK = 10;

type
  TKapatilanSekme = record
    BaglantiAd: string;
    Metin: string;
    { Yalniz dosyasi degismemis sekmede dolu; kaydedilmeden kapatilan yazi dosyasiz geri gelir (dosya ezilmesin). }
    Dosya: string;
  end;

procedure KapatilaniSakla(const BaglantiAd, Metin, Dosya: string);
{ En son kapatilani verir ama listeden cikarmaz; liste bossa False. }
function KapatilanSonuncu(out Sekme: TKapatilanSekme): Boolean;
procedure KapatilanSonuncuyuCikar;
function KapatilanSayisi: Integer;

implementation

uses
  System.SysUtils, System.Generics.Collections;

var
  Liste: TList<TKapatilanSekme>;

procedure KapatilaniSakla(const BaglantiAd, Metin, Dosya: string);
var
  Sekme: TKapatilanSekme;
begin
  if Trim(Metin) = '' then
    Exit;
  Sekme.BaglantiAd := BaglantiAd;
  Sekme.Metin := Metin;
  Sekme.Dosya := Dosya;
  Liste.Add(Sekme);
  while Liste.Count > KAPATILAN_EN_COK do
    Liste.Delete(0);
end;

function KapatilanSonuncu(out Sekme: TKapatilanSekme): Boolean;
begin
  Sekme := Default(TKapatilanSekme);
  Result := Liste.Count > 0;
  if Result then
    Sekme := Liste.Last;
end;

procedure KapatilanSonuncuyuCikar;
begin
  if Liste.Count > 0 then
    Liste.Delete(Liste.Count - 1);
end;

function KapatilanSayisi: Integer;
begin
  Result := Liste.Count;
end;

initialization
  Liste := TList<TKapatilanSekme>.Create;

finalization
  Liste.Free;

end.

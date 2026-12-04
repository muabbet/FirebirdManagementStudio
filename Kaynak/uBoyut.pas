{ uBoyut.pas - Veritabani boyut raporu (7w-13). Yalniz okur.
  Dosya boyutu: MON$ sayfa sayisi x sayfa boyutu (uVeritabaniOzellik). Tablo basina: kayit sayisi (COUNT(*), sunucuda),
  kolon sayisi ve index sayisi; kayit sayisina gore buyukten kucuge siralanir. Kayit sayisi okunamazsa (yetki vb.) -1 yazilir.
  Test edilen Firebird surumleri: 3.0.14, 4.0.7 (BoyutTest) }
unit uBoyut;

interface

uses
  System.SysUtils, uBaglanti;

type
  TTabloBoyutu = record
    Ad: string;
    { COUNT(*) sonucu; okunamadiysa -1 }
    Kayit: Int64;
    KolonSayisi: Integer;
    IndexSayisi: Integer;
  end;

  TBoyutRaporu = record
    { Sayfa sayisi x sayfa boyutu; MON$ okunamadiysa 0 }
    DosyaBayt: Int64;
    Tablolar: TArray<TTabloBoyutu>;
  end;

{ Raporu okur. Her tablo icin ayri COUNT(*) calisir; cok buyuk tablolarda biraz surebilir. }
function BoyutRaporuOku(Bag: TAcikBaglanti): TBoyutRaporu;

{ Bayt sayisini "12,3 MB" gibi yazar. }
function BaytMetni(Bayt: Int64): string;

implementation

uses
  System.Generics.Collections, System.Generics.Defaults, FireDAC.Comp.Client,
  uMetadata, uSorgu, uVeritabaniOzellik;

function BaytMetni(Bayt: Int64): string;
begin
  if Bayt < 1024 then
    Result := IntToStr(Bayt) + ' B'
  else if Bayt < 1024 * 1024 then
    Result := FormatFloat('0.0', Bayt / 1024) + ' KB'
  else if Bayt < Int64(1024) * 1024 * 1024 then
    Result := FormatFloat('0.0', Bayt / (1024 * 1024)) + ' MB'
  else
    Result := FormatFloat('0.00', Bayt / (Int64(1024) * 1024 * 1024)) + ' GB';
end;

function BoyutRaporuOku(Bag: TAcikBaglanti): TBoyutRaporu;
var
  Ozet: TArray<TTabloOzeti>;
  Indexler: TDictionary<string, Integer>;
  Sorgu: TFDQuery;
  Liste: TList<TTabloBoyutu>;
  Satir: TTabloBoyutu;
  O: TVeritabaniOzellikleri;
  i, Sayi: Integer;
begin
  Result := Default(TBoyutRaporu);
  O := OzellikleriOku(Bag);
  if not O.Okunamadi then
    Result.DosyaBayt := O.SayfaSayisi * O.SayfaBoyutu;
  Indexler := TDictionary<string, Integer>.Create;
  Liste := TList<TTabloBoyutu>.Create;
  try
    Sorgu := TFDQuery.Create(nil);
    try
      Sorgu.Connection := Bag.Baglanti;
      Sorgu.SQL.Text := 'select rdb$relation_name, count(*) from rdb$indices ' +
        'where coalesce(rdb$system_flag, 0) = 0 group by rdb$relation_name';
      Sorgu.Open;
      while not Sorgu.Eof do
      begin
        Indexler.AddOrSetValue(Trim(Sorgu.Fields[0].AsString), Sorgu.Fields[1].AsInteger);
        Sorgu.Next;
      end;
    finally
      Sorgu.Free;
    end;
    Ozet := TabloOzetleriniOku(Bag);
    for i := 0 to High(Ozet) do
    begin
      Satir.Ad := Ozet[i].Ad;
      Satir.KolonSayisi := Ozet[i].AlanSayisi;
      if Indexler.TryGetValue(Ozet[i].Ad, Sayi) then
        Satir.IndexSayisi := Sayi
      else
        Satir.IndexSayisi := 0;
      try
        Satir.Kayit := KayitSayisi(Bag, Ozet[i].Ad, '');
      except
        Satir.Kayit := -1;
      end;
      Liste.Add(Satir);
    end;
    Liste.Sort(TComparer<TTabloBoyutu>.Construct(
      function(const A, B: TTabloBoyutu): Integer
      begin
        if A.Kayit > B.Kayit then
          Result := -1
        else if A.Kayit < B.Kayit then
          Result := 1
        else
          Result := CompareText(A.Ad, B.Ad);
      end));
    Result.Tablolar := Liste.ToArray;
  finally
    Liste.Free;
    Indexler.Free;
  end;
end;

end.

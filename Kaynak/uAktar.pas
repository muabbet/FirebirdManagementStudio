{ uAktar.pas - Sonucu CSV dosyasina aktarma (Asama 3b).

  Hedeflenen Firebird surumleri: 2.5, 3.0, 4.0, 5.0
  Denenen Firebird surumleri: 5.0.4 (2.5.9 sunucuda sahibi deneyecek; 3.0 ve 4.0 henuz denenmedi)

  Disa aktarma, sonucu ureten SELECT'i yeniden calistirir: ayni baglantida, YENI ve SALT OKUNUR bir islemle.
  Satirlar bellekte biriktirilmez, tek tek dosyaya yazilir; bellek satir sayisina bagli buyumez.
  Windows'a bagli tek sey liste ayraci ve ondalik ayracidir (WindowsCsvSecenekleri). }
unit uAktar;

interface

uses
  System.SysUtils, System.Classes, Data.DB, FireDAC.Comp.Client, uBaglanti;

const
  { Excel bir sayfada en fazla bu kadar veri satiri (baslik haric) acabilir. }
  EXCEL_SATIR_SINIRI = 1048575;
  { INSERT script sorgu editorune konur; editor cok buyuk metinde yavaslar, bu yuzden sinir var. }
  INSERT_SATIR_SINIRI = 50000;

type
  { INSERT script'in acilacagi yeni sorgu sekmesini ana pencere acar. }
  TScriptAcici = procedure(const BaglantiAd, Metin: string) of object;

  TCsvSecenekleri = record
    Ayrac: Char;
    Ondalik: Char;
  end;

  { Satirlar yazilirken sik sik cagrilir. Iptal True yapilirsa aktarma durur. }
  TCsvIlerlemesi = procedure(SatirSayisi: Int64; var Iptal: Boolean) of object;

{ Kullanicinin Windows liste ayraci ve ondalik ayraci. Liste ayraci bos ya da ondalik ayraciyla ayniysa ';' olur. }
function WindowsCsvSecenekleri: TCsvSecenekleri;

{ "tablo_20260101_120000.csv" gibi varsayilan dosya adi (dosya adinda olmaz denen karakterler '_' olur). }
function VarsayilanCsvAdi(const Ad: string): string;

{ Sql'i yeni, salt okunur bir islemle yeniden calistirir ve tum satirlari CSV olarak Yazici'ya yazar
  (UTF-8 BOM'u kodlamayi kuran cagirandadir). Ilk satir kolon adlaridir. SatirSayisi baslik haric yazilan satirdir.
  Ikili BLOB kolonlari bos yazilir; ikili kolon atlandiysa ve/veya Excel siniri asildiysa Uyarilar'a cumle eklenir.
  Iptalde False doner; yazilan kisim tam satirlardan olusur. Hata istisna olarak firlar
  (cagiran AktarmaHatasiniCevir ile gosterir). }
{ Degeri CSV alani olarak yazar: ayrac, tirnak ya da satir sonu iceriyorsa tirnaklanir. }
function CsvAlani(const Deger: string; Ayrac: Char): string;

function CsvAktar(Bag: TAcikBaglanti; const Sql: string; Yazici: TTextWriter; const Secenekler: TCsvSecenekleri;
  Uyarilar: TStrings; Ilerleme: TCsvIlerlemesi; out SatirSayisi: Int64): Boolean;

{ Sql'in sonucunu "INSERT INTO Tablo (...) VALUES (...);" satirlari olarak Yazici'ya yazar (satir basina bir komut;
  ayni salt okunur islem, parca parca okuma). En cok INSERT_SATIR_SINIRI satir yazilir, fazlasi icin Uyarilar'a cumle
  eklenir. Ikili BLOB degerleri NULL yazilir (uyari eklenir). Iptalde False doner. Komut CALISTIRILMAZ. }
function InsertScriptiUret(Bag: TAcikBaglanti; const Sql, Tablo: string; Yazici: TTextWriter;
  Uyarilar: TStrings; Ilerleme: TCsvIlerlemesi; out SatirSayisi: Int64): Boolean;

{ JSON metni: tirnak, ters bolu ve kontrol karakterleri kacirilir, cift tirnak icinde doner. }
function JsonYazisi(const Metin: string): string;

{ Alanin gecerli satirdaki degeri JSON degeri olarak (sayi, "yazi", ISO tarih, true/false, null; ikili BLOB null). }
function JsonAlanDegeri(Alan: TField): string;

{ Sql'i yeni, salt okunur bir islemle yeniden calistirir ve tum satirlari JSON dizisi olarak Yazici'ya yazar. }
function JsonAktar(Bag: TAcikBaglanti; const Sql: string; Yazici: TTextWriter; Uyarilar: TStrings;
  Ilerleme: TCsvIlerlemesi; out SatirSayisi: Int64): Boolean;

{ Sql'in tum satirlarini tek bir HTML tablosu olarak yazar (tarayicida acilir, Word'e yapistirilabilir; JavaScript yok).
  NULL gri, ikili BLOB "(ikili veri)" yazilir. Iptalde False doner. }
function HtmlAktar(Bag: TAcikBaglanti; const Sql: string; Yazici: TTextWriter; Uyarilar: TStrings;
  Ilerleme: TCsvIlerlemesi; out SatirSayisi: Int64): Boolean;

{ HTML icin ozel karakterleri kacisli yazar; satir sonu <br> olur. }
function HtmlYazisi(const Metin: string): string;

{ Sql'i yeni, salt okunur, anlik goruntulu bir islemle acar (Islem ve Sorgu cagiranin, o serbest birakir; once
  Sorgu.Free, sonra Islem.Rollback ve Islem.Free). CSV, INSERT script ve veri farki ayni yolu kullanir. }
procedure SaltOkunurSorguAc(Bag: TAcikBaglanti; const Sql: string; Islem: TFDTransaction; Sorgu: TFDQuery);

{ Alanin gecerli satirdaki degeri SQL degeri olarak: NULL, 'metin' (kesme isareti ikiye katlanir), sayi, 'tarih'.
  Ikili BLOB her zaman NULL doner (AlanIkiliMi ile ayrica sorulur). Iki degerin ayni olup olmadigini bakmak icin de kullanilir. }
function AlanSqlDegeri(Alan: TField): string;

{ Alan ikili BLOB mu (SQL degeri olarak yazilamaz)? }
function AlanIkiliMi(Alan: TField): Boolean;

{ Aktarma hatasini anlasilir cumleye cevirir: dosya sorunlari (klasor yok, disk dolu, dosya acik) icin
  kendi cumlemiz, veritabani hatalari icin uBaglanti.HataMetniniCevir. }
function AktarmaHatasiniCevir(Hata: Exception): string;

implementation

uses
  Winapi.Windows, System.Math, Data.FmtBcd,
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Param, FireDAC.Stan.Error,
  FireDAC.DatS, FireDAC.Phys.Intf, FireDAC.DApt.Intf, FireDAC.Comp.DataSet,
  uDil, uSorgu;

const
  { Ekrandaki sonuc 500'er satir cekilir; aktarma da ayni buyuklukte parcalarla okur. }
  OKUMA_PARCASI = 500;
  { Ilerleme geri cagrisi bu kadar satirda bir cagrilir. }
  ILERLEME_ARALIGI = 100;

type
  TKolonTuru = (ktMetin, ktTamSayi, ktKayan, ktTekKayan, ktBcd, ktTarih, ktSaat, ktZaman, ktMantik,
    ktMetinBlob, ktIkili);

function YerelBilgi(Tur: LCTYPE): string;
var
  Tampon: array[0..15] of Char;
begin
  Result := '';
  if GetLocaleInfo(LOCALE_USER_DEFAULT, Tur, Tampon, Length(Tampon)) > 0 then
    Result := Tampon;
end;

function WindowsCsvSecenekleri: TCsvSecenekleri;
var
  Ayrac, Ondalik: string;
begin
  Ayrac := YerelBilgi(LOCALE_SLIST);
  Ondalik := YerelBilgi(LOCALE_SDECIMAL);
  if Length(Ondalik) = 1 then
    Result.Ondalik := Ondalik[1]
  else
    Result.Ondalik := ',';
  if (Length(Ayrac) = 1) and (Ayrac[1] <> Result.Ondalik) then
    Result.Ayrac := Ayrac[1]
  else
    Result.Ayrac := ';';
  { Ondalik ayrac ';' ise (cok olagandisi) ayrac ile cakismasin diye ayrac ',' olur. }
  if Result.Ayrac = Result.Ondalik then
    Result.Ayrac := ',';
end;

function VarsayilanCsvAdi(const Ad: string): string;
const
  OLMAZ = '\/:*?"<>|';
var
  i: Integer;
begin
  Result := Ad;
  for i := 1 to Length(Result) do
    if (Pos(Result[i], OLMAZ) > 0) or (Result[i] < ' ') then
      Result[i] := '_';
  Result := Result + '_' + FormatDateTime('yyyymmdd_hhnnss', Now) + '.csv';
end;

{ Ayrac, " veya satir sonu iceren deger "..." icine alinir, icindeki " ikiye katlanir. }
function CsvAlani(const Deger: string; Ayrac: Char): string;
begin
  if (Pos(Ayrac, Deger) > 0) or (Pos('"', Deger) > 0) or (Pos(#13, Deger) > 0) or (Pos(#10, Deger) > 0) then
    Result := '"' + StringReplace(Deger, '"', '""', [rfReplaceAll]) + '"'
  else
    Result := Deger;
end;

{ Kayan noktali sayiyi bilimsel gosterim (1E+05) kullanmadan yazar. Basamak: anlamli hane sayisi
  (FLOAT icin 7, DOUBLE icin 15; 0.1 degeri 0.10000000000000001 gibi gurultuyle cikmasin). }
function KayanYaz(Deger: Double; Basamak: Integer; Ondalik: Char): string;
var
  Kayit: TFloatRec;
  Genis: Extended;
  Rakamlar: string;
  Us, i: Integer;
begin
  if IsNaN(Deger) or IsInfinite(Deger) then
    Exit('');
  Genis := Deger;
  FloatToDecimal(Kayit, Genis, fvExtended, Basamak, 9999);
  Rakamlar := '';
  i := 0;
  while (i < Length(Kayit.Digits)) and (Kayit.Digits[i] <> 0) do
  begin
    Rakamlar := Rakamlar + Chr(Kayit.Digits[i]);
    Inc(i);
  end;
  while (Rakamlar <> '') and (Rakamlar[Length(Rakamlar)] = '0') do
    Delete(Rakamlar, Length(Rakamlar), 1);
  if Rakamlar = '' then
    Exit('0');
  { Deger = 0.RAKAMLAR x 10^Us }
  Us := Kayit.Exponent;
  if Us <= 0 then
    Result := '0' + Ondalik + StringOfChar('0', -Us) + Rakamlar
  else if Us >= Length(Rakamlar) then
    Result := Rakamlar + StringOfChar('0', Us - Length(Rakamlar))
  else
    Result := Copy(Rakamlar, 1, Us) + Ondalik + Copy(Rakamlar, Us + 1, MaxInt);
  if Kayit.Negative then
    Result := '-' + Result;
end;

function KolonTuruBul(Alan: TField): TKolonTuru;
begin
  case Alan.DataType of
    ftSmallint, ftInteger, ftLargeint, ftWord, ftShortint, ftByte, ftLongWord, ftAutoInc:
      Result := ktTamSayi;
    ftFloat, ftExtended:
      Result := ktKayan;
    ftSingle:
      Result := ktTekKayan;
    ftBCD, ftFMTBCD, ftCurrency:
      Result := ktBcd;
    ftDate:
      Result := ktTarih;
    ftTime:
      Result := ktSaat;
    ftDateTime, ftTimeStamp:
      Result := ktZaman;
    ftBoolean:
      Result := ktMantik;
    ftMemo, ftWideMemo, ftFmtMemo:
      Result := ktMetinBlob;
    ftBlob, ftGraphic, ftTypedBinary, ftBytes, ftVarBytes, ftOraBlob, ftOraClob:
      Result := ktIkili;
  else
    Result := ktMetin;
  end;
end;

function DegeriYaz(Alan: TField; Tur: TKolonTuru; const Bicim: TFormatSettings): string;
begin
  if Alan.IsNull then
    Exit('');
  case Tur of
    ktTamSayi:
      Result := IntToStr(Alan.AsLargeInt);
    ktKayan:
      Result := KayanYaz(Alan.AsFloat, 15, Bicim.DecimalSeparator);
    ktTekKayan:
      Result := KayanYaz(Alan.AsFloat, 7, Bicim.DecimalSeparator);
    ktBcd:
      Result := BcdToStr(Alan.AsBCD, Bicim);
    ktTarih:
      Result := FormatDateTime('yyyy-mm-dd', Alan.AsDateTime, Bicim);
    ktSaat:
      Result := FormatDateTime('hh:nn:ss', Alan.AsDateTime, Bicim);
    ktZaman:
      Result := FormatDateTime('yyyy-mm-dd hh:nn:ss', Alan.AsDateTime, Bicim);
    ktMantik:
      if Alan.AsBoolean then
        Result := 'TRUE'
      else
        Result := 'FALSE';
    ktIkili:
      Result := '';
  else
    Result := Alan.AsString;
  end;
end;

{ Sql'i YENI, SALT OKUNUR, anlik goruntulu bir islemle acar (Islem ve Sorgu cagiranin, o serbest birakir).
  Salt okunur: SELECT ... FROM prosedur gibi yan etkili bir komut veri yazamaz, Firebird hata verir.
  Anlik goruntu: uzun surse bile cikti tek bir andaki veriyi yansitir. }
procedure SaltOkunurSorguAc(Bag: TAcikBaglanti; const Sql: string; Islem: TFDTransaction; Sorgu: TFDQuery);
var
  Kural: TFDMapRule;
begin
  Islem.Connection := Bag.Baglanti;
  Islem.Options.ReadOnly := True;
  Islem.Options.Isolation := xiSnapshot;
  Islem.Options.AutoCommit := False;
  Sorgu.Connection := Bag.Baglanti;
  Sorgu.Transaction := Islem;
  { Komut oldugu gibi gitsin: ':ad' parametre, '!ad' makro sayilmasin. }
  Sorgu.ResourceOptions.ParamCreate := False;
  Sorgu.ResourceOptions.MacroCreate := False;
  Sorgu.ResourceOptions.MacroExpand := False;
  Sorgu.ResourceOptions.EscapeExpand := False;
  Sorgu.UpdateOptions.ReadOnly := True;
  { Bellekte biriktirme yok: parca parca okunur, okunan satir birakilir. }
  Sorgu.FetchOptions.Mode := fmOnDemand;
  Sorgu.FetchOptions.Unidirectional := True;
  Sorgu.FetchOptions.RowsetSize := OKUMA_PARCASI;
  Sorgu.FetchOptions.Cache := [];
  { NUMERIC(18,2) gibi degerler Currency'ye (4 hane, ~9e14) sigmasin diye hep FMTBCD okunur. }
  Sorgu.FormatOptions.OwnMapRules := True;
  Kural := Sorgu.FormatOptions.MapRules.Add;
  Kural.SourceDataType := dtBCD;
  Kural.TargetDataType := dtFmtBCD;
  Sorgu.SQL.Text := Trim(Sql);
  Sorgu.Open;
end;

function CsvAktar(Bag: TAcikBaglanti; const Sql: string; Yazici: TTextWriter; const Secenekler: TCsvSecenekleri;
  Uyarilar: TStrings; Ilerleme: TCsvIlerlemesi; out SatirSayisi: Int64): Boolean;
var
  Islem: TFDTransaction;
  Sorgu: TFDQuery;
  Bicim: TFormatSettings;
  Turler: array of TKolonTuru;
  Satir: TStringBuilder;
  Atlanan: string;
  i: Integer;
  Iptal: Boolean;
begin
  SatirSayisi := 0;
  Result := True;
  Iptal := False;
  Bicim := TFormatSettings.Invariant;
  Bicim.DecimalSeparator := Secenekler.Ondalik;
  Islem := TFDTransaction.Create(nil);
  Sorgu := TFDQuery.Create(nil);
  Satir := TStringBuilder.Create;
  try
    SaltOkunurSorguAc(Bag, Sql, Islem, Sorgu);

    SetLength(Turler, Sorgu.FieldCount);
    Atlanan := '';
    for i := 0 to Sorgu.FieldCount - 1 do
    begin
      Turler[i] := KolonTuruBul(Sorgu.Fields[i]);
      if Turler[i] = ktIkili then
      begin
        if Atlanan <> '' then
          Atlanan := Atlanan + ', ';
        Atlanan := Atlanan + Sorgu.Fields[i].FieldName;
      end;
      if i > 0 then
        Satir.Append(Secenekler.Ayrac);
      Satir.Append(CsvAlani(Sorgu.Fields[i].FieldName, Secenekler.Ayrac));
    end;
    Satir.Append(#13#10);
    Yazici.Write(Satir.ToString);

    while not Sorgu.Eof do
    begin
      Satir.Clear;
      for i := 0 to Sorgu.FieldCount - 1 do
      begin
        if i > 0 then
          Satir.Append(Secenekler.Ayrac);
        Satir.Append(CsvAlani(DegeriYaz(Sorgu.Fields[i], Turler[i], Bicim), Secenekler.Ayrac));
      end;
      Satir.Append(#13#10);
      Yazici.Write(Satir.ToString);
      Inc(SatirSayisi);
      if (SatirSayisi mod ILERLEME_ARALIGI = 0) and Assigned(Ilerleme) then
      begin
        Ilerleme(SatirSayisi, Iptal);
        if Iptal then
        begin
          Result := False;
          Break;
        end;
      end;
      Sorgu.Next;
    end;
    Yazici.Flush;
    if Assigned(Ilerleme) and Result then
      Ilerleme(SatirSayisi, Iptal);
    if Atlanan <> '' then
      Uyarilar.Add(TF('AKTAR_UYARI_BLOB', [Atlanan]));
    if SatirSayisi > EXCEL_SATIR_SINIRI then
      Uyarilar.Add(TF('AKTAR_UYARI_EXCEL', [EXCEL_SATIR_SINIRI]));
  finally
    Satir.Free;
    Sorgu.Free;
    { Salt okunur islemde commit ile rollback ayni sonucu verir; hicbir sey degismez. }
    if Islem.Active then
      Islem.Rollback;
    Islem.Free;
  end;
end;

function InsertDegeri(Alan: TField; Tur: TKolonTuru; const Bicim: TFormatSettings): string;
begin
  if Alan.IsNull or (Tur = ktIkili) then
    Exit('NULL');
  case Tur of
    ktMetin, ktMetinBlob:
      Result := '''' + StringReplace(Alan.AsString, '''', '''''', [rfReplaceAll]) + '''';
    ktTarih:
      Result := '''' + DegeriYaz(Alan, Tur, Bicim) + '''';
    { Saat ve zaman damgasi: kesirli saniye de yazilir (CSV'deki gibi kirpilmaz). }
    ktSaat:
      Result := '''' + FormatDateTime('hh:nn:ss.zzz', Alan.AsDateTime, Bicim) + '''';
    ktZaman:
      Result := '''' + FormatDateTime('yyyy-mm-dd hh:nn:ss.zzz', Alan.AsDateTime, Bicim) + '''';
  else
    Result := DegeriYaz(Alan, Tur, Bicim);
  end;
end;

function AlanSqlDegeri(Alan: TField): string;
begin
  Result := InsertDegeri(Alan, KolonTuruBul(Alan), TFormatSettings.Invariant);
end;

function AlanIkiliMi(Alan: TField): Boolean;
begin
  Result := KolonTuruBul(Alan) = ktIkili;
end;

{ Sql'in tum satirlarini JSON dizisi olarak yazar (her satir bir nesne; ayni salt okunur islem, parca parca okuma).
  Sayilar sayi, tarihler ISO yazi, NULL null; ikili BLOB null yazilir ve Uyarilar'a cumle eklenir. Iptalde False doner. }
function JsonAktar(Bag: TAcikBaglanti; const Sql: string; Yazici: TTextWriter; Uyarilar: TStrings;
  Ilerleme: TCsvIlerlemesi; out SatirSayisi: Int64): Boolean;
var
  Islem: TFDTransaction;
  Sorgu: TFDQuery;
  Satir, Atlanan: string;
  i: Integer;
  Iptal: Boolean;
begin
  SatirSayisi := 0;
  Result := True;
  Iptal := False;
  Islem := TFDTransaction.Create(nil);
  Sorgu := TFDQuery.Create(nil);
  try
    SaltOkunurSorguAc(Bag, Sql, Islem, Sorgu);
    Atlanan := '';
    for i := 0 to Sorgu.FieldCount - 1 do
      if AlanIkiliMi(Sorgu.Fields[i]) then
      begin
        if Atlanan <> '' then
          Atlanan := Atlanan + ', ';
        Atlanan := Atlanan + Sorgu.Fields[i].FieldName;
      end;
    Yazici.Write('[');
    while not Sorgu.Eof do
    begin
      Satir := '';
      for i := 0 to Sorgu.FieldCount - 1 do
      begin
        if i > 0 then
          Satir := Satir + ', ';
        Satir := Satir + JsonYazisi(Sorgu.Fields[i].FieldName) + ': ' + JsonAlanDegeri(Sorgu.Fields[i]);
      end;
      if SatirSayisi > 0 then
        Yazici.Write(',');
      Yazici.Write(sLineBreak + '  {' + Satir + '}');
      Inc(SatirSayisi);
      if (SatirSayisi mod ILERLEME_ARALIGI = 0) and Assigned(Ilerleme) then
      begin
        Ilerleme(SatirSayisi, Iptal);
        if Iptal then
        begin
          Result := False;
          Break;
        end;
      end;
      Sorgu.Next;
    end;
    Yazici.Write(sLineBreak + ']' + sLineBreak);
    Yazici.Flush;
    if Assigned(Ilerleme) and Result then
      Ilerleme(SatirSayisi, Iptal);
    if Atlanan <> '' then
      Uyarilar.Add(TF('AKTAR_UYARI_BLOB_NULL', [Atlanan]));
  finally
    Sorgu.Free;
    if Islem.Active then
      Islem.Rollback;
    Islem.Free;
  end;
end;

function HtmlYazisi(const Metin: string): string;
begin
  Result := StringReplace(Metin, '&', '&amp;', [rfReplaceAll]);
  Result := StringReplace(Result, '<', '&lt;', [rfReplaceAll]);
  Result := StringReplace(Result, '>', '&gt;', [rfReplaceAll]);
  Result := StringReplace(Result, '"', '&quot;', [rfReplaceAll]);
  Result := StringReplace(Result, #13#10, #10, [rfReplaceAll]);
  Result := StringReplace(Result, #10, '<br>', [rfReplaceAll]);
end;

function HtmlAktar(Bag: TAcikBaglanti; const Sql: string; Yazici: TTextWriter; Uyarilar: TStrings;
  Ilerleme: TCsvIlerlemesi; out SatirSayisi: Int64): Boolean;
var
  Islem: TFDTransaction;
  Sorgu: TFDQuery;
  Satir: string;
  i: Integer;
  Iptal: Boolean;
begin
  SatirSayisi := 0;
  Result := True;
  Iptal := False;
  Islem := TFDTransaction.Create(nil);
  Sorgu := TFDQuery.Create(nil);
  try
    SaltOkunurSorguAc(Bag, Sql, Islem, Sorgu);
    Yazici.Write('<!DOCTYPE html>' + sLineBreak + '<html><head><meta charset="utf-8"><style>' + sLineBreak +
      'body{font-family:Segoe UI,Arial,sans-serif;font-size:13px}table{border-collapse:collapse}' + sLineBreak +
      'th,td{border:1px solid #ccc;padding:3px 8px;text-align:left;vertical-align:top}th{background:#eee}' + sLineBreak +
      'tr:nth-child(even){background:#f7f7f7}i{color:#999}</style></head><body><table>' + sLineBreak + '<tr>');
    for i := 0 to Sorgu.FieldCount - 1 do
      Yazici.Write('<th>' + HtmlYazisi(Sorgu.Fields[i].FieldName) + '</th>');
    Yazici.Write('</tr>' + sLineBreak);
    while not Sorgu.Eof do
    begin
      Satir := '<tr>';
      for i := 0 to Sorgu.FieldCount - 1 do
        if Sorgu.Fields[i].IsNull then
          Satir := Satir + '<td><i>NULL</i></td>'
        else if AlanIkiliMi(Sorgu.Fields[i]) then
          Satir := Satir + '<td><i>' + HtmlYazisi(T('HTML_IKILI')) + '</i></td>'
        else
          Satir := Satir + '<td>' + HtmlYazisi(Sorgu.Fields[i].AsString) + '</td>';
      Yazici.Write(Satir + '</tr>' + sLineBreak);
      Inc(SatirSayisi);
      if (SatirSayisi mod ILERLEME_ARALIGI = 0) and Assigned(Ilerleme) then
      begin
        Ilerleme(SatirSayisi, Iptal);
        if Iptal then
        begin
          Result := False;
          Break;
        end;
      end;
      Sorgu.Next;
    end;
    Yazici.Write('</table></body></html>' + sLineBreak);
    Yazici.Flush;
    if Assigned(Ilerleme) and Result then
      Ilerleme(SatirSayisi, Iptal);
  finally
    Sorgu.Free;
    if Islem.Active then
      Islem.Rollback;
    Islem.Free;
  end;
end;

function JsonYazisi(const Metin: string): string;
var
  i: Integer;
begin
  Result := '"';
  for i := 1 to Length(Metin) do
    case Metin[i] of
      '"': Result := Result + '\"';
      '\': Result := Result + '\\';
      #8: Result := Result + '\b';
      #9: Result := Result + '\t';
      #10: Result := Result + '\n';
      #12: Result := Result + '\f';
      #13: Result := Result + '\r';
    else
      if Metin[i] < ' ' then
        Result := Result + '\u' + IntToHex(Ord(Metin[i]), 4)
      else
        Result := Result + Metin[i];
    end;
  Result := Result + '"';
end;

{ Bir alanin JSON degeri. }
function JsonAlanDegeri(Alan: TField): string;
var
  Ayar: TFormatSettings;
begin
  Ayar := TFormatSettings.Invariant;
  if Alan.IsNull or AlanIkiliMi(Alan) then
    Exit('null');
  case Alan.DataType of
    ftSmallint, ftInteger, ftLargeint, ftWord, ftAutoInc, ftShortint, ftByte, ftLongWord:
      Result := Alan.AsString;
    ftFloat, ftCurrency, ftSingle, ftExtended:
      Result := FloatToStr(Alan.AsFloat, Ayar);
    ftBCD, ftFMTBcd:
      Result := StringReplace(Alan.AsString, FormatSettings.DecimalSeparator, '.', []);
    ftBoolean:
      if Alan.AsBoolean then
        Result := 'true'
      else
        Result := 'false';
    ftDate:
      Result := JsonYazisi(FormatDateTime('yyyy-mm-dd', Alan.AsDateTime, Ayar));
    ftTime:
      Result := JsonYazisi(FormatDateTime('hh:nn:ss', Alan.AsDateTime, Ayar));
    ftDateTime, ftTimeStamp:
      Result := JsonYazisi(FormatDateTime('yyyy-mm-dd"T"hh:nn:ss', Alan.AsDateTime, Ayar));
  else
    Result := JsonYazisi(Alan.AsString);
  end;
end;


function InsertScriptiUret(Bag: TAcikBaglanti; const Sql, Tablo: string; Yazici: TTextWriter;
  Uyarilar: TStrings; Ilerleme: TCsvIlerlemesi; out SatirSayisi: Int64): Boolean;
var
  Islem: TFDTransaction;
  Sorgu: TFDQuery;
  Bicim: TFormatSettings;
  Turler: array of TKolonTuru;
  Satir: TStringBuilder;
  Baslangic, Atlanan: string;
  i: Integer;
  Iptal: Boolean;
begin
  SatirSayisi := 0;
  Result := True;
  Iptal := False;
  Bicim := TFormatSettings.Invariant;
  Islem := TFDTransaction.Create(nil);
  Sorgu := TFDQuery.Create(nil);
  Satir := TStringBuilder.Create;
  try
    SaltOkunurSorguAc(Bag, Sql, Islem, Sorgu);
    SetLength(Turler, Sorgu.FieldCount);
    Baslangic := 'INSERT INTO ' + TirnakliAd(Tablo) + ' (';
    Atlanan := '';
    for i := 0 to Sorgu.FieldCount - 1 do
    begin
      Turler[i] := KolonTuruBul(Sorgu.Fields[i]);
      if Turler[i] = ktIkili then
      begin
        if Atlanan <> '' then
          Atlanan := Atlanan + ', ';
        Atlanan := Atlanan + Sorgu.Fields[i].FieldName;
      end;
      if i > 0 then
        Baslangic := Baslangic + ', ';
      Baslangic := Baslangic + TirnakliAd(Sorgu.Fields[i].FieldName);
    end;
    Baslangic := Baslangic + ') VALUES (';

    while (not Sorgu.Eof) and (SatirSayisi < INSERT_SATIR_SINIRI) do
    begin
      Satir.Clear;
      Satir.Append(Baslangic);
      for i := 0 to Sorgu.FieldCount - 1 do
      begin
        if i > 0 then
          Satir.Append(', ');
        Satir.Append(InsertDegeri(Sorgu.Fields[i], Turler[i], Bicim));
      end;
      Satir.Append(');').Append(#13#10);
      Yazici.Write(Satir.ToString);
      Inc(SatirSayisi);
      if (SatirSayisi mod ILERLEME_ARALIGI = 0) and Assigned(Ilerleme) then
      begin
        Ilerleme(SatirSayisi, Iptal);
        if Iptal then
        begin
          Result := False;
          Break;
        end;
      end;
      Sorgu.Next;
    end;
    if Result and (not Sorgu.Eof) then
      Uyarilar.Add(TF('AKTAR_UYARI_INSERT_SINIR', [INSERT_SATIR_SINIRI]));
    if Atlanan <> '' then
      Uyarilar.Add(TF('AKTAR_UYARI_BLOB_NULL', [Atlanan]));
  finally
    Satir.Free;
    Sorgu.Free;
    if Islem.Active then
      Islem.Rollback;
    Islem.Free;
  end;
end;

function AktarmaHatasiniCevir(Hata: Exception): string;
begin
  { EStreamError: dosya acilamadi/yazilamadi; EInOutError: klasor yok, yol gecersiz gibi. }
  if (Hata is EStreamError) or (Hata is EInOutError) then
    Result := T('ERR_AKTAR_DOSYA')
  else
    Result := HataMetniniCevir(Hata);
end;

end.

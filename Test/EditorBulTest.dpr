program EditorBulTest;

{ Editorde Bul / Degistir / Tumunu degistir (TSqlEditor.Bul, Degistir, TumunuDegistir) testi: gercek TSynEdit uzerinde.
  Veritabani gerekmez. Ortam: FBTEST_CIKTI (bos ise ekrana yazar). Cikis kodu: hata sayisi. }

{$APPTYPE CONSOLE}

uses
  System.SysUtils, System.Classes, Winapi.Windows, Vcl.Forms, Vcl.Controls,
  SynEdit, SynEditTypes,
  uEditor;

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

function Satirlar(Edit: TSynEdit): string;
var
  i: Integer;
begin
  Result := '';
  for i := 0 to Edit.Lines.Count - 1 do
    Result := Result + Edit.Lines[i] + '|';
end;

var
  Cagrilan: TSqlEditor;

procedure Isaretle(E: TSqlEditor);
begin
  Cagrilan := E;
end;

procedure Dene;
var
  Form: TForm;
  Ed: TSqlEditor;
  Edit: TSynEdit;
  i: Integer;
  Key: Word;
begin
  Form := TForm.Create(nil);
  try
    Ed := TSqlEditor.Create(Form);
    Edit := nil;
    for i := 0 to Form.ControlCount - 1 do
      if Form.Controls[i] is TSynEdit then
        Edit := TSynEdit(Form.Controls[i]);
    Kontrol('Editor bulundu', Edit <> nil);
    if Edit = nil then
      Exit;
    Ed.MetinYaz('select Id, ID2, id from t' + sLineBreak + 'where id = 1 and Id2 = 2');

    { Bul: imlecten sonra, sona gelince basa sarar }
    Kontrol('Ilk bulma (buyuk/kucuk fark etmez)', Ed.Bul('id', False, False) and (Ed.SeciliMetin = 'Id'));
    Kontrol('Ikinci bulma', Ed.Bul('id', False, False) and (Ed.SeciliMetin = 'ID'));
    Kontrol('Tum kelime: ID2 atlanir', Ed.Bul('id', False, True) and (Ed.SeciliMetin = 'id') and (Edit.CaretY = 1));
    Kontrol('Alt satirda bulur', Ed.Bul('id', False, True) and (Edit.CaretY = 2));
    Edit.CaretY := 2;
    Edit.CaretX := 100;
    Kontrol('Sona gelince bastan devam eder', Ed.Bul('select', False, False) and (Edit.CaretY = 1));
    Kontrol('Buyuk/kucuk harf duyarli', not Ed.Bul('SELECT', True, False));
    Kontrol('Olmayan yazi bulunamaz', not Ed.Bul('xyz', False, False));
    Kontrol('Bos arama bulunamaz', not Ed.Bul('', False, False));

    { Degistir: secili eslesmeyi degistirir ve sonrakine gecer }
    Ed.MetinYaz('a b a b a');
    Edit.CaretX := 1;
    Edit.CaretY := 1;
    Ed.Bul('a', True, True);
    Kontrol('Degistir secili eslesmeyi degistirir', Ed.Degistir('a', 'XX', True, True) and (Satirlar(Edit) = 'XX b a b a|'));
    Kontrol('Degistir sonrakini secer', Ed.SeciliMetin = 'a');
    Edit.Undo;
    Kontrol('Geri al degistirmeyi geri alir', Satirlar(Edit) = 'a b a b a|');

    { Secim yokken Degistir yalnizca bulur }
    Edit.SelStart := 0;
    Edit.BlockEnd := Edit.BlockBegin;
    Kontrol('Secimsiz Degistir degistirmez', not Ed.Degistir('b', 'Y', True, True) and (Satirlar(Edit) = 'a b a b a|'));

    { Tumunu degistir }
    Ed.MetinYaz('id, ID, Id2' + sLineBreak + 'id');
    Kontrol('Tumunu degistir sayisi', Ed.TumunuDegistir('id', 'K', False, False) = 4);
    Kontrol('Tumunu degistir sonucu', Satirlar(Edit) = 'K, K, K2|K|');
    Edit.Undo;
    Kontrol('Tumunu degistir tek adimda geri alinir', Satirlar(Edit) = 'id, ID, Id2|id|');
    Ed.MetinYaz('id id' + sLineBreak + 'id id');
    Kontrol('Tum kelime + buyuk/kucuk', Ed.TumunuDegistir('ID', 'K', True, True) = 0);
    Edit.BlockBegin := BufferCoord(1, 2);
    Edit.BlockEnd := BufferCoord(6, 2);
    Kontrol('Cok satirli degil: tum metinde', Ed.TumunuDegistir('id', 'K', True, True) = 4);
    Ed.MetinYaz('id' + sLineBreak + 'id' + sLineBreak + 'id');
    Edit.BlockBegin := BufferCoord(1, 2);
    Edit.BlockEnd := BufferCoord(3, 3);
    Kontrol('Cok satirli secimde yalniz secim', Ed.TumunuDegistir('id', 'K', True, True) = 2);
    Kontrol('Secim disi dokunulmaz', Satirlar(Edit) = 'id|K|K|');
    Ed.MetinYaz('abc');
    Kontrol('Yeni yazi aranani iceriyebilir', Ed.TumunuDegistir('b', 'bb', True, False) = 1);
    Kontrol('... sonsuz dongu olmaz', Satirlar(Edit) = 'abbc|');

    { Ctrl+F ve Ctrl+H pencereyi acar (editor formu bilmez) }
    Key := Ord('F');
    Edit.OnKeyDown(Edit, Key, [ssCtrl]);
    Kontrol('Pencere atanmadiysa Ctrl+F dokunmaz', Key = Ord('F'));
    BulDegistirGoster := Isaretle;
    Key := Ord('F');
    Edit.OnKeyDown(Edit, Key, [ssCtrl]);
    Kontrol('Ctrl+F pencereyi acar', (Cagrilan = Ed) and (Key = 0));
    Cagrilan := nil;
    Key := Ord('H');
    Edit.OnKeyDown(Edit, Key, [ssCtrl]);
    Kontrol('Ctrl+H pencereyi acar', (Cagrilan = Ed) and (Key = 0));
    Cagrilan := nil;
    Key := Ord('F');
    Edit.OnKeyDown(Edit, Key, [ssCtrl, ssShift]);
    Kontrol('Ctrl+Shift+F pencereyi acmaz (bicimler)', Cagrilan = nil);
  finally
    Form.Free;
  end;
end;

var
  CiktiYolu: string;
begin
  Cikti := TStringList.Create;
  Hatalar := 0;
  try
    Dene;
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

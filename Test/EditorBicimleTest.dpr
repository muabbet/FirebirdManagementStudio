program EditorBicimleTest;

{ Editorde Ctrl+Shift+F (TSqlEditor.Bicimle) testi: gercek TSynEdit uzerinde; kisayol, secim, geri al.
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

procedure Dene;
var
  Form: TForm;
  Ed: TSqlEditor;
  Edit: TSynEdit;
  i: Integer;
  Key: Word;
  Ilk: string;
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
    Ed.AnahtarKelimeleriYukle('..\anahtar_kelimeler.txt', '5.0.4');

    { 1. Tum metin, Ctrl+Shift+F }
    Ed.MetinYaz('select a, b from t where x = 1 and y = 2');
    Key := Ord('F');
    Edit.OnKeyDown(Edit, Key, [ssCtrl, ssShift]);
    Kontrol('Kisayol tusu yutuldu', Key = 0);
    Kontrol('Tum metin biciminlendi',
      Satirlar(Edit) = 'SELECT a,|       b|FROM t|WHERE x = 1|  AND y = 2|');
    Edit.Undo;
    Kontrol('Ctrl+Z tek adimda eski metne doner', Satirlar(Edit) = 'select a, b from t where x = 1 and y = 2|');

    { 2. Ctrl olmadan ya da Shift olmadan hicbir sey olmaz }
    Key := Ord('F');
    Edit.OnKeyDown(Edit, Key, [ssCtrl]);
    Kontrol('Yalniz Ctrl+F dokunmaz', (Key = Ord('F')) and (Satirlar(Edit) = 'select a, b from t where x = 1 and y = 2|'));

    { 3. Yalniz secili satir }
    Ed.MetinYaz('select 1 from a;' + sLineBreak + 'select 2 from b;' + sLineBreak + 'select 3 from c;');
    Edit.BlockBegin := BufferCoord(1, 2);
    Edit.BlockEnd := BufferCoord(Length('select 2 from b;') + 1, 2);
    Ed.Bicimle;
    Kontrol('Yalniz secim bicimlenir', Satirlar(Edit) = 'select 1 from a;|SELECT 2|FROM b;|select 3 from c;|');

    { 4. Secim bir sonraki satirin basinda bitiyor: satirlar birlesmemeli }
    Ed.MetinYaz('select 1 from a;' + sLineBreak + 'select 2 from b;' + sLineBreak + 'select 3 from c;');
    Edit.BlockBegin := BufferCoord(1, 2);
    Edit.BlockEnd := BufferCoord(1, 3);
    Ed.Bicimle;
    Kontrol('Secimin sonundaki satir sonu korunur',
      Satirlar(Edit) = 'select 1 from a;|SELECT 2|FROM b;|select 3 from c;|');

    { 5. Ikinci kez: degisiklik yok, geri al yigini kirlenmez }
    Ed.MetinYaz('select 1 from t');
    Ed.Bicimle;
    Ilk := Satirlar(Edit);
    Ed.Bicimle;
    Kontrol('Ikinci bicimleme ayni', Satirlar(Edit) = Ilk);
    Kontrol('Sonuc beklenen', Ilk = 'SELECT 1|FROM t|');

    { 6. Bos metin }
    Ed.MetinYaz('   ');
    Ed.Bicimle;
    Kontrol('Bos metne dokunulmaz', Satirlar(Edit) = '   |');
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

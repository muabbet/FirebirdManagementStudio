program EditorSatirTest;

{ Editorde satir cogaltma (Ctrl+D) ve satir tasima (Alt+Yukari/Asagi) testi: gercek TSynEdit uzerinde.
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
const
  UC = 'bir'#13#10'iki'#13#10'uc';
var
  Form: TForm;
  Ed: TSqlEditor;
  Edit: TSynEdit;
  i: Integer;

  procedure Yaz(const Metin: string; X, Y: Integer);
  begin
    Ed.MetinYaz(Metin);
    Edit.CaretXY := BufferCoord(X, Y);
    Edit.BlockBegin := Edit.CaretXY;
    Edit.BlockEnd := Edit.CaretXY;
  end;

  procedure Sec(X1, Y1, X2, Y2: Integer);
  begin
    Edit.CaretXY := BufferCoord(X2, Y2);
    Edit.BlockBegin := BufferCoord(X1, Y1);
    Edit.BlockEnd := BufferCoord(X2, Y2);
  end;

  function Bas(Tus: Word; Shift: TShiftState): Boolean;
  var
    Key: Word;
  begin
    Key := Tus;
    Edit.OnKeyDown(Edit, Key, Shift);
    Result := Key = 0;
  end;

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

    { Cogaltma }
    Yaz(UC, 3, 2);
    Kontrol('Ctrl+D tusu yutulur', Bas(Ord('D'), [ssCtrl]));
    Kontrol('Imlec satiri cogalir', Satirlar(Edit) = 'bir|iki|iki|uc|');
    Kontrol('Imlec kopyada, ayni sutunda', (Edit.CaretY = 3) and (Edit.CaretX = 3));
    Edit.Undo;
    Kontrol('Cogaltma tek adimda geri alinir', Satirlar(Edit) = 'bir|iki|uc|');
    Yaz(UC, 1, 3);
    Ed.SatiriCogalt;
    Kontrol('Son satir cogalir', Satirlar(Edit) = 'bir|iki|uc|uc|');
    Yaz(UC, 1, 1);
    Sec(2, 1, 2, 2);
    Ed.SatiriCogalt;
    Kontrol('Secili iki satir birlikte cogalir', Satirlar(Edit) = 'bir|iki|bir|iki|uc|');
    Kontrol('Kopya secili kalir', Ed.SeciliMetin = 'bir'#13#10'iki');
    Yaz(UC, 1, 1);
    Sec(1, 1, 1, 2);
    Ed.SatiriCogalt;
    Kontrol('Satir basinda biten secim alt satiri almaz', Satirlar(Edit) = 'bir|bir|iki|uc|');

    { Tasima }
    Yaz(UC, 2, 2);
    Kontrol('Alt+Yukari tusu yutulur', Bas(VK_UP, [ssAlt]));
    Kontrol('Satir yukari tasinir', Satirlar(Edit) = 'iki|bir|uc|');
    Kontrol('Imlec satirla gider', (Edit.CaretY = 1) and (Edit.CaretX = 2));
    Edit.Undo;
    Kontrol('Tasima tek adimda geri alinir', Satirlar(Edit) = 'bir|iki|uc|');
    Yaz(UC, 2, 2);
    Kontrol('Alt+Asagi tusu yutulur', Bas(VK_DOWN, [ssAlt]));
    Kontrol('Satir asagi tasinir', Satirlar(Edit) = 'bir|uc|iki|');
    Kontrol('Imlec asagida', (Edit.CaretY = 3) and (Edit.CaretX = 2));
    Yaz(UC, 1, 1);
    Ed.SatiriTasi(True);
    Kontrol('Ilk satir yukari gitmez', Satirlar(Edit) = 'bir|iki|uc|');
    Yaz(UC, 1, 3);
    Ed.SatiriTasi(False);
    Kontrol('Son satir asagi gitmez', Satirlar(Edit) = 'bir|iki|uc|');
    Yaz(UC, 1, 1);
    Sec(1, 2, 3, 3);
    Ed.SatiriTasi(True);
    Kontrol('Secili satirlar yukari', Satirlar(Edit) = 'iki|uc|bir|');
    Kontrol('Secim tasinan satirlarda', Ed.SeciliMetin = 'iki'#13#10'uc');
    Ed.SatiriTasi(False);
    Kontrol('Secili satirlar geri asagi', Satirlar(Edit) = 'bir|iki|uc|');
    Yaz('a'#13#10#13#10'b', 1, 2);
    Ed.SatiriTasi(True);
    Kontrol('Bos satir tasinir', Satirlar(Edit) = '|a|b|');
    Yaz('a'#13#10'b'#13#10, 1, 1);
    Ed.SatiriTasi(False);
    Kontrol('Sondaki bos satir korunur', Satirlar(Edit) = 'b|a||');

    { Harf buyuklugu }
    Yaz('select iI'#13#10'from t', 1, 1);
    Ed.HarfBuyuklugu(True);
    Kontrol('Secimsiz harf donusumu bir sey yapmaz', Satirlar(Edit) = 'select iI|from t|');
    Sec(1, 1, 7, 1);
    Kontrol('Ctrl+Shift+U tusu yutulur', Bas(Ord('U'), [ssCtrl, ssShift]));
    Kontrol('Secili yazi buyur', Satirlar(Edit) = 'SELECT iI|from t|');
    Kontrol('Secim korunur', Ed.SeciliMetin = 'SELECT');
    Kontrol('Ctrl+U tusu yutulur', Bas(Ord('U'), [ssCtrl]));
    Kontrol('Secili yazi kucuk olur', Satirlar(Edit) = 'select iI|from t|');
    Edit.Undo;
    Kontrol('Harf donusumu tek adimda geri alinir', Satirlar(Edit) = 'SELECT iI|from t|');
    Sec(8, 1, 10, 1);
    Ed.HarfBuyuklugu(True);
    Kontrol('Turkce i harfi de I olur', Satirlar(Edit) = 'SELECT II|from t|');

    { Satir silme }
    Yaz(UC, 2, 2);
    Kontrol('Ctrl+Shift+K tusu yutulur', Bas(Ord('K'), [ssCtrl, ssShift]));
    Kontrol('Imlecin satiri silinir', Satirlar(Edit) = 'bir|uc|');
    Kontrol('Imlec ayni sutunda, siradaki satirda', (Edit.CaretY = 2) and (Edit.CaretX = 2));
    Edit.Undo;
    Kontrol('Silme tek adimda geri alinir', Satirlar(Edit) = 'bir|iki|uc|');
    Yaz(UC, 1, 3);
    Ed.SatiriSil;
    Kontrol('Son satir silinince bos satir kalmaz', Satirlar(Edit) = 'bir|iki|');
    Yaz(UC, 1, 1);
    Ed.SatiriSil;
    Kontrol('Ilk satir silinir', Satirlar(Edit) = 'iki|uc|');
    Yaz(UC, 1, 1);
    Sec(2, 1, 2, 2);
    Ed.SatiriSil;
    Kontrol('Secili satirlar silinir', Satirlar(Edit) = 'uc|');
    Yaz(UC, 1, 1);
    Sec(1, 2, 3, 3);
    Ed.SatiriSil;
    Kontrol('Sondaki secili satirlar silinir', Satirlar(Edit) = 'bir|');
    Yaz('tek', 2, 1);
    Ed.SatiriSil;
    Kontrol('Tek satir silinince editor bos', Trim(Edit.Text) = '');

    { Satira git: sorulan metnin cozumu ve imlec }
    Kontrol('Satir no: normal', SatirNoCoz(' 12 ', 50) = 12);
    Kontrol('Satir no: fazlaysa son satir', SatirNoCoz('99', 50) = 50);
    Kontrol('Satir no: yazi gecersiz', SatirNoCoz('abc', 50) = 0);
    Kontrol('Satir no: sifir ve eksi gecersiz', (SatirNoCoz('0', 50) = 0) and (SatirNoCoz('-3', 50) = 0));
    Yaz(UC, 1, 1);
    Ed.SatiraGit(SatirNoCoz('3', Edit.Lines.Count));
    Kontrol('Imlec 3. satira gider', Edit.CaretY = 3);

    { Salt okunur ve bos editor }
    Yaz(UC, 1, 2);
    Edit.ReadOnly := True;
    Ed.SatiriCogalt;
    Ed.SatiriTasi(True);
    Kontrol('Salt okunurda degismez', Satirlar(Edit) = 'bir|iki|uc|');
    Edit.ReadOnly := False;
    Ed.MetinYaz('');
    Ed.SatiriCogalt;
    Ed.SatiriTasi(False);
    Kontrol('Bos editorde hata yok', Trim(Edit.Text) = '');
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

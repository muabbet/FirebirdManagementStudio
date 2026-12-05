program EditorYaziTest;

{ Editor yazi boyu testi (Ctrl+arti / eksi / 0, Ctrl+fare tekerlegi, saklama): gercek TSynEdit uzerinde.
  Veritabani gerekmez; gecici veri klasoru kullanir. Ortam: FBTEST_CIKTI (bos ise ekrana yazar). Cikis kodu: hata sayisi. }

{$APPTYPE CONSOLE}

uses
  System.SysUtils, System.Classes, System.IOUtils, Winapi.Windows, Winapi.Messages, Vcl.Forms, Vcl.Controls,
  SynEdit, SynEditTypes,
  uDil, uEditor;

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

function EditorBul(Form: TForm): TSynEdit;
var
  i: Integer;
begin
  Result := nil;
  for i := 0 to Form.ControlCount - 1 do
    if Form.Controls[i] is TSynEdit then
      Result := TSynEdit(Form.Controls[i]);
end;

procedure Dene;
var
  Form1, Form2: TForm;
  Edit1, Edit2: TSynEdit;
  Klasor, Dosya: string;
  Handled: Boolean;
  Durum: TKeyboardState;

  function Bas(Tus: Word; Shift: TShiftState): Boolean;
  var
    Key: Word;
  begin
    Key := Tus;
    Edit1.OnKeyDown(Edit1, Key, Shift);
    Result := Key = 0;
  end;

  procedure Cevir(Delta: Integer; Shift: TShiftState);
  begin
    Handled := False;
    Edit1.OnMouseWheel(Edit1, Shift, Delta, Point(0, 0), Handled);
  end;

begin
  Klasor := TPath.Combine(TPath.GetTempPath, 'editoryazi_' + FormatDateTime('yyyymmddhhnnsszzz', Now));
  VeriKlasoruAyarla(Klasor);
  Dosya := TPath.Combine(UygulamaVeriKlasoru, 'editoryazi.txt');
  { Ilk okuma: sinir disi deger sinira cekilir. }
  TFile.WriteAllText(Dosya, '100');
  Kontrol('Dosyadaki buyuk deger sinira cekilir', EditorYaziBoyu = EDITOR_YAZI_EN_BUYUK);
  Form1 := TForm.Create(nil);
  Form2 := TForm.Create(nil);
  try
    TSqlEditor.Create(Form1);
    TSqlEditor.Create(Form2);
    Edit1 := EditorBul(Form1);
    Edit2 := EditorBul(Form2);
    Kontrol('Editorler bulundu', (Edit1 <> nil) and (Edit2 <> nil));
    Kontrol('Yeni editor saklanan boyla acilir', Edit1.Font.Size = EDITOR_YAZI_EN_BUYUK);
    Kontrol('Ctrl+0 yutulur', Bas(Ord('0'), [ssCtrl]));
    Kontrol('Ctrl+0 varsayilan boy', Edit1.Font.Size = EDITOR_YAZI_VARSAYILAN);
    Kontrol('Diger acik editor de degisir', Edit2.Font.Size = EDITOR_YAZI_VARSAYILAN);
    Kontrol('Ctrl+arti buyutur', Bas(VK_OEM_PLUS, [ssCtrl]) and (Edit1.Font.Size = 12));
    Kontrol('Sayi tusu arti buyutur', Bas(VK_ADD, [ssCtrl]) and (Edit2.Font.Size = 13));
    Kontrol('Ctrl+eksi kucultur', Bas(VK_OEM_MINUS, [ssCtrl]) and (Edit1.Font.Size = 12));
    Kontrol('Sayi tusu eksi kucultur', Bas(VK_SUBTRACT, [ssCtrl]) and (Edit1.Font.Size = 11));
    Kontrol('Boy dosyaya yazilir', Trim(TFile.ReadAllText(Dosya)) = '11');
    Cevir(120, [ssCtrl]);
    Kontrol('Ctrl+tekerlek yukari buyutur', Handled and (Edit1.Font.Size = 12));
    Cevir(-120, [ssCtrl]);
    Kontrol('Ctrl+tekerlek asagi kucultur', Handled and (Edit1.Font.Size = 11));
    Cevir(120, []);
    Kontrol('Ctrlsiz tekerlek boya dokunmaz', (not Handled) and (Edit1.Font.Size = 11));
    EditorYaziBoyunuAyarla(1);
    Kontrol('En kucuk sinir', Edit1.Font.Size = EDITOR_YAZI_EN_KUCUK);
    Form2.Free;
    Form2 := nil;
    EditorYaziBoyunuAyarla(14);
    Kontrol('Kapanan editor listeden cikar, hata yok', Edit1.Font.Size = 14);
    Kontrol('Duz 0 tusu yutulmaz', not Bas(Ord('0'), []));
    { Turkce Q klavyede ana klavyedeki arti Shift+4'tur. }
    ActivateKeyboardLayout(LoadKeyboardLayout('0000041f', 0), 0);
    Kontrol('Turkce klavyede Ctrl+Shift+4 buyutur', Bas(Ord('4'), [ssCtrl, ssShift]) and (Edit1.Font.Size = 15));
    Kontrol('Turkce klavyede Ctrl+4 (shiftsiz) yutulmaz', not Bas(Ord('4'), [ssCtrl]));
    { Gercek pencere mesaji: Ctrl basiliyken tekerlek SynEdit'ten olaya ulasiyor mu? }
    Edit1.HandleNeeded;
    GetKeyboardState(Durum);
    Durum[VK_CONTROL] := $80;
    SetKeyboardState(Durum);
    Edit1.Perform(WM_MOUSEWHEEL, WPARAM(MakeLong(MK_CONTROL, 120)), 0);
    Durum[VK_CONTROL] := 0;
    SetKeyboardState(Durum);
    Kontrol('WM_MOUSEWHEEL + Ctrl buyutur', Edit1.Font.Size = 16);
  finally
    Form1.Free;
    Form2.Free;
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

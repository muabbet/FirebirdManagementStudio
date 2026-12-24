program YeniOzellik3Test;

{ Gercek ana formu acar ve 7w-80.. maddelerini surec icinden dener. FBTEST_YOL yeni bir dosya olmali (olusturulur).
  Ortam: FBTEST_SUNUCU, FBTEST_PORT, FBTEST_YOL, FBTEST_KULLANICI, FBTEST_SIFRE, FBTEST_CIKTI, FBTEST_KLASOR. }

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, System.IOUtils, Winapi.ActiveX,
  Vcl.Forms, Vcl.Controls, Vcl.ComCtrls, Vcl.DBGrids, Vcl.Clipbrd, Vcl.Menus, SynEdit,
  Data.DB, FireDAC.Comp.Client, uDil, uBaglanti, uSorgu, uEditor, uSonucGrid, uUygulama, uSonDosya, fAna;

{$R ..\Kaynak\Paket.res}

var
  Rapor: TStringList;
  Hata: Integer;

procedure Kontrol(const Ad: string; Sart: Boolean; const Ek: string = '');
begin
  if Sart then
    Rapor.Add('OK    ' + Ad)
  else
  begin
    Rapor.Add('HATA  ' + Ad + '  ' + Ek);
    Inc(Hata);
  end;
  Rapor.SaveToFile(GetEnvironmentVariable('FBTEST_CIKTI'), TEncoding.UTF8);
end;

procedure Bekle(Ms: Cardinal);
var
  Son: UInt64;
begin
  Son := GetTickCount64 + Ms;
  repeat
    Application.ProcessMessages;
    Sleep(10);
  until GetTickCount64 > Son;
end;

{ Odaktaki pencereye gercek tus mesaji gonderir (formun KeyPreview yolu calisir). }
procedure Tus(Kod: Word; Ctrl, Shift, Alt: Boolean);
var
  Durum: TKeyboardState;
  Mesaj: UINT;
  Ek: LPARAM;
begin
  GetKeyboardState(Durum);
  if Ctrl then Durum[VK_CONTROL] := $80 else Durum[VK_CONTROL] := 0;
  if Shift then Durum[VK_SHIFT] := $80 else Durum[VK_SHIFT] := 0;
  if Alt then Durum[VK_MENU] := $80 else Durum[VK_MENU] := 0;
  SetKeyboardState(Durum);
  Mesaj := WM_KEYDOWN;
  Ek := 0;
  if Alt then
  begin
    Mesaj := WM_SYSKEYDOWN;
    Ek := 1 shl 29;
  end;
  SendMessage(GetFocus, Mesaj, Kod, Ek);
  Durum[VK_CONTROL] := 0;
  Durum[VK_SHIFT] := 0;
  Durum[VK_MENU] := 0;
  SetKeyboardState(Durum);
  Bekle(300);
end;

{ Pano baska programlarca (Ditto) kisa sure tutulabilir. }
function Pano: string;
var
  i: Integer;
begin
  for i := 1 to 20 do
    try
      Exit(Clipboard.AsText);
    except
      Sleep(100);
    end;
  Result := '(pano okunamadi)';
end;

procedure PanoyuBosalt;
var
  i: Integer;
begin
  Bekle(300);
  for i := 1 to 20 do
    try
      Clipboard.AsText := '-';
      Exit;
    except
      Sleep(100);
    end;
end;

function Cerceve(Sayfa: TTabSheet): TControl;
begin
  Result := Sayfa.Controls[0];
end;

{ Pano baska programca anlik tutuluyorsa kopyalama yeniden denenir. }
procedure Dene(const Is_: TProc);
var
  i: Integer;
begin
  for i := 1 to 30 do
    try
      Bekle(100);
      Is_();
      Exit;
    except
      on E: EClipboardException do
        if i = 30 then
          raise;
    end;
end;

procedure BirimDene;
var
  Form: TForm;
  Izgara: TDBGrid;
  Kaynak: TDataSource;
  Veri: TFDMemTable;
  Grid: TSonucGrid;
  Liste: TListView;
  Editor: TSqlEditor;
  Edit: TSynEdit;
  Oge: TListItem;
  i: Integer;
begin
  Form := TForm.CreateNew(nil);
  try
    Form.SetBounds(0, 0, 500, 400);
    Veri := TFDMemTable.Create(Form);
    Veri.FieldDefs.Add('ID', ftInteger);
    Veri.FieldDefs.Add('AD', ftString, 20);
    Veri.CreateDataSet;
    Veri.AppendRecord([1, 'elma;sari']);
    Veri.AppendRecord([2, 'armut']);
    Veri.AppendRecord([3, 'kiraz']);
    Veri.First;
    Kaynak := TDataSource.Create(Form);
    Kaynak.DataSet := Veri;
    Izgara := TDBGrid.Create(Form);
    Izgara.Parent := Form;
    Izgara.DataSource := Kaynak;
    Grid := TSonucGrid.Create(Izgara);
    Grid.YeniSonuc;
    PanoyuBosalt;
    i := 0;
    Dene(procedure begin i := Grid.CsvKopyala end);
    Kontrol('CSV: satir sayisi', i = 3);
    FormatSettings.ListSeparator := ';';
    Dene(procedure begin Grid.CsvKopyala end);
    Kontrol('CSV: ayrac ve tirnak', Pano.StartsWith('ID;AD'#13#10'1;"elma;sari"'), Pano);
    Kontrol('Bul: bulur', Grid.SonuctaBul('iraz') and (Veri.FieldByName('ID').AsInteger = 3));
    Kontrol('Bul: basa doner', Grid.SonuctaBul('rmu') and (Veri.FieldByName('ID').AsInteger = 2));
    Kontrol('Bul: yoksa yerinde kalir', not Grid.SonuctaBul('muz') and (Veri.FieldByName('ID').AsInteger = 2));
    PanoyuBosalt;
    Dene(procedure begin GridListesiniKopyala(Izgara) end);
    Kontrol('Yapi listesi kopyala', Pano.StartsWith('ID'#9'AD') and Pano.Contains('kiraz'), Pano);

    Liste := TListView.Create(Form);
    Liste.Parent := Form;
    Liste.ViewStyle := vsReport;
    Liste.Columns.Add.Caption := 'A';
    Liste.Columns.Add.Caption := 'B';
    Oge := Liste.Items.Add;
    Oge.Caption := 'x';
    Oge.SubItems.Add('y');
    PanoyuBosalt;
    Dene(procedure begin ListeyiPanoyaKopyala(Liste) end);
    Kontrol('Rapor listesi kopyala', Pano.Trim = 'A'#9'B'#13#10'x'#9'y', Pano);

    Editor := TSqlEditor.Create(Form);
    Edit := nil;
    for i := 0 to Form.ControlCount - 1 do
      if Form.Controls[i] is TSynEdit then
        Edit := TSynEdit(Form.Controls[i]);
    Kontrol('Editor: sag tik menusu', (Edit <> nil) and (Edit.PopupMenu <> nil) and (Edit.PopupMenu.Items.Count = 6));
    Editor.MetinYaz('SELECT 1');
    Edit.PopupMenu.OnPopup(Edit.PopupMenu);
    Kontrol('Editor: secim yokken Kes pasif', not Edit.PopupMenu.Items[1].Enabled);
    Edit.PopupMenu.Items[4].Click;
    { Menu yeniden acilir: secim olunca Kopyala etkin olur. }
    Edit.PopupMenu.OnPopup(Edit.PopupMenu);
    PanoyuBosalt;
    { SynEdit pano mesgulken (ornegin Ditto) sessizce kopyalamaz: birkac kez denenir. }
    for i := 1 to 10 do
    begin
      Edit.PopupMenu.Items[2].Click;
      Bekle(300);
      if Pano = 'SELECT 1' then
        Break;
    end;
    Kontrol('Editor: tumunu sec ve kopyala', Pano = 'SELECT 1', Pano + ' secim=' + Edit.SelText + ' etkin=' + BoolToStr(Edit.PopupMenu.Items[2].Enabled, True));
    Edit.PopupMenu.Items[5].Click;
    Kontrol('Editor: satir kaydirma acilir ve saklanir', Edit.WordWrap and SatirKaydirmaAcik);
    Edit.PopupMenu.Items[5].Click;
    Kontrol('Editor: satir kaydirma kapanir', not Edit.WordWrap and not SatirKaydirmaAcik);
    Editor.Free;
  finally
    Form.Free;
  end;
end;

procedure Calistir;
var
  Tanim: TBaglantiTanimi;
  Acik: TAcikBaglanti;
  Bag, Dal: TTreeNode;
  Dosya: string;
begin
  Tanim := Default(TBaglantiTanimi);
  Tanim.Ad := 'TEST';
  Tanim.Sunucu := GetEnvironmentVariable('FBTEST_SUNUCU');
  Tanim.Port := StrToInt(GetEnvironmentVariable('FBTEST_PORT'));
  Tanim.VeritabaniYolu := GetEnvironmentVariable('FBTEST_YOL');
  Tanim.Kullanici := GetEnvironmentVariable('FBTEST_KULLANICI');
  Tanim.Sifre := GetEnvironmentVariable('FBTEST_SIFRE');
  Tanim.KarakterSeti := VARSAYILAN_KARAKTER_SETI;
  Tanim.SifreyiKaydet := True;
  if not FileExists(Tanim.VeritabaniYolu) then
    FbVeritabaniOlustur(Tanim);
  Acik := FbGeciciBaglan(Tanim);
  try
    SorguCalistir(Acik, 'RECREATE TABLE STOK (ID INTEGER)').Free;
  finally
    Acik.Free;
  end;
  BaglantiKaydet(Tanim);
  Application.CreateForm(TfrmAna, frmAna);
  frmAna.Show;
  Bekle(500);
  BirimDene;

  Bag := frmAna.tvNesneler.Items.GetFirstNode;
  frmAna.tvNesneler.Selected := Bag;
  frmAna.miBaglanClick(nil);
  Bekle(500);
  Dal := Bag.getFirstChild;
  while (Dal <> nil) and not Dal.Text.StartsWith(T('AGAC_TABLOLAR')) do
    Dal := Dal.getNextSibling;
  Kontrol('Tablolar dali var', Dal <> nil);
  frmAna.tvNesneler.Selected := Dal.getFirstChild;
  PanoyuBosalt;
  Dene(procedure begin frmAna.miScriptKopyalaClick(nil) end);
  Kontrol('Script panoya', Pano.Contains('CREATE TABLE') and Pano.Contains('STOK'), Pano);
  Kontrol('Script panoya: sekme acilmaz', frmAna.pcCalisma.PageCount = 0);

  Dosya := TPath.Combine(GetEnvironmentVariable('FBTEST_KLASOR'), 'a&b.sql');
  TFile.WriteAllText(Dosya, 'SELECT 1 FROM RDB$DATABASE');
  frmAna.tvNesneler.Selected := Bag;
  frmAna.SqlDosyalariniAc([Dosya]);
  frmAna.SqlDosyalariniAc([Dosya]);
  Kontrol('Son dosyalar: bir kez yazilir', (Length(SonDosyalar) = 1) and SameText(SonDosyalar[0], Dosya));
  frmAna.pmSekmePopup(nil);
  Kontrol('Son dosyalar: alt menu', (frmAna.miSonDosyalar.Count = 1) and (frmAna.miSonDosyalar.Items[0].Hint = Dosya));
  frmAna.miSonDosyalar.Items[0].Click;
  Kontrol('Son dosyalar: acar', frmAna.pcCalisma.PageCount = 3);

  frmAna.DigerSekmeleriKapat(frmAna.pcCalisma.Pages[1], True);
  Kontrol('Sagdakileri kapat', (frmAna.pcCalisma.PageCount = 2) and (frmAna.pcCalisma.ActivePageIndex = 1));
  frmAna.DigerSekmeleriKapat(frmAna.pcCalisma.Pages[1], False);
  Kontrol('Digerlerini kapat', frmAna.pcCalisma.PageCount = 1);

  frmAna.memSonuc.Lines.Add('deneme');
  frmAna.miMesajTemizleClick(nil);
  Kontrol('Mesajlari temizle', frmAna.memSonuc.Lines.Count = 0);
  frmAna.pnlSol.Width := 333;
  frmAna.memSonuc.Height := 201;
end;

var
  Klasor: string;
begin
  Rapor := TStringList.Create;
  Klasor := GetEnvironmentVariable('FBTEST_KLASOR');
  ForceDirectories(Klasor);
  VeriKlasoruAyarla(Klasor);
  { SynEdit kopyasi OLE panosunu kullanir. }
  OleInitialize(nil);
  Application.Initialize;
  try
    Calistir;
  except
    on E: Exception do
      Kontrol('BEKLENMEYEN HATA', False, E.ClassName + ': ' + E.Message);
  end;
  { Ana form programdaki gibi kapatilir (kapanis sorulari ve oturum kaydi dahil) ve serbest birakilir. }
  try
    if frmAna <> nil then
    begin
      Kontrol('Kapanis: form kapanmayi kabul eder', frmAna.CloseQuery);
      FreeAndNil(frmAna);
      Bekle(500);
    end;
    Kontrol('Kapanis: form hatasiz serbest birakilir', True);
    Kontrol('Panel boyutu yazildi', Trim(TFile.ReadAllText(TPath.Combine(Klasor, 'panel.txt'))) = '333;201');
    Application.CreateForm(TfrmAna, frmAna);
    Kontrol('Panel boyutu geri gelir', (frmAna.pnlSol.Width = 333) and (frmAna.memSonuc.Height = 201));
    FreeAndNil(frmAna);
  except
    on E: Exception do
      Kontrol('Kapanis', False, E.ClassName + ': ' + E.Message);
  end;
  Rapor.Add('Hata sayisi: ' + IntToStr(Hata));
  Rapor.SaveToFile(GetEnvironmentVariable('FBTEST_CIKTI'), TEncoding.UTF8);
  Halt(Hata);
end.

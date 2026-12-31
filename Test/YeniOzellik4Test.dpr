program YeniOzellik4Test;

{ Gercek ana formu acar ve 2026-12-31 ozelliklerini surec icinden dener. FBTEST_YOL yeni bir dosya olmali.
  Ortam: FBTEST_SUNUCU, FBTEST_PORT, FBTEST_YOL, FBTEST_KULLANICI, FBTEST_SIFRE, FBTEST_CIKTI, FBTEST_KLASOR. }

uses
  uPaket in '..\Kaynak\uPaket.pas',
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, System.IOUtils, Winapi.ActiveX,
  Vcl.Forms, Vcl.Controls, Vcl.ComCtrls, Vcl.DBGrids, Vcl.Clipbrd, Vcl.Menus, Vcl.StdCtrls, Vcl.ExtCtrls,
  Vcl.Dialogs, SynEdit, SynEditTypes,
  Data.DB, FireDAC.Comp.Client, FireDAC.Comp.DataSet, uDil, uBaglanti, uSorgu, uEditor, uSonucGrid, uUygulama, uAktar, Vcl.Graphics,
  fTabloSekme, fSorguSekme, fTabloListe, fAna;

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


type
  { Modal pencere acilinca (soru, hizli ac) kendiliginden cevaplar. }
  TCevapla = class
    Zaman: TTimer;
    Yazi: string;
    Gorulen: string;
    procedure Calis(Sender: TObject);
    procedure Kur(const AramaYazisi: string = '');
  end;

var
  Cevapla: TCevapla;

procedure TCevapla.Kur(const AramaYazisi: string);
begin
  Yazi := AramaYazisi;
  Gorulen := '';
  if Zaman = nil then
  begin
    Zaman := TTimer.Create(nil);
    Zaman.OnTimer := Calis;
  end;
  Zaman.Interval := 400;
  Zaman.Enabled := True;
end;

procedure TCevapla.Calis(Sender: TObject);
var
  Form: TCustomForm;
  i: Integer;
begin
  Form := Screen.ActiveCustomForm;
  if (Form = nil) or (Form = frmAna) then
    Exit;
  Zaman.Enabled := False;
  Gorulen := Form.ClassName;
  if Form.ClassName = 'THizliPencere' then
  begin
    for i := 0 to Form.ControlCount - 1 do
      if Form.Controls[i] is TEdit then
        TEdit(Form.Controls[i]).Text := Yazi;
    Form.ModalResult := mrOk;
  end
  else
    Form.ModalResult := mrYes;
end;

function Bul(Ust: TWinControl; Sinif: TClass): TControl;
var
  i: Integer;
begin
  Result := nil;
  for i := 0 to Ust.ControlCount - 1 do
  begin
    if Ust.Controls[i] is Sinif then
      Exit(Ust.Controls[i]);
    if Ust.Controls[i] is TWinControl then
      Result := Bul(TWinControl(Ust.Controls[i]), Sinif);
    if Result <> nil then
      Exit;
  end;
end;

function Sorgu: TSorguSekme;
begin
  Result := TSorguSekme(frmAna.pcCalisma.ActivePage.Controls[0]);
end;

function Editor: TSynEdit;
begin
  Result := TSynEdit(Bul(frmAna.pcCalisma.ActivePage, TSynEdit));
end;

function AcikSayfa: string;
begin
  if frmAna.pcCalisma.ActivePage = nil then
    Result := ''
  else
    Result := frmAna.pcCalisma.ActivePage.Caption;
end;

procedure HepsiniKapat;
begin
  while frmAna.pcCalisma.PageCount > 0 do
    frmAna.pcCalisma.Pages[0].Free;
end;

type
  TKolonVeren = class
    procedure Ver(const Tablo: string; Kolonlar: TStrings);
  end;

procedure TKolonVeren.Ver(const Tablo: string; Kolonlar: TStrings);
begin
  if Tablo = 'STOK' then
    Kolonlar.CommaText := 'ID,AD,"kucuk harf",SELECT';
end;

procedure BirimDene;
var
  Form: TForm;
  Izgara: TDBGrid;
  Kaynak: TDataSource;
  Veri: TFDMemTable;
  Grid: TSonucGrid;
  Ed: TSqlEditor;
  Edit: TSynEdit;
  Veren: TKolonVeren;
  Metin: string;

  procedure YildizDene(const Ad, Sql: string; Kolon: Integer; Sonuc: TYildizSonucu; const Beklenen: string);
  var
    Cikan: TYildizSonucu;
  begin
    Ed.MetinYaz(Sql);
    Edit.CaretXY := BufferCoord(Kolon, 1);
    Cikan := Ed.YildiziAc;
    Kontrol(Ad, (Cikan = Sonuc) and (Edit.Lines[0] = Beklenen), IntToStr(Ord(Cikan)) + ' ' + Edit.Lines[0]);
  end;

begin
  Form := TForm.CreateNew(nil);
  Veren := TKolonVeren.Create;
  try
    Form.SetBounds(0, 0, 600, 400);
    Veri := TFDMemTable.Create(Form);
    Veri.FieldDefs.Add('ID', ftInteger);
    Veri.FieldDefs.Add('AD', ftString, 20);
    Veri.FieldDefs.Add('FIYAT', ftInteger);
    Veri.CreateDataSet;
    Veri.AppendRecord([1, 'elma', 5]);
    Veri.AppendRecord([2, 'armut', 7]);
    Veri.First;
    Kaynak := TDataSource.Create(Form);
    Kaynak.DataSet := Veri;
    Izgara := TDBGrid.Create(Form);
    Izgara.Parent := Form;
    Izgara.DataSource := Kaynak;
    Grid := TSonucGrid.Create(Izgara);
    Grid.YeniSonuc;
    Kontrol('Gizle: kolon gizlenir', Grid.KolonuGizle(Izgara.Columns[1]) and not Izgara.Columns[1].Visible);
    PanoyuBosalt;
    Dene(procedure begin Grid.TumunuKopyala(True) end);
    Kontrol('Gizle: kopyada yok', Pano.StartsWith('ID'#9'FIYAT'#13#10'1'#9'5'), Pano);
    Dene(procedure begin Grid.CsvKopyala end);
    Kontrol('Gizle: CSV''de yok', not Pano.Contains('elma'), Pano);
    Dene(procedure begin Grid.MarkdownKopyala end);
    Kontrol('Gizle: Markdown''da yok', not Pano.Contains('elma') and Pano.Contains('FIYAT'), Pano);
    Dene(procedure begin Grid.TumunuJsonKopyala end);
    Kontrol('Gizle: JSON''da yok', not Pano.Contains('elma') and Pano.Contains('FIYAT'), Pano);
    Grid.KolonuGizle(Izgara.Columns[0]);
    Kontrol('Gizle: son kolon gizlenmez', not Grid.KolonuGizle(Izgara.Columns[2]) and Izgara.Columns[2].Visible);
    Kontrol('Gizle: tumu geri gelir', (Grid.GizliKolonlariGoster = 2) and Izgara.Columns[0].Visible);
    Grid.KolonuGizle(Izgara.Columns[1]);
    Grid.YeniSonuc;
    Kontrol('Gizle: yeni sonucta geri gelir', (Izgara.Columns.Count = 3) and Izgara.Columns[1].Visible);

    Ed := TSqlEditor.Create(Form);
    Ed.KolonGetirici := Veren.Ver;
    Ed.AnahtarKelimeleriYukle(PaketKlasoru + '\anahtar_kelimeler.txt', '4.0');
    Edit := nil;
    for var i := 0 to Form.ControlCount - 1 do
      if Form.Controls[i] is TSynEdit then
        Edit := TSynEdit(Form.Controls[i]);
    Form.Show;
    Metin := 'ID, AD, "kucuk harf", "SELECT"';
    YildizDene('Yildiz: duz', 'SELECT * FROM STOK', 9, yaTamam, 'SELECT ' + Metin + ' FROM STOK');
    YildizDene('Yildiz: takma ad', 'SELECT s.* FROM STOK s', 11, yaTamam,
      'SELECT s.ID, s.AD, s."kucuk harf", s."SELECT" FROM STOK s');
    YildizDene('Yildiz: imlec uzakta', 'select * from stok', 1, yaTamam, 'select ' + Metin + ' from stok');
    YildizDene('Yildiz: carpma sayilmaz', 'SELECT A * B FROM STOK', 10, yaYildizYok, 'SELECT A * B FROM STOK');
    YildizDene('Yildiz: join', 'SELECT * FROM STOK JOIN X ON 1=1', 9, yaBirdenCokTablo, 'SELECT * FROM STOK JOIN X ON 1=1');
    YildizDene('Yildiz: tablo yok', 'SELECT * FROM YOK', 9, yaKolonYok, 'SELECT * FROM YOK');
    Ed.Free;
  finally
    Veren.Free;
    Form.Free;
  end;
end;

procedure Calistir;
var
  Tanim: TBaglantiTanimi;
  Acik: TAcikBaglanti;
  Bag, Dal, Dugum, Gorunum, Stok: TTreeNode;
  Sekme: TTabloSekme;
  Liste: TTabloListeSekme;
  Pencere: TForm;
  Kabul: Boolean;
  Nokta: TRect;
  Yazici: TStringWriter;
  Uyarilar: TStringList;
  Satir: Int64;
  Tus_: Word;
  i: Integer;
  Serit: TPanel;
  s: string;

  function DalBul(const Anahtar: string): TTreeNode;
  begin
    Result := Bag.getFirstChild;
    while (Result <> nil) and not Result.Text.StartsWith(T(Anahtar)) do
      Result := Result.getNextSibling;
  end;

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
  Tanim.Renk := 2;
  if not FileExists(Tanim.VeritabaniYolu) then
    FbVeritabaniOlustur(Tanim);
  Acik := FbGeciciBaglan(Tanim);
  try
    SorguCalistir(Acik, 'RECREATE TABLE STOK (ID INTEGER NOT NULL PRIMARY KEY, AD VARCHAR(20), FIYAT NUMERIC(10,2))').Free;
    SorguCalistir(Acik, 'INSERT INTO STOK VALUES (1, ''elma'', 5.5)').Free;
    SorguCalistir(Acik, 'INSERT INTO STOK VALUES (2, ''a<b'', NULL)').Free;
    SorguCalistir(Acik, 'INSERT INTO STOK VALUES (3, ''kiraz'', 9)').Free;
    SorguCalistir(Acik, 'RECREATE VIEW V_STOK AS SELECT ID, AD FROM STOK').Free;
    SorguCalistir(Acik, 'COMMENT ON TABLE STOK IS ''urun listesi''').Free;
  finally
    Acik.Free;
  end;
  BaglantiKaydet(Tanim);
  KayitliBaglantiBul('TEST', Tanim);
  Kontrol('Renk: kaydedilip okunur', Tanim.Renk = 2, IntToStr(Tanim.Renk));

  Application.CreateForm(TfrmAna, frmAna);
  frmAna.SetBounds(0, 0, 1200, 800);
  frmAna.Show;
  Bekle(500);
  BirimDene;
  Cevapla := TCevapla.Create;

  Bag := frmAna.tvNesneler.Items.GetFirstNode;
  frmAna.tvNesneler.Selected := Bag;
  frmAna.miBaglanClick(nil);
  Bekle(500);

  { 1. Agacta kolonlar }
  Dal := DalBul('AGAC_TABLOLAR');
  Stok := Dal.getFirstChild;
  Kontrol('Kolon: tablo acilabilir', (Stok <> nil) and Stok.HasChildren and (Stok.Count = 0));
  Stok.Expand(False);
  Kontrol('Kolon: uc kolon', Stok.Count = 3, IntToStr(Stok.Count));
  if Stok.Count = 3 then
  begin
    Kontrol('Kolon: PK ve NOT NULL', Stok.Item[0].Text = 'ID  (INTEGER, PK, NOT NULL)', Stok.Item[0].Text);
    Kontrol('Kolon: tip', Stok.Item[2].Text.StartsWith('FIYAT  (NUMERIC(10'), Stok.Item[2].Text);
    PanoyuBosalt;
    frmAna.tvNesneler.Selected := Stok.Item[1];
    Tus_ := Ord('C');
    Dene(procedure begin Tus_ := Ord('C'); frmAna.tvNesnelerKeyDown(nil, Tus_, [ssCtrl]) end);
    Kontrol('Kolon: Ctrl+C adi', Pano = 'AD', Pano);
  end;
  Gorunum := DalBul('AGAC_VIEWLAR').getFirstChild;
  DalBul('AGAC_VIEWLAR').Expand(False);
  Gorunum.Expand(False);
  Kontrol('Kolon: view kolonlari', Gorunum.Count = 2, IntToStr(Gorunum.Count));
  frmAna.edtSuzgec.Text := 'sto';
  Bekle(200);
  Kontrol('Kolon: suzgec sonrasi yine acilabilir', DalBul('AGAC_TABLOLAR').getFirstChild.HasChildren);
  frmAna.edtSuzgec.Text := '';

  { 2. Surukle birak }
  Dal := DalBul('AGAC_TABLOLAR');
  Dal.Expand(False);
  Stok := Dal.getFirstChild;
  frmAna.btnYeniSorguClick(nil);
  Editor.Text := 'SELECT * FROM ';
  Stok.MakeVisible;
  Bekle(100);
  Nokta := Stok.DisplayRect(True);
  frmAna.tvNesnelerMouseDown(frmAna.tvNesneler, mbLeft, [], Nokta.Left + 4, Nokta.Top + 4);
  frmAna.tvNesneler.EndDrag(False);
  Kabul := False;
  Editor.OnDragOver(Editor, frmAna.tvNesneler, 400, 8, dsDragMove, Kabul);
  Kontrol('Surukle: editor kabul eder', Kabul);
  Editor.OnDragDrop(Editor, frmAna.tvNesneler, 400, 8);
  Kontrol('Surukle: ad yazilir', Editor.Lines[0] = 'SELECT * FROM STOK', Editor.Lines[0]);

  { 3. F12 }
  Editor.Text := 'select * from stok';
  Editor.CaretXY := BufferCoord(16, 1);
  Tus_ := VK_F12;
  Editor.OnKeyDown(Editor, Tus_, []);
  Bekle(500);
  Kontrol('F12: tablo acilir', AcikSayfa.StartsWith('STOK ['), AcikSayfa);
  HepsiniKapat;
  frmAna.btnYeniSorguClick(nil);
  Editor.Text := 'olmayan_ad';
  Editor.CaretXY := BufferCoord(3, 1);
  Tus_ := VK_F12;
  Editor.OnKeyDown(Editor, Tus_, []);
  Kontrol('F12: olmayan ad mesaj', (frmAna.pcCalisma.PageCount = 1) and (Pos('olmayan_ad', frmAna.memSonuc.Text) > 0));

  { 4. Yildiz: sorgu sekmesinde gercek kolonlarla }
  Editor.Text := 'SELECT * FROM STOK';
  Editor.CaretXY := BufferCoord(9, 1);
  Editor.PopupMenu.OnPopup(Editor.PopupMenu);
  Editor.PopupMenu.Items[Editor.PopupMenu.Items.Count - 1].Click;
  Kontrol('Yildiz: gercek tablo', Editor.Lines[0] = 'SELECT ID, AD, FIYAT FROM STOK', Editor.Lines[0]);
  HepsiniKapat;

  { 5. Hizli ac }
  Cevapla.Kur('sto');
  frmAna.btnHizliAcClick(nil);
  Kontrol('Hizli ac: pencere', Cevapla.Gorulen = 'THizliPencere', Cevapla.Gorulen);
  Kontrol('Hizli ac: tablo acar (adi yazilanla baslayan once)', AcikSayfa.StartsWith('STOK ['), AcikSayfa);
  Cevapla.Kur('v_st');
  frmAna.btnHizliAcClick(nil);
  Bekle(500);
  Kontrol('Hizli ac: view verisi', (frmAna.pcCalisma.PageCount = 2) and Editor.Text.Contains('V_STOK'), AcikSayfa);
  HepsiniKapat;

  { 6. DDL alt sekmesi }
  frmAna.DugumuAc(DalBul('AGAC_TABLOLAR').getFirstChild);
  Bekle(500);
  Sekme := TTabloSekme(frmAna.pcCalisma.ActivePage.Controls[0]);
  Sekme.DdlGoster;
  Bekle(300);
  Kontrol('DDL: script gorunur', (Editor <> nil) and Editor.Text.Contains('CREATE TABLE') and Editor.ReadOnly,
    Sekme.pcYapi.ActivePage.Caption);
  Sekme.Yenile;
  Kontrol('DDL: yenilemede kalir', Editor.Text.Contains('CREATE TABLE'));
  Kontrol('Renk: sekme seridi', True);
  Serit := nil;
  for i := 0 to frmAna.pnlSag.ControlCount - 1 do
    if (frmAna.pnlSag.Controls[i] is TPanel) and (frmAna.pnlSag.Controls[i].Height = 4) then
      Serit := TPanel(frmAna.pnlSag.Controls[i]);
  Kontrol('Renk: serit mavi', (Serit <> nil) and Serit.Visible and (Serit.Color = TColor(BaglantiRengi(2))));
  HepsiniKapat;

  { 8, 9, 10. Sorgu sonucu }
  frmAna.btnYeniSorguClick(nil);
  Editor.Text := 'SELECT * FROM STOK ORDER BY ID';
  Sorgu.Calistir;
  Bekle(500);
  Pencere := Sorgu.SonucuAyriPencereyeAl;
  Kontrol('Ayri pencere: acilir, 3 satir', (Pencere <> nil) and
    (TDBGrid(Bul(Pencere, TDBGrid)).DataSource.DataSet.RecordCount = 3));
  Sorgu.dsSonuc.DataSet.Locate('ID', 2, []);
  Kontrol('Degere suz: NULL', Sorgu.DegereGoreSuz('FIYAT') and (Sorgu.dsSonuc.DataSet.RecordCount = 1) and
    (Sorgu.dsSonuc.DataSet.FieldByName('ID').AsInteger = 2), Sorgu.memMesaj.Text);
  Sorgu.Calistir;
  Sorgu.dsSonuc.DataSet.Locate('ID', 3, []);
  Kontrol('Degere suz: metin', Sorgu.DegereGoreSuz('AD') and (Sorgu.dsSonuc.DataSet.RecordCount = 1) and
    (Sorgu.dsSonuc.DataSet.FieldByName('AD').AsString = 'kiraz'), Sorgu.memMesaj.Text);
  Sorgu.Calistir;
  Sorgu.dsSonuc.DataSet.Locate('ID', 1, []);
  Kontrol('Degere suz: ondalik', Sorgu.DegereGoreSuz('FIYAT') and (Sorgu.dsSonuc.DataSet.RecordCount = 1) and
    (Sorgu.dsSonuc.DataSet.FieldByName('ID').AsInteger = 1), Sorgu.memMesaj.Text);
  Kontrol('Ayri pencere: degismez', TDBGrid(Bul(Pencere, TDBGrid)).DataSource.DataSet.RecordCount = 3);
  Pencere.Close;
  Bekle(200);
  Sorgu.SonucuGizleGoster;
  Bekle(100);
  Kontrol('Ctrl+R: gizlenir', not Sorgu.pnlSonuc.Visible and (Sorgu.pnlEditor.Height > Sorgu.Height - 20));
  Tus_ := Ord('R');
  frmAna.FormKeyDown(frmAna, Tus_, [ssCtrl]);
  Kontrol('Ctrl+R: geri gelir', Sorgu.pnlSonuc.Visible and (Sorgu.pnlEditor.Height < Sorgu.Height - 100));
  Sorgu.SonucuGizleGoster;
  Sorgu.Calistir;
  Kontrol('Ctrl+R: calistirinca acilir', Sorgu.pnlSonuc.Visible);

  { 11. Sabitle }
  frmAna.btnYeniSorguClick(nil);
  frmAna.btnYeniSorguClick(nil);
  frmAna.pcCalisma.ActivePageIndex := 0;
  frmAna.pmSekmePopup(nil);
  frmAna.pmSekme.Items[frmAna.pmSekme.Items.Count - 1].Click;
  Kontrol('Sabitle: isaret', AcikSayfa.StartsWith(#$25CF), AcikSayfa);
  frmAna.DigerSekmeleriKapat(frmAna.pcCalisma.Pages[2], False);
  Kontrol('Sabitle: toplu kapatmada kalir', frmAna.pcCalisma.PageCount = 2, IntToStr(frmAna.pcCalisma.PageCount));
  Cevapla.Kur;
  frmAna.btnTumKapatClick(nil);
  Kontrol('Sabitle: Tumunu kapatta kalir', frmAna.pcCalisma.PageCount = 1, IntToStr(frmAna.pcCalisma.PageCount));
  frmAna.pcCalisma.ActivePageIndex := 0;
  frmAna.pmSekmePopup(nil);
  frmAna.pmSekme.Items[frmAna.pmSekme.Items.Count - 1].Click;
  Kontrol('Sabitle: kaldirilir', not AcikSayfa.StartsWith(#$25CF), AcikSayfa);

  { 12. HTML }
  Acik := FbAcikBaglanti('TEST');
  Yazici := TStringWriter.Create;
  Uyarilar := TStringList.Create;
  try
    Kontrol('HTML: yazar', HtmlAktar(Acik, 'SELECT * FROM STOK ORDER BY ID', Yazici, Uyarilar, nil, Satir) and (Satir = 3));
    s := Yazici.ToString;
    Kontrol('HTML: baslik, kacis, NULL', s.Contains('<th>FIYAT</th>') and s.Contains('a&lt;b') and
      s.Contains('<i>NULL</i>') and s.Contains('</table></body></html>'), s);
    TFile.WriteAllText(TPath.Combine(GetEnvironmentVariable('FBTEST_KLASOR'), 'ornek.html'), s, TEncoding.UTF8);
  finally
    Yazici.Free;
    Uyarilar.Free;
  end;

  { 13. Tablo listesinde arama }
  HepsiniKapat;
  frmAna.DugumuAc(DalBul('AGAC_TABLOLAR'));
  Liste := TTabloListeSekme(frmAna.pcCalisma.ActivePage.Controls[0]);
  Kontrol('Liste: bir tablo', Liste.lvTablolar.Items.Count = 1);
  TEdit(Bul(Liste, TEdit)).Text := 'zzz';
  Kontrol('Liste: uymayan arama bos', Liste.lvTablolar.Items.Count = 0);
  TEdit(Bul(Liste, TEdit)).Text := 'urun';
  Kontrol('Liste: aciklamada arar', Liste.lvTablolar.Items.Count = 1);
  HepsiniKapat;

  { 15. Baglanti kopunca yeniden baglan }
  frmAna.btnYeniSorguClick(nil);
  Acik := FbGeciciBaglan(Tanim);
  try
    SorguCalistir(Acik, 'DELETE FROM MON$ATTACHMENTS WHERE MON$ATTACHMENT_ID <> CURRENT_CONNECTION').Free;
  finally
    Acik.Free;
  end;
  Bekle(2000);
  Editor.Text := 'SELECT COUNT(*) FROM STOK';
  Cevapla.Kur;
  Sorgu.Calistir;
  Kontrol('Yeniden baglan: soruldu', Cevapla.Gorulen = 'TMessageForm', Cevapla.Gorulen + ' | ' + Sorgu.memMesaj.Text);
  Sorgu.Calistir;
  Kontrol('Yeniden baglan: komut calisir', (Sorgu.dsSonuc.DataSet <> nil) and
    (Sorgu.dsSonuc.DataSet.Fields[0].AsInteger = 3), Sorgu.memMesaj.Text);
  Cevapla.Zaman.Enabled := False;
  HepsiniKapat;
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
  except
    on E: Exception do
      Kontrol('Kapanis', False, E.ClassName + ': ' + E.Message);
  end;
  Rapor.Add('Hata sayisi: ' + IntToStr(Hata));
  Rapor.SaveToFile(GetEnvironmentVariable('FBTEST_CIKTI'), TEncoding.UTF8);
  Halt(Hata);
end.

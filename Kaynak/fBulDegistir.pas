{ fBulDegistir.pas - SQL editoru icin "Bul ve degistir" penceresi (Ctrl+F, Ctrl+H, seritte Bul / Degistir).

  Pencere editorun yanindan ayrilmaz (modal degil): arayip bulunani editorde gorup yazmaya devam edilebilir.
  Is TSqlEditor.Bul/Degistir/TumunuDegistir'de yapilir; burasi sadece arayuz. Pencere kod icinde kurulur
  (.dfm yok), bir kez olusturulur ve gizlenip yeniden acilir. Editor kapanirsa (sekme kapatilinca)
  pencere de gizlenir, kapanmis editore dokunulmaz. }
unit fBulDegistir;

interface

uses
  System.SysUtils, System.Classes, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls, Vcl.ExtCtrls,
  uDil, uEditor;

type
  TfrmBulDegistir = class(TForm)
  private
    FEditor: TSqlEditor;
    lblAranan: TLabel;
    lblYeni: TLabel;
    edtAranan: TEdit;
    edtYeni: TEdit;
    chkBuyukKucuk: TCheckBox;
    chkTumKelime: TCheckBox;
    pnlDugmeler: TFlowPanel;
    btnSonraki: TButton;
    btnDegistir: TButton;
    btnTumunu: TButton;
    btnKapat: TButton;
    lblDurum: TLabel;
    procedure DugmeKur(Dugme: TButton; Tiklama: TNotifyEvent);
    procedure Yazilar;
    procedure SonrakiClick(Sender: TObject);
    procedure DegistirClick(Sender: TObject);
    procedure TumunuClick(Sender: TObject);
    procedure KapatClick(Sender: TObject);
    procedure KapaninGizle(Sender: TObject; var Action: TCloseAction);
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    constructor Create(Sahip: TComponent); override;
    procedure Goster(Editor: TSqlEditor);
  end;

{ uEditor.BulDegistirGoster buraya baglanir (fAna olusturulurken). }
procedure BulDegistirGoster(Editor: TSqlEditor);

implementation

var
  Pencere: TfrmBulDegistir;

procedure BulDegistirGoster(Editor: TSqlEditor);
begin
  if Pencere = nil then
    Pencere := TfrmBulDegistir.Create(Application);
  Pencere.Goster(Editor);
end;

constructor TfrmBulDegistir.Create(Sahip: TComponent);
begin
  inherited CreateNew(Sahip);
  BorderStyle := bsDialog;
  Position := poMainFormCenter;
  PopupParent := Application.MainForm;
  KeyPreview := False;
  ClientWidth := 560;
  Font.Name := 'Segoe UI';
  Font.Size := 9;
  OnClose := KapaninGizle;

  lblAranan := TLabel.Create(Self);
  lblAranan.Parent := Self;
  lblYeni := TLabel.Create(Self);
  lblYeni.Parent := Self;
  edtAranan := TEdit.Create(Self);
  edtAranan.Parent := Self;
  edtYeni := TEdit.Create(Self);
  edtYeni.Parent := Self;
  chkBuyukKucuk := TCheckBox.Create(Self);
  chkBuyukKucuk.Parent := Self;
  chkTumKelime := TCheckBox.Create(Self);
  chkTumKelime.Parent := Self;
  pnlDugmeler := TFlowPanel.Create(Self);
  pnlDugmeler.Parent := Self;
  pnlDugmeler.BevelOuter := bvNone;
  pnlDugmeler.FlowStyle := fsLeftRightTopBottom;
  lblDurum := TLabel.Create(Self);
  lblDurum.Parent := Self;
  btnSonraki := TButton.Create(Self);
  DugmeKur(btnSonraki, SonrakiClick);
  btnDegistir := TButton.Create(Self);
  DugmeKur(btnDegistir, DegistirClick);
  btnTumunu := TButton.Create(Self);
  DugmeKur(btnTumunu, TumunuClick);
  btnKapat := TButton.Create(Self);
  DugmeKur(btnKapat, KapatClick);
  btnSonraki.Default := True;
  btnKapat.Cancel := True;
end;

procedure TfrmBulDegistir.DugmeKur(Dugme: TButton; Tiklama: TNotifyEvent);
begin
  Dugme.Parent := pnlDugmeler;
  Dugme.OnClick := Tiklama;
  Dugme.Margins.SetBounds(0, 0, 8, 0);
  Dugme.AlignWithMargins := True;
end;

{ Yazilar secili dilde yazilir; her acilista yenilenir (dil aninda degisebilsin). Konumlar yaziya gore. }
procedure TfrmBulDegistir.Yazilar;
var
  Etiket, Kutu, Y, Genislik, i: Integer;
begin
  Caption := T('BUL_BASLIK');
  lblAranan.Caption := T('BUL_ARANAN');
  lblYeni.Caption := T('BUL_YENI');
  chkBuyukKucuk.Caption := T('BUL_BUYUK_KUCUK');
  chkTumKelime.Caption := T('BUL_TUM_KELIME');
  btnSonraki.Caption := T('BUL_SONRAKI');
  btnDegistir.Caption := T('BUL_DEGISTIR');
  btnTumunu.Caption := T('BUL_TUMUNU');
  btnKapat.Caption := T('BTN_KAPAT');
  Canvas.Font.Assign(Font);
  Etiket := Canvas.TextWidth(lblAranan.Caption);
  if Canvas.TextWidth(lblYeni.Caption) > Etiket then
    Etiket := Canvas.TextWidth(lblYeni.Caption);
  Kutu := 12 + Etiket + 12;
  lblAranan.SetBounds(12, 18, Etiket, 16);
  lblYeni.SetBounds(12, 50, Etiket, 16);
  edtAranan.SetBounds(Kutu, 14, ClientWidth - Kutu - 12, 24);
  edtYeni.SetBounds(Kutu, 46, ClientWidth - Kutu - 12, 24);
  Y := 80;
  chkBuyukKucuk.Width := Canvas.TextWidth(chkBuyukKucuk.Caption) + 28;
  chkTumKelime.Width := Canvas.TextWidth(chkTumKelime.Caption) + 28;
  chkBuyukKucuk.SetBounds(Kutu, Y, chkBuyukKucuk.Width, 20);
  chkTumKelime.SetBounds(Kutu + chkBuyukKucuk.Width + 12, Y, chkTumKelime.Width, 20);
  { Dugmeler yaziya gore uzar (Almanca kesilmesin); sigmazsa alt satira iner. }
  Genislik := 0;
  for i := 0 to pnlDugmeler.ControlCount - 1 do
    if pnlDugmeler.Controls[i] is TButton then
    begin
      pnlDugmeler.Controls[i].Width := Canvas.TextWidth(TButton(pnlDugmeler.Controls[i]).Caption) + 32;
      if pnlDugmeler.Controls[i].Width < 90 then
        pnlDugmeler.Controls[i].Width := 90;
      pnlDugmeler.Controls[i].Height := 28;
      Genislik := Genislik + pnlDugmeler.Controls[i].Width + 8;
    end;
  if Genislik + 24 > ClientWidth then
    ClientWidth := Genislik + 24;
  edtAranan.Width := ClientWidth - Kutu - 12;
  edtYeni.Width := ClientWidth - Kutu - 12;
  pnlDugmeler.SetBounds(12, Y + 32, ClientWidth - 24, 32);
  lblDurum.SetBounds(12, Y + 72, ClientWidth - 24, 16);
  ClientHeight := Y + 100;
end;

procedure TfrmBulDegistir.Goster(Editor: TSqlEditor);
var
  Secili: string;
begin
  FEditor := Editor;
  FEditor.FreeNotification(Self);
  Yazilar;
  lblDurum.Caption := '';
  { Editorde tek satirlik yazi seciliyse arananin yerine konur. }
  Secili := Editor.SeciliMetin;
  if (Secili <> '') and (Pos(#10, Secili) = 0) and (Pos(#13, Secili) = 0) then
    edtAranan.Text := Secili;
  Show;
  BringToFront;
  edtAranan.SetFocus;
  edtAranan.SelectAll;
end;

procedure TfrmBulDegistir.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited;
  if (Operation = opRemove) and (AComponent = FEditor) then
  begin
    FEditor := nil;
    Hide;
  end;
end;

procedure TfrmBulDegistir.SonrakiClick(Sender: TObject);
begin
  if FEditor = nil then
    Exit;
  if FEditor.Bul(edtAranan.Text, chkBuyukKucuk.Checked, chkTumKelime.Checked) then
    lblDurum.Caption := ''
  else
    lblDurum.Caption := T('BUL_YOK');
end;

procedure TfrmBulDegistir.DegistirClick(Sender: TObject);
begin
  if FEditor = nil then
    Exit;
  FEditor.Degistir(edtAranan.Text, edtYeni.Text, chkBuyukKucuk.Checked, chkTumKelime.Checked);
  lblDurum.Caption := '';
end;

procedure TfrmBulDegistir.TumunuClick(Sender: TObject);
var
  Sayi: Integer;
begin
  if FEditor = nil then
    Exit;
  Sayi := FEditor.TumunuDegistir(edtAranan.Text, edtYeni.Text, chkBuyukKucuk.Checked, chkTumKelime.Checked);
  if Sayi = 0 then
    lblDurum.Caption := T('BUL_YOK')
  else
    lblDurum.Caption := TF('BUL_SAYI', [Sayi]);
end;

procedure TfrmBulDegistir.KapatClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmBulDegistir.KapaninGizle(Sender: TObject; var Action: TCloseAction);
begin
  Action := caHide;
  if (FEditor <> nil) and (Application.MainForm <> nil) and Application.MainForm.Visible then
    FEditor.OdakVer;
end;

end.

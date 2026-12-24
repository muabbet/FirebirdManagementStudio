{ fBoyut.pas - "Veritabani boyutu" penceresi (7w-13). Yalniz okur.
  Ustte dosya boyutu, altta tablolar (kayit, kolon, index sayisi; kayit sayisina gore buyukten kucuge).
  Is uBoyut'ta; burasi sadece arayuz. Pencere kod icinde kurulur (.dfm yok). }
unit fBoyut;

interface

uses
  System.SysUtils, System.Classes, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls,
  uDil, uOnay, uBaglanti, uBoyut;

type
  TfrmBoyut = class(TForm)
  private
    lblDosya: TLabel;
    lblNot: TLabel;
    lvTablo: TListView;
    pnlAlt: TPanel;
    btnKapat: TButton;
    btnKopyala: TButton;
    procedure btnKopyalaClick(Sender: TObject);
  public
    constructor Create(Sahip: TComponent); override;
    procedure Doldur(Bag: TAcikBaglanti);
  end;

procedure BoyutPenceresiniGoster(Bag: TAcikBaglanti);

implementation

uses
  uUygulama;

procedure BoyutPenceresiniGoster(Bag: TAcikBaglanti);
var
  Pencere: TfrmBoyut;
begin
  Pencere := TfrmBoyut.Create(Application);
  try
    Pencere.Doldur(Bag);
    Pencere.ShowModal;
  finally
    Pencere.Free;
  end;
end;

constructor TfrmBoyut.Create(Sahip: TComponent);
var
  Kolon: TListColumn;
  i: Integer;
begin
  inherited CreateNew(Sahip);
  Position := poMainFormCenter;
  PopupParent := Application.MainForm;
  ClientWidth := 640;
  ClientHeight := 460;
  Font.Name := 'Segoe UI';
  Font.Size := 9;
  lblDosya := TLabel.Create(Self);
  lblDosya.Parent := Self;
  lblDosya.Align := alTop;
  lblDosya.AlignWithMargins := True;
  lblDosya.Margins.SetBounds(12, 12, 12, 0);
  lblNot := TLabel.Create(Self);
  lblNot.Parent := Self;
  { Aciklama, dosya boyutu satirinin altinda dursun. }
  lblNot.Top := 100;
  lblNot.Align := alTop;
  lblNot.AlignWithMargins := True;
  lblNot.Margins.SetBounds(12, 4, 12, 8);
  lblNot.WordWrap := True;
  pnlAlt := TPanel.Create(Self);
  pnlAlt.Parent := Self;
  pnlAlt.Align := alBottom;
  pnlAlt.Height := 44;
  pnlAlt.BevelOuter := bvNone;
  btnKapat := TButton.Create(Self);
  btnKapat.Parent := pnlAlt;
  btnKapat.ModalResult := mrCancel;
  btnKapat.Cancel := True;
  btnKapat.Default := True;
  btnKopyala := TButton.Create(Self);
  btnKopyala.Parent := pnlAlt;
  btnKopyala.OnClick := btnKopyalaClick;
  lvTablo := TListView.Create(Self);
  lvTablo.Parent := Self;
  lvTablo.Align := alClient;
  lvTablo.AlignWithMargins := True;
  lvTablo.Margins.SetBounds(12, 0, 12, 0);
  lvTablo.ViewStyle := vsReport;
  lvTablo.ReadOnly := True;
  lvTablo.RowSelect := True;
  for i := 0 to 3 do
  begin
    Kolon := lvTablo.Columns.Add;
    if i = 0 then
      Kolon.Width := 280
    else
    begin
      Kolon.Width := 100;
      Kolon.Alignment := taRightJustify;
    end;
  end;
end;

procedure TfrmBoyut.btnKopyalaClick(Sender: TObject);
begin
  ListeyiPanoyaKopyala(lvTablo);
end;

procedure TfrmBoyut.Doldur(Bag: TAcikBaglanti);
var
  Rapor: TBoyutRaporu;
  Tablo: TTabloBoyutu;
  Oge: TListItem;
  Toplam: Int64;
begin
  Caption := T('BOYUT_BASLIK') + ' - ' + Bag.Tanim.Ad;
  lvTablo.Columns[0].Caption := T('BOYUT_KOL_TABLO');
  lvTablo.Columns[1].Caption := T('BOYUT_KOL_KAYIT');
  lvTablo.Columns[2].Caption := T('BOYUT_KOL_KOLON');
  lvTablo.Columns[3].Caption := T('BOYUT_KOL_INDEX');
  btnKapat.Caption := T('BTN_KAPAT');
  DugmeyiYaziyaUydur(btnKapat);
  btnKapat.SetBounds(ClientWidth - btnKapat.Width - 12, 8, btnKapat.Width, 28);
  btnKapat.Anchors := [akTop, akRight];
  btnKopyala.Caption := T('MENU_LISTE_KOPYALA');
  DugmeyiYaziyaUydur(btnKopyala);
  btnKopyala.SetBounds(12, 8, btnKopyala.Width, 28);
  lblNot.Caption := T('BOYUT_NOT');
  Screen.Cursor := crHourGlass;
  try
    Rapor := BoyutRaporuOku(Bag);
  finally
    Screen.Cursor := crDefault;
  end;
  if Rapor.DosyaBayt > 0 then
    lblDosya.Caption := TF('BOYUT_DOSYA', [BaytMetni(Rapor.DosyaBayt)])
  else
    lblDosya.Caption := T('BOYUT_DOSYA_YOK');
  Toplam := 0;
  lvTablo.Items.BeginUpdate;
  try
    lvTablo.Items.Clear;
    for Tablo in Rapor.Tablolar do
    begin
      Oge := lvTablo.Items.Add;
      Oge.Caption := Tablo.Ad;
      if Tablo.Kayit < 0 then
        Oge.SubItems.Add('?')
      else
      begin
        Oge.SubItems.Add(FormatFloat('#,##0', Tablo.Kayit));
        Toplam := Toplam + Tablo.Kayit;
      end;
      Oge.SubItems.Add(IntToStr(Tablo.KolonSayisi));
      Oge.SubItems.Add(IntToStr(Tablo.IndexSayisi));
    end;
  finally
    lvTablo.Items.EndUpdate;
  end;
  lblDosya.Caption := lblDosya.Caption + '   ' + TF('BOYUT_TOPLAM', [Length(Rapor.Tablolar), FormatFloat('#,##0', Toplam)]);
end;

end.

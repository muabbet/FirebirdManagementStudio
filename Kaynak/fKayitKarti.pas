{ fKayitKarti.pas - Kayit karti penceresi (7w-9): gridde secili kaydin kolonlari alt alta (kolon | deger).
  Onceki / Sonraki gridin imlecini oynatir (grid de birlikte gider). Secilen degerin tamami alttaki kutuda gorunur.
  Yalniz okur: hicbir deger degistirilmez. Satirlari hazirlayan is uKayitKarti'dadir. }
unit fKayitKarti;

interface

uses
  System.SysUtils, System.Classes, System.Types, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls,
  Vcl.Graphics, Vcl.Clipbrd, Data.DB,
  uDil, uKayitKarti;

type
  TfrmKayitKarti = class(TForm)
    pnlUst: TPanel;
    lblKonum: TLabel;
    btnSonraki: TButton;
    btnOnceki: TButton;
    lvAlanlar: TListView;
    spAyirici: TSplitter;
    memDeger: TMemo;
    pnlAlt: TPanel;
    btnKopyala: TButton;
    btnTumunuKopyala: TButton;
    btnKapat: TButton;
    procedure btnOncekiClick(Sender: TObject);
    procedure btnSonrakiClick(Sender: TObject);
    procedure btnKopyalaClick(Sender: TObject);
    procedure btnTumunuKopyalaClick(Sender: TObject);
    procedure lvAlanlarSelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
    procedure lvAlanlarCustomDrawSubItem(Sender: TCustomListView; Item: TListItem; SubItem: Integer;
      State: TCustomDrawState; var DefaultDraw: Boolean);
  private
    FVeri: TDataSet;
    FBaslik: string;
    FSatirlar: TArray<TKartSatiri>;
    procedure Doldur;
    function DegerYazisi(const Satir: TKartSatiri): string;
  end;

{ Veri kumesinin bulundugu kayit icin karti acar (pencere kapanana kadar bekler). Baslik: tablo adi ya da "Sorgu 1". }
procedure KayitKartiGoster(const Baslik: string; Veri: TDataSet);

implementation

{$R *.dfm}

procedure DugmeyiYaziyaUydur(Pencere: TForm; Dugme: TButton);
begin
  Pencere.Canvas.Font.Assign(Pencere.Font);
  Dugme.Width := Dugme.Constraints.MinWidth;
  if Pencere.Canvas.TextWidth(Dugme.Caption) + 32 > Dugme.Width then
    Dugme.Width := Pencere.Canvas.TextWidth(Dugme.Caption) + 32;
end;

procedure KayitKartiGoster(const Baslik: string; Veri: TDataSet);
var
  Pencere: TfrmKayitKarti;
begin
  if (Veri = nil) or not Veri.Active or Veri.IsEmpty then
    Exit;
  Pencere := TfrmKayitKarti.Create(Application);
  try
    Pencere.FVeri := Veri;
    Pencere.FBaslik := Baslik;
    Pencere.Caption := TF('KART_BASLIK', [Baslik]);
    Pencere.btnOnceki.Caption := T('KART_ONCEKI');
    Pencere.btnSonraki.Caption := T('KART_SONRAKI');
    Pencere.btnKopyala.Caption := T('KART_KOPYALA');
    Pencere.btnTumunuKopyala.Caption := T('KART_TUMUNU_KOPYALA');
    Pencere.btnKapat.Caption := T('BTN_KAPAT');
    Pencere.lvAlanlar.Columns[0].Caption := T('KART_KOLON');
    Pencere.lvAlanlar.Columns[1].Caption := T('KART_DEGER');
    DugmeyiYaziyaUydur(Pencere, Pencere.btnOnceki);
    DugmeyiYaziyaUydur(Pencere, Pencere.btnSonraki);
    DugmeyiYaziyaUydur(Pencere, Pencere.btnKopyala);
    DugmeyiYaziyaUydur(Pencere, Pencere.btnTumunuKopyala);
    DugmeyiYaziyaUydur(Pencere, Pencere.btnKapat);
    Pencere.Doldur;
    Pencere.ShowModal;
  finally
    Pencere.Free;
  end;
end;

function TfrmKayitKarti.DegerYazisi(const Satir: TKartSatiri): string;
begin
  if Satir.Bos then
    Result := 'NULL'
  else if Satir.Ikili then
    Result := TF('KART_IKILI', [Satir.Boyut])
  else
    Result := Satir.Deger;
end;

{ Bulunulan kaydi listeye yazar; secili kolon (varsa) secili kalir. }
procedure TfrmKayitKarti.Doldur;
var
  Satir: TKartSatiri;
  Oge: TListItem;
  Secili, i: Integer;
begin
  Secili := 0;
  if lvAlanlar.Selected <> nil then
    Secili := lvAlanlar.Selected.Index;
  FSatirlar := KartSatirlari(FVeri);
  lvAlanlar.Items.BeginUpdate;
  try
    lvAlanlar.Items.Clear;
    for Satir in FSatirlar do
    begin
      Oge := lvAlanlar.Items.Add;
      Oge.Caption := Satir.Ad;
      Oge.SubItems.Add(TekSatir(DegerYazisi(Satir)));
    end;
  finally
    lvAlanlar.Items.EndUpdate;
  end;
  lvAlanlar.Columns[0].Width := 60;
  Canvas.Font.Assign(lvAlanlar.Font);
  for i := 0 to High(FSatirlar) do
    if Canvas.TextWidth(FSatirlar[i].Ad) + 24 > lvAlanlar.Columns[0].Width then
      lvAlanlar.Columns[0].Width := Canvas.TextWidth(FSatirlar[i].Ad) + 24;
  { Deger kolonu kalan genisligi kendisi doldurur (AutoSize, dfm'de). }
  if lvAlanlar.Items.Count > 0 then
  begin
    if Secili >= lvAlanlar.Items.Count then
      Secili := 0;
    lvAlanlar.Items[Secili].Selected := True;
    lvAlanlar.Items[Secili].MakeVisible(False);
  end
  else
    memDeger.Clear;
  lblKonum.Caption := TF('KART_KONUM', [FVeri.RecNo, FVeri.RecordCount]);
  btnOnceki.Enabled := FVeri.RecNo > 1;
  btnSonraki.Enabled := not FVeri.Eof;
end;

procedure TfrmKayitKarti.btnOncekiClick(Sender: TObject);
begin
  FVeri.Prior;
  Doldur;
end;

{ Son yuklenmis kayitta Next, sorgu sekmesinde sunucudan devamini getirir; gercekten son kayitsa Eof olur. }
procedure TfrmKayitKarti.btnSonrakiClick(Sender: TObject);
begin
  FVeri.Next;
  Doldur;
end;

procedure TfrmKayitKarti.lvAlanlarSelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
begin
  if Selected and (Item <> nil) and (Item.Index <= High(FSatirlar)) then
    memDeger.Text := DegerYazisi(FSatirlar[Item.Index]);
end;

{ NULL ve ikili BLOB yazisi gri ve egik (gridde oldugu gibi). }
procedure TfrmKayitKarti.lvAlanlarCustomDrawSubItem(Sender: TCustomListView; Item: TListItem; SubItem: Integer;
  State: TCustomDrawState; var DefaultDraw: Boolean);
begin
  if (Item.Index <= High(FSatirlar)) and (FSatirlar[Item.Index].Bos or FSatirlar[Item.Index].Ikili) then
  begin
    Sender.Canvas.Font.Color := clGray;
    Sender.Canvas.Font.Style := [fsItalic];
  end
  else
  begin
    Sender.Canvas.Font.Color := clWindowText;
    Sender.Canvas.Font.Style := [];
  end;
end;

procedure TfrmKayitKarti.btnKopyalaClick(Sender: TObject);
begin
  if lvAlanlar.Selected <> nil then
    Clipboard.AsText := memDeger.Text;
end;

procedure TfrmKayitKarti.btnTumunuKopyalaClick(Sender: TObject);
begin
  Clipboard.AsText := KartMetni(FSatirlar, 'NULL', T('KART_IKILI'));
end;

end.

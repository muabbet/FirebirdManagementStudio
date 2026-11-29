{ fParametre.pas - Sorgudaki parametrelerin degerini soran kucuk pencere.
  Her parametre icin bir satir (ad ve yazi kutusu) kodla eklenir. Is (bulma, yerine koyma) uParametre'dedir. }
unit fParametre;

interface

uses
  System.SysUtils, System.Classes, System.Math, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls, Vcl.ExtCtrls,
  uDil;

type
  TfrmParametre = class(TForm)
    lblAciklama: TLabel;
    sbSatirlar: TScrollBox;
    pnlAlt: TPanel;
    btnIptal: TButton;
    btnTamam: TButton;
  end;

{ Adlar'daki her parametrenin degerini sorar. Degerler "AD=deger" satirlaridir: varsa kutuya onceki deger gelir,
  Tamam'da yazilanlar geri yazilir. Iptal'de False doner, Degerler degismez. }
function ParametreSor(Adlar, Degerler: TStrings): Boolean;

implementation

{$R *.dfm}

const
  SATIR_YUKSEKLIGI = 34;
  GORUNEN_SATIR = 10;

procedure DugmeyiYaziyaUydur(Pencere: TForm; Dugme: TButton);
begin
  Pencere.Canvas.Font.Assign(Pencere.Font);
  Dugme.Width := Dugme.Constraints.MinWidth;
  if Pencere.Canvas.TextWidth(Dugme.Caption) + 32 > Dugme.Width then
    Dugme.Width := Pencere.Canvas.TextWidth(Dugme.Caption) + 32;
end;

function ParametreSor(Adlar, Degerler: TStrings): Boolean;
var
  Pencere: TfrmParametre;
  Kutular: array of TEdit;
  Satir: TPanel;
  Etiket: TLabel;
  i, Sira, EtiketGenisligi: Integer;
begin
  Pencere := TfrmParametre.Create(Application);
  try
    Pencere.Caption := T('PARAM_BASLIK');
    Pencere.lblAciklama.Caption := T('PARAM_ACIKLAMA');
    Pencere.btnTamam.Caption := T('BTN_TAMAM');
    Pencere.btnIptal.Caption := T('BTN_IPTAL');
    DugmeyiYaziyaUydur(Pencere, Pencere.btnTamam);
    DugmeyiYaziyaUydur(Pencere, Pencere.btnIptal);
    Pencere.Canvas.Font.Assign(Pencere.Font);
    EtiketGenisligi := 60;
    for i := 0 to Adlar.Count - 1 do
      EtiketGenisligi := Max(EtiketGenisligi, Pencere.Canvas.TextWidth(':' + Adlar[i]) + 16);
    SetLength(Kutular, Adlar.Count);
    { Satirlar alTop: Top, Align'dan once verilir ki ekranda sorgudaki sirayla (ilk parametre en ustte) dizilsin. }
    for i := 0 to Adlar.Count - 1 do
    begin
      Satir := TPanel.Create(Pencere);
      Satir.Parent := Pencere.sbSatirlar;
      Satir.SetBounds(0, i * SATIR_YUKSEKLIGI, Pencere.sbSatirlar.ClientWidth, SATIR_YUKSEKLIGI);
      Satir.Align := alTop;
      Satir.BevelOuter := bvNone;
      Etiket := TLabel.Create(Pencere);
      Etiket.Parent := Satir;
      Etiket.Align := alLeft;
      Etiket.AutoSize := False;
      Etiket.Width := EtiketGenisligi;
      Etiket.Layout := tlCenter;
      Etiket.Caption := ':' + Adlar[i];
      Kutular[i] := TEdit.Create(Pencere);
      Kutular[i].Parent := Satir;
      Kutular[i].AlignWithMargins := True;
      Kutular[i].Margins.SetBounds(4, 4, 4, 4);
      Kutular[i].Align := alClient;
      Kutular[i].Text := Degerler.Values[Adlar[i]];
    end;
    for i := 0 to High(Kutular) do
      Kutular[i].TabOrder := i;
    Pencere.ClientHeight := Pencere.ClientHeight - Pencere.sbSatirlar.Height +
      Min(Adlar.Count, GORUNEN_SATIR) * SATIR_YUKSEKLIGI + 4;
    if Length(Kutular) > 0 then
      Pencere.ActiveControl := Kutular[0];
    Result := Pencere.ShowModal = mrOk;
    { Values[...] := '' satiri silerdi; bos deger de ('' metni) saklansin diye satir elle yazilir. }
    if Result then
      for i := 0 to Adlar.Count - 1 do
      begin
        Sira := Degerler.IndexOfName(Adlar[i]);
        if Sira >= 0 then
          Degerler[Sira] := Adlar[i] + '=' + Kutular[i].Text
        else
          Degerler.Add(Adlar[i] + '=' + Kutular[i].Text);
      end;
  finally
    Pencere.Free;
  end;
end;

end.

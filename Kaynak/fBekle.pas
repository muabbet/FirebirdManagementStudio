{ fBekle.pas - Uzun suren sorguyu bekleme ve durdurma.

  Sorgu ayri bir is parcaciginda calisir; boylece pencere kilitlenmez. Yarim saniyede bitmezse kucuk bir pencere
  cikar: gecen sure ve "Sorguyu durdur" dugmesi (Esc de durdurur). Pencere modal oldugu icin calisma surerken
  programin geri kalani (ve ayni veritabani baglantisi) kullanilamaz. Pencere kod icinde kurulur (.dfm yok). }
unit fBekle;

interface

uses
  System.SysUtils, System.Classes, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls, Vcl.ExtCtrls,
  uDil;

type
  TfrmBekle = class(TForm)
  private
    FIs: TThread;
    FDurdur: TProc;
    FBaslangic: UInt64;
    FDurduruluyor: Boolean;
    lblYazi: TLabel;
    tmrBak: TTimer;
    procedure Kur;
    procedure YaziyiYaz;
    procedure BakTimer(Sender: TObject);
    procedure DurdurClick(Sender: TObject);
    procedure KapanabilirMi(Sender: TObject; var CanClose: Boolean);
  public
    btnDurdur: TButton;
  end;

{ Isi ayri is parcaciginda calistirir ve bitmesini bekler; Durdur isi keser. Isin hatasi burada yeniden firlar.
  uSorgu.SorguBekleyici buraya baglanir (fAna olusturulurken). }
procedure BekleyerekCalistir(const Isi, Durdur: TProc);

implementation

uses
  Winapi.Windows;

const
  GECIKME_MS = 500;

procedure TfrmBekle.Kur;
begin
  BorderStyle := bsDialog;
  BorderIcons := [];
  Position := poMainFormCenter;
  Font.Assign(Screen.MessageFont);
  Font.Height := -15;
  Caption := T('BEKLE_BASLIK');
  ClientWidth := ScaleValue(360);
  ClientHeight := ScaleValue(120);
  OnCloseQuery := KapanabilirMi;

  lblYazi := TLabel.Create(Self);
  lblYazi.Parent := Self;
  lblYazi.SetBounds(ScaleValue(24), ScaleValue(22), ScaleValue(312), ScaleValue(24));

  btnDurdur := TButton.Create(Self);
  btnDurdur.Parent := Self;
  btnDurdur.Caption := T('BTN_DURDUR');
  btnDurdur.Cancel := True;
  btnDurdur.OnClick := DurdurClick;
  btnDurdur.SetBounds(ScaleValue(90), ScaleValue(66), ScaleValue(180), ScaleValue(34));

  tmrBak := TTimer.Create(Self);
  tmrBak.Interval := 100;
  tmrBak.OnTimer := BakTimer;
  YaziyiYaz;
end;

procedure TfrmBekle.YaziyiYaz;
var
  Saniye: Integer;
begin
  Saniye := (GetTickCount64 - FBaslangic) div 1000;
  if FDurduruluyor then
    lblYazi.Caption := TF('BEKLE_DURDURULUYOR', [Saniye])
  else
    lblYazi.Caption := TF('BEKLE_CALISIYOR', [Saniye]);
end;

procedure TfrmBekle.BakTimer(Sender: TObject);
begin
  YaziyiYaz;
  if WaitForSingleObject(FIs.Handle, 0) = WAIT_OBJECT_0 then
    ModalResult := mrOk;
end;

{ Dugme birden fazla basilabilir: ilk istek sorgu sunucuya ulasmadan gelirse bosa gider. }
procedure TfrmBekle.DurdurClick(Sender: TObject);
begin
  FDurduruluyor := True;
  YaziyiYaz;
  try
    FDurdur();
  except
    on E: Exception do
      lblYazi.Caption := E.Message;
  end;
end;

{ Is bitmeden pencere kapanmaz (Alt+F4 de durdurma ister). }
procedure TfrmBekle.KapanabilirMi(Sender: TObject; var CanClose: Boolean);
begin
  CanClose := WaitForSingleObject(FIs.Handle, 0) = WAIT_OBJECT_0;
  if not CanClose then
    DurdurClick(Sender);
end;

procedure BekleyerekCalistir(const Isi, Durdur: TProc);
var
  Calisan: TThread;
  Hata: TObject;
  Pencere: TfrmBekle;
  Baslangic: UInt64;
begin
  Hata := nil;
  Baslangic := GetTickCount64;
  Calisan := TThread.CreateAnonymousThread(
    procedure
    begin
      try
        Isi();
      except
        Hata := AcquireExceptionObject;
      end;
    end);
  Calisan.FreeOnTerminate := False;
  try
    Calisan.Start;
    if WaitForSingleObject(Calisan.Handle, GECIKME_MS) = WAIT_TIMEOUT then
    begin
      Pencere := TfrmBekle.CreateNew(Application);
      try
        Pencere.FIs := Calisan;
        Pencere.FDurdur := Durdur;
        Pencere.FBaslangic := Baslangic;
        Pencere.Kur;
        Pencere.ShowModal;
      finally
        Pencere.Free;
      end;
    end;
    Calisan.WaitFor;
  finally
    Calisan.Free;
  end;
  if Hata <> nil then
    raise Hata;
end;

end.

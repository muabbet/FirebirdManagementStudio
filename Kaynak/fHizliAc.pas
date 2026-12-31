{ fHizliAc.pas - "Hizli ac" penceresi (Ctrl+P): yazdikca daralan nesne listesi, Enter ile acilir.
  Liste ana formdan hazir gelir (agacta zaten okunmus nesneler); pencere sunucuya gitmez. }
unit fHizliAc;

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes, System.Generics.Collections, System.StrUtils,
  Vcl.Controls, Vcl.Forms, Vcl.StdCtrls,
  uDil;

type
  THizliOge = record
    BaglantiAd: string;
    Ad: string;
    DalNo: Integer;
    { Listede gorunen yazi: "STOK  -  Tablolar  [uretim]". }
    Yazi: string;
  end;

{ Secim yapildiysa True. }
function HizliAcSec(const Ogeler: TArray<THizliOge>; out Secim: THizliOge): Boolean;

implementation

const
  EN_FAZLA_SATIR = 200;

type
  THizliPencere = class(TForm)
  private
    FArama: TEdit;
    FListe: TListBox;
    FOgeler: TArray<THizliOge>;
    { Listedeki her satirin FOgeler icindeki sirasi. }
    FSiralar: TList<Integer>;
    procedure Doldur;
    procedure AramaDegisti(Sender: TObject);
    procedure AramaTusu(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure ListeCiftTik(Sender: TObject);
  public
    destructor Destroy; override;
    procedure Kur(const Ogeler: TArray<THizliOge>);
  end;

destructor THizliPencere.Destroy;
begin
  FSiralar.Free;
  inherited;
end;

procedure THizliPencere.Kur(const Ogeler: TArray<THizliOge>);
var
  Tamam, Iptal: TButton;
begin
  FOgeler := Ogeler;
  FSiralar := TList<Integer>.Create;
  Caption := T('HIZLI_AC_BASLIK');
  Position := poScreenCenter;
  BorderStyle := bsSizeable;
  ClientWidth := 640;
  ClientHeight := 460;
  Font.Name := 'Segoe UI';
  Font.Size := 10;

  FArama := TEdit.Create(Self);
  FArama.Parent := Self;
  FArama.Align := alTop;
  FArama.TextHint := T('HIZLI_AC_IPUCU');
  FArama.OnChange := AramaDegisti;
  FArama.OnKeyDown := AramaTusu;

  FListe := TListBox.Create(Self);
  FListe.Parent := Self;
  FListe.Align := alClient;
  FListe.OnDblClick := ListeCiftTik;

  { Gorunmeyen dugmeler: Enter ve Esc. }
  Tamam := TButton.Create(Self);
  Tamam.Parent := Self;
  Tamam.Default := True;
  Tamam.ModalResult := mrOk;
  Tamam.SetBounds(-100, -100, 10, 10);
  Iptal := TButton.Create(Self);
  Iptal.Parent := Self;
  Iptal.Cancel := True;
  Iptal.ModalResult := mrCancel;
  Iptal.SetBounds(-100, -100, 10, 10);
  ActiveControl := FArama;
  Doldur;
end;

{ Once adi yazilanla baslayanlar, sonra icinde gecenler. }
procedure THizliPencere.Doldur;
var
  Aranan: string;
  Tur, i: Integer;
  Basliyor: Boolean;
begin
  Aranan := Trim(FArama.Text);
  FListe.Items.BeginUpdate;
  try
    FListe.Items.Clear;
    FSiralar.Clear;
    for Tur := 0 to 1 do
      for i := 0 to High(FOgeler) do
      begin
        if FListe.Items.Count >= EN_FAZLA_SATIR then
          Break;
        Basliyor := (Aranan = '') or StartsText(Aranan, FOgeler[i].Ad);
        if ((Tur = 0) and Basliyor) or ((Tur = 1) and not Basliyor and ContainsText(FOgeler[i].Ad, Aranan)) then
        begin
          FListe.Items.Add(FOgeler[i].Yazi);
          FSiralar.Add(i);
        end;
      end;
    if FListe.Items.Count > 0 then
      FListe.ItemIndex := 0;
  finally
    FListe.Items.EndUpdate;
  end;
end;

procedure THizliPencere.AramaDegisti(Sender: TObject);
begin
  Doldur;
end;

{ Yazi kutusundayken asagi / yukari ok listede gezer. }
procedure THizliPencere.AramaTusu(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_DOWN) and (FListe.ItemIndex < FListe.Items.Count - 1) then
    FListe.ItemIndex := FListe.ItemIndex + 1
  else if (Key = VK_UP) and (FListe.ItemIndex > 0) then
    FListe.ItemIndex := FListe.ItemIndex - 1;
  if (Key = VK_DOWN) or (Key = VK_UP) then
    Key := 0;
end;

procedure THizliPencere.ListeCiftTik(Sender: TObject);
begin
  ModalResult := mrOk;
end;

function HizliAcSec(const Ogeler: TArray<THizliOge>; out Secim: THizliOge): Boolean;
var
  Pencere: THizliPencere;
begin
  Secim := Default(THizliOge);
  Pencere := THizliPencere.CreateNew(Application);
  try
    Pencere.Kur(Ogeler);
    Result := (Pencere.ShowModal = mrOk) and (Pencere.FListe.ItemIndex >= 0);
    if Result then
      Secim := Pencere.FOgeler[Pencere.FSiralar[Pencere.FListe.ItemIndex]];
  finally
    Pencere.Free;
  end;
end;

end.

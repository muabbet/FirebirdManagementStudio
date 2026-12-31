{ fSonucPencere.pas - Sorgu sonucunun ayri pencerede tutulan kopyasi (sag tik "Sonucu ayri pencerede tut").
  Iki sonucu yan yana karsilastirmak icin. Yalniz yuklenmis satirlar kopyalanir; sunucuya gidilmez,
  pencere kapanana kadar degismez. Pencere modal degildir, istenen kadar acilabilir. }
unit fSonucPencere;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Vcl.Controls, Vcl.Forms, Vcl.DBGrids, Vcl.Menus,
  FireDAC.Comp.Client, FireDAC.Comp.DataSet, FireDAC.Stan.Option,
  uDil, uSonucGrid;

{ Veri bos ya da kapaliysa nil doner. Pencere kapatilinca kendini siler. }
function SonucPenceresiAc(Veri: TDataSet; const Baslik: string): TForm;

implementation

type
  TSonucPencere = class(TForm)
  private
    procedure Kapaniyor(Sender: TObject; var Action: TCloseAction);
  end;

  TVeriErisim = class(TFDDataSet);

procedure TSonucPencere.Kapaniyor(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

{ Yuklenmis satirlari bellek tablosuna kopyalar (sunucudan yeni satir cekilmez). }
function Kopyala(Veri: TDataSet; Sahip: TComponent): TFDMemTable;
var
  Yer: TBookmark;
  EskiKip: TFDFetchMode;
  i: Integer;
begin
  Result := TFDMemTable.Create(Sahip);
  for i := 0 to Veri.FieldCount - 1 do
    Result.FieldDefs.Add(Veri.Fields[i].FieldName, Veri.Fields[i].DataType, Veri.Fields[i].Size);
  Result.CreateDataSet;
  EskiKip := fmAll;
  if Veri is TFDDataSet then
  begin
    EskiKip := TVeriErisim(Veri).FetchOptions.Mode;
    TVeriErisim(Veri).FetchOptions.Mode := fmManual;
  end;
  Veri.DisableControls;
  Yer := Veri.GetBookmark;
  try
    Veri.First;
    while not Veri.Eof do
    begin
      Result.Append;
      for i := 0 to Veri.FieldCount - 1 do
        if not Veri.Fields[i].IsNull then
          Result.Fields[i].Assign(Veri.Fields[i]);
      Result.Post;
      Veri.Next;
    end;
    Veri.GotoBookmark(Yer);
  finally
    Veri.FreeBookmark(Yer);
    Veri.EnableControls;
    if Veri is TFDDataSet then
      TVeriErisim(Veri).FetchOptions.Mode := EskiKip;
  end;
  Result.First;
end;

function SonucPenceresiAc(Veri: TDataSet; const Baslik: string): TForm;
var
  Pencere: TSonucPencere;
  Grid: TDBGrid;
  Kaynak: TDataSource;
  Sonuc: TSonucGrid;
  Menu: TPopupMenu;
  Tablo: TFDMemTable;
begin
  Result := nil;
  if (Veri = nil) or not Veri.Active then
    Exit;
  Pencere := TSonucPencere.CreateNew(Application);
  Pencere.Caption := Baslik;
  Pencere.Position := poScreenCenter;
  Pencere.ClientWidth := 760;
  Pencere.ClientHeight := 420;
  Pencere.Font.Name := 'Segoe UI';
  Pencere.Font.Size := 9;
  Pencere.OnClose := Pencere.Kapaniyor;

  Tablo := Kopyala(Veri, Pencere);
  Kaynak := TDataSource.Create(Pencere);
  Grid := TDBGrid.Create(Pencere);
  Grid.Parent := Pencere;
  Grid.Align := alClient;
  Grid.ReadOnly := True;
  Grid.DataSource := Kaynak;
  { Zebra, NULL gorunumu, kolon genisligi, Ctrl+C ve sag tik menusu asil gridle ayni. }
  Sonuc := TSonucGrid.Create(Grid);
  Menu := TPopupMenu.Create(Pencere);
  Grid.PopupMenu := Menu;
  Sonuc.MenuEkle(Menu);
  Menu.OnPopup := Sonuc.MenuAcilirken;
  Kaynak.DataSet := Tablo;
  Sonuc.YeniSonuc;
  Pencere.Show;
  Result := Pencere;
end;

end.

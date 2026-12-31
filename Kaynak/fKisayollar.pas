unit fKisayollar;

{ Klavye kisayollari penceresi (F1 ve Gorunum > Kisayollar): tus ve ne yaptigi, iki kolonlu liste.
  Yalniz okunur; her satirin yazisi dil dosyasindan gelir (KS_...). Pencere kodla kurulur (.dfm yok). }

interface

procedure KisayollariGoster;

implementation

uses
  System.Classes, Vcl.Forms, Vcl.Controls, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls, uDil;

type
  TKisayol = record
    Tus: string;
    Anahtar: string;
  end;

const
  KISAYOLLAR: array[0..31] of TKisayol = (
    (Tus: 'F5'; Anahtar: 'KS_F5'),
    (Tus: 'Ctrl+Enter'; Anahtar: 'KS_CTRL_ENTER'),
    (Tus: 'Ctrl+L'; Anahtar: 'KS_PLAN'),
    (Tus: 'Ctrl+Space'; Anahtar: 'KS_TAMAMLA'),
    (Tus: 'Ctrl+T'; Anahtar: 'KS_YENI_SEKME'),
    (Tus: 'Ctrl+W'; Anahtar: 'KS_SEKME_KAPAT'),
    (Tus: 'Ctrl+Shift+T'; Anahtar: 'KS_SEKME_GERI_AC'),
    (Tus: 'Ctrl+O'; Anahtar: 'KS_SQL_AC'),
    (Tus: 'Ctrl+S'; Anahtar: 'KS_KAYDET'),
    (Tus: 'Ctrl+Shift+S'; Anahtar: 'KS_FARKLI_KAYDET'),
    (Tus: 'Ctrl+C'; Anahtar: 'KS_AGAC_KOPYALA'),
    (Tus: 'Enter'; Anahtar: 'KS_AGAC_ENTER'),
    (Tus: 'Ctrl+Tab / Ctrl+Shift+Tab'; Anahtar: 'KS_SEKME_GEC'),
    (Tus: 'Alt+1 .. Alt+9'; Anahtar: 'KS_SEKME_NO'),
    (Tus: 'Ctrl+F / Ctrl+H'; Anahtar: 'KS_BUL'),
    (Tus: 'F3 / Shift+F3'; Anahtar: 'KS_SONRAKI_BUL'),
    (Tus: 'Ctrl+G'; Anahtar: 'KS_SATIRA_GIT'),
    (Tus: 'Ctrl+D'; Anahtar: 'KS_SATIR_COGALT'),
    (Tus: 'Alt+Up / Alt+Down'; Anahtar: 'KS_SATIR_TASI'),
    (Tus: 'Ctrl+Shift+K'; Anahtar: 'KS_SATIR_SIL'),
    (Tus: 'Ctrl+/'; Anahtar: 'KS_YORUM'),
    (Tus: 'Ctrl+U / Ctrl+Shift+U'; Anahtar: 'KS_HARF'),
    (Tus: 'Ctrl+Shift+F'; Anahtar: 'KS_BICIMLE'),
    (Tus: 'Ctrl++ / Ctrl+- / Ctrl+0'; Anahtar: 'KS_YAZI_BOYU'),
    (Tus: 'Ctrl+Shift+L'; Anahtar: 'KS_IN_LISTESI'),
    (Tus: 'Ctrl+Shift+V'; Anahtar: 'KS_IN_YAPISTIR'),
    (Tus: 'Ctrl+Z / Ctrl+Shift+Z'; Anahtar: 'KS_GERI_AL'),
    (Tus: 'Tab / Shift+Tab'; Anahtar: 'KS_GIRINTI'),
    (Tus: 'Ctrl+P'; Anahtar: 'KS_HIZLI_AC'),
    (Tus: 'F12'; Anahtar: 'KS_NESNE_AC'),
    (Tus: 'Ctrl+R'; Anahtar: 'KS_SONUC_GIZLE'),
    (Tus: 'F1'; Anahtar: 'KS_F1')
  );

procedure KisayollariGoster;
var
  Form: TForm;
  Liste: TListView;
  Alt: TPanel;
  Kapat: TButton;
  Sutun: TListColumn;
  Oge: TListItem;
  i: Integer;
begin
  Form := TForm.CreateNew(Application);
  try
    Form.Caption := T('KS_BASLIK');
    Form.Position := poScreenCenter;
    Form.ClientWidth := 980;
    Form.ClientHeight := 600;
    Form.BorderStyle := bsSizeable;

    Alt := TPanel.Create(Form);
    Alt.Parent := Form;
    Alt.Align := alBottom;
    Alt.Height := 48;
    Alt.BevelOuter := bvNone;

    Kapat := TButton.Create(Form);
    Kapat.Parent := Alt;
    Kapat.Caption := T('BTN_KAPAT');
    Kapat.ModalResult := mrCancel;
    Kapat.Cancel := True;
    Kapat.Default := True;
    Kapat.Width := 120;
    Kapat.Height := 30;
    Kapat.Anchors := [akRight, akTop];
    Kapat.Left := Alt.Width - Kapat.Width - 12;
    Kapat.Top := 9;

    Liste := TListView.Create(Form);
    Liste.Parent := Form;
    Liste.Align := alClient;
    Liste.ViewStyle := vsReport;
    Liste.ReadOnly := True;
    Liste.RowSelect := True;
    Liste.Font.Name := 'Segoe UI';
    Liste.Font.Size := 10;
    Sutun := Liste.Columns.Add;
    Sutun.Caption := T('KS_KOLON_TUS');
    Sutun.Width := 230;
    Sutun := Liste.Columns.Add;
    Sutun.Caption := T('KS_KOLON_ACIKLAMA');
    Sutun.Width := 690;
    for i := Low(KISAYOLLAR) to High(KISAYOLLAR) do
    begin
      Oge := Liste.Items.Add;
      Oge.Caption := KISAYOLLAR[i].Tus;
      Oge.SubItems.Add(T(KISAYOLLAR[i].Anahtar));
    end;
    Form.ShowModal;
  finally
    Form.Free;
  end;
end;

end.

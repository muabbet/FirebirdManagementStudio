object frmKayitKarti: TfrmKayitKarti
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu, biMaximize]
  ClientHeight = 540
  ClientWidth = 660
  Color = clBtnFace
  Constraints.MinHeight = 320
  Constraints.MinWidth = 420
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -13
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poOwnerFormCenter
  object spAyirici: TSplitter
    Left = 0
    Top = 366
    Width = 660
    Height = 6
    Cursor = crVSplit
    Align = alBottom
  end
  object pnlUst: TPanel
    Left = 0
    Top = 0
    Width = 660
    Height = 48
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
    object lblKonum: TLabel
      AlignWithMargins = True
      Left = 12
      Top = 8
      Width = 4
      Height = 30
      Margins.Left = 12
      Margins.Top = 8
      Margins.Bottom = 10
      Align = alLeft
      Layout = tlCenter
    end
    object edtAra: TEdit
      AlignWithMargins = True
      Left = 32
      Top = 11
      Width = 440
      Height = 25
      Margins.Left = 16
      Margins.Top = 11
      Margins.Right = 12
      Margins.Bottom = 12
      Align = alClient
      TabOrder = 2
      OnChange = edtAraChange
    end
    object chkBos: TCheckBox
      AlignWithMargins = True
      Left = 360
      Top = 8
      Width = 110
      Height = 30
      Margins.Left = 0
      Margins.Top = 8
      Margins.Right = 8
      Margins.Bottom = 10
      Align = alRight
      TabOrder = 3
      OnClick = edtAraChange
    end
    object btnSonraki: TButton
      AlignWithMargins = True
      Left = 568
      Top = 8
      Width = 80
      Height = 30
      Margins.Left = 4
      Margins.Top = 8
      Margins.Right = 12
      Margins.Bottom = 10
      Align = alRight
      Constraints.MinWidth = 80
      TabOrder = 1
      OnClick = btnSonrakiClick
    end
    object btnOnceki: TButton
      AlignWithMargins = True
      Left = 484
      Top = 8
      Width = 80
      Height = 30
      Margins.Left = 4
      Margins.Top = 8
      Margins.Right = 0
      Margins.Bottom = 10
      Align = alRight
      Constraints.MinWidth = 80
      TabOrder = 0
      OnClick = btnOncekiClick
    end
  end
  object lvAlanlar: TListView
    AlignWithMargins = True
    Left = 12
    Top = 48
    Width = 636
    Height = 318
    Margins.Left = 12
    Margins.Top = 0
    Margins.Right = 12
    Margins.Bottom = 0
    Align = alClient
    Columns = <
      item
        Width = 160
      end
      item
        AutoSize = True
      end>
    GridLines = True
    HideSelection = False
    ReadOnly = True
    RowSelect = True
    TabOrder = 1
    ViewStyle = vsReport
    OnCustomDrawSubItem = lvAlanlarCustomDrawSubItem
    OnSelectItem = lvAlanlarSelectItem
  end
  object memDeger: TMemo
    AlignWithMargins = True
    Left = 12
    Top = 372
    Width = 636
    Height = 116
    Margins.Left = 12
    Margins.Top = 0
    Margins.Right = 12
    Margins.Bottom = 0
    Align = alBottom
    ReadOnly = True
    ScrollBars = ssVertical
    TabOrder = 2
  end
  object pnlAlt: TPanel
    Left = 0
    Top = 488
    Width = 660
    Height = 52
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 3
    object btnKopyala: TButton
      AlignWithMargins = True
      Left = 12
      Top = 8
      Width = 80
      Height = 34
      Margins.Left = 12
      Margins.Top = 8
      Margins.Right = 4
      Margins.Bottom = 10
      Align = alLeft
      Constraints.MinWidth = 80
      TabOrder = 0
      OnClick = btnKopyalaClick
    end
    object btnTumunuKopyala: TButton
      AlignWithMargins = True
      Left = 96
      Top = 8
      Width = 80
      Height = 34
      Margins.Left = 0
      Margins.Top = 8
      Margins.Right = 4
      Margins.Bottom = 10
      Align = alLeft
      Constraints.MinWidth = 80
      TabOrder = 1
      OnClick = btnTumunuKopyalaClick
    end
    object btnDosyaya: TButton
      AlignWithMargins = True
      Left = 180
      Top = 8
      Width = 80
      Height = 34
      Margins.Left = 0
      Margins.Top = 8
      Margins.Right = 4
      Margins.Bottom = 10
      Align = alLeft
      Constraints.MinWidth = 80
      TabOrder = 3
      OnClick = btnDosyayaClick
    end
    object btnKapat: TButton
      AlignWithMargins = True
      Left = 568
      Top = 8
      Width = 80
      Height = 34
      Margins.Left = 4
      Margins.Top = 8
      Margins.Right = 12
      Margins.Bottom = 10
      Align = alRight
      Cancel = True
      Constraints.MinWidth = 80
      ModalResult = 2
      TabOrder = 2
    end
  end
end

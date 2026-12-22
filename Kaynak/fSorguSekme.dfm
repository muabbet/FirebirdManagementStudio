object SorguSekme: TSorguSekme
  Left = 0
  Top = 0
  Width = 720
  Height = 480
  TabOrder = 0
  object pnlEditor: TPanel
    Left = 0
    Top = 0
    Width = 720
    Height = 150
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
  end
  object Bolucu: TSplitter
    Left = 0
    Top = 150
    Width = 720
    Height = 5
    Cursor = crVSplit
    Align = alTop
  end
  object pnlSonuc: TPanel
    Left = 0
    Top = 225
    Width = 720
    Height = 255
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 1
    object pnlSonucBaslik: TPanel
      Left = 0
      Top = 0
      Width = 720
      Height = 29
      Align = alTop
      BevelOuter = bvNone
      TabOrder = 2
      object lblSonuc: TLabel
        AlignWithMargins = True
        Left = 8
        Top = 0
        Width = 600
        Height = 29
        Margins.Left = 8
        Margins.Top = 0
        Margins.Right = 8
        Margins.Bottom = 0
        Align = alClient
        AutoSize = False
        Font.Style = [fsBold]
        ParentFont = False
        Layout = tlCenter
      end
      object btnDisaAktar: TButton
        AlignWithMargins = True
        Left = 620
        Top = 2
        Width = 92
        Height = 25
        Margins.Top = 2
        Margins.Right = 8
        Margins.Bottom = 2
        Align = alRight
        Constraints.MinWidth = 92
        Enabled = False
        TabOrder = 0
        OnClick = btnDisaAktarClick
      end
    end
    object BolucuMesaj: TSplitter
      Left = 0
      Top = 135
      Width = 720
      Height = 5
      Cursor = crVSplit
      Align = alBottom
    end
    object memMesaj: TMemo
      Left = 0
      Top = 185
      Width = 720
      Height = 70
      Align = alBottom
      ReadOnly = True
      ScrollBars = ssVertical
      TabOrder = 1
    end
    object gridSonuc: TDBGrid
      Left = 0
      Top = 25
      Width = 720
      Height = 110
      Align = alClient
      DataSource = dsSonuc
      Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgCancelOnExit]
      PopupMenu = pmSonuc
      ReadOnly = True
      TabOrder = 0
    end
  end
  object dsSonuc: TDataSource
    OnDataChange = dsSonucDataChange
    Left = 40
    Top = 300
  end
  object pmSonuc: TPopupMenu
    OnPopup = pmSonucPopup
    Left = 120
    Top = 300
    object miKopyala: TMenuItem
      OnClick = miKopyalaClick
    end
    object miBaslikliKopyala: TMenuItem
      OnClick = miBaslikliKopyalaClick
    end
    object miTumunuKopyala: TMenuItem
      OnClick = miTumunuKopyalaClick
    end
    object miTumunuBaslikli: TMenuItem
      OnClick = miTumunuBaslikliClick
    end
    object miInListesi: TMenuItem
      OnClick = miInListesiClick
    end
    object miKayitKarti: TMenuItem
      OnClick = miKayitKartiClick
    end
    object miOzet: TMenuItem
      OnClick = miOzetClick
    end
    object miDagilim: TMenuItem
      OnClick = miDagilimClick
    end
    object miKolonAdlari: TMenuItem
      OnClick = miKolonAdlariClick
    end
    object miJson: TMenuItem
      OnClick = miJsonClick
    end
    object miInsertKopyala: TMenuItem
      OnClick = miInsertKopyalaClick
    end
    object miSqlDegeri: TMenuItem
      OnClick = miSqlDegeriClick
    end
    object miToplam: TMenuItem
      OnClick = miToplamClick
    end
  end
end

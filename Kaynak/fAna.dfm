object frmAna: TfrmAna
  Left = 0
  Top = 0
  ClientHeight = 700
  ClientWidth = 1100
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -13
  Font.Name = 'Segoe UI'
  Font.Style = []
  KeyPreview = True
  Position = poScreenCenter
  WindowState = wsMaximized
  OnCreate = FormCreate
  OnKeyDown = FormKeyDown
  OnDestroy = FormDestroy
  object pnlUst: TPanel
    Left = 0
    Top = 0
    Width = 1100
    Height = 104
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
    object pnlDil: TPanel
      Left = 910
      Top = 0
      Width = 190
      Height = 104
      Align = alRight
      BevelOuter = bvNone
      TabOrder = 1
      object cmbDil: TComboBox
        AlignWithMargins = True
        Left = 8
        Top = 8
        Width = 174
        Height = 25
        Margins.Left = 8
        Margins.Top = 8
        Margins.Right = 8
        Margins.Bottom = 8
        Align = alTop
        Style = csDropDownList
        ShowHint = True
        TabOrder = 0
        OnChange = cmbDilChange
      end
      object btnYonetici: TButton
        AlignWithMargins = True
        Left = 8
        Top = 41
        Width = 174
        Height = 25
        Margins.Left = 8
        Margins.Top = 0
        Margins.Right = 8
        Margins.Bottom = 8
        Align = alTop
        ShowHint = True
        TabOrder = 1
        OnClick = btnYoneticiClick
      end
    end
  end
  object stbDurum: TStatusBar
    Left = 0
    Top = 681
    Width = 1100
    Height = 19
    Panels = <
      item
        Width = 560
      end
      item
        Width = 160
      end
      item
        Width = 240
      end
      item
        Width = 120
      end
      item
        Width = 120
      end>
  end
  object pnlSol: TPanel
    Left = 0
    Top = 104
    Width = 270
    Height = 577
    Align = alLeft
    BevelOuter = bvNone
    TabOrder = 1
    object edtSuzgec: TEdit
      AlignWithMargins = True
      Left = 3
      Top = 3
      Width = 264
      Height = 23
      Align = alTop
      TabOrder = 0
      OnChange = edtSuzgecChange
      OnKeyDown = edtSuzgecKeyDown
    end
    object tvNesneler: TTreeView
      Left = 0
      Top = 29
      Width = 270
      Height = 548
      Align = alClient
      HideSelection = False
      Images = vilIkonlar
      Indent = 19
      PopupMenu = pmNesne
      ReadOnly = True
      RightClickSelect = True
      ShowHint = True
      TabOrder = 1
      OnChange = tvNesnelerChange
      OnCustomDrawItem = tvNesnelerCustomDrawItem
      OnDblClick = tvNesnelerDblClick
      OnDragDrop = tvNesnelerDragDrop
      OnDragOver = tvNesnelerDragOver
      OnMouseDown = tvNesnelerMouseDown
      OnMouseMove = tvNesnelerMouseMove
      OnKeyDown = tvNesnelerKeyDown
      OnExpanding = tvNesnelerExpanding
    end
  end
  object bolSol: TSplitter
    Left = 270
    Top = 104
    Width = 5
    Height = 577
  end
  object pnlSag: TPanel
    Left = 275
    Top = 104
    Width = 825
    Height = 577
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 2
    object pcCalisma: TPageControl
      Left = 0
      Top = 0
      Width = 825
      Height = 482
      Align = alClient
      Images = vilIkonlar
      PopupMenu = pmSekme
      TabOrder = 0
      OnChange = pcCalismaChange
      OnMouseDown = pcCalismaMouseDown
    end
    object bolAlt: TSplitter
      Left = 0
      Top = 482
      Width = 825
      Height = 5
      Cursor = crVSplit
      Align = alBottom
    end
    object memSonuc: TMemo
      Left = 0
      Top = 487
      Width = 825
      Height = 150
      Align = alBottom
      ReadOnly = True
      PopupMenu = pmMesaj
      ScrollBars = ssVertical
      TabOrder = 1
    end
  end
  object pmMesaj: TPopupMenu
    OnPopup = pmMesajPopup
    Left = 40
    Top = 500
    object miMesajKopyala: TMenuItem
      OnClick = miMesajKopyalaClick
    end
    object miMesajHepsi: TMenuItem
      OnClick = miMesajHepsiClick
    end
    object miMesajTemizle: TMenuItem
      OnClick = miMesajTemizleClick
    end
    object miMesajKaydet: TMenuItem
      OnClick = miMesajKaydetClick
    end
  end
  object icIkonlar: TImageCollection
    Left = 40
    Top = 560
  end
  object vilIkonlar: TVirtualImageList
    AutoFill = True
    ImageCollection = icIkonlar
    Width = 20
    Height = 20
    Left = 100
    Top = 560
  end
  object pmNesne: TPopupMenu
    OnPopup = pmNesnePopup
    Left = 160
    Top = 560
    object miYolKopyala: TMenuItem
      OnClick = miYolKopyalaClick
    end
    object miAc: TMenuItem
      OnClick = miAcClick
    end
    object miBagimliliklar: TMenuItem
      OnClick = miBagimliliklarClick
    end
    object miYetkiler: TMenuItem
      OnClick = miYetkilerClick
    end
    object miScriptUret: TMenuItem
      OnClick = miScriptUretClick
    end
    object miProsedurCagri: TMenuItem
      OnClick = miProsedurCagriClick
    end
    object miTabloScript: TMenuItem
      object miTsCreate: TMenuItem
        Tag = 1
        OnClick = miTabloScriptClick
      end
      object miTsSelect: TMenuItem
        Tag = 2
        OnClick = miTabloScriptClick
      end
      object miTsInsert: TMenuItem
        Tag = 3
        OnClick = miTabloScriptClick
      end
      object miTsUpdate: TMenuItem
        Tag = 4
        OnClick = miTabloScriptClick
      end
      object miTsDelete: TMenuItem
        Tag = 5
        OnClick = miTabloScriptClick
      end
    end
    object miNesneDuzenle: TMenuItem
      OnClick = miNesneDuzenleClick
    end
    object miTetikDurum: TMenuItem
      OnClick = miTetikDurumClick
    end
    object miYeniTabloTasarim: TMenuItem
      OnClick = miYeniTabloTasarimClick
    end
    object miYeniNesne: TMenuItem
      OnClick = miYeniNesneClick
    end
    object miDomVarsayilan: TMenuItem
      OnClick = miDomVarsayilanClick
    end
    object miDomKontrol: TMenuItem
      OnClick = miDomKontrolClick
    end
    object miDomAd: TMenuItem
      OnClick = miDomAdClick
    end
    object miGenDeger: TMenuItem
      OnClick = miGenDegerClick
    end
    object miBaglan: TMenuItem
      OnClick = miBaglanClick
    end
    object miKes: TMenuItem
      OnClick = miKesClick
    end
    object miYenile: TMenuItem
      OnClick = miYenileClick
    end
    object miTabloKopyala: TMenuItem
      OnClick = miTabloKopyalaClick
    end
    object miTabloBosalt: TMenuItem
      OnClick = miTabloBosaltClick
    end
    object miScriptKopyala: TMenuItem
      OnClick = miScriptKopyalaClick
    end
    object miDbKlasoru: TMenuItem
      OnClick = miDbKlasoruClick
    end
    object miAdiSorguya: TMenuItem
      OnClick = miAdiSorguyaClick
    end
    object miAdlariKopyala: TMenuItem
      OnClick = miAdlariKopyalaClick
    end
    object miTablosunuAc: TMenuItem
      OnClick = miTablosunuAcClick
    end
    object miAciklama: TMenuItem
      OnClick = miAciklamaClick
    end
    object miNesneSil: TMenuItem
      OnClick = miNesneSilClick
    end
    object miMetadataCikar: TMenuItem
      OnClick = miMetadataCikarClick
    end
    object miYedek: TMenuItem
      OnClick = miYedekClick
    end
    object miKlonla: TMenuItem
      OnClick = btnKlonlaClick
    end
    object miVeritabaniKopyala: TMenuItem
      OnClick = miVeritabaniKopyalaClick
    end
    object miDuzenle: TMenuItem
      OnClick = miDuzenleClick
    end
    object miKaldir: TMenuItem
      OnClick = miKaldirClick
    end
    object miKlasorAdi: TMenuItem
      OnClick = miKlasorAdiClick
    end
    object miKlasorKaldir: TMenuItem
      OnClick = miKlasorKaldirClick
    end
    object miYeniKlasor: TMenuItem
      OnClick = miYeniKlasorClick
    end
    object miBagDisaAktar: TMenuItem
      OnClick = miBagDisaAktarClick
    end
    object miBagIceAktar: TMenuItem
      OnClick = miBagIceAktarClick
    end
  end
  object pmSekme: TPopupMenu
    OnPopup = pmSekmePopup
    Left = 220
    Top = 560
    object miSekmeYenile: TMenuItem
      OnClick = miSekmeYenileClick
    end
    object miSekmeKapat: TMenuItem
      OnClick = miSekmeKapatClick
    end
    object miTumSekmeleriKapat: TMenuItem
      OnClick = miTumSekmeleriKapatClick
    end
    object miSekmeCogalt: TMenuItem
      OnClick = miSekmeCogaltClick
    end
    object miSekmeSola: TMenuItem
      OnClick = miSekmeSolaClick
    end
    object miSekmeSaga: TMenuItem
      OnClick = miSekmeSagaClick
    end
    object miDigerleriniKapat: TMenuItem
      OnClick = miDigerleriniKapatClick
    end
    object miSagdakileriKapat: TMenuItem
      OnClick = miSagdakileriKapatClick
    end
    object miSonDosyalar: TMenuItem
    end
    object miSekmeAdlandir: TMenuItem
      OnClick = miSekmeAdlandirClick
    end
    object miSekmeKlasor: TMenuItem
      OnClick = miSekmeKlasorClick
    end
    object miSekmeGeriAc: TMenuItem
      OnClick = miSekmeGeriAcClick
    end
  end
end

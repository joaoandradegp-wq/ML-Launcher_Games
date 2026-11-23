object frmPrincipal: TfrmPrincipal
  Left = 0
  Top = 0
  Caption = 'ML Launcher'
  ClientHeight = 459
  ClientWidth = 1020
  Color = clBtnFace
  Constraints.MinHeight = 560
  Constraints.MinWidth = 860
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Menu = MainMenu1
  Position = poScreenCenter
  OnAfterMonitorDpiChanged = FormAfterMonitorDpiChanged
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnShow = FormShow
  TextHeight = 15
  object pnlLista: TPanel
    Left = 0
    Top = 0
    Width = 280
    Height = 440
    Align = alLeft
    BevelOuter = bvNone
    TabOrder = 0
    ExplicitHeight = 542
    object edtBusca: TEdit
      AlignWithMargins = True
      Left = 3
      Top = 3
      Width = 274
      Height = 23
      Align = alTop
      TabOrder = 0
      TextHint = 'Buscar jogo...'
      OnChange = edtBuscaChange
    end
    object lvJogos: TListView
      Left = 0
      Top = 29
      Width = 280
      Height = 411
      Align = alClient
      Columns = <
        item
          AutoSize = True
        end>
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -15
      Font.Name = 'Segoe UI'
      Font.Style = []
      HideSelection = False
      ReadOnly = True
      RowSelect = True
      ParentFont = False
      ShowColumnHeaders = False
      TabOrder = 1
      ViewStyle = vsReport
      OnSelectItem = lvJogosSelectItem
      ExplicitHeight = 513
    end
  end
  object pnlPalco: TPanel
    Left = 280
    Top = 0
    Width = 740
    Height = 440
    Align = alClient
    BevelOuter = bvNone
    DoubleBuffered = True
    ParentBackground = False
    ParentDoubleBuffered = False
    TabOrder = 1
    OnResize = pnlPalcoResize
    ExplicitWidth = 760
    ExplicitHeight = 542
    object pbPalco: TPaintBox
      Left = 0
      Top = 0
      Width = 740
      Height = 440
      Align = alClient
      OnDblClick = pbPalcoDblClick
      OnMouseDown = pbPalcoMouseDown
      OnMouseMove = pbPalcoMouseMove
      OnPaint = pbPalcoPaint
      ExplicitWidth = 760
      ExplicitHeight = 542
    end
    object lblDica: TLabel
      Left = 24
      Top = 8
      Width = 712
      Height = 15
      Alignment = taCenter
      AutoSize = False
      Transparent = True
      Visible = False
    end
    object lblOpcao: TLabel
      Left = 240
      Top = 440
      Width = 3
      Height = 15
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      Transparent = True
      Visible = False
    end
    object cbOpcao: TComboBox
      Left = 330
      Top = 436
      Width = 220
      Height = 23
      Style = csDropDownList
      TabOrder = 0
      Visible = False
      OnDropDown = cbOpcaoDropDown
    end
    object btnJogar: TButton
      Left = 260
      Top = 478
      Width = 240
      Height = 40
      Caption = 'INICIAR'
      Enabled = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -16
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 1
      OnClick = btnJogarClick
    end
  end
  object StatusBar1: TStatusBar
    Left = 0
    Top = 440
    Width = 1020
    Height = 19
    Panels = <
      item
        Width = 320
      end
      item
        Width = 50
      end>
    ExplicitTop = 542
    ExplicitWidth = 1040
  end
  object MainMenu1: TMainMenu
    Left = 13
    Top = 3
    object mnuArquivo: TMenuItem
      Caption = '&Arquivo'
      object mnuSair: TMenuItem
        Caption = '&Sair'
        OnClick = mnuSairClick
      end
    end
    object mnuExtras: TMenuItem
      Caption = '&Extras'
      Visible = False
    end
    object mnuRegistro: TMenuItem
      Caption = '&Registro'
      OnClick = mnuRegistroClick
    end
    object mnuSobre: TMenuItem
      Caption = 'S&obre...'
      OnClick = mnuSobreClick
    end
  end
end

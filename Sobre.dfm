object frmSobre: TfrmSobre
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'Registro'
  ClientHeight = 190
  ClientWidth = 420
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poOwnerFormCenter
  OnCreate = FormCreate
  TextHeight = 15
  object pbLogo: TPaintBox
    Left = 16
    Top = 16
    Width = 96
    Height = 96
    OnPaint = pbLogoPaint
  end
  object lblTexto: TLabel
    Left = 128
    Top = 16
    Width = 276
    Height = 120
    AutoSize = False
    WordWrap = True
  end
  object btnOk: TButton
    Left = 329
    Top = 152
    Width = 75
    Height = 25
    Caption = 'OK'
    Default = True
    ModalResult = 1
    TabOrder = 0
  end
end

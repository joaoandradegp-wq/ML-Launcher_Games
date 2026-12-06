object frmCartoes: TfrmCartoes
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'Cart'#245'es de refer'#234'ncia'
  ClientHeight = 480
  ClientWidth = 640
  Color = clBlack
  DoubleBuffered = True
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  KeyPreview = True
  Position = poOwnerFormCenter
  OnKeyPress = FormKeyPress
  TextHeight = 15
  object pbTela: TPaintBox
    Left = 0
    Top = 0
    Width = 640
    Height = 480
    Align = alClient
    OnMouseDown = pbTelaMouseDown
    OnMouseMove = pbTelaMouseMove
    OnPaint = pbTelaPaint
  end
end

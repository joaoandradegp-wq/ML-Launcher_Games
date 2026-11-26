object dmImagens: TdmImagens
  OnCreate = DataModuleCreate
  Height = 450
  Width = 645
  PixelsPerInch = 288
  object Colecao: TImageCollection
    Images = <>
    Left = 96
    Top = 72
  end
  object IconesJogos: TVirtualImageList
    AutoFill = True
    Images = <>
    ImageCollection = Colecao
    Width = 24
    Height = 24
    Left = 336
    Top = 72
  end
end

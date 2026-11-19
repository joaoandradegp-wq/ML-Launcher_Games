object dmImagens: TdmImagens
  OnCreate = DataModuleCreate
  Height = 150
  Width = 215
  object Colecao: TImageCollection
    Images = <>
    Left = 32
    Top = 24
  end
  object IconesJogos: TVirtualImageList
    AutoFill = True
    Images = <>
    ImageCollection = Colecao
    Width = 24
    Height = 24
    Left = 112
    Top = 24
  end
end

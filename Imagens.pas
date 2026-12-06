unit Imagens;

{ Data module com TImageCollection (guarda as imagens) + TVirtualImageList (ícones da lista).
  As imagens são localizadas SEMPRE pelo nome (ex.: 'dig_logo'), nunca por índice.

  Fontes das imagens, na ordem:
    1) itens que já estão dentro do ImageCollection (embutidos no Imagens.dfm pelo IDE);
    2) arquivos da pasta BIN\LOGO\ (nome do arquivo sem extensão = nome da imagem).
       Itens com o mesmo nome que já existem no ImageCollection não são duplicados. }

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  Vcl.Graphics, Vcl.ImgList, Vcl.ImageCollection, Vcl.VirtualImageList,
  System.ImageList, Vcl.BaseImageCollection;

type
  TdmImagens = class(TDataModule)
    Colecao: TImageCollection;
    IconesJogos: TVirtualImageList;
    procedure DataModuleCreate(Sender: TObject);
  private
    FIndice: TDictionary<string, Integer>;
    procedure ReconstruirIndice;
    procedure CarregarPastaExterna;
  public
    destructor Destroy; override;
    { Posição do item no ImageCollection, ou -1. }
    function IndicePorNome(const Nome: string): Integer;
    { Imagem pelo nome (nil se não existir). O objeto pertence ao ImageCollection: não liberar. }
    function Imagem(const Nome: string): TGraphic;
    { Índice para usar em TListView.ImageIndex com IconesJogos (-1 se não houver). }
    function IndiceIcone(const Nome: string): Integer;
  end;

var
  dmImagens: TdmImagens;
  {SPLASH - 01/04}
  GProgressoImagens: TProc<Integer, Integer> = nil;   // (atual, total), usado pela splash

implementation

uses
  Funcoes;

{$R *.dfm}

procedure TdmImagens.DataModuleCreate(Sender: TObject);
begin
  FIndice := TDictionary<string, Integer>.Create;
  CarregarPastaExterna;
  ReconstruirIndice;
  // força a lista virtual a se refazer com tudo que está no ImageCollection
  IconesJogos.ImageCollection := nil;
  IconesJogos.ImageCollection := Colecao;
end;

destructor TdmImagens.Destroy;
begin
  FIndice.Free;
  inherited;
end;

procedure TdmImagens.ReconstruirIndice;
var
  i: Integer;
begin
  FIndice.Clear;
  for i := 0 to Colecao.Images.Count - 1 do
    FIndice.AddOrSetValue(LowerCase(Colecao.Images[i].Name), i);
end;

procedure TdmImagens.CarregarPastaExterna;
var
  Pasta, Arq, Ext, Nome: string;
  Item: TImageCollectionItem;
  {SPLASH - 02/04}
  Lista: TArray<string>;
  Atual: Integer;
begin
  Pasta := PastaJogos + 'BIN\LOGO\'; {PASTA LOGO - 01/02}
  if not DirectoryExists(Pasta) then {PASTA LOGO - 01/02}
    Pasta := LocalizarPasta('BIN\LOGO'); {PASTA LOGO - 01/02}
  if Pasta = '' then
    Exit;

  ReconstruirIndice;
  {SPLASH - 02/04}
  Lista := ListarArquivos(Pasta, '*.*');
  Atual := 0;
  for Arq in Lista do
  begin
    {SPLASH - 02/04}
    Inc(Atual);
    if Assigned(GProgressoImagens) then
      GProgressoImagens(Atual, Length(Lista));

    Ext := LowerCase(ExtractFileExt(Arq));
    if (Ext <> '.png') and (Ext <> '.jpg') and (Ext <> '.jpeg') and (Ext <> '.bmp') then
      Continue;
    Nome := LowerCase(ChangeFileExt(ExtractFileName(Arq), ''));
    if FIndice.ContainsKey(Nome) then
      Continue;

    Item := nil;
    try
      Item := TImageCollectionItem(Colecao.Images.Add);
      Item.Name := Nome;
      TImageCollectionSourceItem(Item.SourceImages.Add).Image.LoadFromFile(Arq);
    except
      Item.Free; // arquivo inválido: descarta o item vazio
    end;
  end;
end;

function TdmImagens.IndicePorNome(const Nome: string): Integer;
begin
  if (Nome = '') or not FIndice.TryGetValue(LowerCase(Nome), Result) then
    Result := -1;
end;

function TdmImagens.Imagem(const Nome: string): TGraphic;
var
  i: Integer;
begin
  Result := nil;
  i := IndicePorNome(Nome);
  if (i >= 0) and (Colecao.Images[i].SourceImages.Count > 0) then
    Result := Colecao.Images[i].SourceImages[0].Image;
end;

function TdmImagens.IndiceIcone(const Nome: string): Integer;
begin
  Result := IndicePorNome(Nome);
  if (Result >= IconesJogos.Count) then
    Result := -1;
end;

end.

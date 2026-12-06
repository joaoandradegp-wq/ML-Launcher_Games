unit Cartoes;

{ Tela de "cartões de referência": uma imagem com áreas clicáveis (hotspots).
  Ao clicar numa área, abre o arquivo (PDF) ligado a ela e toca o som do personagem.
  Os dados (imagem, áreas, PDFs, sons) vêm do jogo, cadastrados no Catalogo.pas. }

interface

uses
  System.SysUtils, System.Classes, System.Types,
  Winapi.Windows, Winapi.ShellAPI, Winapi.MMSystem,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.ExtCtrls,
  Jogos;

type
  TfrmCartoes = class(TForm)
    pbTela: TPaintBox;
    procedure FormKeyPress(Sender: TObject; var Key: Char);
    procedure pbTelaPaint(Sender: TObject);
    procedure pbTelaMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure pbTelaMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
  private
    FJogo: TJogo;
    FImagem: TGraphic;
    FHover: Integer;
    FCache: TBitmap;     // imagem já desenhada, para não redesenhar a cada movimento do mouse
    function LarguraBase: Integer;
    function AlturaBase: Integer;
    function RectNaTela(const H: THotspot): TRect;
    function HotspotEm(X, Y: Integer): Integer;
    procedure TocarSom(const Relativo: string);
    procedure AbrirHotspot(Indice: Integer);
  public
    destructor Destroy; override;
    class procedure Mostrar(AOwner: TComponent; AJogo: TJogo);
  end;

implementation

uses
  Funcoes, Imagens;

{$R *.dfm}

destructor TfrmCartoes.Destroy;
begin
  FCache.Free;
  inherited;
end;

class procedure TfrmCartoes.Mostrar(AOwner: TComponent; AJogo: TJogo);
var
  F: TfrmCartoes;
begin
  F := TfrmCartoes.Create(AOwner);
  try
    F.FJogo := AJogo;
    F.FHover := -1;
    F.FImagem := dmImagens.Imagem(AJogo.TelaImagem);
    // mantém a proporção da imagem original
    if F.FImagem <> nil then
      F.ClientHeight := MulDiv(F.ClientWidth, F.FImagem.Height, F.FImagem.Width);
    F.ShowModal;
  finally
    F.Free;
  end;
end;

function TfrmCartoes.LarguraBase: Integer;
begin
  if FImagem <> nil then
    Result := FImagem.Width
  else
    Result := 640;
end;

function TfrmCartoes.AlturaBase: Integer;
begin
  if FImagem <> nil then
    Result := FImagem.Height
  else
    Result := 480;
end;

{ As áreas são cadastradas em pixels da imagem original; aqui viram pixels da tela. }
function TfrmCartoes.RectNaTela(const H: THotspot): TRect;
var
  Fx, Fy: Double;
begin
  Fx := pbTela.Width / LarguraBase;
  Fy := pbTela.Height / AlturaBase;
  Result := Rect(Round(H.Area.Left * Fx), Round(H.Area.Top * Fy),
    Round(H.Area.Right * Fx), Round(H.Area.Bottom * Fy));
end;

function TfrmCartoes.HotspotEm(X, Y: Integer): Integer;
var
  i: Integer;
begin
  for i := 0 to FJogo.Hotspots.Count - 1 do
    if RectNaTela(FJogo.Hotspots[i]).Contains(Point(X, Y)) then
      Exit(i);
  Result := -1;
end;

procedure TfrmCartoes.TocarSom(const Relativo: string);
begin
  if (Relativo <> '') and FileExists(PastaJogos + Relativo) then
    PlaySound(PChar(PastaJogos + Relativo), 0, SND_FILENAME or SND_ASYNC or SND_NODEFAULT);
end;

procedure TfrmCartoes.AbrirHotspot(Indice: Integer);
var
  H: THotspot;
  Alvo: string;
  Res: HINST;
begin
  H := FJogo.Hotspots[Indice];
  Alvo := PastaJogos + H.Alvo;

  if not FileExists(Alvo) then
  begin
    TocarSom(FJogo.TelaSomErro);
    Application.MessageBox('Cartão de referência não encontrado!',
      PChar(Application.Title), MB_ICONERROR or MB_OK);
    Exit;
  end;

  Res := ShellExecute(Handle, 'open', PChar(Alvo), nil, nil, SW_SHOWMAXIMIZED);
  if Res = SE_ERR_NOASSOC then
    Application.MessageBox('Necessário um leitor de PDF instalado.',
      PChar(Application.Title), MB_ICONINFORMATION or MB_OK)
  else if Res > 32 then
    TocarSom(H.Som);
end;

procedure TfrmCartoes.FormKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #27 then
    Close;
end;

procedure TfrmCartoes.pbTelaPaint(Sender: TObject);
var
  Cv: TCanvas;
  R: TRect;
begin
  Cv := pbTela.Canvas;

  // a imagem é desenhada UMA vez num bitmap; depois só copiamos esse bitmap
  if (FCache = nil) or (FCache.Width <> pbTela.Width) or
     (FCache.Height <> pbTela.Height) then
  begin
    if FCache = nil then
      FCache := TBitmap.Create;
    FCache.SetSize(pbTela.Width, pbTela.Height);
    FCache.Canvas.Brush.Color := clBlack;
    FCache.Canvas.FillRect(Rect(0, 0, FCache.Width, FCache.Height));
    DesenharImagem(FCache.Canvas, Rect(0, 0, FCache.Width, FCache.Height),
      FImagem, miEsticar);
  end;
  Cv.Draw(0, 0, FCache);

  // moldura branca no cartão sob o mouse
  if (FHover >= 0) and (FHover < FJogo.Hotspots.Count) then
  begin
    R := RectNaTela(FJogo.Hotspots[FHover]);
    Cv.Pen.Color := clWhite;
    Cv.Pen.Width := 2;
    Cv.Brush.Style := bsClear;
    Cv.Rectangle(R.Left + 2, R.Top + 2, R.Right - 2, R.Bottom - 2);
    Cv.Brush.Style := bsSolid;
  end;
end;

procedure TfrmCartoes.pbTelaMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  i: Integer;
begin
  i := HotspotEm(X, Y);
  if i <> FHover then
  begin
    FHover := i;
    if i >= 0 then
      pbTela.Cursor := crHandPoint
    else
      pbTela.Cursor := crDefault;
    pbTela.Invalidate;
  end;
end;

procedure TfrmCartoes.pbTelaMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  i: Integer;
begin
  if Button <> mbLeft then
    Exit;
  i := HotspotEm(X, Y);
  if i >= 0 then
    AbrirHotspot(i);
end;

end.

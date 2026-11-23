unit Principal;

interface

uses
  System.SysUtils, System.Classes, System.Types, System.StrUtils, System.UITypes,
  Winapi.Windows, Winapi.Messages,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls,
  Vcl.ComCtrls, Vcl.Menus,
  Jogos, Funcoes;

type
  { Um "card" no palco: a capa de um título clicável. }
  TCartao = record
    Titulo: TTitulo;   // título exibido agora (pode ser o alternativo, após duplo clique)
    Area: TRect;       // posição na tela (vazio se o título não tem capa)
  end;

  TfrmPrincipal = class(TForm)
    MainMenu1: TMainMenu;
    mnuArquivo: TMenuItem;
    mnuSair: TMenuItem;
    mnuExtras: TMenuItem;
    mnuRegistro: TMenuItem;
    mnuSobre: TMenuItem;
    StatusBar1: TStatusBar;
    pnlLista: TPanel;
    edtBusca: TEdit;
    lvJogos: TListView;
    pnlPalco: TPanel;
    pbPalco: TPaintBox;
    lblDica: TLabel;
    lblOpcao: TLabel;
    cbOpcao: TComboBox;
    btnJogar: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormAfterMonitorDpiChanged(Sender: TObject; OldDPI, NewDPI: Integer);
    procedure mnuSairClick(Sender: TObject);
    procedure mnuRegistroClick(Sender: TObject);
    procedure mnuSobreClick(Sender: TObject);
    procedure edtBuscaChange(Sender: TObject);
    procedure lvJogosSelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
    procedure pnlPalcoResize(Sender: TObject);
    procedure pbPalcoPaint(Sender: TObject);
    procedure pbPalcoMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure pbPalcoMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure pbPalcoDblClick(Sender: TObject);
    procedure cbOpcaoDropDown(Sender: TObject);
    procedure btnJogarClick(Sender: TObject);
  private
    FCatalogo: TCatalogo;
    FJogo: TJogo;
    FTitulo: TTitulo;
    FSlot: Integer;
    FCartoes: TArray<TCartao>;
    FEscolhas: TArray<TEscolha>;
    FFundo: TGraphic;
    FOcupado: Boolean;
    FAvisouImagens: Boolean;
    function S(Valor: Integer): Integer;
    procedure AjustarIcones;
    procedure PreencherLista(const Filtro: string);
    procedure AbrirJogo(AJogo: TJogo);
    procedure SelecionarSlot(Indice: Integer);
    procedure AplicarTitulo(ATitulo: TTitulo);
    procedure AlternarTitulo;
    procedure CarregarOpcoesDoTitulo(const ValorAnterior: string);
    procedure Reposicionar;
    procedure DefinirOcupado(Valor: Boolean);
    procedure MontarMenuExtras;
    procedure ExtraClick(Sender: TObject);
    function CartaoEm(X, Y: Integer): Integer;
    function TotalDeCards: Integer;
    function EscolhaAtual: string;
  end;

var
  frmPrincipal: TfrmPrincipal;

implementation

uses
  Imagens, Catalogo, Sobre;

{$R *.dfm}

var
  { variável de unit (e não campo do form) para as threads poderem consultá-la
    com segurança mesmo depois que o form for destruído }
  GEncerrando: Boolean = False;

const
  COR_SELECAO = $000078FF; // laranja (BGR)

function CorDoTexto(Fundo: TColor): TColor;
var
  C: Cardinal;
begin
  C := Cardinal(ColorToRGB(Fundo));
  if (GetRValue(C) * 299 + GetGValue(C) * 587 + GetBValue(C) * 114) div 1000 < 128 then
    Result := clWhite
  else
    Result := clWindowText;
end;

{ ---------------------------------------------------------------- high DPI }

{ Converte um valor de design (96 DPI) para o DPI do monitor atual. }
function TfrmPrincipal.S(Valor: Integer): Integer;
begin
  Result := MulDiv(Valor, CurrentPPI, 96);
end;

{ Ajusta o tamanho dos ícones da lista de jogos ao DPI atual do form. }
procedure TfrmPrincipal.AjustarIcones;
const
  ICONE_BASE = 36; // tamanho do ícone em 96 DPI (use 20 ou 32 se preferir)
begin
  dmImagens.IconesJogos.SetSize(S(ICONE_BASE), S(ICONE_BASE));
  // reatribui para o ListView reler o novo tamanho
  lvJogos.SmallImages := nil;
  lvJogos.SmallImages := dmImagens.IconesJogos;
end;

procedure TfrmPrincipal.FormAfterMonitorDpiChanged(Sender: TObject;
  OldDPI, NewDPI: Integer);
begin
  // janela movida entre monitores com escalas diferentes
  AjustarIcones;
  Reposicionar;
  pbPalco.Invalidate;
end;

{ ---------------------------------------------------------------- ciclo de vida }

procedure TfrmPrincipal.FormCreate(Sender: TObject);
begin
  FSlot := -1;
  AjustarIcones;

  FCatalogo := TCatalogo.Create;
  RegistrarJogos(FCatalogo);

  StatusBar1.Panels[1].Text := '© ' + IntToStr(CurrentYear) +
    ', JMBA Softwares. Todos os direitos reservados.';
  PreencherLista('');
  if lvJogos.Items.Count > 0 then
    lvJogos.Items[0].Selected := True;
end;

procedure TfrmPrincipal.FormDestroy(Sender: TObject);
begin
  GEncerrando := True;
  FCatalogo.LimparTemporarios(PastaJogos);
  FCatalogo.Free;
end;

procedure TfrmPrincipal.FormShow(Sender: TObject);
begin
  if FAvisouImagens then
    Exit;
  FAvisouImagens := True;
  if dmImagens.Colecao.Images.Count = 0 then
    MessageBox(Handle,
      'Nenhuma imagem foi encontrada.'#13#10#13#10 +
      'Coloque a pasta "Imagens" ao lado do executável (ou na pasta do projeto) ' +
      'ou adicione as imagens ao ImageCollection do Imagens.dfm.',
      PChar(Application.Title), MB_ICONWARNING);
end;

{ ---------------------------------------------------------------- lista de jogos }

procedure TfrmPrincipal.PreencherLista(const Filtro: string);
var
  J: TJogo;
  Item: TListItem;
begin
  lvJogos.Items.BeginUpdate;
  try
    lvJogos.Items.Clear;
    for J in FCatalogo.Jogos do
      if (Filtro = '') or ContainsText(J.Nome, Filtro) then
      begin
        Item := lvJogos.Items.Add;
        Item.Caption := J.Nome;
        Item.ImageIndex := dmImagens.IndiceIcone(J.Icone);
        Item.Data := J;
        if J = FJogo then
          Item.Selected := True;
      end;
  finally
    lvJogos.Items.EndUpdate;
  end;
end;

procedure TfrmPrincipal.edtBuscaChange(Sender: TObject);
begin
  PreencherLista(Trim(edtBusca.Text));
end;

procedure TfrmPrincipal.lvJogosSelectItem(Sender: TObject; Item: TListItem;
  Selected: Boolean);
begin
  if Selected and (Item <> nil) and (Item.Data <> nil) and
     (TJogo(Item.Data) <> FJogo) then
    AbrirJogo(TJogo(Item.Data));
end;

{ ---------------------------------------------------------------- jogo / título atual }

procedure TfrmPrincipal.AbrirJogo(AJogo: TJogo);
var
  Visiveis: TArray<TTitulo>;
  i: Integer;
  Cor: TColor;
begin
  FJogo := AJogo;
  Visiveis := AJogo.TitulosVisiveis;
  SetLength(FCartoes, Length(Visiveis));
  for i := 0 to High(Visiveis) do
  begin
    FCartoes[i].Titulo := Visiveis[i];
    FCartoes[i].Area := TRect.Empty;
  end;

  pnlPalco.Color := AJogo.CorFundo;
  Cor := CorDoTexto(AJogo.CorFundo);
  lblDica.Font.Color := Cor;
  lblOpcao.Font.Color := Cor;
  lblDica.Caption := AJogo.Dica;
  lblDica.Visible := AJogo.Dica <> '';

  StatusBar1.Panels[0].Text := AJogo.Nome;
  MontarMenuExtras;

  FTitulo := nil;
  if Length(FCartoes) > 0 then
    SelecionarSlot(0)
  else
    AplicarTitulo(nil);
end;

procedure TfrmPrincipal.SelecionarSlot(Indice: Integer);
begin
  if (Indice < 0) or (Indice > High(FCartoes)) then
    Exit;
  FSlot := Indice;
  AplicarTitulo(FCartoes[Indice].Titulo);
end;

procedure TfrmPrincipal.AplicarTitulo(ATitulo: TTitulo);
begin
  FTitulo := ATitulo;

  if (ATitulo <> nil) and (ATitulo.Fundo <> '') then
    FFundo := dmImagens.Imagem(ATitulo.Fundo)
  else if FJogo <> nil then
    FFundo := dmImagens.Imagem(FJogo.Fundo)
  else
    FFundo := nil;

  if ATitulo <> nil then
    btnJogar.Caption := ATitulo.Legenda
  else
    btnJogar.Caption := 'INICIAR';
  btnJogar.Enabled := (ATitulo <> nil) and (ATitulo.Motor <> nil) and not FOcupado;

  CarregarOpcoesDoTitulo('');
  Reposicionar;
  pbPalco.Invalidate;
end;

procedure TfrmPrincipal.AlternarTitulo;
begin
  if FOcupado or (FTitulo = nil) or (FTitulo.Alternativo = nil) or (FSlot < 0) then
    Exit;
  FCartoes[FSlot].Titulo := FTitulo.Alternativo;
  AplicarTitulo(FTitulo.Alternativo);
end;

{ ---------------------------------------------------------------- opções (combo) }

function TfrmPrincipal.EscolhaAtual: string;
begin
  Result := '';
  if cbOpcao.Visible and (cbOpcao.ItemIndex >= 0) and
     (cbOpcao.ItemIndex <= High(FEscolhas)) then
    Result := FEscolhas[cbOpcao.ItemIndex].Valor;
end;

procedure TfrmPrincipal.CarregarOpcoesDoTitulo(const ValorAnterior: string);
var
  i, Sel: Integer;
begin
  cbOpcao.Items.Clear;
  FEscolhas := nil;

  if (FTitulo <> nil) and FTitulo.TemOpcoes then
  begin
    FEscolhas := FTitulo.ObterOpcoes(PastaJogos);
    Sel := 0;
    for i := 0 to High(FEscolhas) do
    begin
      cbOpcao.Items.Add(FEscolhas[i].Texto);
      if (ValorAnterior <> '') and (FEscolhas[i].Valor = ValorAnterior) then
        Sel := i;
    end;
    if cbOpcao.Items.Count > 0 then
      cbOpcao.ItemIndex := Sel;
    lblOpcao.Caption := FTitulo.OpcaoRotulo;
  end;

  cbOpcao.Visible := cbOpcao.Items.Count > 0;
  lblOpcao.Visible := cbOpcao.Visible;
end;

procedure TfrmPrincipal.cbOpcaoDropDown(Sender: TObject);
begin
  // opções dinâmicas (ex.: savegames) são relidas toda vez que o combo é aberto
  if (FTitulo <> nil) and Assigned(FTitulo.CarregarOpcoes) then
    CarregarOpcoesDoTitulo(EscolhaAtual);
end;

{ ---------------------------------------------------------------- palco }

function TfrmPrincipal.TotalDeCards: Integer;
var
  C: TCartao;
begin
  Result := 0;
  for C in FCartoes do
    if C.Titulo.Capa <> '' then
      Inc(Result);
end;

procedure TfrmPrincipal.Reposicionar;
const
  // valores de design em 96 DPI; sempre convertidos com S() ao usar
  MARGEM = 24;
  GAP = 28;
  BTN_W = 240;
  BTN_H = 40;
  BASE = 24;
var
  W, H, i, N, TopoArea, BaseArea, BaseCentro, MaxH, MaxW, X, Y, LinhaOpcao, TotalW: Integer;
  G: TGraphic;
  Escala, Fator: Double;
  Tam: TArray<TSize>;
  JogoTemOpcoes: Boolean;
  Tit: TTitulo;
begin
  W := pnlPalco.ClientWidth;
  H := pnlPalco.ClientHeight;
  Fator := CurrentPPI / 96;

  btnJogar.SetBounds((W - S(BTN_W)) div 2, H - S(BASE) - S(BTN_H), S(BTN_W), S(BTN_H));
  BaseArea := btnJogar.Top - S(8);
  BaseCentro := BaseArea;   // <- acrescente: área usada só para centralizar

    // reserva a linha de opções se QUALQUER título do jogo tiver opções,
  // para as capas não "pularem" ao trocar de título
  JogoTemOpcoes := False;
  if FJogo <> nil then
    for Tit in FJogo.Titulos do
      if Tit.TemOpcoes then
        JogoTemOpcoes := True;

  LinhaOpcao := btnJogar.Top - S(12) - cbOpcao.Height;
  if JogoTemOpcoes then
    BaseArea := LinhaOpcao - S(8);

  if cbOpcao.Visible then
  begin
    TotalW := lblOpcao.Width + S(8) + cbOpcao.Width;
    lblOpcao.Left := (W - TotalW) div 2;
    lblOpcao.Top := LinhaOpcao + (cbOpcao.Height - lblOpcao.Height) div 2;
    cbOpcao.SetBounds(lblOpcao.Left + lblOpcao.Width + S(8), LinhaOpcao,
      cbOpcao.Width, cbOpcao.Height);
  end;

  TopoArea := 0;
  if lblDica.Visible then
  begin
    lblDica.SetBounds(S(MARGEM), S(8), W - 2 * S(MARGEM), lblDica.Height);
    TopoArea := lblDica.Top + lblDica.Height + S(4);
  end;

  N := TotalDeCards;
  if N = 0 then
    Exit;

  MaxH := BaseArea - TopoArea - 2 * S(MARGEM);
  if MaxH < S(40) then
    MaxH := S(40);
  MaxW := (W - 2 * S(MARGEM) - (N - 1) * S(GAP)) div N;
  if MaxW < S(40) then
    MaxW := S(40);

    // 1) tamanho de cada card: original, reduzido só se não couber
  SetLength(Tam, Length(FCartoes));
  TotalW := 0;
  for i := 0 to High(FCartoes) do
  begin
    Tam[i] := TSize.Create(0, 0);
    if FCartoes[i].Titulo.Capa = '' then
      Continue;
    G := dmImagens.Imagem(FCartoes[i].Titulo.Capa);
    if G = nil then
      Continue;
    Escala := FCartoes[i].Titulo.CapaEscala * Fator;
    if Escala <= 0 then
      Escala := 1.0;
    if G.Width * Escala > MaxW then
      Escala := MaxW / G.Width;
    if G.Height * Escala > MaxH then
      Escala := MaxH / G.Height;
    Tam[i] := TSize.Create(Round(G.Width * Escala), Round(G.Height * Escala));
    Inc(TotalW, Tam[i].cx);
  end;

  Inc(TotalW, (N - 1) * S(GAP));

  // 2) posiciona: centralizado na horizontal e na vertical da área livre
  X := (W - TotalW) div 2;
  for i := 0 to High(FCartoes) do
  begin
    if Tam[i].cx = 0 then
    begin
      FCartoes[i].Area := TRect.Empty;
      Continue;
    end;
    Y := TopoArea + (BaseCentro - TopoArea - Tam[i].cy) div 2;
      if Y + Tam[i].cy > BaseArea then      // não invade a linha do combo
      Y := BaseArea - Tam[i].cy;
    FCartoes[i].Area := Rect(X, Y, X + Tam[i].cx, Y + Tam[i].cy);
    Inc(X, Tam[i].cx + S(GAP));
  end;
end;

procedure TfrmPrincipal.pnlPalcoResize(Sender: TObject);
begin
  Reposicionar;
  pbPalco.Invalidate;
end;

procedure TfrmPrincipal.pbPalcoPaint(Sender: TObject);
var
  i: Integer;
  R: TRect;
  Cv: TCanvas;
begin
  Cv := pbPalco.Canvas;
  Cv.Brush.Color := pnlPalco.Color;
  Cv.FillRect(pbPalco.ClientRect);

  if FJogo <> nil then
    DesenharImagem(Cv, pbPalco.ClientRect, FFundo, FJogo.ModoFundo);

  for i := 0 to High(FCartoes) do
  begin
    R := FCartoes[i].Area;
    if R.Width <= 0 then
      Continue;
    DesenharImagem(Cv, R, dmImagens.Imagem(FCartoes[i].Titulo.Capa), miEsticar);

    // moldura laranja no card selecionado (só quando há mais de um card)
    if (i = FSlot) and (TotalDeCards > 1) then
    begin
      Cv.Pen.Color := COR_SELECAO;
      Cv.Pen.Width := S(4);
      Cv.Brush.Style := bsClear;
      Cv.Rectangle(R.Left - S(4), R.Top - S(4), R.Right + S(4), R.Bottom + S(4));
      Cv.Brush.Style := bsSolid;
    end;
  end;
end;

function TfrmPrincipal.CartaoEm(X, Y: Integer): Integer;
var
  i: Integer;
begin
  for i := 0 to High(FCartoes) do
    if FCartoes[i].Area.Contains(Point(X, Y)) then
      Exit(i);
  Result := -1;
end;

procedure TfrmPrincipal.pbPalcoMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  i: Integer;
begin
  if FOcupado or (Button <> mbLeft) then
    Exit;
  i := CartaoEm(X, Y);
  if (i >= 0) and (i <> FSlot) then
  begin
    SelecionarSlot(i);
  end;
end;

procedure TfrmPrincipal.pbPalcoMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if (TotalDeCards > 1) and (CartaoEm(X, Y) >= 0) then
    pbPalco.Cursor := crHandPoint
  else
    pbPalco.Cursor := crDefault;
end;

procedure TfrmPrincipal.pbPalcoDblClick(Sender: TObject);
begin
  AlternarTitulo;
end;

{ ---------------------------------------------------------------- executar }

procedure TfrmPrincipal.DefinirOcupado(Valor: Boolean);
begin
  FOcupado := Valor;
  lvJogos.Enabled := not Valor;
  edtBusca.Enabled := not Valor;
  cbOpcao.Enabled := not Valor;
  if Valor then
  begin
    btnJogar.Caption := 'Iniciando...';
    btnJogar.Enabled := False;
    Cursor := crHourGlass;
  end
  else
  begin
    Cursor := crDefault;
    if FTitulo <> nil then
      btnJogar.Caption := FTitulo.Legenda;
    btnJogar.Enabled := (FTitulo <> nil) and (FTitulo.Motor <> nil);
  end;
end;

procedure TfrmPrincipal.btnJogarClick(Sender: TObject);
var
  Titulo: TTitulo;
  Ctx: TContexto;
  Voz: string;
  Antes, Depois: Integer;
begin
  Titulo := FTitulo;
  if (Titulo = nil) or (Titulo.Motor = nil) or FOcupado then
    Exit;

  Ctx.PastaJogos := PastaJogos;
  Ctx.Janela := Handle;
  Ctx.Escolha := EscolhaAtual;
  Voz := Titulo.ArquivoVoz(PastaJogos);
  Antes := Titulo.EsperaAntes;
  Depois := Titulo.EsperaDepois;

  DefinirOcupado(True);

  // voz -> espera -> executa -> espera -> libera o botão (sem travar a tela)
  TThread.CreateAnonymousThread(
    procedure
    begin
      try
        if Voz <> '' then
          TocarWavSincrono(Voz);
        Sleep(Antes);
        if GEncerrando then
          Exit;

        TThread.Synchronize(nil,
          procedure
          begin
            try
              Titulo.Motor.Executar(Ctx);
            except
              on E: Exception do
                Application.MessageBox(PChar(E.Message), PChar(Application.Title),
                  MB_ICONERROR or MB_OK);
            end;
          end);

        Sleep(Depois);
      finally
        if not GEncerrando then
          TThread.Queue(nil,
            procedure
            begin
              if not GEncerrando then
                DefinirOcupado(False);
            end);
      end;
    end).Start;
end;

{ ---------------------------------------------------------------- menus }

procedure TfrmPrincipal.MontarMenuExtras;
var
  i: Integer;
  Item: TMenuItem;
begin
  mnuExtras.Clear;
  for i := 0 to FJogo.Extras.Count - 1 do
  begin
    Item := TMenuItem.Create(Self);
    Item.Caption := FJogo.Extras[i].Texto;
    Item.Tag := i;
    Item.OnClick := ExtraClick;
    mnuExtras.Add(Item);
  end;
  mnuExtras.Visible := mnuExtras.Count > 0;
end;

procedure TfrmPrincipal.ExtraClick(Sender: TObject);
var
  Alvo: string;
begin
  Alvo := PastaJogos + FJogo.Extras[TMenuItem(Sender).Tag].Alvo;
  if FileExists(Alvo) or DirectoryExists(Alvo) then
    AbrirComPadrao(Handle, Alvo)
  else
    MessageBox(Handle, PChar('Não encontrado:'#13#10 + Alvo), PChar(Application.Title),
      MB_ICONWARNING);
end;

procedure TfrmPrincipal.mnuSairClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmPrincipal.mnuRegistroClick(Sender: TObject);
var
  F: TfrmSobre;
begin
  F := TfrmSobre.Create(Self);
  try
    F.ShowModal;
  finally
    F.Free;
  end;
end;

procedure TfrmPrincipal.mnuSobreClick(Sender: TObject);
begin
  AbrirComPadrao(Handle, URL_SITE);
end;

end.

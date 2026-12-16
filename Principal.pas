unit Principal;

interface

uses
  System.SysUtils, System.Classes, System.Types, System.StrUtils, System.UITypes,
  Winapi.Windows, Winapi.Messages, Winapi.TlHelp32,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls,
  Vcl.ComCtrls, Vcl.Menus,
  {LISTA INSTALADOS - 01/07}
  System.Generics.Collections,
  {BOTÃO STEAM - 01/11}
  System.Math,
  {LOGIN - 01/05}
  Acesso,
  {JOGOS BLOQUEADOS - 01/08}
  Vcl.ImgList,
  Jogos, Funcoes, Instalador, Vcl.BaseImageCollection, Vcl.ImageCollection;

type
  { Um "card" no palco: a capa de um título clicável. }
  TCartao = record
    Titulo: TTitulo;   // título exibido agora (pode ser o alternativo, após duplo clique)
    Area: TRect;       // posição na tela (vazio se o título não tem capa)
  end;

  {BOTÃO INSTALAR - 01/05}
  TTipoBotao = (tbJogar, tbInstalar, tbParar);

  {BOTÃO STEAM - 02/11}
  { Botão estilo Steam (gradiente): verde com ícone de play (JOGAR) ou azul com ícone de download (INSTALAR). }
  TBotaoSteam = class(TCustomControl)
  private
    FHover: Boolean;
    FDown: Boolean;
    FTipo: TTipoBotao;
    FProgresso: Integer;   // -1 = sem barra; 0..100 = barra de progresso
    procedure SetProgresso(Valor: Integer);
    procedure SetTipo(Valor: TTipoBotao);
    procedure CMMouseEnter(var Message: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
    procedure CMEnabledChanged(var Message: TMessage); message CM_ENABLEDCHANGED;
    procedure CMTextChanged(var Message: TMessage); message CM_TEXTCHANGED;
  protected
    procedure Paint; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
    property Caption;
    property OnClick;
    property Tipo: TTipoBotao read FTipo write SetTipo;
    property Progresso: Integer read FProgresso write SetProgresso;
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
    ImageCollection_Status: TImageCollection;
    Panel_Status: TPanel;
    IMG_STATUS: TImage;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormAfterMonitorDpiChanged(Sender: TObject; OldDPI, NewDPI: Integer);
    procedure mnuSairClick(Sender: TObject);
    procedure mnuRegistroClick(Sender: TObject);
    procedure mnuSobreClick(Sender: TObject);
    {DESLOGAR - 01/04}
    procedure mnuDeslogarClick(Sender: TObject);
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
    FRaizRede: string; {DESCONECTAR REDE}
    {MODO LOCAL - 01/05}
    FLocal: Boolean;   // True = EXE rodando de disco local (sem conexão com a Deimos)
    FGravacaoTestada: Boolean;   // o teste de gravação roda uma vez só
    FGravacaoOk: Boolean;
    {LOGIN - 02/05}
    FAcesso: TAcesso;  // usuário logado e jogos liberados
    FCatalogo: TCatalogo;
    FJogo: TJogo;
    FTitulo: TTitulo;
    FSlot: Integer;
    FCartoes: TArray<TCartao>;
    FEscolhas: TArray<TEscolha>;
    FFundo: TGraphic;
    FOcupado: Boolean;
    FAvisouImagens: Boolean;
    {LISTA INSTALADOS - 02/07}
    FInstalados: TDictionary<TJogo, Boolean>;   // resultado da checagem de arquivos, por jogo
    {BOTÃO STEAM - 03/11}
    btnJogar: TBotaoSteam;
    FInstalador: TInstalador;
    FInstalando: Boolean;
    FPacotes: TArray<TPacoteInstalacao>;   // JSON de instalação (versões dos jogos)
    {TÍTULO DO JOGO - 01/04}
    FTituloBase: string;   // texto original da janela ("ML Launcher")
    {ESC DUPLO - 06/09}
    FTimerEsc: TTimer;
    FProcessoEsc: string;        // processo a encerrar (vazio = nenhum jogo marcado em execução)
    FEscPressionada: Boolean;
    FEscUltimo: UInt64;
    {BOTÃO PARAR}
    FTimerJogo: TTimer;
    FJogoAtivo: Boolean;         // há um jogo em execução (botão em modo PARAR)
    FProcessoJogo: string;       // nome extra a vigiar (Titulo.FecharComEsc; pode ser vazio)
    procedure TimerEscTimer(Sender: TObject);
    {BOTÃO PARAR}
    procedure TimerJogoTimer(Sender: TObject);
    function ListarProcessosJogo(const NomeExtra: string): TArray<DWORD>;
    procedure EntrarModoParar(const Processo: string);
    procedure SairModoParar;
    procedure PararJogo;
    procedure FecharJogoAtual;
    function S(Valor: Integer): Integer;
    procedure AjustarIcones;
    {JOGOS BLOQUEADOS - 02/08}
    function JogoLiberado(AJogo: TJogo): Boolean;
    {JOGO INSTALADO - 14/19}
    procedure AtualizarBotaoJogar;
    procedure IniciarInstalacao;
    procedure CarregarPacotes;
    function PacoteDesatualizado(const IdPacote: string): Boolean;
    procedure ColetarPastas(AJogo: TJogo; const IdPacote: string; Principais, Extras: TStrings;
      Fora: Boolean);
    function PastasParaApagar(const IdPacote: string; Principais, Extras: TStrings): TArray<string>;
    procedure ProgressoInstalacao(Fase: TFaseInstalacao; Pct: Integer);
    procedure TerminoInstalacao(Sucesso: Boolean; const Msg: string);
    procedure cbOpcaoChange(Sender: TObject);
    {LISTA INSTALADOS - 03/07}
    procedure VerificarInstalados;
    function JogoInstalado(AJogo: TJogo): Boolean;
    procedure lvJogosDrawItem(Sender: TCustomListView; Item: TListItem;
      Rect: TRect; State: TOwnerDrawState);
    {STATUS REDE - 01/09}
    procedure AtualizarStatusRede(Conectado: Boolean);
    procedure PosicionarStatusRede;
    procedure StatusBar1Resize(Sender: TObject);
    procedure PreencherLista(const Filtro: string);
    procedure AbrirJogo(AJogo: TJogo);
    procedure SelecionarSlot(Indice: Integer);
    procedure AplicarTitulo(ATitulo: TTitulo);
    procedure AlternarTitulo;
    procedure CarregarOpcoesDoTitulo(const ValorAnterior: string);
    procedure Reposicionar;
    procedure DefinirOcupado(Valor: Boolean);
    procedure MontarMenuExtras;
    {MENU EXTRAS - 01/04}
    procedure AtualizarMenuExtras;
    procedure ExtraClick(Sender: TObject);
    function CartaoEm(X, Y: Integer): Integer;
    function TotalDeCards: Integer;
    function EscolhaAtual: string;
  end;

var
  frmPrincipal: TfrmPrincipal;

implementation

uses
  {ESC DUPLO - 05/09}
  Winapi.ShellAPI,
  {STATUS REDE - 02/09}
  Winapi.CommCtrl,
  {LOGIN - 03/05}
  Login,
  Imagens, Catalogo, Sobre, Cartoes;

{$R *.dfm}

var
  GEncerrando: Boolean = False;

const
  COR_SELECAO = $000078FF; // laranja (BGR)

{CONEXAO REDE - 01/04}
function ConectarPastaRede(const Caminho, Usuario, Senha: string): DWORD;
var
  NR: TNetResource;
begin
  FillChar(NR, SizeOf(NR), 0);
  NR.dwType := RESOURCETYPE_DISK;
  NR.lpRemoteName := PChar(Caminho);
  Result := WNetAddConnection2(NR, PChar(Senha), PChar(Usuario), 0);
  if Result = ERROR_ALREADY_ASSIGNED then
    Result := NO_ERROR;
end;

{MODO LOCAL - 02/05}
{ Local = EXE fora de caminho UNC e fora de unidade mapeada de rede. }
function ExecutandoLocal: Boolean;
var
  Caminho: string;
begin
  Caminho := ExtractFilePath(ParamStr(0));

  if Copy(Caminho, 1, 2) = '\\' then      // \\server\deimos\DOS\...
    Exit(False);

  Result := GetDriveType(PChar(ExtractFileDrive(Caminho) + '\')) <> DRIVE_REMOTE;
end;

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

{BOTÃO STEAM - 04/11}
{ ---------------------------------------------------------------- botão Steam }

constructor TBotaoSteam.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csOpaque];
  DoubleBuffered := True;
  Cursor := crHandPoint;
  Width := 240;
  Height := 40;
  Font.Name := 'Segoe UI';
  FProgresso := -1;
end;

procedure TBotaoSteam.CMMouseEnter(var Message: TMessage);
begin
  inherited;
  FHover := True;
  Invalidate;
end;

procedure TBotaoSteam.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  FHover := False;
  FDown := False;
  Invalidate;
end;

procedure TBotaoSteam.CMEnabledChanged(var Message: TMessage);
begin
  inherited;
  Invalidate;
end;

procedure TBotaoSteam.CMTextChanged(var Message: TMessage);
begin
  inherited;
  Invalidate;
end;

procedure TBotaoSteam.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  inherited;
  if Button = mbLeft then
  begin
    FDown := True;
    Invalidate;
  end;
end;

procedure TBotaoSteam.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  inherited;
  FDown := False;
  Invalidate;
end;

procedure TBotaoSteam.SetProgresso(Valor: Integer);
begin
  if FProgresso <> Valor then
  begin
    FProgresso := Valor;
    Invalidate;
  end;
end;

{BOTÃO INSTALAR - 02/05}
procedure TBotaoSteam.SetTipo(Valor: TTipoBotao);
begin
  if FTipo <> Valor then
  begin
    FTipo := Valor;
    Invalidate;
  end;
end;

{BOTÃO INSTALAR - 03/05}
procedure TBotaoSteam.Paint;
var
  Esq, Dir, CorTexto, Cor: TColor;
  X, W, H, ProgX, IconH, IconW, Gap, TextW, TextH, L, T, Cx, Th: Integer;

  function Mistura(A, B: TColor; Pos, Total: Integer): TColor;
  begin
    Result := TColor(RGB(
      GetRValue(A) + (GetRValue(B) - GetRValue(A)) * Pos div Total,
      GetGValue(A) + (GetGValue(B) - GetGValue(A)) * Pos div Total,
      GetBValue(A) + (GetBValue(B) - GetBValue(A)) * Pos div Total));
  end;

begin
  W := Width;
  H := Height;

  // cores do gradiente (esquerda -> direita), como os botões JOGAR / INSTALAR da Steam
  if not Enabled and (FProgresso < 0) then
  begin
    Esq := TColor(RGB(82, 90, 100));
    Dir := TColor(RGB(66, 72, 80));
    CorTexto := TColor(RGB(150, 158, 168));
  end
  else
  begin
    CorTexto := clWhite;
    if FTipo in [tbInstalar, tbParar] then
    begin
      // azul (INSTALAR / PARAR)
      if FDown then
      begin
        Esq := TColor(RGB(30, 150, 210));
        Dir := TColor(RGB(40, 100, 210));
      end
      else if FHover then
      begin
        Esq := TColor(RGB(90, 220, 255));
        Dir := TColor(RGB(90, 160, 255));
      end
      else
      begin
        Esq := TColor(RGB(56, 205, 255));
        Dir := TColor(RGB(70, 140, 255));
      end;
    end
    else
    begin
      // verde (JOGAR)
      if FDown then
      begin
        Esq := TColor(RGB(52, 160, 38));
        Dir := TColor(RGB(16, 140, 70));
      end
      else if FHover then
      begin
        Esq := TColor(RGB(104, 224, 60));
        Dir := TColor(RGB(36, 200, 108));
      end
      else
      begin
        Esq := TColor(RGB(84, 204, 48));
        Dir := TColor(RGB(24, 178, 90));
      end;
    end;
  end;

  ProgX := -1;
  if FProgresso >= 0 then
    ProgX := W * Min(FProgresso, 100) div 100;

  for X := 0 to W - 1 do
  begin
    Cor := Mistura(Esq, Dir, X, Max(W - 1, 1));
    if (ProgX >= 0) and (X >= ProgX) then
      Cor := Mistura(Cor, TColor(RGB(30, 40, 56)), 65, 100);   // parte ainda não concluída
    Canvas.Brush.Color := Cor;
    Canvas.FillRect(Rect(X, 0, X + 1, H));
  end;

  if FTipo in [tbInstalar, tbParar] then
  begin
    IconH := Round(H * 0.38);
    IconW := IconH;
  end
  else
  begin
    IconH := Round(H * 0.34);
    IconW := Round(IconH * 0.9);
  end;
  Gap := Round(H * 0.3);

  // diminui a fonte até o ícone + texto caberem no botão
  // altura da fonte em pixels proporcional à altura do botão (que já vem escalada pelo DPI)
  Canvas.Font.Assign(Font);
  Canvas.Font.Color := CorTexto;
  Canvas.Font.Height := -Round(H * 0.38);
  while (Canvas.Font.Height < -9) and
        (IconW + Gap + Canvas.TextWidth(Caption) > W - 16) do
    Canvas.Font.Height := Canvas.Font.Height + 1;
  TextW := Canvas.TextWidth(Caption);
  TextH := Canvas.TextHeight(Caption);

  L := (W - (IconW + Gap + TextW)) div 2;
  T := (H - IconH) div 2;

  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := CorTexto;
  Canvas.Pen.Color := CorTexto;

  if FTipo = tbInstalar then
  begin
    // ícone de download: seta para baixo + bandeja
    Th := Max(2, IconH div 7);
    Cx := L + IconW div 2;
    Canvas.FillRect(Rect(Cx - Th div 2, T, Cx - Th div 2 + Th, T + Round(IconH * 0.50)));
    Canvas.Polygon([Point(Cx - Round(IconW * 0.30), T + Round(IconH * 0.34)),
                    Point(Cx + Round(IconW * 0.30), T + Round(IconH * 0.34)),
                    Point(Cx, T + Round(IconH * 0.68))]);
    Canvas.FillRect(Rect(L, T + Round(IconH * 0.60), L + Th, T + IconH));
    Canvas.FillRect(Rect(L + IconW - Th, T + Round(IconH * 0.60), L + IconW, T + IconH));
    Canvas.FillRect(Rect(L, T + IconH - Th, L + IconW, T + IconH));
  end
  else if FTipo = tbParar then
  begin
    // ícone X estilo Steam: duas barras diagonais de espessura uniforme, pontas cortadas retas
    Th := Max(3, Round(IconW * 0.21));
    Canvas.Polygon([Point(L + Th, T), Point(L + IconW, T + IconH - Th),
                    Point(L + IconW - Th, T + IconH), Point(L, T + Th)]);
    Canvas.Polygon([Point(L + IconW - Th, T), Point(L + IconW, T + Th),
                    Point(L + Th, T + IconH), Point(L, T + IconH - Th)]);
  end
  else
    Canvas.Polygon([Point(L, T), Point(L, T + IconH), Point(L + IconW, T + IconH div 2)]);

  Canvas.Brush.Style := bsClear;
  Canvas.TextOut(L + IconW + Gap, (H - TextH) div 2, Caption);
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

{JOGOS BLOQUEADOS - 03/08}
{ O jogo está liberado para o usuário logado? (aceita Id ou Nome do catálogo) }
function TfrmPrincipal.JogoLiberado(AJogo: TJogo): Boolean;
begin
  Result := (AJogo <> nil) and (FAcesso <> nil) and
    FAcesso.Liberado(AJogo.Id, AJogo.Nome);
end;

{JOGO INSTALADO - 15/19}
{BOTÃO INSTALAR - 04/05}
{ Sem permissão: botão desabilitado (cinza). Com permissão e não instalado: INSTALAR (azul).
  Com permissão e instalado: JOGAR (verde). }
procedure TfrmPrincipal.AtualizarBotaoJogar;
var
  TemMotor, Instalado, Liberado, Atualizar: Boolean;
begin
  if FInstalando then
    Exit;
  if FJogoAtivo then   // jogo em execução: botão vira PARAR
  begin
    btnJogar.Tipo := tbParar;
    btnJogar.Caption := 'PARAR';
    btnJogar.Enabled := not FOcupado;
    AtualizarMenuExtras;
    Exit;
  end;
  TemMotor := (FTitulo <> nil) and (FTitulo.Motor <> nil);
  Instalado := TemMotor and (not FTitulo.TemOpcoes or cbOpcao.Visible) and
    FTitulo.Instalado(PastaJogos, EscolhaAtual);
  Liberado := JogoLiberado(FJogo);
  Atualizar := Instalado and PacoteDesatualizado(FTitulo.IdPacote);   // há versão nova do ZIP

  if (TemMotor and not Instalado) or Atualizar then
  begin
    btnJogar.Tipo := tbInstalar;
    if Atualizar then
      btnJogar.Caption := 'ATUALIZAR'
    else
      btnJogar.Caption := 'INSTALAR';
    btnJogar.Enabled := Liberado and not FOcupado;
  end
  else
  begin
    btnJogar.Tipo := tbJogar;
    btnJogar.Enabled := Instalado and Liberado and not FOcupado;
    if not FOcupado then
      btnJogar.Caption := 'JOGAR';
  end;
  {MENU EXTRAS - 04/04}
  AtualizarMenuExtras;   // acompanha o botão (troca de usuário, instalação etc.)
end;

procedure TfrmPrincipal.cbOpcaoChange(Sender: TObject);
begin
  AtualizarBotaoJogar;   // a opção escolhida (ex.: idioma) pode usar outros arquivos
end;

{LISTA INSTALADOS - 04/07}
{ Confere uma vez, ao iniciar, se os arquivos de cada jogo estão na pasta (o desenho da lista
  roda toda hora e não pode consultar o disco/rede a cada vez). Jogo sem nenhum título
  instalado fica desabilitado na lista, como os jogos bloqueados. }
procedure TfrmPrincipal.VerificarInstalados;
var
  J: TJogo;
  T: TTitulo;
  TemMotor, Achou: Boolean;
begin
  if FInstalados = nil then
    FInstalados := TDictionary<TJogo, Boolean>.Create
  else
    FInstalados.Clear;

  for J in FCatalogo.Jogos do
  begin
    TemMotor := False;
    Achou := False;
    for T in J.Titulos do
      if T.Motor <> nil then
      begin
        TemMotor := True;
        if T.Instalado(PastaJogos, '') then
        begin
          Achou := True;
          Break;
        end;
      end;
    FInstalados.Add(J, Achou or not TemMotor);
  end;
end;

function TfrmPrincipal.JogoInstalado(AJogo: TJogo): Boolean;
begin
  // sem informação (ainda não verificado): não marca como não instalado
  if (AJogo = nil) or (FInstalados = nil) or not FInstalados.TryGetValue(AJogo, Result) then
    Result := True;
end;

{JOGOS BLOQUEADOS - 04/08}
{ Desenha cada item da lista; jogo bloqueado fica com ícone e texto em cinza (desabilitado). }
procedure TfrmPrincipal.lvJogosDrawItem(Sender: TCustomListView; Item: TListItem;
  Rect: TRect; State: TOwnerDrawState);
var
  Lista: TCustomImageList;
  Liberado: Boolean;
  R: TRect;
  X, Y: Integer;
begin
  {LISTA INSTALADOS - 05/07}
  {BOTÃO INSTALAR - 06/06}
  // só a permissão desabilita o item; jogo liberado mas não instalado continua habilitado (botão vira INSTALAR)
  Liberado := (Item.Data <> nil) and JogoLiberado(TJogo(Item.Data));
  Lista := lvJogos.SmallImages;

  with lvJogos.Canvas do
  begin
    Font.Assign(lvJogos.Font);
    if odSelected in State then
      Brush.Color := TColor(RGB(205, 232, 255))
    else
      Brush.Color := lvJogos.Color;
    FillRect(Rect);

    if Liberado then
      Font.Color := clWindowText
    else
      Font.Color := clGrayText;

    X := Rect.Left + S(2);
    if (Lista <> nil) and (Item.ImageIndex >= 0) then
    begin
      Y := Rect.Top + (Rect.Bottom - Rect.Top - Lista.Height) div 2;
      Lista.Draw(lvJogos.Canvas, X, Y, Item.ImageIndex, Liberado);   // False = ícone desabilitado
      Inc(X, Lista.Width + S(6));
    end;

    R := Rect;
    R.Left := X;
    R.Right := R.Right - S(4);
    Brush.Style := bsClear;
    Winapi.Windows.DrawText(Handle, PChar(Item.Caption), -1, R,
      DT_SINGLELINE or DT_VCENTER or DT_END_ELLIPSIS or DT_NOPREFIX);
    Brush.Style := bsSolid;

    if odFocused in State then
      Winapi.Windows.DrawFocusRect(Handle, Rect);
  end;
end;

{STATUS REDE - 03/09}
{ Bolinha na barra de status (ImageCollection_Status):
  0 = vermelha (sem conexão com o servidor)   1 = verde (local, gravação liberada)
  2 = amarela (somente leitura)               3 = azul (servidor, gravação liberada) }
procedure TfrmPrincipal.AtualizarStatusRede(Conectado: Boolean);
var
  Idx: Integer;
  Bmp: TBitmap;
  Texto: string;
begin
  if not FLocal and not Conectado then
  begin
    Idx := 0;
    Texto := 'Sem conexão com o servidor';
  end
  else
  begin
    // só testa a gravação quando há onde gravar (local ou servidor conectado)
    if not FGravacaoTestada then
    begin
      FGravacaoOk := PastaGravavel(PastaJogos);
      FGravacaoTestada := True;
    end;

    if not FGravacaoOk then
    begin
      Idx := 2;
      if FLocal then
        Texto := 'Execução Local - Somente Leitura'
      else
        Texto := 'Servidor - Somente Leitura em Nuvem';
    end
    else if FLocal then
    begin
      Idx := 1;
      Texto := 'Execução Local - Modo Gravação Local';
    end
    else
    begin
      Idx := 3;
      Texto := 'Servidor - Modo Gravação em Nuvem';
    end;
  end;

  if Idx >= ImageCollection_Status.Count then
    Idx := 0;

  Bmp := ImageCollection_Status.GetBitmap(Idx, S(16), S(16));
  try
    Bmp.AlphaFormat := afDefined;
    IMG_STATUS.Picture.Assign(Bmp);
  finally
    Bmp.Free;
  end;

  Panel_Status.Hint := Texto;
end;

{ Encaixa o Panel_Status no último painel da StatusBar, alinhado à direita. }
{STATUS REDE - 03/09}
{ Encaixa o Panel_Status dentro do painel [0] da StatusBar (bolinha no canto esquerdo). }
procedure TfrmPrincipal.PosicionarStatusRede;
var
  R: TRect;
  Lado: Integer;
begin
  if StatusBar1.Panels.Count < 2 then
    Exit;

  // larguras: bolinha (fixa) | copyright (o que sobra)
  StatusBar1.Panels[0].Width := S(24);
  StatusBar1.Panels[1].Width := Max(StatusBar1.ClientWidth -
  StatusBar1.Panels[0].Width, S(100));

  StatusBar1.Perform(SB_GETRECT, 0, LPARAM(@R));
  Lado := S(16);
  Panel_Status.SetBounds(R.Left + (R.Width - Lado) div 2,
    R.Top + (R.Height - Lado) div 2, Lado, Lado);
end;

procedure TfrmPrincipal.StatusBar1Resize(Sender: TObject);
begin
  PosicionarStatusRede;
end;

procedure TfrmPrincipal.FormAfterMonitorDpiChanged(Sender: TObject;
  OldDPI, NewDPI: Integer);
begin
  // janela movida entre monitores com escalas diferentes
  AjustarIcones;
  {STATUS REDE - 04/09}
  AtualizarStatusRede(FRaizRede <> '');  // refaz a bolinha no novo DPI
  PosicionarStatusRede;
  Reposicionar;
  pbPalco.Invalidate;
end;

{ ---------------------------------------------------------------- ciclo de vida }

procedure TfrmPrincipal.FormCreate(Sender: TObject);
var
{CONEXAO REDE}
Raiz: string;
Erro: DWORD;
{DESLOGAR - 02/04}
ItemMenu: TMenuItem;
begin

  {MODO LOCAL - 04/05}
  FLocal := ExecutandoLocal;

  {LOGIN - 04/05}
  FAcesso := TAcesso.Create;
  if FAcesso.TentarSalvo <> rlOk then      // sem login gravado (ou inválido): pede
    if not TfrmLogin.Pedir(FAcesso) then
    begin
      {LOGIN - FECHAR AO CANCELAR}
      // Halt rodava a finalização com o form pela metade (FCatalogo ainda nil no FormDestroy)
      // e o processo ficava preso no gerenciador de tarefas. Aqui ainda não há nada a limpar.
      ExitProcess(0);
    end;

    {STATUS REDE - 05/09}
  if StatusBar1.Panels.Count < 2 then
  StatusBar1.Panels.Add;              // 2º painel: texto do copyright

  StatusBar1.OnResize := StatusBar1Resize;

  Panel_Status.Parent := StatusBar1;
  Panel_Status.BevelOuter := bvNone;
  Panel_Status.ParentBackground := True;
  Panel_Status.ShowHint := True;
  IMG_STATUS.Align := alClient;
  IMG_STATUS.Stretch := True;
  IMG_STATUS.Proportional := True;
  IMG_STATUS.Center := True;
  IMG_STATUS.Transparent := True;
  AtualizarStatusRede(False);           // começa vermelho (ou "03" se for local)
  PosicionarStatusRede;

  {CONEXAO REDE}
  Raiz := '\\server.yakalo-trout.ts.net\deimos\';
  {MODO LOCAL - 05/05}
  if (Raiz <> '') and not FLocal then   // local: não conecta na Deimos
  begin
  Erro := ConectarPastaRede(Raiz, 'deimos', 'deimos@launcher');

    if Erro <> NO_ERROR then
    AtualizarStatusRede(False)
    else
    begin
    FRaizRede := Raiz;
    AtualizarStatusRede(True);
    end;

  end;

  FSlot := -1;

  {TÍTULO DO JOGO - 02/04}
  FTituloBase := Caption;

  {BOTÃO STEAM - 05/11}
  // remove o TButton antigo, caso ele ainda exista no Principal.dfm
  if FindComponent('btnJogar') <> nil then
  FindComponent('btnJogar').Free;

  btnJogar := TBotaoSteam.Create(Self);
  btnJogar.Parent := pnlPalco;
  btnJogar.Caption := 'JOGAR';
  btnJogar.OnClick := btnJogarClick;

  {JOGOS BLOQUEADOS - 05/08}
  lvJogos.OwnerDraw := True;
  lvJogos.OnDrawItem := lvJogosDrawItem;

  {JOGO INSTALADO - 16/19}
  cbOpcao.OnChange := cbOpcaoChange;

  {DESLOGAR - 03/04}
  // "Registro" vira submenu: "Registro..." (comportamento antigo) e "Deslogar"
  mnuRegistro.OnClick := nil;
  mnuRegistro.Clear;
  ItemMenu := TMenuItem.Create(Self);
  ItemMenu.Caption := 'Usuário Registrado';
  ItemMenu.OnClick := mnuRegistroClick;
  mnuRegistro.Add(ItemMenu);
  ItemMenu := TMenuItem.Create(Self);
  ItemMenu.Caption := 'Deslogar';
  ItemMenu.OnClick := mnuDeslogarClick;
  mnuRegistro.Add(ItemMenu);

  AjustarIcones;

  FCatalogo := TCatalogo.Create;
  RegistrarJogos(FCatalogo);
  {LISTA INSTALADOS - 06/07}
  VerificarInstalados;
  CarregarPacotes;   // versões dos jogos (JSON de instalação), em segundo plano

  StatusBar1.Panels[1].Text := '© ' + IntToStr(CurrentYear) + ', JMBA Softwares. Todos os direitos reservados.';

  {STATUS REDE - 08/09}
  PosicionarStatusRede;                 // recalcula as larguras com o texto final

  PreencherLista('');
  if lvJogos.Items.Count > 0 then
    lvJogos.Items[0].Selected := True;

  {ESC DUPLO - 07/09}
  FTimerEsc := TTimer.Create(Self);
  FTimerEsc.Interval := 30;
  FTimerEsc.OnTimer := TimerEscTimer;
  {BOTÃO PARAR}
  FTimerJogo := TTimer.Create(Self);
  FTimerJogo.Enabled := False;
  FTimerJogo.Interval := 500;
  FTimerJogo.OnTimer := TimerJogoTimer;
end;

procedure TfrmPrincipal.FormDestroy(Sender: TObject);
begin
  GEncerrando := True;
  if FInstalador <> nil then
    FInstalador.Cancelar;
  if FCatalogo <> nil then
    FCatalogo.LimparTemporarios(PastaJogos);
  FCatalogo.Free;
  {LISTA INSTALADOS - 07/07}
  FInstalados.Free;
  {LOGIN - 05/05}
  FAcesso.Free;
    {DESCONECTAR REDE}
    if FRaizRede <> '' then
    WNetCancelConnection2(PChar(FRaizRede), 0, False);
end;

procedure TfrmPrincipal.FormShow(Sender: TObject);
begin

  if FAvisouImagens then
   Exit;
  FAvisouImagens := True;

  {STATUS REDE - 09/09}
  AtualizarStatusRede(FRaizRede <> '');
  PosicionarStatusRede;

  if dmImagens.Colecao.Images.Count = 0 then
    MessageBox(Handle,
      'Nenhuma imagem foi encontrada.'#13#10#13#10 +
      'Coloque as imagens na pasta "BIN\LOGO" (dentro da pasta dos jogos) ' + {PASTA LOGO - 02/02}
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
    {LISTA ALFABÉTICA - 01/01}
    lvJogos.AlphaSort;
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

    if AJogo.Id = 'aitd' then
    Cor := clWhite;

  lblDica.Font.Color := Cor;
  lblOpcao.Font.Color := Cor;
  lblDica.Caption := AJogo.Dica;
  lblDica.Visible := AJogo.Dica <> '';

  {TÍTULO DO JOGO - 03/04}
  Caption := FTituloBase + ' - ' + AJogo.Nome;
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

  {BOTÃO STEAM - 06/11}
  btnJogar.Caption := 'JOGAR';
  {JOGOS BLOQUEADOS - 06/08}
  btnJogar.Enabled := (ATitulo <> nil) and (ATitulo.Motor <> nil) and not FOcupado and
    JogoLiberado(FJogo);

  CarregarOpcoesDoTitulo('');
  {JOGO INSTALADO - 17/19}
  AtualizarBotaoJogar;   // depois do combo carregado: a opção escolhida entra na checagem
  Reposicionar;
  pbPalco.Invalidate;
end;

procedure TfrmPrincipal.AlternarTitulo;
begin
  if FOcupado or FJogoAtivo or (FTitulo = nil) or (FTitulo.Alternativo = nil) or (FSlot < 0) then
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
  Instalado: Boolean;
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

    // jogo não instalado (nenhuma das opções tem arquivos): não mostra o combo
    Instalado := False;
    for i := 0 to High(FEscolhas) do
      if FTitulo.Instalado(PastaJogos, FEscolhas[i].Valor) then
      begin
        Instalado := True;
        Break;
      end;
    if not Instalado then
    begin
      cbOpcao.Items.Clear;
      FEscolhas := nil;
    end;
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
  {BOTÃO STEAM - 07/11}
  BTN_W = 170;      // largo o bastante para 'INSTALANDO... 100%' sem espremer o texto
  BTN_H = 40;
  BASE = 24;
  {BOTÃO STEAM - 08/11}
  BTN_MARGEM = 32;  // distância do botão até a borda esquerda do palco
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

  {BOTÃO STEAM - 09/11}
  btnJogar.SetBounds(S(BTN_MARGEM), H - S(BASE) - S(BTN_H), S(BTN_W), S(BTN_H));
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
  if FOcupado or FJogoAtivo or (Button <> mbLeft) then
    Exit;
  i := CartaoEm(X, Y);
  if (i >= 0) and (i <> FSlot) then
  begin
    SelecionarSlot(i);
  end;
end;

procedure TfrmPrincipal.pbPalcoMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if (TotalDeCards > 1) and not FJogoAtivo and (CartaoEm(X, Y) >= 0) then
    pbPalco.Cursor := crHandPoint
  else
    pbPalco.Cursor := crDefault;
end;

procedure TfrmPrincipal.pbPalcoDblClick(Sender: TObject);
begin
  AlternarTitulo;
end;

{ ---------------------------------------------------------------- executar }

procedure TfrmPrincipal.CarregarPacotes;
begin
  TThread.CreateAnonymousThread(
    procedure
    var
      Lista: TArray<TPacoteInstalacao>;
    begin
      if not BaixarListaPacotes(Lista) then
        Exit;   // sem internet: nada de atualização por enquanto
      TThread.Queue(nil,
        procedure
        begin
          if GEncerrando then
            Exit;
          FPacotes := Lista;
          AtualizarBotaoJogar;   // pode virar ATUALIZAR
        end);
    end).Start;
end;

// o pacote (ZIP) está instalado e o JSON tem uma versão maior que a instalada
function TfrmPrincipal.PacoteDesatualizado(const IdPacote: string): Boolean;
var
  P: TPacoteInstalacao;
  Local: string;
begin
  Result := False;
  if IdPacote = '' then
    Exit;
  for P in FPacotes do
    if SameText(P.Id, IdPacote) then
    begin
      Local := VersaoInstalada(PastaJogos, IdPacote);
      if Local = '' then
        Local := '1.0';   // instalado à mão: conta como a versão inicial
      Result := CompararVersao(P.Versao, Local) > 0;
      Break;
    end;
end;

// Pastas (principais e extras) dos títulos do jogo, de todas as opções de idioma.
// Fora = False: só os títulos do pacote IdPacote; Fora = True: só os que NÃO são dele.
procedure TfrmPrincipal.ColetarPastas(AJogo: TJogo; const IdPacote: string;
  Principais, Extras: TStrings; Fora: Boolean);
var
  T: TTitulo;
  Op: TEscolha;
  Ctx: TContexto;
  Lista: TStringList;

  procedure Coletar(ATitulo: TTitulo; const Escolha: string);
  var
    Princ, Pasta: string;
  begin
    Ctx.Escolha := Escolha;
    Lista.Clear;
    Princ := '';
    ATitulo.Motor.PastasInstalacao(Ctx, Princ, Lista);
    if (Princ <> '') and (Principais.IndexOf(Princ) < 0) then
      Principais.Add(Princ);
    for Pasta in Lista do
      if Extras.IndexOf(Pasta) < 0 then
        Extras.Add(Pasta);
  end;

begin
  Ctx.PastaJogos := PastaJogos;
  Ctx.Janela := 0;
  Lista := TStringList.Create;
  try
    for T in AJogo.Titulos do
      if (T.Motor <> nil) and (SameText(T.IdPacote, IdPacote) <> Fora) then
      begin
        if Length(T.Opcoes) > 0 then
          for Op in T.Opcoes do
            Coletar(T, Op.Valor)
        else
          Coletar(T, '');
      end;
  finally
    Lista.Free;
  end;
end;

// Atualização: pastas do pacote que podem ser apagadas por inteiro. Fora ficam as pastas de
// 1º nível (INSTALL, ISO, DOS...) e qualquer pasta que outro pacote (ou outro jogo) também use.
function TfrmPrincipal.PastasParaApagar(const IdPacote: string; Principais,
  Extras: TStrings): TArray<string>;
var
  Outros, Candidatas: TStringList;
  J: TJogo;
  F, O: string;
  Seguro: Boolean;
begin
  SetLength(Result, 0);
  Outros := TStringList.Create;
  Candidatas := TStringList.Create;
  try
    for J in FCatalogo.Jogos do
      ColetarPastas(J, IdPacote, Outros, Outros, True);   // tudo que não é deste pacote

    Candidatas.AddStrings(Principais);
    for F in Extras do
      if Candidatas.IndexOf(F) < 0 then
        Candidatas.Add(F);

    for F in Candidatas do
    begin
      Seguro := Pos('\', F) > 0;
      for O in Outros do
        if SameText(F, O) or
           SameText(Copy(F, 1, Length(O) + 1), O + '\') or
           SameText(Copy(O, 1, Length(F) + 1), F + '\') then
        begin
          Seguro := False;
          Break;
        end;
      if Seguro then
      begin
        SetLength(Result, Length(Result) + 1);
        Result[High(Result)] := F;
      end;
    end;
  finally
    Outros.Free;
    Candidatas.Free;
  end;
end;

procedure TfrmPrincipal.IniciarInstalacao;
var
  Jogo: TJogo;
  Pacote: string;
  ListaPrinc, ListaExtras: TStringList;
  Principais, Extras, Apagar: TArray<string>;
  Atualizando: Boolean;
  i: Integer;
begin
  if (FTitulo = nil) or (FTitulo.Motor = nil) then
    Exit;
  Jogo := FJogo;
  Pacote := FTitulo.IdPacote;   // o ZIP é do título (ex.: aitd2 inclui o Jack) ou do jogo todo

  // jogo já instalado com versão nova no JSON = atualização (apaga as pastas antes)
  Atualizando := FTitulo.Instalado(PastaJogos, EscolhaAtual) and PacoteDesatualizado(Pacote);
  SetLength(Apagar, 0);

  // os motores dos títulos do pacote dizem onde cada parte é instalada
  ListaPrinc := TStringList.Create;
  ListaExtras := TStringList.Create;
  try
    ColetarPastas(Jogo, Pacote, ListaPrinc, ListaExtras, False);
    SetLength(Principais, ListaPrinc.Count);
    for i := 0 to ListaPrinc.Count - 1 do
      Principais[i] := ListaPrinc[i];
    SetLength(Extras, ListaExtras.Count);
    for i := 0 to ListaExtras.Count - 1 do
      Extras[i] := ListaExtras[i];
    if Atualizando then
      Apagar := PastasParaApagar(Pacote, ListaPrinc, ListaExtras);
  finally
    ListaPrinc.Free;
    ListaExtras.Free;
  end;

  if Length(Principais) = 0 then
  begin
    Application.MessageBox('Não foi possível identificar a pasta de instalação deste jogo.',
      PChar(Application.Title), MB_ICONWARNING or MB_OK);
    Exit;
  end;

  if Atualizando then
    if Application.MessageBox('Atualizar vai APAGAR a pasta completa deste jogo (inclusive ISOs e ' +
         'jogos salvos que estejam dentro dela) e instalar a versão nova. Deseja continuar?',
         PChar(Application.Title), MB_ICONQUESTION or MB_YESNO or MB_DEFBUTTON2) <> IDYES then
      Exit;

  FInstalando := True;
  DefinirOcupado(True);
  btnJogar.Progresso := 0;
  btnJogar.Caption := 'BAIXANDO... 0%';

  FInstalador := TInstalador.Create(Pacote, PastaJogos,
    ExtractFilePath(ParamStr(0)) + 'TEMP\', Principais, Extras, Apagar,
    procedure(Fase: TFaseInstalacao; Pct: Integer)
    begin
      if not GEncerrando then
        ProgressoInstalacao(Fase, Pct);
    end,
    procedure(Sucesso: Boolean; const Msg: string)
    begin
      if not GEncerrando then
        TerminoInstalacao(Sucesso, Msg);
    end);
  FInstalador.Start;
end;

procedure TfrmPrincipal.ProgressoInstalacao(Fase: TFaseInstalacao; Pct: Integer);
begin
  btnJogar.Progresso := Pct;
  if Fase = fiBaixando then
    btnJogar.Caption := Format('BAIXANDO... %d%%', [Pct])
  else
    btnJogar.Caption := Format('INSTALANDO... %d%%', [Pct]);
end;

procedure TfrmPrincipal.TerminoInstalacao(Sucesso: Boolean; const Msg: string);
begin
  FInstalador := nil;
  FInstalando := False;
  btnJogar.Progresso := -1;
  VerificarInstalados;
  CarregarOpcoesDoTitulo('');   // agora instalado: o combo pode aparecer
  Reposicionar;
  DefinirOcupado(False);   // reabilita a tela e refaz o botão (JOGAR ou INSTALAR)
  lvJogos.Invalidate;

  if (not Sucesso) and (Msg <> '') then
    Application.MessageBox(PChar(Msg), PChar(Application.Title), MB_ICONERROR or MB_OK)
  else if Sucesso and (btnJogar.Tipo = tbInstalar) then
    Application.MessageBox('A instalação terminou, mas o jogo não foi encontrado na pasta esperada. ' +
      'Confira o conteúdo do ZIP: cada título numa pasta com o nome final da pasta dele ' +
      '(ex.: INDARK2) e, nos jogos com ISO, a pasta da imagem (ex.: ALONE1).',
      PChar(Application.Title), MB_ICONWARNING or MB_OK);
end;

procedure TfrmPrincipal.DefinirOcupado(Valor: Boolean);
begin
  FOcupado := Valor;
  lvJogos.Enabled := not (Valor or FJogoAtivo);   // jogo aberto: lista, busca e opção travadas
  edtBusca.Enabled := not (Valor or FJogoAtivo);
  cbOpcao.Enabled := not (Valor or FJogoAtivo);
  if Valor then
  begin
    {BOTÃO STEAM - 10/11}
    if not FInstalando then
    begin
      btnJogar.Caption := 'ABRINDO...';
      btnJogar.Enabled := False;
      Cursor := crHourGlass;
    end;
  end
  else
  begin
    Cursor := crDefault;
    {TÍTULO DO JOGO - 04/04}
    btnJogar.Caption := 'JOGAR';
    {JOGOS BLOQUEADOS - 07/08}
    btnJogar.Enabled := (FTitulo <> nil) and (FTitulo.Motor <> nil) and
      JogoLiberado(FJogo);
    {JOGO INSTALADO - 18/19}
    AtualizarBotaoJogar;
  end;
end;

procedure TfrmPrincipal.btnJogarClick(Sender: TObject);
var
  Titulo: TTitulo;
  Ctx: TContexto;
  Voz: string;
  Antes, Depois: Integer;
begin
  {BOTÃO PARAR}
  if btnJogar.Tipo = tbParar then
  begin
    PararJogo;
    Exit;
  end;
  Titulo := FTitulo;
  if (Titulo = nil) or (Titulo.Motor = nil) or FOcupado then
    Exit;
  {BOTÃO INSTALAR - 05/05}
  if btnJogar.Tipo = tbInstalar then
  begin
    if JogoLiberado(FJogo) then
      IniciarInstalacao;
    Exit;
  end;
  {JOGOS BLOQUEADOS - 08/08}
  if not JogoLiberado(FJogo) then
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
              {ESC DUPLO - 08/09}
              FProcessoEsc := Titulo.FecharComEsc;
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
              begin
                EntrarModoParar(Titulo.FecharComEsc);
                DefinirOcupado(False);
              end;
            end);
      end;
    end).Start;
end;

{ ---------------------------------------------------------------- ESC duplo }

{ESC DUPLO - 09/09}
const
  INTERVALO_ESC_DUPLO = 500; // ms máximos entre os dois toques

procedure TfrmPrincipal.TimerEscTimer(Sender: TObject);
var
  Pressionada: Boolean;
  Agora: UInt64;
begin
  if FProcessoEsc = '' then
    Exit;

  Pressionada := (GetAsyncKeyState(VK_ESCAPE) and $8000) <> 0;
  if Pressionada and not FEscPressionada then   // só conta a descida da tecla
  begin
    Agora := GetTickCount64;
    if (FEscUltimo <> 0) and (Agora - FEscUltimo <= INTERVALO_ESC_DUPLO) then
    begin
      FEscUltimo := 0;
      FecharJogoAtual;
    end
    else
      FEscUltimo := Agora;
  end;
  FEscPressionada := Pressionada;
end;

{BOTÃO PARAR}
{ Processos do jogo em execução: (1) filhos diretos deste launcher (DOSBox, ScummVM, .exe...),
  qualquer que seja o motor; (2) o processo NomeExtra (Titulo.FecharComEsc), se informado. }
function TfrmPrincipal.ListarProcessosJogo(const NomeExtra: string): TArray<DWORD>;
var
  Snap: THandle;
  PE: TProcessEntry32;
  Meu: DWORD;
  Alvo: string;
  Lista: TList<DWORD>;
begin
  Meu := GetCurrentProcessId;
  Alvo := NomeExtra;
  if (Alvo <> '') and (ExtractFileExt(Alvo) = '') then
    Alvo := Alvo + '.exe';
  Lista := TList<DWORD>.Create;
  try
    Snap := CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
    if Snap <> INVALID_HANDLE_VALUE then
    try
      PE.dwSize := SizeOf(PE);
      if Process32First(Snap, PE) then
        repeat
          if PE.th32ProcessID = Meu then
            Continue;
          if SameText(PE.szExeFile, 'taskkill.exe') or SameText(PE.szExeFile, 'conhost.exe') then
            Continue;
          if (PE.th32ParentProcessID = Meu) or
             ((Alvo <> '') and SameText(PE.szExeFile, Alvo)) then
            Lista.Add(PE.th32ProcessID);
        until not Process32Next(Snap, PE);
    finally
      CloseHandle(Snap);
    end;
    Result := Lista.ToArray;
  finally
    Lista.Free;
  end;
end;

procedure TfrmPrincipal.EntrarModoParar(const Processo: string);
begin
  FProcessoJogo := Processo;
  if Length(ListarProcessosJogo(Processo)) = 0 then   // nada rodando: continua como JOGAR
    Exit;
  FJogoAtivo := True;
  FTimerJogo.Enabled := True;
end;

procedure TfrmPrincipal.SairModoParar;
begin
  FTimerJogo.Enabled := False;
  FJogoAtivo := False;
  FProcessoJogo := '';
  FProcessoEsc := '';
  FEscUltimo := 0;
  lvJogos.Enabled := not FOcupado;   // destrava lista, busca e opção
  edtBusca.Enabled := not FOcupado;
  cbOpcao.Enabled := not FOcupado;
  AtualizarBotaoJogar;   // volta para JOGAR
end;

procedure TfrmPrincipal.TimerJogoTimer(Sender: TObject);
begin
  if not FJogoAtivo then
  begin
    FTimerJogo.Enabled := False;
    Exit;
  end;
  if Length(ListarProcessosJogo(FProcessoJogo)) = 0 then
    SairModoParar;   // jogo fechado (pelo PARAR, pelo ESC duplo ou normalmente)
end;

procedure TfrmPrincipal.PararJogo;
var
  Pids: TArray<DWORD>;
  Args: string;
  Pid: DWORD;
begin
  Pids := ListarProcessosJogo(FProcessoJogo);
  if Length(Pids) = 0 then
    Exit;
  Args := '/F /T';
  for Pid in Pids do
    Args := Args + ' /PID ' + IntToStr(Pid);
  ShellExecute(0, 'open', 'taskkill', PChar(Args), nil, SW_HIDE);
  // o TimerJogo percebe que o processo sumiu e devolve o botão para JOGAR
end;

procedure TfrmPrincipal.FecharJogoAtual;
var
  Processo: string;
begin
  Processo := FProcessoEsc;
  FProcessoEsc := '';
  if Processo <> '' then
    ShellExecute(0, 'open', 'taskkill', PChar('/F /T /IM "' + Processo + '"'),
      nil, SW_HIDE);
end;

{ ---------------------------------------------------------------- menus }

procedure TfrmPrincipal.MontarMenuExtras;
var
  i: Integer;
  Item: TMenuItem;
begin
  mnuExtras.Clear;

  if FJogo.TelaImagem <> '' then
  begin
    Item := TMenuItem.Create(Self);
    Item.Caption := 'Cartões de referência...';
    Item.Tag := -1;                      // -1 = abre a tela de cartões
    Item.OnClick := ExtraClick;
    mnuExtras.Add(Item);
  end;

  for i := 0 to FJogo.Extras.Count - 1 do
  begin
    Item := TMenuItem.Create(Self);
    Item.Caption := FJogo.Extras[i].Texto;
    Item.Tag := i;
    Item.OnClick := ExtraClick;
    mnuExtras.Add(Item);
  end;
  mnuExtras.Visible := mnuExtras.Count > 0;
  {MENU EXTRAS - 02/04}
  AtualizarMenuExtras;
end;

{MENU EXTRAS - 03/04}
{ O menu Extras só fica habilitado se o usuário tem acesso ao jogo e ele está instalado. }
procedure TfrmPrincipal.AtualizarMenuExtras;
begin
  mnuExtras.Enabled := (FJogo <> nil) and JogoLiberado(FJogo) and JogoInstalado(FJogo);
end;

procedure TfrmPrincipal.ExtraClick(Sender: TObject);
var
  Alvo: string;
begin
  if TMenuItem(Sender).Tag = -1 then
  begin
    TfrmCartoes.Mostrar(Self, FJogo);
    Exit;
  end;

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

{DESLOGAR - 04/04}
procedure TfrmPrincipal.mnuDeslogarClick(Sender: TObject);
begin
  if FOcupado or FJogoAtivo then
    Exit;
  if MessageBox(Handle, 'Deslogar e entrar com outro usuário?',
    PChar(Application.Title), MB_ICONQUESTION or MB_YESNO) <> IDYES then
    Exit;

  FAcesso.Deslogar;                       // apaga o login.ini
  if not TfrmLogin.Pedir(FAcesso) then
  begin
    Close;                                // cancelou: sem login não há acesso aos jogos
    Exit;
  end;

  // novo usuário: atualiza a lista e o botão JOGAR
  PreencherLista(Trim(edtBusca.Text));
  lvJogos.Invalidate;
  btnJogar.Enabled := (FTitulo <> nil) and (FTitulo.Motor <> nil) and
    not FOcupado and JogoLiberado(FJogo);
  {JOGO INSTALADO - 19/19}
  AtualizarBotaoJogar;
end;

procedure TfrmPrincipal.mnuSobreClick(Sender: TObject);
begin
  AbrirComPadrao(Handle, URL_SITE);
end;

{BOTÃO STEAM - 11/11}
{ o Principal.dfm ainda contém o TButton antigo; como nenhum campo do form usa
  mais esse tipo, o linker o descarta e o carregamento do form falha. }
initialization
  System.Classes.RegisterClass(TButton);

end.

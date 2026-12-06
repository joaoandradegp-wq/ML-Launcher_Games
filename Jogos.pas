unit Jogos;

{ Modelo de dados do ML Launcher: o que é um jogo, um título e um motor de execução.
  Esta unit NÃO tem interface gráfica nem sabe de DOSBox/ScummVM — isso fica em Motores.pas.
  Para cadastrar jogos, veja Catalogo.pas. }

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections, System.UITypes,
  Winapi.Windows, Vcl.Graphics, Funcoes, System.Types;

type
  { Item de uma lista de opções mostrada ao usuário antes de jogar
    (idioma do áudio, savegame a carregar...). }
  TEscolha = record
    Texto: string;   // o que aparece no combo
    Valor: string;   // o que o motor recebe em TContexto.Escolha
    class function Criar(const ATexto, AValor: string): TEscolha; static;
  end;

  { Tudo que um motor precisa saber na hora de executar. }
  TContexto = record
    PastaJogos: string;   // raiz dos jogos, com '\' no final
    Escolha: string;      // valor da opção selecionada (vazio se não houver)
    Janela: HWND;         // janela dona (para ShellExecute)
  end;

  { Estratégia de execução (ScummVM, DOSBox, .exe direto...). Implementações em Motores.pas. }
  TMotor = class
  public
    procedure Executar(const Ctx: TContexto); virtual; abstract;
    { Chamado ao fechar o launcher, para apagar arquivos temporários gerados. }
    procedure Limpar(const APastaJogos: string); virtual;
    {JOGO INSTALADO - 01/19}
    { Os arquivos do jogo estão na pasta? Se não, o botão JOGAR fica desabilitado. }
    function Disponivel(const Ctx: TContexto): Boolean; virtual;
    {INSTALAÇÃO - 01/02}
    { Onde o jogo é instalado (relativo à PastaJogos, sem '\' no final).
      Principal = pasta que recebe os arquivos soltos do ZIP.
      Extras    = outras pastas (ISO etc.) que o ZIP traz como subpasta de mesmo nome.
      Principal vazio = o motor não sabe onde instalar. }
    procedure PastasInstalacao(const Ctx: TContexto; out Principal: string;
      Extras: TStrings); virtual;
  end;

  TJogo = class;

  { Um "título" é algo que o botão JOGAR inicia: ex. Monkey Island 1 e Monkey Island 2
    são dois títulos do mesmo jogo/pacote. }
  TTitulo = class
  private
    FMotor: TMotor;
  public
    Jogo: TJogo;
    Id: string;
    Legenda: string;              // texto do botão JOGAR quando este título está selecionado
    Capa: string;                 // nome da imagem no ImageCollection exibida como "card" (opcional)
    CapaEscala: Double;           // 1.0 = tamanho original; 1.5 = 150%...
    Fundo: string;                // imagem de fundo que substitui a do jogo ao selecionar (opcional)
    Voz: string;                  // .wav tocado antes de iniciar (relativo à PastaJogos); vazio = usa o do jogo
    VozFn: TFunc<string, string>; // alternativa dinâmica à Voz (recebe PastaJogos, devolve o caminho)
    EsperaAntes: Integer;         // ms entre o fim da voz e a execução
    EsperaDepois: Integer;        // ms até o botão voltar a ficar habilitado
    Oculto: Boolean;              // True = não vira card; só aparece como alternativo de outro título
    Alternativo: TTitulo;         // título que entra no lugar ao dar duplo clique
    Pacote: string;               // id do ZIP de instalação deste título; vazio = o ZIP é do jogo (Jogo.Id)
    OpcaoRotulo: string;          // texto ao lado do combo de opções (ex.: 'Idioma do áudio:')
    Opcoes: TArray<TEscolha>;     // opções fixas
    CarregarOpcoes: TFunc<string, TArray<TEscolha>>; // opções dinâmicas (recebe PastaJogos)
    {ESC DUPLO - 01/09}
    FecharComEsc: string;         // nome do processo a encerrar com ESC 2x rápido (vazio = desligado)
    constructor Create(AJogo: TJogo; const AId, ALegenda: string);
    destructor Destroy; override;
    function ArquivoVoz(const APastaJogos: string): string;
    function IdPacote: string;   // id do ZIP/versão: Pacote, ou o id do jogo se não houver
    function ObterOpcoes(const APastaJogos: string): TArray<TEscolha>;
    function TemOpcoes: Boolean;
    {JOGO INSTALADO - 02/19}
    function Instalado(const APastaJogos, AEscolha: string): Boolean;
    property Motor: TMotor read FMotor write FMotor; // o título é dono do motor
  end;

  TExtra = record
    Texto: string;     // item de menu
    Alvo: string;      // arquivo/pasta relativo à PastaJogos
  end;

  THotspot = record
    Area: TRect;      // em pixels da imagem original
    Alvo: string;     // arquivo a abrir (relativo à PastaJogos)
    Som: string;      // .wav tocado ao abrir (relativo), opcional
  end;

  TJogo = class
  public
    Id: string;
    Nome: string;
    Icone: string;
    Fundo: string;
    ModoFundo: TModoImagem;
    CorFundo: TColor;
    Voz: string;
    Dica: string;
    Titulos: TObjectList<TTitulo>;
    Extras: TList<TExtra>;
    TelaImagem: string;           // <- campos novos aqui, junto dos outros campos
    TelaSomErro: string;
    Hotspots: TList<THotspot>;
    constructor Create(const AId, ANome, AIcone: string);
    destructor Destroy; override;
    function NovoTitulo(const AId, ALegenda: string): TTitulo;
    procedure AdicionarExtra(const ATexto, AAlvo: string);
    procedure AdicionarHotspot(L, T, R, B: Integer; const AAlvo: string;
      const ASom: string = '');   // <- o método novo fica entre os métodos
    function TitulosVisiveis: TArray<TTitulo>;
  end;

  TCatalogo = class
  public
    Jogos: TObjectList<TJogo>;
    constructor Create;
    destructor Destroy; override;
    function Novo(const AId, ANome, AIcone: string): TJogo;
    procedure LimparTemporarios(const APastaJogos: string);
  end;

implementation

{ TEscolha }

class function TEscolha.Criar(const ATexto, AValor: string): TEscolha;
begin
  Result.Texto := ATexto;
  Result.Valor := AValor;
end;

{ TMotor }

procedure TMotor.Limpar(const APastaJogos: string);
begin
  // por padrão não há nada a limpar
end;

{JOGO INSTALADO - 03/19}
function TMotor.Disponivel(const Ctx: TContexto): Boolean;
begin
  Result := True;   // por padrão assume que o jogo está presente
end;

{INSTALAÇÃO - 02/02}
procedure TMotor.PastasInstalacao(const Ctx: TContexto; out Principal: string;
  Extras: TStrings);
begin
  Principal := '';   // por padrão o motor não sabe onde instalar
end;

{ TTitulo }

constructor TTitulo.Create(AJogo: TJogo; const AId, ALegenda: string);
begin
  inherited Create;
  Jogo := AJogo;
  Id := AId;
  Legenda := ALegenda;
  CapaEscala := 1.0;
  EsperaAntes := 4000;
  EsperaDepois := 4000;
end;

destructor TTitulo.Destroy;
begin
  FMotor.Free;
  inherited;
end;

function TTitulo.IdPacote: string;
begin
  if Pacote <> '' then
    Result := Pacote
  else if Jogo <> nil then
    Result := Jogo.Id
  else
    Result := Id;
end;

function TTitulo.ArquivoVoz(const APastaJogos: string): string;
begin
  if Assigned(VozFn) then
    Exit(VozFn(APastaJogos));
  if Voz <> '' then
    Result := APastaJogos + Voz
  else if (Jogo <> nil) and (Jogo.Voz <> '') then
    Result := APastaJogos + Jogo.Voz
  else
    Result := '';
end;

function TTitulo.ObterOpcoes(const APastaJogos: string): TArray<TEscolha>;
begin
  if Assigned(CarregarOpcoes) then
    Result := CarregarOpcoes(APastaJogos)
  else
    Result := Opcoes;
end;

function TTitulo.TemOpcoes: Boolean;
begin
  Result := Assigned(CarregarOpcoes) or (Length(Opcoes) > 0);
end;

{JOGO INSTALADO - 04/19}
{ True se o motor existe e os arquivos do jogo estão na PastaJogos. }
function TTitulo.Instalado(const APastaJogos, AEscolha: string): Boolean;
var
  Ctx: TContexto;
begin
  Result := False;
  if FMotor = nil then
    Exit;
  Ctx.PastaJogos := APastaJogos;
  Ctx.Escolha := AEscolha;
  Ctx.Janela := 0;
  Result := FMotor.Disponivel(Ctx);
end;

{ TJogo }

constructor TJogo.Create(const AId, ANome, AIcone: string);
begin
  inherited Create;
  Id := AId;
  Nome := ANome;
  Icone := AIcone;
  ModoFundo := miAjustar;
  CorFundo := clBtnFace;
  Titulos := TObjectList<TTitulo>.Create(True);
  Extras := TList<TExtra>.Create;
  Hotspots := TList<THotspot>.Create;
end;

destructor TJogo.Destroy;
begin
  Hotspots.Free;
  Extras.Free;
  Titulos.Free;
  inherited;
end;

function TJogo.NovoTitulo(const AId, ALegenda: string): TTitulo;
begin
  Result := TTitulo.Create(Self, AId, ALegenda);
  Titulos.Add(Result);
end;

procedure TJogo.AdicionarExtra(const ATexto, AAlvo: string);
var
  E: TExtra;
begin
  E.Texto := ATexto;
  E.Alvo := AAlvo;
  Extras.Add(E);
end;

procedure TJogo.AdicionarHotspot(L, T, R, B: Integer; const AAlvo, ASom: string);
var
  H: THotspot;
begin
  H.Area := Rect(L, T, R, B);
  H.Alvo := AAlvo;
  H.Som := ASom;
  Hotspots.Add(H);
end;

function TJogo.TitulosVisiveis: TArray<TTitulo>;
var
  T: TTitulo;
  Lista: TList<TTitulo>;
begin
  Lista := TList<TTitulo>.Create;
  try
    for T in Titulos do
      if not T.Oculto then
        Lista.Add(T);
    Result := Lista.ToArray;
  finally
    Lista.Free;
  end;
end;

{ TCatalogo }

constructor TCatalogo.Create;
begin
  inherited Create;
  Jogos := TObjectList<TJogo>.Create(True);
end;

destructor TCatalogo.Destroy;
begin
  Jogos.Free;
  inherited;
end;

function TCatalogo.Novo(const AId, ANome, AIcone: string): TJogo;
begin
  Result := TJogo.Create(AId, ANome, AIcone);
  Jogos.Add(Result);
end;

procedure TCatalogo.LimparTemporarios(const APastaJogos: string);
var
  J: TJogo;
  T: TTitulo;
begin
  for J in Jogos do
    for T in J.Titulos do
      if T.Motor <> nil then
        T.Motor.Limpar(APastaJogos);
  System.SysUtils.DeleteFile(APastaJogos + 'stdout.txt');
  System.SysUtils.DeleteFile(APastaJogos + 'stderr.txt');
end;

end.

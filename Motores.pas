unit Motores;

{ Motores de execução: a "receita" de como iniciar cada tipo de jogo.
  Para um jogo novo normalmente basta escolher um destes motores no Catalogo.pas.
  Se surgir um tipo de jogo diferente, crie aqui uma nova classe derivada de TMotor
  e implemente o Executar. }

interface

uses
  System.SysUtils, System.Classes, System.StrUtils,
  Winapi.Windows,
  Jogos, Funcoes;

type
  {INI SCUMMVM - 01/05}
  { ScummVM: gera um .ini novo a partir do modelo geral (BIN\scumm.ini) e executa
    BIN\scummvm.exe -f -n -c"<ini gerado>" -p"<pasta>" <id-do-jogo>
      Ajuste     -> chave da seção [scummvm] (geral)
      AjusteJogo -> chave da seção do jogo ([<id>])
      PastaSave  -> pasta dos saves (padrão: a própria pasta do jogo) }
  TMotorScummVM = class(TMotor)
  private
    FPasta: string;     // relativa à PastaJogos, sem '\' no final (ex.: 'LUCAS\DIG')
    FJogoId: string;    // id do ScummVM (ex.: 'dig')
    FIniBase: string;   // modelo, relativo à PastaJogos (ex.: 'BIN\scumm.ini')
    FIniNome: string;   // ini gerado, relativo à PastaJogos
    FAjustes: TStringList;     // chave=valor da seção [scummvm]
    FAjustesJogo: TStringList; // chave=valor da seção do jogo
    FPastaSave: string;        // relativa à PastaJogos ('' = pasta do jogo)
    procedure GerarIni(const Ctx: TContexto);
  public
    constructor Create(const APasta, AJogoId: string;
      const AIniBase: string = 'BIN\scumm.ini');
    destructor Destroy; override;
    // Cada um devolve Self para permitir encadear: Create(...).Ajuste(...).AjusteJogo(...)
    function Ajuste(const Chave, Valor: string): TMotorScummVM;
    function AjusteJogo(const Chave, Valor: string): TMotorScummVM;
    function PastaSave(const APasta: string): TMotorScummVM;
    procedure Executar(const Ctx: TContexto); override;
    procedure Limpar(const APastaJogos: string); override;
    {JOGO INSTALADO - 05/19}
    function Disponivel(const Ctx: TContexto): Boolean; override;
    {INSTALAÇÃO - 03/07}
    procedure PastasInstalacao(const Ctx: TContexto; out Principal: string;
      Extras: TStrings); override;
  end;

  { Executa um .exe diretamente. }
  TMotorExe = class(TMotor)
  private
    FExe: string;           // relativo à PastaJogos
    FPastaTrabalho: string; // relativa à PastaJogos ('' = a própria PastaJogos)
    FParametros: string;
    FMostrar: Integer;
  public
    constructor Create(const AExe: string; const APastaTrabalho: string = '';
      const AParametros: string = ''; AMostrar: Integer = SW_SHOW);
    procedure Executar(const Ctx: TContexto); override;
    {JOGO INSTALADO - 06/19}
    function Disponivel(const Ctx: TContexto): Boolean; override;
    {INSTALAÇÃO - 04/07}
    procedure PastasInstalacao(const Ctx: TContexto; out Principal: string;
      Extras: TStrings); override;
  end;

  // DOSBox: gera um .conf novo a partir de um modelo, aplicando os "ajustes"
  // (chave=valor) e acrescentando as linhas do [autoexec].
  // Nas linhas do autoexec use:
  //   {APP}      -> PastaJogos (com '\' no final)
  //   {ESCOLHA}  -> valor da opção escolhida no combo (ex.: imagem de CD do idioma)
  TMotorDosBox = class(TMotor)
  private
    FConfBase: string;      // modelo, relativo à PastaJogos (ex.: 'BIN\dosbox-0.74.conf')
    FConfNome: string;      // conf gerado, relativo à PastaJogos
    FExe: string;           // executável do DOSBox, relativo à PastaJogos (ex.: 'BIN\DOSBox.exe')
    FAjustes: TStringList;  // chave=valor
    FAutoexec: TStringList;
    FArgumentos: string;
    FMostrar: Integer;
    FTeclas: string;        // sequência digitada no DOSBox depois de aberto
    FTeclasAtraso: Integer; // espera (ms) antes de digitar
    function Expandir(const Linha: string; const Ctx: TContexto): string;
    procedure GerarConf(const Ctx: TContexto);
  public
    // AExe: executável a abrir (padrão: o DOSBox 0.74 em BIN\DOSBox.exe).
    // Para o DOSBox-X use ex.: 'BIN\DOSBOXX\dosbox-x.exe'.
    constructor Create(const AConfBase, AConfNome: string;
      const AExe: string = 'BIN\DOSBox.exe');
    destructor Destroy; override;
    // Cada um devolve Self para permitir encadear: Create(...).Ajuste(...).Linha(...)
    function Ajuste(const Chave, Valor: string): TMotorDosBox;
    function Linha(const Texto: string): TMotorDosBox;
    function Linhas(const Textos: array of string): TMotorDosBox;
    // Argumentos extras da linha de comando (depois de -conf) e modo da janela.
    function Argumentos(const Valor: string; AMostrar: Integer): TMotorDosBox;
    // Digita teclas no DOSBox depois de AtrasoMs (ex.: Teclas(4000, '3'))
    function Teclas(AtrasoMs: Integer; const Sequencia: string): TMotorDosBox;
    procedure Executar(const Ctx: TContexto); override;
    procedure Limpar(const APastaJogos: string); override;
    {JOGO INSTALADO - 07/19}
    function Disponivel(const Ctx: TContexto): Boolean; override;
    {INSTALAÇÃO - 05/07}
    procedure PastasInstalacao(const Ctx: TContexto; out Principal: string;
      Extras: TStrings); override;
  end;

  { PIXRUN (Creature Crunch): PIXRUN.exe "<nome>" <pasta-dados> <drive> "<savegame>" 8 96 DEBUG }
  TMotorPixRun = class(TMotor)
  private
    FExe, FNome, FPastaDados: string;
  public
    constructor Create(const AExe, ANome, APastaDados: string);
    procedure Executar(const Ctx: TContexto); override;
    {JOGO INSTALADO - 08/19}
    function Disponivel(const Ctx: TContexto): Boolean; override;
    {INSTALAÇÃO - 06/07}
    procedure PastasInstalacao(const Ctx: TContexto; out Principal: string;
      Extras: TStrings); override;
  end;

implementation

{INI SCUMMVM - 02/05}
procedure DefinirChave(Lista: TStringList; const Chave, Valor: string);
var
  i: Integer;
begin
  for i := 0 to Lista.Count - 1 do
    if StartsText(Chave + '=', Lista[i]) then
    begin
      Lista[i] := Chave + '=' + Valor;
      Exit;
    end;
  Lista.Add(Chave + '=' + Valor);
end;

{JOGO INSTALADO - 09/19}
{ Extrai de uma linha "mount"/"imgmount" (já expandida) o caminho que começa na PastaJogos.
  Devolve '' se a linha não aponta para a PastaJogos. }
function CaminhoDaMontagem(const Linha, PastaJogos: string): string;
var
  P, Fim: Integer;
  Resto: string;
begin
  Result := '';
  P := Pos(PastaJogos, Linha);
  if P = 0 then
    Exit;
  Resto := Copy(Linha, P, MaxInt);
  if (P > 1) and (Linha[P - 1] = '"') then
    Fim := Pos('"', Resto)        // caminho entre aspas
  else
    Fim := Pos(' -', Resto);      // sem aspas: vai até a próxima opção (-t iso, -freesize...)
  if Fim = 0 then
    Fim := Length(Resto) + 1;
  Result := Trim(Copy(Resto, 1, Fim - 1));
end;

{ TMotorScummVM }

{INI SCUMMVM - 03/05}
constructor TMotorScummVM.Create(const APasta, AJogoId: string;
  const AIniBase: string);
begin
  inherited Create;
  FPasta := APasta;
  FJogoId := AJogoId;
  FIniBase := AIniBase;
  FIniNome := 'scumm_' + AJogoId + '.ini';
  FAjustes := TStringList.Create;
  FAjustesJogo := TStringList.Create;
end;

destructor TMotorScummVM.Destroy;
begin
  FAjustesJogo.Free;
  FAjustes.Free;
  inherited;
end;

function TMotorScummVM.Ajuste(const Chave, Valor: string): TMotorScummVM;
begin
  FAjustes.Add(Chave + '=' + Valor);
  Result := Self;
end;

function TMotorScummVM.AjusteJogo(const Chave, Valor: string): TMotorScummVM;
begin
  FAjustesJogo.Add(Chave + '=' + Valor);
  Result := Self;
end;

function TMotorScummVM.PastaSave(const APasta: string): TMotorScummVM;
begin
  FPastaSave := APasta;
  Result := Self;
end;

{INI SCUMMVM - 04/05}
procedure TMotorScummVM.GerarIni(const Ctx: TContexto);
var
  Base, Ini, Jogo: TStringList;
  Enc: TUTF8Encoding;
  i: Integer;
  Linha, PastaJogo, PastaSalvar: string;
  Dentro: Boolean;
begin
  if not FileExists(Ctx.PastaJogos + FIniBase) then
    raise Exception.CreateFmt('Arquivo de configuração base do ScummVM não encontrado:'#13#10'%s',
      [Ctx.PastaJogos + FIniBase]);

  PastaJogo := Ctx.PastaJogos + FPasta;
  if FPastaSave = '' then
    PastaSalvar := PastaJogo
  else
    PastaSalvar := Ctx.PastaJogos + FPastaSave;

  Base := TStringList.Create;
  Ini := TStringList.Create;
  Jogo := TStringList.Create;
  try
    Base.LoadFromFile(Ctx.PastaJogos + FIniBase);

    // 1) copia só a seção [scummvm] do modelo
    Ini.Add('[scummvm]');
    Dentro := False;
    for i := 0 to Base.Count - 1 do
    begin
      Linha := Trim(Base[i]);
      if StartsStr('[', Linha) then
        Dentro := SameText(Linha, '[scummvm]')
      else if Dentro and (Linha <> '') then
        Ini.Add(Linha);
    end;

    // 2) ajustes gerais
    for i := 0 to FAjustes.Count - 1 do
      DefinirChave(Ini, FAjustes.Names[i], FAjustes.ValueFromIndex[i]);

    // 3) seção do jogo (lista separada para não sobrescrever chaves da geral)
    Jogo.Add('gameid=' + FJogoId);
    Jogo.Add('path=' + PastaJogo);
    Jogo.Add('savepath=' + PastaSalvar);
    for i := 0 to FAjustesJogo.Count - 1 do
      DefinirChave(Jogo, FAjustesJogo.Names[i], FAjustesJogo.ValueFromIndex[i]);

    Ini.Add('');
    Ini.Add('[' + FJogoId + ']');
    Ini.AddStrings(Jogo);

    // UTF-8 sem BOM (o BOM quebraria a primeira linha do .ini)
    Enc := TUTF8Encoding.Create(False);
    try
      Ini.SaveToFile(Ctx.PastaJogos + FIniNome, Enc);
    finally
      Enc.Free;
    end;
  finally
    Jogo.Free;
    Ini.Free;
    Base.Free;
  end;
end;

{INI SCUMMVM - 05/05}
procedure TMotorScummVM.Executar(const Ctx: TContexto);
var
  Pasta: string;
begin
  GerarIni(Ctx);
  Pasta := Ctx.PastaJogos + FPasta;
  IniciarProcesso(Ctx.Janela,
    '"' + Ctx.PastaJogos + 'BIN\scummvm.exe"',
    '-f -n -c"' + Ctx.PastaJogos + FIniNome + '" -p"' + Pasta + '" ' + FJogoId,
    Ctx.PastaJogos, SW_HIDE);
end;

procedure TMotorScummVM.Limpar(const APastaJogos: string);
begin
  System.SysUtils.DeleteFile(APastaJogos + FIniNome);
end;

{INSTALAÇÃO - 07/07}
procedure TMotorScummVM.PastasInstalacao(const Ctx: TContexto; out Principal: string;
  Extras: TStrings);
begin
  Principal := ExcludeTrailingPathDelimiter(FPasta);
end;

{JOGO INSTALADO - 10/19}
function TMotorScummVM.Disponivel(const Ctx: TContexto): Boolean;
begin
  Result := DirectoryExists(Ctx.PastaJogos + FPasta);
end;

{ TMotorExe }

constructor TMotorExe.Create(const AExe, APastaTrabalho, AParametros: string;
  AMostrar: Integer);
begin
  inherited Create;
  FExe := AExe;
  FPastaTrabalho := APastaTrabalho;
  FParametros := AParametros;
  FMostrar := AMostrar;
end;

procedure TMotorExe.Executar(const Ctx: TContexto);
var
  Trabalho: string;
begin
  if FPastaTrabalho <> '' then
    Trabalho := Ctx.PastaJogos + FPastaTrabalho
  else
    Trabalho := Ctx.PastaJogos;
  IniciarProcesso(Ctx.Janela, '"' + Ctx.PastaJogos + FExe + '"', FParametros,
    Trabalho, FMostrar);
end;

procedure TMotorExe.PastasInstalacao(const Ctx: TContexto; out Principal: string;
  Extras: TStrings);
begin
  // a pasta do próprio .exe (ex.: 'POINT\MMD\Maniac.exe' -> 'POINT\MMD')
  Principal := ExcludeTrailingPathDelimiter(ExtractFilePath(FExe));
end;

{JOGO INSTALADO - 11/19}
function TMotorExe.Disponivel(const Ctx: TContexto): Boolean;
begin
  Result := FileExists(Ctx.PastaJogos + FExe);
end;

{ TMotorDosBox }

constructor TMotorDosBox.Create(const AConfBase, AConfNome, AExe: string);
begin
  inherited Create;
  FConfBase := AConfBase;
  FConfNome := AConfNome;
  FExe := AExe;
  FAjustes := TStringList.Create;
  FAutoexec := TStringList.Create;
  FArgumentos := ' -noconsole -c "exit"';
  FMostrar := SW_HIDE;
end;

destructor TMotorDosBox.Destroy;
begin
  FAutoexec.Free;
  FAjustes.Free;
  inherited;
end;

function TMotorDosBox.Ajuste(const Chave, Valor: string): TMotorDosBox;
begin
  FAjustes.Add(Chave + '=' + Valor);
  Result := Self;
end;

function TMotorDosBox.Linha(const Texto: string): TMotorDosBox;
begin
  FAutoexec.Add(Texto);
  Result := Self;
end;

function TMotorDosBox.Linhas(const Textos: array of string): TMotorDosBox;
var
  S: string;
begin
  for S in Textos do
    FAutoexec.Add(S);
  Result := Self;
end;

function TMotorDosBox.Argumentos(const Valor: string; AMostrar: Integer): TMotorDosBox;
begin
  FArgumentos := Valor;
  FMostrar := AMostrar;
  Result := Self;
end;

function TMotorDosBox.Teclas(AtrasoMs: Integer; const Sequencia: string): TMotorDosBox;
begin
  FTeclasAtraso := AtrasoMs;
  FTeclas := Sequencia;
  Result := Self;
end;

function TMotorDosBox.Expandir(const Linha: string; const Ctx: TContexto): string;
var
  P: Integer;
  Parte1, Parte2: string;
begin
  {ESCOLHA DUPLA - 01/03}
  P := Pos('|', Ctx.Escolha);
  if P > 0 then
  begin
    Parte1 := Copy(Ctx.Escolha, 1, P - 1);
    Parte2 := Copy(Ctx.Escolha, P + 1, MaxInt);
  end
  else
  begin
    Parte1 := Ctx.Escolha;
    Parte2 := '';
  end;

  Result := StringReplace(Linha, '{APP}', Ctx.PastaJogos, [rfReplaceAll]);
  Result := StringReplace(Result, '{ESCOLHA1}', Parte1, [rfReplaceAll]);
  Result := StringReplace(Result, '{ESCOLHA2}', Parte2, [rfReplaceAll]);
  Result := StringReplace(Result, '{ESCOLHA}', Ctx.Escolha, [rfReplaceAll]);
end;

procedure TMotorDosBox.GerarConf(const Ctx: TContexto);
var
  Conf: TStringList;
  i, j, P: Integer;
  Chave: string;
  TemAutoexec: Boolean;
begin
  if not FileExists(Ctx.PastaJogos + FConfBase) then
    raise Exception.CreateFmt('Arquivo de configuração base do DOSBox não encontrado:'#13#10'%s',
      [Ctx.PastaJogos + FConfBase]);

  Conf := TStringList.Create;
  try
    Conf.LoadFromFile(Ctx.PastaJogos + FConfBase);

    // 1) troca o valor das chaves listadas em Ajuste(...)
    //    (aceita espaços em volta do '=', como no dosbox-x.conf: "fullscreen        = false")
    for i := 0 to Conf.Count - 1 do
      for j := 0 to FAjustes.Count - 1 do
      begin
        Chave := FAjustes.Names[j];
        P := Pos('=', Conf[i]);
        if (P > 0) and (Conf[i][1] <> '#') and
           SameText(Trim(Copy(Conf[i], 1, P - 1)), Chave) then
        begin
          Conf[i] := Chave + '=' + FAjustes.ValueFromIndex[j];
          Break;
        end;
      end;

    // 2) acrescenta as linhas no final do [autoexec]
    TemAutoexec := False;
    for i := 0 to Conf.Count - 1 do
      if StartsText('[autoexec]', Conf[i]) then
      begin
        TemAutoexec := True;
        Break;
      end;
    if not TemAutoexec then
      Conf.Add('[autoexec]');
    for i := 0 to FAutoexec.Count - 1 do
      Conf.Add(Expandir(FAutoexec[i], Ctx));

    Conf.SaveToFile(Ctx.PastaJogos + FConfNome);
  finally
    Conf.Free;
  end;
end;

procedure TMotorDosBox.Executar(const Ctx: TContexto);
begin
  GerarConf(Ctx);
  IniciarProcesso(Ctx.Janela, Ctx.PastaJogos + FExe,
    '-conf ' + FConfNome + FArgumentos, Ctx.PastaJogos, FMostrar);
  if FTeclas <> '' then
    EnviarTeclasAoDOSBox(FTeclasAtraso, FTeclas);
end;

procedure TMotorDosBox.Limpar(const APastaJogos: string);
begin
  System.SysUtils.DeleteFile(APastaJogos + FConfNome);
end;

{ Lê o [autoexec] do jogo: "mount c" = pasta principal; as outras montagens (imgmount d ...
  ISO\ALONE1\ALONECD.cue, mount d ...) viram pastas extras (a pasta que contém a imagem). }
procedure TMotorDosBox.PastasInstalacao(const Ctx: TContexto; out Principal: string;
  Extras: TStrings);
var
  i: Integer;
  Linha, Caminho, Rel, Pasta: string;
  {HD EM IMAGEM - 01/03}
  EhDiscoC, EhHdImagem: Boolean;
begin
  Principal := '';
  for i := 0 to FAutoexec.Count - 1 do
  begin
    Linha := Trim(Expandir(FAutoexec[i], Ctx));
    if not (StartsText('mount ', Linha) or StartsText('imgmount ', Linha)) then
      Continue;
    Caminho := CaminhoDaMontagem(Linha, Ctx.PastaJogos);
    if Caminho = '' then
      Continue;
    Rel := ExcludeTrailingPathDelimiter(Copy(Caminho, Length(Ctx.PastaJogos) + 1, MaxInt));
    if Rel = '' then
      Continue;   // sem caminho útil (ex.: opção do combo ainda vazia)

    {HD EM IMAGEM - 02/03}
    // DOSBox-X: "imgmount 2 ...\SO.IMG -t hdd" (ou "imgmount c") é o disco C: do jogo;
    // a pasta que contém a imagem é a pasta principal de instalação.
    EhDiscoC := StartsText('mount c ', Linha);
    EhHdImagem := StartsText('imgmount 2 ', Linha) or StartsText('imgmount c ', Linha);

    {HD EM IMAGEM - 03/03}
    if EhDiscoC then
      Principal := Rel
    else if EhHdImagem then
    begin
      if ExtractFileExt(Rel) <> '' then
        Principal := ExcludeTrailingPathDelimiter(ExtractFilePath(Rel))
      else
        Principal := Rel;
    end
    else
    begin
      if ExtractFileExt(Rel) <> '' then   // arquivo de imagem: usa a pasta que o contém
        Pasta := ExcludeTrailingPathDelimiter(ExtractFilePath(Rel))
      else
        Pasta := Rel;
      if (Pasta <> '') and (Extras.IndexOf(Pasta) < 0) then
        Extras.Add(Pasta);
    end;
  end;

  // extra igual à pasta principal (ou dentro dela) já é coberto pelos arquivos soltos
  for i := Extras.Count - 1 downto 0 do
    if (Principal <> '') and (SameText(Extras[i], Principal) or
       StartsText(Principal + '\', Extras[i])) then
      Extras.Delete(i);
end;

{JOGO INSTALADO - 12/19}
{ Lê o próprio [autoexec] do jogo: toda pasta/imagem montada (mount, imgmount) precisa existir
  e o programa executado depois de "c:" (.exe, .com, .bat) precisa estar na unidade C. }
function TMotorDosBox.Disponivel(const Ctx: TContexto): Boolean;
var
  i, P: Integer;
  Linha, Caminho, Prog, PastaC: string;
  ViuCd: Boolean;
begin
  Result := True;
  PastaC := '';
  ViuCd := False;
  for i := 0 to FAutoexec.Count - 1 do
  begin
    Linha := Trim(Expandir(FAutoexec[i], Ctx));

    if StartsText('mount ', Linha) or StartsText('imgmount ', Linha) then
    begin
      Caminho := CaminhoDaMontagem(Linha, Ctx.PastaJogos);
      // sem caminho, ou igual à própria PastaJogos (opção do combo ainda vazia): não dá para checar
      if (Caminho = '') or
         SameText(IncludeTrailingPathDelimiter(Caminho), Ctx.PastaJogos) then
        Continue;
      if not (DirectoryExists(Caminho) or FileExists(Caminho)) then
        Exit(False);
      if StartsText('mount c ', Linha) then
        PastaC := IncludeTrailingPathDelimiter(Caminho);
    end
    else if StartsText('cd ', Linha) then
      ViuCd := True          // o programa pode estar numa subpasta: não confere o .exe
    else if (PastaC <> '') and not ViuCd then
    begin
      P := Pos(' ', Linha);
      if P > 0 then
        Prog := Copy(Linha, 1, P - 1)
      else
        Prog := Linha;
      if (EndsText('.exe', Prog) or EndsText('.com', Prog) or EndsText('.bat', Prog)) and
         (Pos('\', Prog) = 0) and (Pos(':', Prog) = 0) then
        if not FileExists(PastaC + Prog) then
          Exit(False);
    end;
  end;
end;

{ TMotorPixRun }

constructor TMotorPixRun.Create(const AExe, ANome, APastaDados: string);
begin
  inherited Create;
  FExe := AExe;
  FNome := ANome;
  FPastaDados := APastaDados;
end;

procedure TMotorPixRun.Executar(const Ctx: TContexto);
var
  Save, Params: string;
begin
  // mantém exatamente o formato de parâmetros do launcher original (savegame entre aspas)
  if Ctx.Escolha <> '' then
    Save := '"' + Ctx.Escolha + '"'
  else
    Save := ' ';

  Params := '"' + FNome + '" ' + Ctx.PastaJogos + FPastaDados + ' ' +
    ExtractFileDrive(Ctx.PastaJogos) + ' "' + Save + '" 8 96 DEBUG';

  IniciarProcesso(Ctx.Janela, Ctx.PastaJogos + FExe, Params, Ctx.PastaJogos, SW_SHOW);
end;

procedure TMotorPixRun.PastasInstalacao(const Ctx: TContexto; out Principal: string;
  Extras: TStrings);
begin
  Principal := ExcludeTrailingPathDelimiter(FPastaDados);
end;

{JOGO INSTALADO - 13/19}
function TMotorPixRun.Disponivel(const Ctx: TContexto): Boolean;
begin
  Result := FileExists(Ctx.PastaJogos + FExe);
end;

end.

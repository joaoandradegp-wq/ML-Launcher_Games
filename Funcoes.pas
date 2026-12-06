unit Funcoes;

{ Funções utilitárias compartilhadas pelo ML Launcher.
  Nada aqui conhece jogos específicos: só pastas, arquivos, som e desenho. }

interface

uses
  System.SysUtils, System.Classes, System.Types, System.IOUtils, System.Math,
  System.IniFiles, System.StrUtils,
  Winapi.Windows, Winapi.ShellAPI, Winapi.MMSystem,
  Vcl.Graphics;

type
  { Como a imagem é encaixada numa área:
    miEsticar     - preenche toda a área (pode distorcer)
    miAjustar     - cabe inteira, mantendo a proporção, centralizada
    miCentralizar - tamanho original, centralizada
    miLadrilhar   - repete a imagem lado a lado, em tamanho original }
  TModoImagem = (miEsticar, miAjustar, miCentralizar, miLadrilhar);

const
  VERSAO_APP = '1.0';
  URL_SITE   = 'http://phobosfreeware.blogspot.com';

var
  { Pasta raiz dos jogos (onde ficam BIN, LUCAS, ISO, WIN...). Sempre com '\' no final.
    Por padrão é a pasta do .exe; pode ser trocada no MLLauncher.ini ([Geral] PastaJogos=). }
  PastaJogos: string;

{ Pasta do executável, com '\' no final. }
function PastaDoExe: string;

{ Procura uma subpasta (ex.: 'Imagens') na pasta do exe e até 3 níveis acima.
  Útil porque durante o desenvolvimento o exe fica em Win32\Debug. Retorna '' se não achar. }
function LocalizarPasta(const Nome: string): string;

{ Lê o MLLauncher.ini (se existir) e define PastaJogos. Chamar uma vez ao iniciar. }
procedure InicializarPastas;

{PASTA GRAVÁVEL - 01/02}
{ Testa se é possível gravar na pasta (cria um arquivo temporário que se apaga sozinho).
  Retorna False se a pasta não existir ou estiver somente leitura. }
function PastaGravavel(const Pasta: string): Boolean;

function CalcularRetangulo(const Area: TRect; LarguraImg, AlturaImg: Integer;
  Modo: TModoImagem): TRect;
procedure DesenharImagem(ACanvas: TCanvas; const Area: TRect; Img: TGraphic;
  Modo: TModoImagem);

{ Arquivos de uma pasta (só nomes completos). Se a pasta não existir, retorna vazio. }
function ListarArquivos(const Pasta, Mascara: string): TStringDynArray;

{ Sorteia um .wav (procura nas subpastas) cujo nome começa com Prefixo e que tenha
  menos de TamanhoMax bytes. Retorna '' se não achar nenhum. }
function WavAleatorio(const Pasta, Prefixo: string; TamanhoMax: Int64): string;

{ Toca o .wav e só retorna quando terminar (chamar fora da thread principal). }
procedure TocarWavSincrono(const Arquivo: string);

{ Abre um arquivo/pasta/URL com o programa padrão do Windows. }
procedure AbrirComPadrao(Janela: HWND; const Alvo: string);

{ Inicia um programa. Levanta exceção com mensagem amigável se falhar. }
procedure IniciarProcesso(Janela: HWND; const Exe, Parametros, PastaTrabalho: string;
  Mostrar: Integer);

// Espera a janela do DOSBox ficar ativa, aguarda AtrasoMs e digita a sequência nela.
// Em Sequencia, letras minúsculas e números são digitados como estão; teclas especiais
// entre chaves: ENTER, ESC, SPACE, TAB, UP, DOWN, LEFT, RIGHT, F1..F12 e WAIT=500
// (pausa em ms). Exemplos: '3'   '3{ENTER}'   '{WAIT=1000}n{ENTER}'
// Roda em thread própria, sem travar a tela.
procedure EnviarTeclasAoDOSBox(AtrasoMs: Integer; const Sequencia: string);

implementation

{ ---------------------------------------------------------------- teclas no DOSBox }

function TituloJanelaAtiva: string;
var
  H: HWND;
  Buf: array[0..255] of Char;
begin
  H := GetForegroundWindow;
  if H = 0 then
    Exit('');
  GetWindowText(H, Buf, Length(Buf));
  Result := Buf;
end;

procedure PressionarTecla(VK: Word);
var
  Entrada: TInput;
begin
  ZeroMemory(@Entrada, SizeOf(Entrada));
  Entrada.Itype := INPUT_KEYBOARD;
  Entrada.ki.wVk := VK;
  Entrada.ki.wScan := MapVirtualKey(VK, 0);

  SendInput(1, Entrada, SizeOf(TInput));      // tecla para baixo
  Sleep(80);                                   // o jogo precisa "ver" a tecla pressionada
  Entrada.ki.dwFlags := KEYEVENTF_KEYUP;
  SendInput(1, Entrada, SizeOf(TInput));      // tecla para cima
end;

procedure EnviarSequencia(const Seq: string);
var
  i, Fim, N: Integer;
  Tok: string;
  VK: SmallInt;
begin
  i := 1;
  while i <= Length(Seq) do
  begin
    if Seq[i] = '{' then
    begin
      Fim := PosEx('}', Seq, i);
      if Fim = 0 then
        Break;
      Tok := UpperCase(Copy(Seq, i + 1, Fim - i - 1));
      i := Fim + 1;

      if StartsText('WAIT=', Tok) then
        Sleep(StrToIntDef(Copy(Tok, 6, 10), 500))
      else if Tok = 'ENTER' then PressionarTecla(VK_RETURN)
      else if Tok = 'ESC' then PressionarTecla(VK_ESCAPE)
      else if Tok = 'SPACE' then PressionarTecla(VK_SPACE)
      else if Tok = 'TAB' then PressionarTecla(VK_TAB)
      else if Tok = 'UP' then PressionarTecla(VK_UP)
      else if Tok = 'DOWN' then PressionarTecla(VK_DOWN)
      else if Tok = 'LEFT' then PressionarTecla(VK_LEFT)
      else if Tok = 'RIGHT' then PressionarTecla(VK_RIGHT)
      else if (Tok <> '') and (Tok[1] = 'F') then
      begin
        N := StrToIntDef(Copy(Tok, 2, 2), 0);
        if (N >= 1) and (N <= 12) then
          PressionarTecla(VK_F1 + N - 1);
      end;
    end
    else
    begin
      VK := VkKeyScan(LowerCase(Seq[i])[1]);
      if VK <> -1 then
        PressionarTecla(VK and $FF);
      Inc(i);
    end;
    Sleep(150);
  end;
end;

procedure EnviarTeclasAoDOSBox(AtrasoMs: Integer; const Sequencia: string);
begin
  TThread.CreateAnonymousThread(
    procedure
    var
      T0: Cardinal;
    begin
      // espera até 20 s a janela do DOSBox ficar em primeiro plano
      T0 := GetTickCount;
      while (GetTickCount - T0 < 20000) and
            (Pos('DOSBOX', UpperCase(TituloJanelaAtiva)) = 0) do
        Sleep(200);

      if Pos('DOSBOX', UpperCase(TituloJanelaAtiva)) = 0 then
        Exit;
      Sleep(AtrasoMs);
      // só digita se o DOSBox ainda estiver ativo (evita digitar em outro programa)
      if Pos('DOSBOX', UpperCase(TituloJanelaAtiva)) > 0 then
        EnviarSequencia(Sequencia);
    end).Start;
end;

{ ---------------------------------------------------------------- pastas }

function PastaDoExe: string;
begin
  Result := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));
end;

function LocalizarPasta(const Nome: string): string;
var
  Base: string;
  Nivel: Integer;
begin
  Base := PastaDoExe;
  for Nivel := 0 to 3 do
  begin
    if DirectoryExists(Base + Nome) then
      Exit(Base + Nome + PathDelim);
    Base := IncludeTrailingPathDelimiter(
      ExtractFilePath(ExcludeTrailingPathDelimiter(Base)));
  end;
  Result := '';
end;

procedure InicializarPastas;
var
  Ini: TIniFile;
  Valor: string;
begin
  PastaJogos := PastaDoExe;
  if FileExists(PastaDoExe + 'MLLauncher.ini') then
  begin
    Ini := TIniFile.Create(PastaDoExe + 'MLLauncher.ini');
    try
      Valor := Trim(Ini.ReadString('Geral', 'PastaJogos', ''));
    finally
      Ini.Free;
    end;
    if (Valor <> '') and DirectoryExists(Valor) then
      PastaJogos := IncludeTrailingPathDelimiter(Valor);
  end;
end;

{PASTA GRAVÁVEL - 02/02}
{ Cria um arquivo temporário na pasta com FILE_FLAG_DELETE_ON_CLOSE: se a criação
  funcionar, a pasta aceita gravação; o Windows apaga o arquivo ao fechar o handle. }
function PastaGravavel(const Pasta: string): Boolean;
const
  ACESSO_DELETE = $00010000;   // direito DELETE (o Delphi não expõe com esse nome)
var
  Arq: string;
  H: THandle;
begin
  Result := False;
  if (Pasta = '') or not DirectoryExists(Pasta) then
    Exit;

  Arq := IncludeTrailingPathDelimiter(Pasta) +
    '~gravacao_' + IntToHex(GetCurrentProcessId, 8) + '.tmp';

  H := CreateFile(PChar(Arq), GENERIC_WRITE or ACESSO_DELETE, 0, nil, CREATE_ALWAYS,
    FILE_ATTRIBUTE_TEMPORARY or FILE_FLAG_DELETE_ON_CLOSE, 0);
  if H = INVALID_HANDLE_VALUE then
    Exit;

  CloseHandle(H);   // o arquivo é apagado aqui
  Result := True;
end;

{ ---------------------------------------------------------------- desenho }

function CalcularRetangulo(const Area: TRect; LarguraImg, AlturaImg: Integer;
  Modo: TModoImagem): TRect;
var
  LarguraArea, AlturaArea, W, H: Integer;
  Escala: Double;
begin
  LarguraArea := Area.Right - Area.Left;
  AlturaArea := Area.Bottom - Area.Top;
  if (LarguraImg <= 0) or (AlturaImg <= 0) or (Modo = miEsticar) then
    Exit(Area);

  if Modo = miAjustar then
  begin
    Escala := Min(LarguraArea / LarguraImg, AlturaArea / AlturaImg);
    W := Round(LarguraImg * Escala);
    H := Round(AlturaImg * Escala);
  end
  else
  begin
    W := LarguraImg;
    H := AlturaImg;
  end;

  Result.Left := Area.Left + (LarguraArea - W) div 2;
  Result.Top := Area.Top + (AlturaArea - H) div 2;
  Result.Right := Result.Left + W;
  Result.Bottom := Result.Top + H;
end;

procedure DesenharImagem(ACanvas: TCanvas; const Area: TRect; Img: TGraphic;
  Modo: TModoImagem);
var
  X, Y: Integer;
begin
  if (Img = nil) or Img.Empty then
    Exit;

  if Img is TWICImage then
    TWICImage(Img).InterpolationMode := wipmHighQualityCubic;

  if Modo = miLadrilhar then
  begin
    if (Img.Width <= 0) or (Img.Height <= 0) then
      Exit;
    Y := Area.Top;
    while Y < Area.Bottom do
    begin
      X := Area.Left;
      while X < Area.Right do
      begin
        ACanvas.Draw(X, Y, Img);
        Inc(X, Img.Width);
      end;
      Inc(Y, Img.Height);
    end;
    Exit;
  end;

  ACanvas.StretchDraw(CalcularRetangulo(Area, Img.Width, Img.Height, Modo), Img);
end;

{ ---------------------------------------------------------------- arquivos e som }

function ListarArquivos(const Pasta, Mascara: string): TStringDynArray;
begin
  try
    Result := TDirectory.GetFiles(Pasta, Mascara);
  except
    SetLength(Result, 0);
  end;
end;

function TamanhoArquivo(const Arq: string): Int64;
var
  SR: TSearchRec;
begin
  Result := -1;
  if FindFirst(Arq, faAnyFile, SR) = 0 then
  begin
    Result := SR.Size;
    System.SysUtils.FindClose(SR);
  end;
end;

function WavAleatorio(const Pasta, Prefixo: string; TamanhoMax: Int64): string;
var
  Todos: TStringDynArray;
  Validos: TStringList;
  Arq: string;
begin
  Result := '';
  try
    Todos := TDirectory.GetFiles(Pasta, '*.wav', TSearchOption.soAllDirectories);
  except
    Exit;
  end;

  Validos := TStringList.Create;
  try
    for Arq in Todos do
      if SameText(Copy(ExtractFileName(Arq), 1, Length(Prefixo)), Prefixo) and
         (TamanhoArquivo(Arq) < TamanhoMax) then
        Validos.Add(Arq);

    if Validos.Count > 0 then
    begin
      Randomize;
      Result := Validos[Random(Validos.Count)];
    end;
  finally
    Validos.Free;
  end;
end;

procedure TocarWavSincrono(const Arquivo: string);
begin
  if FileExists(Arquivo) then
    PlaySound(PChar(Arquivo), 0, SND_FILENAME or SND_SYNC or SND_NODEFAULT);
end;

{ ---------------------------------------------------------------- processos }

procedure AbrirComPadrao(Janela: HWND; const Alvo: string);
begin
  ShellExecute(Janela, 'open', PChar(Alvo), nil, nil, SW_SHOWNORMAL);
end;

procedure IniciarProcesso(Janela: HWND; const Exe, Parametros, PastaTrabalho: string;
  Mostrar: Integer);
var
  Res: HINST;
begin
  Res := ShellExecute(Janela, 'open', PChar(Exe), PChar(Parametros),
    PChar(PastaTrabalho), Mostrar);
  if Res <= 32 then
    raise Exception.CreateFmt('Não foi possível iniciar:'#13#10'%s'#13#10#13#10 +
      '%s', [Exe, SysErrorMessage(GetLastError)]);
end;

initialization
  InicializarPastas;

end.

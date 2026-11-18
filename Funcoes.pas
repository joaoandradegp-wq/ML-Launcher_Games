unit Funcoes;

{ Funções utilitárias compartilhadas pelo ML Launcher.
  Nada aqui conhece jogos específicos: só pastas, arquivos, som e desenho. }

interface

uses
  System.SysUtils, System.Classes, System.Types, System.IOUtils, System.Math,
  System.IniFiles,
  Winapi.Windows, Winapi.ShellAPI, Winapi.MMSystem,
  Vcl.Graphics;

type
  { Como a imagem é encaixada numa área:
    miEsticar     - preenche toda a área (pode distorcer)
    miAjustar     - cabe inteira, mantendo a proporção, centralizada
    miCentralizar - tamanho original, centralizada }
  TModoImagem = (miEsticar, miAjustar, miCentralizar);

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

implementation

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
begin
  if (Img = nil) or Img.Empty then
    Exit;
  ACanvas.StretchDraw(CalcularRetangulo(Area, Img.Width, Img.Height, Modo), Img);
end;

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

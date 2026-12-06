unit Acesso;

{ Controle de acesso do ML Launcher.
  1) Usuário local (admin) é verificado primeiro, sem internet.
  2) Os demais usuários são verificados em um JSON hospedado no GitHub.
  3) Após o 1º login, grava login.ini (em %APPDATA%\ML Launcher) para não pedir de novo.
     Nas próximas aberturas o JSON é consultado em segundo plano (para atualizar os
     jogos liberados); sem internet, usa a lista gravada no .ini. }

interface

uses
  System.SysUtils, System.Classes, RegistroWin;

const
  // >>> TROQUE pelo link "raw" do seu JSON no GitHub <<<
  URL_ACESSO = 'https://raw.githubusercontent.com/joaoandradegp-wq/ML-Launcher_Logins/refs/heads/main/acesso.json';

type
  TResultadoLogin = (rlOk, rlInvalido, rlSemInternet);

  TAcesso = class
  private
    FUsuario: string;
    FAdmin: Boolean;
    FJogos: TStringList;      // ids/nomes liberados ("*" = todos)
    function CaminhoIni: string;
    function BaixarJson(out Json: string): Boolean;
    function ProcurarUsuario(const Json, Usuario, SenhaHash: string;
      out Jogos: string; out Dados: TDadosRegistro): Boolean;
    function JogosComoTexto: string;
    procedure CarregarJogos(const Lista: string);
    procedure DefinirAdmin;
    procedure SalvarIni(const SenhaHash: string);
    procedure EsquecerLogin;
  public
    constructor Create;
    destructor Destroy; override;
    { Login gravado no .ini (abertura normal do programa). rlInvalido = precisa pedir login. }
    function TentarSalvo: TResultadoLogin;
    { Login digitado pelo usuário. Grava o .ini se der certo. }
    function Entrar(const Usuario, Senha: string): TResultadoLogin;
    { O jogo pode ser jogado? Aceita o Id ou o Nome do jogo (como está no Catalogo.pas). }
    function Liberado(const IdJogo, NomeJogo: string): Boolean;
    {DESLOGAR - 01/02}
    { Apaga o login.ini e limpa o usuário atual (para entrar com outro usuário). }
    procedure Deslogar;
    property Usuario: string read FUsuario;
    property Admin: Boolean read FAdmin;
  end;

function HashSenha(const Senha: string): string;

implementation

uses
  System.IOUtils, System.IniFiles, System.Hash, System.JSON,
  System.Net.HttpClient, System.Net.URLClient;

const
  USUARIO_ADMIN = 'admin';
  // SHA-256 da senha local (a senha em si não fica no código)
  HASH_ADMIN = 'c7f4fdc2484d714d7f5c4afbc59df4a96d9a54eeefc6c4e95211921e38043e18';

function HashSenha(const Senha: string): string;
begin
  Result := THashSHA2.GetHashString(Senha);   // SHA-256, hex minúsculo
end;

constructor TAcesso.Create;
begin
  inherited Create;
  FJogos := TStringList.Create;
  FJogos.CaseSensitive := False;
  FJogos.Sorted := True;
  FJogos.Duplicates := dupIgnore;
end;

destructor TAcesso.Destroy;
begin
  FJogos.Free;
  inherited;
end;

function TAcesso.CaminhoIni: string;
begin
  // a pasta do EXE pode ser somente leitura (rede), então o .ini fica no perfil do usuário
  Result := TPath.Combine(TPath.Combine(TPath.GetHomePath, 'ML Launcher'), 'login.ini');
end;

function TAcesso.BaixarJson(out Json: string): Boolean;
var
  Http: THTTPClient;
  Resp: IHTTPResponse;
  Url: string;
begin
  Json := '';
  Result := False;

  // parâmetro anti-cache; usa "&" se a URL já tiver "?token=..." (repositório privado)
  Url := URL_ACESSO;
  if Pos('?', Url) > 0 then
    Url := Url + '&'
  else
    Url := Url + '?';
  Url := Url + 't=' + FormatDateTime('yyyymmddhhnnss', Now);

  Http := THTTPClient.Create;
  try
    Http.ConnectionTimeout := 6000;
    Http.ResponseTimeout := 8000;
    try
      Resp := Http.Get(Url);
      if Resp.StatusCode = 200 then
      begin
        Json := Resp.ContentAsString(TEncoding.UTF8);
        if (Json <> '') and (Json[1] = #$FEFF) then
          Delete(Json, 1, 1);
        Result := True;
      end;
    except
      Result := False;
    end;
  finally
    Http.Free;
  end;
end;

{ Procura o usuário no JSON. Devolve True só se usuário E senha conferem;
  Jogos recebe a lista liberada separada por "|". }
function TAcesso.ProcurarUsuario(const Json, Usuario, SenhaHash: string;
  out Jogos: string; out Dados: TDadosRegistro): Boolean;
var
  Raiz, Item: TJSONValue;
  Lista, Jg: TJSONArray;
  O: TJSONObject;
  U, S, H: string;
  Ok: Boolean;
  k: Integer;
begin
  Result := False;
  Jogos := '';
  Dados := Default(TDadosRegistro);
  Raiz := TJSONObject.ParseJSONValue(Json);
  if Raiz = nil then
    Exit;
  try
    if not (Raiz is TJSONObject) then
      Exit;
    if not TJSONObject(Raiz).TryGetValue<TJSONArray>('usuarios', Lista) then
      Exit;

    for Item in Lista do
    begin
      if not (Item is TJSONObject) then
        Continue;
      O := TJSONObject(Item);
      if not O.TryGetValue<string>('usuario', U) then
        Continue;
      if not SameText(U, Usuario) then
        Continue;

      // senha: "senhaHash" (SHA-256, recomendado) ou "senha" (texto)
      if O.TryGetValue<string>('senhaHash', H) and (H <> '') then
        Ok := SameText(H, SenhaHash)
      else if O.TryGetValue<string>('senha', S) then
        Ok := SameText(HashSenha(S), SenhaHash)
      else
        Ok := False;
      if not Ok then
        Exit;   // usuário existe, mas a senha não confere

      if O.TryGetValue<TJSONArray>('jogos', Jg) then
        for k := 0 to Jg.Count - 1 do
        begin
          if Jogos <> '' then
            Jogos := Jogos + '|';
          Jogos := Jogos + Jg.Items[k].Value;
        end;
      O.TryGetValue<string>('site', Dados.Site);
      O.TryGetValue<string>('nome', Dados.Nome);
      O.TryGetValue<string>('obs', Dados.Obs);
      O.TryGetValue<string>('loginSite', Dados.LoginSite);
      Exit(True);
    end;
  finally
    Raiz.Free;
  end;
end;

procedure TAcesso.CarregarJogos(const Lista: string);
begin
  FJogos.Clear;
  FJogos.StrictDelimiter := True;
  FJogos.Delimiter := '|';
  if Lista <> '' then
    FJogos.DelimitedText := Lista;
end;

function TAcesso.JogosComoTexto: string;
var
  i: Integer;
begin
  Result := '';
  for i := 0 to FJogos.Count - 1 do
  begin
    if Result <> '' then
      Result := Result + '|';
    Result := Result + FJogos[i];
  end;
end;

procedure TAcesso.DefinirAdmin;
begin
  FAdmin := True;
  FUsuario := USUARIO_ADMIN;
  FJogos.Clear;
  ApagarRegistro;
end;

procedure TAcesso.SalvarIni(const SenhaHash: string);
var
  Ini: TIniFile;
begin
  try
    ForceDirectories(ExtractFilePath(CaminhoIni));
    Ini := TIniFile.Create(CaminhoIni);
    try
      Ini.WriteString('Login', 'Usuario', FUsuario);
      Ini.WriteString('Login', 'SenhaHash', SenhaHash);   // só o hash, nunca a senha
      Ini.WriteString('Login', 'Jogos', JogosComoTexto);  // cópia para uso sem internet
    finally
      Ini.Free;
    end;
  except
    // sem permissão de gravação: apenas pedirá o login de novo na próxima vez
  end;
end;

procedure TAcesso.EsquecerLogin;
begin
  try
    if FileExists(CaminhoIni) then
      DeleteFile(CaminhoIni);
    ApagarRegistro;
  except
  end;
end;

function TAcesso.Entrar(const Usuario, Senha: string): TResultadoLogin;
var
  H, Json, Lista: string;
  D: TDadosRegistro;
begin
  FAdmin := False;
  FJogos.Clear;
  FUsuario := '';
  H := HashSenha(Senha);

  // 1) local primeiro (sem internet)
  if SameText(Usuario, USUARIO_ADMIN) and SameText(H, HASH_ADMIN) then
  begin
    DefinirAdmin;
    SalvarIni(H);
    Exit(rlOk);
  end;

  // 2) internet (JSON no GitHub)
  if not BaixarJson(Json) then
    Exit(rlSemInternet);

  if ProcurarUsuario(Json, Usuario, H, Lista, D) then
  begin
    FUsuario := Usuario;
    CarregarJogos(Lista);
    GravarRegistro(D);
    SalvarIni(H);
    Result := rlOk;
  end
  else
    Result := rlInvalido;
end;

function TAcesso.TentarSalvo: TResultadoLogin;
var
  Ini: TIniFile;
  U, H, Cache, Json, Lista: string;
  D: TDadosRegistro;
begin
  FAdmin := False;
  FJogos.Clear;
  FUsuario := '';

  if not FileExists(CaminhoIni) then
    Exit(rlInvalido);

  Ini := TIniFile.Create(CaminhoIni);
  try
    U := Ini.ReadString('Login', 'Usuario', '');
    H := Ini.ReadString('Login', 'SenhaHash', '');
    Cache := Ini.ReadString('Login', 'Jogos', '');
  finally
    Ini.Free;
  end;

  if (U = '') or (H = '') then
    Exit(rlInvalido);

  // usuário local: não precisa de internet
  if SameText(U, USUARIO_ADMIN) and SameText(H, HASH_ADMIN) then
  begin
    DefinirAdmin;
    Exit(rlOk);
  end;

  if BaixarJson(Json) then
  begin
    if ProcurarUsuario(Json, U, H, Lista, D) then
    begin
      FUsuario := U;
      CarregarJogos(Lista);   // atualiza os jogos liberados
      GravarRegistro(D);      // atualiza também os dados do registro
      SalvarIni(H);
      Result := rlOk;
    end
    else
    begin
      EsquecerLogin;          // usuário removido ou senha trocada no JSON
      Result := rlInvalido;
    end;
  end
  else
  begin
    FUsuario := U;            // sem internet: usa a lista gravada no .ini
    CarregarJogos(Cache);
    Result := rlOk;
  end;
end;

{DESLOGAR - 02/02}
procedure TAcesso.Deslogar;
begin
  EsquecerLogin;
  FAdmin := False;
  FJogos.Clear;
  FUsuario := '';
end;

function TAcesso.Liberado(const IdJogo, NomeJogo: string): Boolean;
begin
  Result := FAdmin or (FJogos.IndexOf('*') >= 0) or
    ((IdJogo <> '') and (FJogos.IndexOf(IdJogo) >= 0)) or
    ((NomeJogo <> '') and (FJogos.IndexOf(NomeJogo) >= 0));
end;

end.

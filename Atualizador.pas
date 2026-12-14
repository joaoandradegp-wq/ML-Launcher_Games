unit Atualizador;

{ Verificação de atualização do ML Launcher.

  Lê o update.json do GitHub, compara com VERSAO_ATUAL e, se houver versão
  nova, pergunta ao usuário. OK  = baixa o instalador (com barra de progresso),
  abre o instalador e fecha o launcher. Cancelar = fecha o launcher. }

interface

const
  { Versão deste executável: altere a cada release, junto com o update.json. }
  VERSAO_ATUAL = '1.0';

  URL_UPDATE =
    'https://raw.githubusercontent.com/joaoandradegp-wq/ML-Launcher_Games/main/update.json';

  { False = se não conseguir consultar o JSON (sem internet), o programa abre
    normalmente. True = sem conseguir verificar, o programa não abre. }
  BLOQUEAR_SEM_VERIFICAR = False;

{ Retorna True se o programa pode continuar abrindo.
  Retorna False se deve fechar (usuário cancelou, download falhou ou o
  instalador foi aberto). }
function VerificarAtualizacao: Boolean;

implementation

uses
  System.SysUtils, System.Classes, System.JSON, System.IOUtils,
  System.Net.HttpClient, System.Net.URLClient,
  Winapi.Windows, Winapi.ShellAPI,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls, Vcl.ComCtrls;

type
  { Janela de download montada só por código (não tem .dfm), no mesmo
    estilo da splash. }
  TfrmAtualizacao = class(TForm)
  private
    FTitulo: TLabel;
    FStatus: TLabel;
    FBarra: TProgressBar;
    procedure ReceberDados(const Sender: TObject; AContentLength,
      AReadCount: Int64; var AAbort: Boolean);
  public
    constructor Create(AOwner: TComponent); override;
    function Baixar(const AUrl, ADestino: string): Boolean;
  end;

{ TfrmAtualizacao }

constructor TfrmAtualizacao.Create(AOwner: TComponent);
var
  Esc: Integer;

  function S(V: Integer): Integer;
  begin
    Result := MulDiv(V, Esc, 96);
  end;

begin
  inherited CreateNew(AOwner);   // form só por código, sem .dfm
  Esc := Screen.PixelsPerInch;

  BorderStyle := bsNone;
  Position := poScreenCenter;
  FormStyle := fsStayOnTop;
  Color := TColor(RGB(24, 26, 32));
  ClientWidth := S(600);
  ClientHeight := S(200);

  FTitulo := TLabel.Create(Self);
  FTitulo.Parent := Self;
  FTitulo.Caption := 'ATUALIZANDO';
  FTitulo.Font.Name := 'Segoe UI';
  FTitulo.Font.Height := -S(36);
  FTitulo.Font.Style := [fsBold];
  FTitulo.Font.Color := clWhite;
  FTitulo.AutoSize := False;
  FTitulo.Alignment := taCenter;
  FTitulo.SetBounds(0, S(50), ClientWidth, S(52));

  FStatus := TLabel.Create(Self);
  FStatus.Parent := Self;
  FStatus.Caption := 'Conectando...';
  FStatus.Font.Name := 'Segoe UI';
  FStatus.Font.Height := -S(14);
  FStatus.Font.Color := TColor(RGB(150, 158, 168));
  FStatus.AutoSize := False;
  FStatus.Alignment := taCenter;
  FStatus.SetBounds(0, S(112), ClientWidth, S(24));

  FBarra := TProgressBar.Create(Self);
  FBarra.Parent := Self;
  FBarra.SetBounds(S(40), S(156), ClientWidth - S(80), S(10));
  FBarra.Min := 0;
  FBarra.Max := 100;
end;

procedure TfrmAtualizacao.ReceberDados(const Sender: TObject; AContentLength,
  AReadCount: Int64; var AAbort: Boolean);
begin
  if AContentLength > 0 then
  begin
    FBarra.Position := Integer(AReadCount * 100 div AContentLength);
    FStatus.Caption := Format('Baixando atualização... %d%%  (%.1f / %.1f MB)',
      [FBarra.Position, AReadCount / 1048576, AContentLength / 1048576]);
  end
  else
    FStatus.Caption := Format('Baixando atualização... %.1f MB',
      [AReadCount / 1048576]);

  Application.ProcessMessages;   // repinta a janela enquanto o download roda
end;

function TfrmAtualizacao.Baixar(const AUrl, ADestino: string): Boolean;
var
  Cli: THTTPClient;
  Arq: TFileStream;
  Resp: IHTTPResponse;
begin
  Result := False;
  Cli := THTTPClient.Create;
  try
    Cli.ConnectionTimeout := 10000;
    Cli.ResponseTimeout := 30000;
    Cli.OnReceiveData := ReceberDados;
    Arq := TFileStream.Create(ADestino, fmCreate);
    try
      try
        Resp := Cli.Get(AUrl, Arq);   // segue o redirect do GitHub Releases
        Result := (Resp.StatusCode = 200) and (Arq.Size > 0);
      except
        Result := False;
      end;
    finally
      Arq.Free;
    end;
  finally
    Cli.Free;
  end;

  if not Result then
    DeleteFile(PChar(ADestino));
end;

{ Funções auxiliares }

{ Compara versões "2.4", "1.10.3" etc. número a número.
  Retorna -1 se A < B, 0 se iguais, 1 se A > B. }
function CompararVersoes(const A, B: string): Integer;
var
  PA, PB: TArray<string>;
  I, VA, VB, Qtd: Integer;
begin
  PA := A.Split(['.']);
  PB := B.Split(['.']);
  Qtd := Length(PA);
  if Length(PB) > Qtd then
    Qtd := Length(PB);

  for I := 0 to Qtd - 1 do
  begin
    VA := 0;
    VB := 0;
    if I < Length(PA) then VA := StrToIntDef(Trim(PA[I]), 0);
    if I < Length(PB) then VB := StrToIntDef(Trim(PB[I]), 0);
    if VA < VB then Exit(-1);
    if VA > VB then Exit(1);
  end;
  Result := 0;
end;

{ Lê o update.json do GitHub. Retorna False se não conseguir. }
function ObterInfoUpdate(out Versao, Url: string): Boolean;
var
  Cli: THTTPClient;
  Resp: IHTTPResponse;
  Json: TJSONValue;
begin
  Result := False;
  Versao := '';
  Url := '';
  Cli := THTTPClient.Create;
  try
    Cli.ConnectionTimeout := 5000;
    Cli.ResponseTimeout := 8000;
    try
      // o parâmetro t evita que o cache do GitHub devolva um JSON antigo
      Resp := Cli.Get(URL_UPDATE + '?t=' + IntToStr(GetTickCount64));
      if Resp.StatusCode <> 200 then
        Exit;

      Json := TJSONObject.ParseJSONValue(Resp.ContentAsString(TEncoding.UTF8));
      if Json = nil then
        Exit;
      try
        Result := Json.TryGetValue<string>('version', Versao) and
                  Json.TryGetValue<string>('url', Url) and
                  (Versao <> '') and (Url <> '');
      finally
        Json.Free;
      end;
    except
      Result := False;
    end;
  finally
    Cli.Free;
  end;
end;

function VerificarAtualizacao: Boolean;
var
  VersaoNova, UrlInstalador, NomeArq, Destino: string;
  Frm: TfrmAtualizacao;
  Baixou: Boolean;
begin
  Result := True;

  if not ObterInfoUpdate(VersaoNova, UrlInstalador) then
  begin
    if BLOQUEAR_SEM_VERIFICAR then
    begin
      MessageBox(0, 'Não foi possível verificar se há atualização.' + sLineBreak +
        'Verifique sua conexão com a internet.', 'ML Launcher',
        MB_ICONERROR or MB_OK);
      Result := False;
    end;
    Exit;
  end;

  // já está na versão atual (ou mais nova): segue a abertura normal
  if CompararVersoes(VersaoNova, VERSAO_ATUAL) <= 0 then
    Exit;

  if MessageBox(0, PChar(Format(
       'Há uma nova versão do ML Launcher disponível.' + sLineBreak + sLineBreak +
       'Versão atual: %s' + sLineBreak +
       'Nova versão: %s' + sLineBreak + sLineBreak +
       'Clique em OK para atualizar agora ou em Cancelar para fechar o programa.',
       [VERSAO_ATUAL, VersaoNova])), 'ML Launcher - Atualização',
       MB_OKCANCEL or MB_ICONINFORMATION or MB_TOPMOST) <> IDOK then
    Exit(False);

  // pasta temporária do usuário + nome do .exe que está na URL
  NomeArq := TPath.GetFileName(StringReplace(UrlInstalador, '/', '\', [rfReplaceAll]));
  if NomeArq = '' then
    NomeArq := 'MLLauncher_Setup.exe';
  Destino := TPath.Combine(TPath.GetTempPath, NomeArq);

  Frm := TfrmAtualizacao.Create(nil);
  try
    Frm.Show;
    Frm.Update;
    Baixou := Frm.Baixar(UrlInstalador, Destino);
  finally
    Frm.Free;
  end;

  if not Baixou then
  begin
    MessageBox(0, 'Não foi possível baixar a atualização.' + sLineBreak +
      'Verifique sua conexão e tente novamente.', 'ML Launcher',
      MB_ICONERROR or MB_OK);
    Exit(False);
  end;

  // abre o instalador; o launcher se fecha logo em seguida (Result = False)
  if ShellExecute(0, 'open', PChar(Destino), nil, nil, SW_SHOWNORMAL) <= 32 then
    MessageBox(0, PChar('Não foi possível abrir o instalador:' + sLineBreak + Destino),
      'ML Launcher', MB_ICONERROR or MB_OK);

  Result := False;
end;

end.

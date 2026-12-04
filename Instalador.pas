unit Instalador;

{ Instalação de jogos pelo botão INSTALAR.
  1) consulta o JSON de instalação no GitHub (id do jogo -> url do ZIP);
  2) baixa o ZIP para a pasta TEMP (ao lado do .exe), informando o progresso;
  3) descompacta informando o progresso, no destino que o motor do jogo indica:
     arquivos soltos do ZIP -> pasta principal do jogo (ex.: DOS\PAN);
     subpasta do ZIP com o nome de uma pasta extra (ex.: ALONE1) -> essa pasta (ISO\ALONE1);
     as pastas são criadas se não existirem;
  4) apaga o ZIP.
  Tudo roda em uma thread própria; os avisos chegam à tela pelo TThread.Queue. }

interface

uses
  System.SysUtils, System.Classes;

const
  // >>> TROQUE pelo link "raw" do seu JSON de instalação no GitHub <<<
  URL_INSTALACAO = 'https://raw.githubusercontent.com/joaoandradegp-wq/ML-Launcher_Logins/refs/heads/main/instalar.json';

type
  TFaseInstalacao = (fiBaixando, fiInstalando);

  TProgressoInstalacao = reference to procedure(Fase: TFaseInstalacao; Percentual: Integer);
  TTerminoInstalacao = reference to procedure(Sucesso: Boolean; const Mensagem: string);

  TInstalador = class(TThread)
  private
    FIdJogo: string;
    FPastaJogos: string;
    FPastaTemp: string;
    FPrincipal: string;           // pasta principal do jogo, relativa à PastaJogos
    FExtras: TArray<string>;      // pastas extras (ISO etc.), relativas à PastaJogos
    FUrl: string;
    FZip: string;
    FCancelado: Boolean;
    FFaseAnt: TFaseInstalacao;
    FPctAnt: Integer;
    FNoProgresso: TProgressoInstalacao;
    FNoTermino: TTerminoInstalacao;
    procedure Avisar(Fase: TFaseInstalacao; Pct: Integer);
    procedure Terminar(Sucesso: Boolean; const Msg: string);
    procedure BuscarPacote;
    procedure Baixar;
    function DestinoDe(const Base, Nome: string): string;
    procedure Descompactar;
    procedure ReceberDados(const Sender: TObject; AContentLength, AReadCount: Int64;
      var AAbort: Boolean);
  protected
    procedure Execute; override;
  public
    constructor Create(const IdJogo, PastaJogos, PastaTemp, PastaPrincipal: string;
      const PastasExtras: TArray<string>;
      NoProgresso: TProgressoInstalacao; NoTermino: TTerminoInstalacao);
    procedure Cancelar;
  end;

implementation

uses
  System.JSON, System.Zip, System.Net.HttpClient, System.Net.URLClient;

constructor TInstalador.Create(const IdJogo, PastaJogos, PastaTemp, PastaPrincipal: string;
  const PastasExtras: TArray<string>;
  NoProgresso: TProgressoInstalacao; NoTermino: TTerminoInstalacao);
begin
  inherited Create(True);
  FreeOnTerminate := True;
  FIdJogo := IdJogo;
  FPastaJogos := PastaJogos;
  FPastaTemp := IncludeTrailingPathDelimiter(PastaTemp);
  FPrincipal := ExcludeTrailingPathDelimiter(PastaPrincipal);
  FExtras := PastasExtras;
  FZip := FPastaTemp + IdJogo + '.zip';
  FNoProgresso := NoProgresso;
  FNoTermino := NoTermino;
  FPctAnt := -1;
end;

procedure TInstalador.Cancelar;
begin
  FCancelado := True;
end;

procedure TInstalador.Avisar(Fase: TFaseInstalacao; Pct: Integer);
var
  Cb: TProgressoInstalacao;
begin
  if Pct < 0 then Pct := 0;
  if Pct > 100 then Pct := 100;
  if (Fase = FFaseAnt) and (Pct = FPctAnt) then
    Exit;
  FFaseAnt := Fase;
  FPctAnt := Pct;
  Cb := FNoProgresso;
  if Assigned(Cb) then
    TThread.Queue(nil,
      procedure
      begin
        Cb(Fase, Pct);
      end);
end;

procedure TInstalador.Terminar(Sucesso: Boolean; const Msg: string);
var
  Cb: TTerminoInstalacao;
begin
  Cb := FNoTermino;
  if Assigned(Cb) then
    TThread.Queue(nil,
      procedure
      begin
        Cb(Sucesso, Msg);
      end);
end;

// Procura o jogo no JSON de instalação:
// {"jogos": [ {"id": "aitd2", "url": "https://.../aitd2.zip"} ]}
procedure TInstalador.BuscarPacote;
var
  Http: THTTPClient;
  Resp: IHTTPResponse;
  Url, Txt, Id: string;
  Raiz: TJSONValue;
  Arr: TJSONArray;
  O: TJSONObject;
  I: Integer;
begin
  Url := URL_INSTALACAO;
  if Pos('?', Url) > 0 then
    Url := Url + '&'
  else
    Url := Url + '?';
  Url := Url + 't=' + FormatDateTime('yyyymmddhhnnss', Now);   // anti-cache

  Http := THTTPClient.Create;
  try
    Http.ConnectionTimeout := 8000;
    Http.ResponseTimeout := 10000;
    Resp := Http.Get(Url);
    if Resp.StatusCode <> 200 then
      raise Exception.Create('Não foi possível consultar a lista de instalação.');
    Txt := Resp.ContentAsString(TEncoding.UTF8);
  finally
    Http.Free;
  end;

  FUrl := '';
  Raiz := TJSONObject.ParseJSONValue(Txt);
  if Raiz = nil then
    raise Exception.Create('A lista de instalação está inválida.');
  try
    if (Raiz is TJSONObject) and TJSONObject(Raiz).TryGetValue<TJSONArray>('jogos', Arr) then
      for I := 0 to Arr.Count - 1 do
        if Arr.Items[I] is TJSONObject then
        begin
          O := TJSONObject(Arr.Items[I]);
          if O.TryGetValue<string>('id', Id) and SameText(Trim(Id), FIdJogo) then
          begin
            O.TryGetValue<string>('url', FUrl);
            Break;
          end;
        end;
  finally
    Raiz.Free;
  end;

  FUrl := Trim(FUrl);
  if FUrl = '' then
    raise Exception.Create('Este jogo ainda não está disponível para instalação.');
end;

procedure TInstalador.ReceberDados(const Sender: TObject; AContentLength,
  AReadCount: Int64; var AAbort: Boolean);
begin
  AAbort := FCancelado;
  if AContentLength > 0 then
    Avisar(fiBaixando, Integer(AReadCount * 100 div AContentLength));
end;

procedure TInstalador.Baixar;
var
  Http: THTTPClient;
  Resp: IHTTPResponse;
  Fs: TFileStream;
begin
  ForceDirectories(FPastaTemp);
  if FileExists(FZip) then
    DeleteFile(FZip);

  Fs := TFileStream.Create(FZip, fmCreate);
  try
    Http := THTTPClient.Create;
    try
      Http.ConnectionTimeout := 15000;
      Http.ResponseTimeout := 30000;
      Http.OnReceiveData := ReceberDados;
      Resp := Http.Get(FUrl, Fs);
      if FCancelado then
        Exit;
      if (Resp.StatusCode < 200) or (Resp.StatusCode >= 300) then
        raise Exception.CreateFmt('Falha no download (HTTP %d).', [Resp.StatusCode]);
    finally
      Http.Free;
    end;
  finally
    Fs.Free;
  end;
  Avisar(fiBaixando, 100);
end;

{ Para onde vai um item do ZIP: se a 1ª pasta do caminho tem o mesmo nome de uma pasta extra
  (ex.: ALONE1 -> ISO\ALONE1) o item vai para essa pasta; o resto vai para a pasta principal. }
function TInstalador.DestinoDe(const Base, Nome: string): string;
var
  Rel, Topo, Resto, Extra: string;
  P: Integer;
begin
  Rel := StringReplace(Nome, '/', '\', [rfReplaceAll]);
  P := Pos('\', Rel);
  if P > 1 then
  begin
    Topo := Copy(Rel, 1, P - 1);
    Resto := Copy(Rel, P + 1, MaxInt);
    for Extra in FExtras do
      if SameText(ExtractFileName(Extra), Topo) then
        Exit(Base + Extra + '\' + Resto);
  end;
  Result := Base + FPrincipal + '\' + Rel;
end;

procedure TInstalador.Descompactar;
var
  Z: TZipFile;
  Nomes: TArray<string>;
  Base, Nome, Caminho: string;
  I, N: Integer;
  Total, Feito: Int64;
  Entrada: TStream;
  Cab: TZipHeader;
  Saida: TFileStream;
  Buf: TBytes;
begin
  if not TZipFile.IsValid(FZip) then
    raise Exception.Create('O arquivo baixado está corrompido ou não é um ZIP válido.');

  // raiz dos jogos; o destino de cada item é calculado por DestinoDe
  Base := IncludeTrailingPathDelimiter(FPastaJogos);
  ForceDirectories(Base);

  Z := TZipFile.Create;
  try
    Z.Open(FZip, zmRead);
    Nomes := Z.FileNames;

    Total := 0;
    for I := 0 to Z.FileCount - 1 do
      Inc(Total, Int64(Z.FileInfo[I].UncompressedSize));

    SetLength(Buf, 256 * 1024);
    Avisar(fiInstalando, 0);
    Feito := 0;
    for I := 0 to Z.FileCount - 1 do
    begin
      if FCancelado then
        Exit;
      Nome := Nomes[I];
      if Nome.Contains('../') or Nome.Contains('..\') or Nome.StartsWith('/') or
         Nome.StartsWith('\') or (Pos(':', Nome) > 0) then
        raise Exception.Create('O pacote contém um caminho inválido.');

      Caminho := DestinoDe(Base, Nome);
      if Nome.EndsWith('/') then
        ForceDirectories(Caminho)                      // pasta (inclusive vazia)
      else
      begin
        ForceDirectories(ExtractFilePath(Caminho));    // cria a pasta do jogo se não existir
        // copia em blocos para a barra andar mesmo com um arquivo grande (ex.: ISO)
        Z.Read(I, Entrada, Cab);
        try
          Saida := TFileStream.Create(Caminho, fmCreate);
          try
            repeat
              if FCancelado then
                Exit;
              N := Entrada.Read(Buf[0], Length(Buf));
              if N > 0 then
              begin
                Saida.WriteBuffer(Buf[0], N);
                Inc(Feito, N);
                if Total > 0 then
                  Avisar(fiInstalando, Integer(Feito * 100 div Total));
              end;
            until N = 0;
          finally
            Saida.Free;
          end;
        finally
          Entrada.Free;
        end;
      end;
    end;
    Avisar(fiInstalando, 100);
  finally
    Z.Free;
  end;
end;

procedure TInstalador.Execute;
begin
  try
    try
      Avisar(fiBaixando, 0);
      BuscarPacote;
      if FCancelado then Exit;
      Baixar;
      if FCancelado then Exit;
      Descompactar;
      if FCancelado then Exit;
      Terminar(True, '');
    except
      on E: Exception do
        if FCancelado then
          Terminar(False, '')
        else
          Terminar(False, E.Message);
    end;
  finally
    // o ZIP sempre é apagado (sucesso, erro ou cancelamento); a TEMP some se ficar vazia
    if FileExists(FZip) then
      DeleteFile(FZip);
    RemoveDir(FPastaTemp);
  end;
end;

end.

unit Instalador;

{ Instalação e atualização de jogos pelo botão INSTALAR / ATUALIZAR.
  Cada ZIP é de um JOGO (uma linha da lista), com todos os títulos dele juntos.
  1) consulta o JSON de instalação no GitHub (id do jogo -> versão, link oficial e link backup);
  2) baixa o ZIP para a pasta TEMP (ao lado do .exe); se o link oficial falhar, usa o backup;
     (atualização: só depois de baixar e conferir o ZIP é que as pastas antigas do jogo são
     apagadas por inteiro, ISOs incluídos; assim uma falha no download não deixa o jogo sem arquivos)
  3) descompacta informando o progresso. Destino de cada item do ZIP:
       - uma pasta do ZIP cujo nome é o final de uma pasta do jogo (INDARK2, ALONE1...) vai
         para essa pasta (INSTALL\INFOGRAM\INDARK2, ISO\ALONE1...);
       - jogo com uma só pasta principal: o que não casar com nada vai para ela (ex.: DOS\PAN);
       - as pastas são criadas se não existirem;
  4) grava a versão instalada (BIN\versoes.ini) e apaga o ZIP.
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

  // um item do JSON de instalação
  TPacoteInstalacao = record
    Id: string;       // id do jogo (o mesmo do Catalogo.pas)
    Versao: string;   // versão do ZIP do jogo (ex.: 1.0)
    Url: string;      // link oficial
    Backup: string;   // link reserva, usado se o oficial falhar
  end;

  TInstalador = class(TThread)
  private
    FIdJogo: string;
    FPastaJogos: string;
    FPastaTemp: string;
    FPrincipais: TArray<string>;  // pastas principais dos títulos, relativas à PastaJogos
    FExtras: TArray<string>;      // pastas extras (ISO etc.), relativas à PastaJogos
    FApagar: TArray<string>;      // pastas a apagar antes de instalar (só na atualização)
    FUrl: string;
    FBackup: string;
    FVersao: string;
    FZip: string;
    FCancelado: Boolean;
    FFaseAnt: TFaseInstalacao;
    FPctAnt: Integer;
    FNoProgresso: TProgressoInstalacao;
    FNoTermino: TTerminoInstalacao;
    procedure Avisar(Fase: TFaseInstalacao; Pct: Integer);
    procedure Terminar(Sucesso: Boolean; const Msg: string);
    procedure BuscarPacote;
    procedure BaixarDe(const Url: string);
    procedure Baixar;
    function DestinoDe(const Base, Nome: string): string;
    procedure ValidarZip;
    procedure ApagarPastas;
    procedure Descompactar;
    procedure ReceberDados(const Sender: TObject; AContentLength, AReadCount: Int64;
      var AAbort: Boolean);
  protected
    procedure Execute; override;
  public
    constructor Create(const IdJogo, PastaJogos, PastaTemp: string;
      const Principais, Extras, Apagar: TArray<string>;
      NoProgresso: TProgressoInstalacao; NoTermino: TTerminoInstalacao);
    procedure Cancelar;
  end;

// Baixa o JSON de instalação (chamar fora da thread da tela). False se não conseguiu.
function BaixarListaPacotes(out Lista: TArray<TPacoteInstalacao>): Boolean;
// Versão do jogo gravada na instalação ('' = sem registro, ex.: instalado à mão).
function VersaoInstalada(const PastaJogos, IdJogo: string): string;
procedure GravarVersaoInstalada(const PastaJogos, IdJogo, Versao: string);
// <0 se A < B, 0 se iguais, >0 se A > B (compara 1.0, 1.2.10 etc. número a número).
function CompararVersao(const A, B: string): Integer;

implementation

uses
  System.IOUtils, System.JSON, System.Zip, System.IniFiles, System.Net.HttpClient, System.Net.URLClient;

{ ---- versões ---- }

function CompararVersao(const A, B: string): Integer;
var
  PA, PB: TArray<string>;
  I, N, VA, VB: Integer;
begin
  PA := Trim(A).Split(['.']);
  PB := Trim(B).Split(['.']);
  N := Length(PA);
  if Length(PB) > N then
    N := Length(PB);
  for I := 0 to N - 1 do
  begin
    if I < Length(PA) then VA := StrToIntDef(Trim(PA[I]), 0) else VA := 0;
    if I < Length(PB) then VB := StrToIntDef(Trim(PB[I]), 0) else VB := 0;
    if VA < VB then Exit(-1);
    if VA > VB then Exit(1);
  end;
  Result := 0;
end;

function ArquivoVersoes(const PastaJogos: string): string;
begin
  Result := IncludeTrailingPathDelimiter(PastaJogos) + 'BIN\versoes.ini';
end;

function VersaoInstalada(const PastaJogos, IdJogo: string): string;
var
  Ini: TIniFile;
begin
  Result := '';
  try
    if not FileExists(ArquivoVersoes(PastaJogos)) then
      Exit;
    Ini := TIniFile.Create(ArquivoVersoes(PastaJogos));
    try
      Result := Trim(Ini.ReadString('Versoes', IdJogo, ''));
    finally
      Ini.Free;
    end;
  except
    Result := '';
  end;
end;

procedure GravarVersaoInstalada(const PastaJogos, IdJogo, Versao: string);
var
  Ini: TIniFile;
begin
  try
    ForceDirectories(ExtractFilePath(ArquivoVersoes(PastaJogos)));
    Ini := TIniFile.Create(ArquivoVersoes(PastaJogos));
    try
      Ini.WriteString('Versoes', IdJogo, Versao);
    finally
      Ini.Free;
    end;
  except
    // sem permissão de gravação: o jogo foi instalado, só não fica registrada a versão
  end;
end;

// ---- JSON de instalação ----
// {"jogos": [ {"id": "aitd", "versao": "1.0", "url": "...", "backup": "..."} ]}

function BaixarListaPacotes(out Lista: TArray<TPacoteInstalacao>): Boolean;
var
  Http: THTTPClient;
  Resp: IHTTPResponse;
  Url, Txt: string;
  Raiz: TJSONValue;
  Arr: TJSONArray;
  O: TJSONObject;
  P: TPacoteInstalacao;
  I: Integer;
begin
  Result := False;
  SetLength(Lista, 0);
  try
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
        Exit;
      Txt := Resp.ContentAsString(TEncoding.UTF8);
    finally
      Http.Free;
    end;

    Raiz := TJSONObject.ParseJSONValue(Txt);
    if Raiz = nil then
      Exit;
    try
      if (Raiz is TJSONObject) and TJSONObject(Raiz).TryGetValue<TJSONArray>('jogos', Arr) then
        for I := 0 to Arr.Count - 1 do
          if Arr.Items[I] is TJSONObject then
          begin
            O := TJSONObject(Arr.Items[I]);
            P := Default(TPacoteInstalacao);
            O.TryGetValue<string>('id', P.Id);
            O.TryGetValue<string>('versao', P.Versao);
            O.TryGetValue<string>('url', P.Url);
            O.TryGetValue<string>('backup', P.Backup);
            P.Id := Trim(P.Id);
            P.Versao := Trim(P.Versao);
            P.Url := Trim(P.Url);
            P.Backup := Trim(P.Backup);
            if P.Versao = '' then
              P.Versao := '1.0';
            if P.Id <> '' then
            begin
              SetLength(Lista, Length(Lista) + 1);
              Lista[High(Lista)] := P;
            end;
          end;
    finally
      Raiz.Free;
    end;
    Result := True;
  except
    Result := False;
  end;
end;

{ ---- TInstalador ---- }

constructor TInstalador.Create(const IdJogo, PastaJogos, PastaTemp: string;
  const Principais, Extras, Apagar: TArray<string>;
  NoProgresso: TProgressoInstalacao; NoTermino: TTerminoInstalacao);
begin
  inherited Create(True);
  FreeOnTerminate := True;
  FIdJogo := IdJogo;
  FPastaJogos := PastaJogos;
  FPastaTemp := IncludeTrailingPathDelimiter(PastaTemp);
  FPrincipais := Principais;
  FExtras := Extras;
  FApagar := Apagar;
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

procedure TInstalador.BuscarPacote;
var
  Lista: TArray<TPacoteInstalacao>;
  P: TPacoteInstalacao;
begin
  if not BaixarListaPacotes(Lista) then
    raise Exception.Create('Não foi possível consultar a lista de instalação.');

  FUrl := '';
  FBackup := '';
  FVersao := '1.0';
  for P in Lista do
    if SameText(P.Id, FIdJogo) then
    begin
      FUrl := P.Url;
      FBackup := P.Backup;
      FVersao := P.Versao;
      Break;
    end;

  if (FUrl = '') and (FBackup = '') then
    raise Exception.Create('Este jogo ainda não está disponível para instalação.');
end;

procedure TInstalador.ReceberDados(const Sender: TObject; AContentLength,
  AReadCount: Int64; var AAbort: Boolean);
begin
  AAbort := FCancelado;
  if AContentLength > 0 then
    Avisar(fiBaixando, Integer(AReadCount * 100 div AContentLength));
end;

procedure TInstalador.BaixarDe(const Url: string);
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
      Resp := Http.Get(Url, Fs);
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

// tenta o link oficial; se falhar (não existe, sem rede...), tenta o backup
procedure TInstalador.Baixar;
begin
  if FUrl = '' then
  begin
    BaixarDe(FBackup);
    Exit;
  end;

  try
    BaixarDe(FUrl);
  except
    on E: Exception do
    begin
      if FCancelado or (FBackup = '') then
        raise;
      Avisar(fiBaixando, 0);
      try
        BaixarDe(FBackup);
      except
        on E2: Exception do
          if FCancelado then
            raise
          else
            raise Exception.Create('Não foi possível baixar o jogo: o link oficial e o backup ' +
              'estão indisponíveis.');
      end;
    end;
  end;
end;

{ Para onde vai um item do ZIP.
  Compara as primeiras pastas do caminho do item com o FINAL de cada pasta do jogo
  (INDARK2 -> INSTALL\INFOGRAM\INDARK2; ALONE1 -> ISO\ALONE1; INFOGRAM\INDARK3 -> ...).
  Vale a combinação mais longa; empate entre pasta principal e pasta de ISO vale o ISO.
  Sem combinação: se o jogo tem uma só pasta principal, o item vai para ela. }
function TInstalador.DestinoDe(const Base, Nome: string): string;
var
  Segs: TArray<string>;
  Rel, Melhor, Dest: string;
  MelhorK: Integer;
  MelhorExtra, Ambiguo: Boolean;

  procedure Testar(const D: string; IsExtra: Boolean);
  var
    DS: TArray<string>;
    K, MaxK, J: Integer;
    Ok: Boolean;
  begin
    DS := D.Split(['\']);
    MaxK := Length(DS);
    if Length(Segs) - 1 < MaxK then
      MaxK := Length(Segs) - 1;
    for K := MaxK downto 1 do
    begin
      Ok := True;
      for J := 0 to K - 1 do
        if not SameText(Segs[J], DS[Length(DS) - K + J]) then
        begin
          Ok := False;
          Break;
        end;
      if Ok then
      begin
        if (K > MelhorK) or ((K = MelhorK) and IsExtra and not MelhorExtra) then
        begin
          MelhorK := K;
          Melhor := D;
          MelhorExtra := IsExtra;
          Ambiguo := False;
        end
        else if (K = MelhorK) and (IsExtra = MelhorExtra) and not SameText(D, Melhor) then
          Ambiguo := True;
        Break;
      end;
    end;
  end;

begin
  Rel := StringReplace(Nome, '/', '\', [rfReplaceAll]);
  Segs := Rel.Split(['\']);
  MelhorK := 0;
  Melhor := '';
  MelhorExtra := False;
  Ambiguo := False;

  for Dest in FPrincipais do
    Testar(Dest, False);
  for Dest in FExtras do
    Testar(Dest, True);

  if MelhorK > 0 then
  begin
    if Ambiguo then
      raise Exception.CreateFmt('A pasta "%s" do ZIP serve para mais de uma pasta do jogo. ' +
        'Inclua também a pasta-pai (ex.: INFOGRAM\%s).', [Segs[0], Segs[0]]);
    Exit(Base + Melhor + '\' + string.Join('\', Copy(Segs, MelhorK, Length(Segs))));
  end;

  if Length(FPrincipais) = 1 then
    Exit(Base + FPrincipais[0] + '\' + Rel);

  raise Exception.CreateFmt('Não sei onde instalar "%s". Coloque os arquivos de cada título ' +
    'dentro de uma pasta com o nome final da pasta dele (ex.: INDARK2).', [Nome]);
end;

procedure TInstalador.ValidarZip;
begin
  if not TZipFile.IsValid(FZip) then
    raise Exception.Create('O arquivo baixado está corrompido ou não é um ZIP válido.');
end;

// Atualização: apaga as pastas do jogo por inteiro (ISOs incluídos) antes de instalar de novo.
procedure TInstalador.ApagarPastas;
var
  Base, Rel, Completo: string;
begin
  if Length(FApagar) = 0 then
    Exit;
  Base := IncludeTrailingPathDelimiter(FPastaJogos);
  Avisar(fiInstalando, 0);
  for Rel in FApagar do
  begin
    if FCancelado then
      Exit;
    // segurança: só pastas de 2 níveis ou mais (nunca INSTALL, ISO, DOS... inteiras)
    if (Pos('\', Rel) = 0) or Rel.Contains('..') or (Pos(':', Rel) > 0) or Rel.StartsWith('\') then
      Continue;
    Completo := Base + Rel;
    if DirectoryExists(Completo) then
      try
        TDirectory.Delete(Completo, True);
      except
        on Exception do
          raise Exception.CreateFmt('Não foi possível apagar a pasta "%s". ' +
            'Feche o jogo e tente novamente.', [Rel]);
      end;
  end;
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
      if Nome.EndsWith('/') or Nome.EndsWith('\') then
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
      ValidarZip;
      ApagarPastas;
      if FCancelado then Exit;
      Descompactar;
      if FCancelado then Exit;
      GravarVersaoInstalada(FPastaJogos, FIdJogo, FVersao);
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

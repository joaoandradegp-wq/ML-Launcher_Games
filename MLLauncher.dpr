program MLLauncher;

uses
  Winapi.Windows,
  Vcl.Forms,
  Funcoes in 'Funcoes.pas',
  Jogos in 'Jogos.pas',
  Motores in 'Motores.pas',
  Catalogo in 'Catalogo.pas',
  Imagens in 'Imagens.pas' {dmImagens: TDataModule},
  Sobre in 'Sobre.pas' {frmSobre},
  Principal in 'Principal.pas' {frmPrincipal},
  Cartoes in 'Cartoes.pas' {frmCartoes},
  Splash in 'Splash.pas',
  Acesso in 'Acesso.pas',
  Login in 'Login.pas',
  RegistroWin in 'RegistroWin.pas',
  Instalador in 'Instalador.pas',
  Atualizador in 'Atualizador.pas';

{$R *.res}

{INSTANCIA UNICA - 02/03}
var
  MutexUnico: THandle;
  {SPLASH - 03/04}
  frmSplash: TfrmSplash;

begin

  {INSTANCIA UNICA - 03/03}
  MutexUnico := CreateMutex(nil, True, 'MLLauncher_InstanciaUnica');
  if GetLastError = ERROR_ALREADY_EXISTS then
  begin
    MessageBox(0, 'O ML Launcher já está aberto.', 'ML Launcher',
      MB_ICONINFORMATION or MB_OK);
    Exit;
  end;

  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := 'ML Launcher';

  {ATUALIZACAO - 02/02}
  if not VerificarAtualizacao then
    Exit;

  {SPLASH - 03/04}
  frmSplash := TfrmSplash.Create(nil);
  try
    frmSplash.Show;
    frmSplash.Update;
    GProgressoImagens := frmSplash.Progresso;

    Application.CreateForm(TdmImagens, dmImagens);
  Application.CreateForm(TfrmPrincipal, frmPrincipal);
  finally
    {SPLASH - 04/04}
    GProgressoImagens := nil;
    frmSplash.Free;
  end;

  Application.Run;
end.
